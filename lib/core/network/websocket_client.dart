import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../constants/api_constants.dart';
import '../constants/app_constants.dart';
import '../errors/exceptions.dart';
import '../storage/secure_storage_service.dart';

/// Connection states for real-time WebSocket communication
enum WsConnectionState {
  disconnected,
  connecting,
  connected,
  reconnecting,
  failed,
}

/// Provider for WebSocketClient singleton
final webSocketClientProvider = Provider<WebSocketClient>((ref) {
  final storageService = ref.watch(secureStorageServiceProvider);
  final client = WebSocketClient(storageService: storageService);
  ref.onDispose(() {
    client.dispose();
  });
  return client;
});

/// Production-grade WebSocket client managing real-time chat, counselor typing
/// indicators, push notifications, and online presence.
///
/// Features:
/// - Secure token-authenticated handshake
/// - 30-second Ping/Pong heartbeat keeper
/// - Exponential backoff auto-reconnect
/// - Broadcast streams for message dispatching and connection health
class WebSocketClient {
  final SecureStorageService _storageService;

  WebSocketChannel? _channel;
  StreamSubscription? _channelSubscription;
  Timer? _heartbeatTimer;
  Timer? _reconnectTimer;

  WsConnectionState _state = WsConnectionState.disconnected;
  int _reconnectAttempts = 0;
  bool _isManuallyClosed = false;
  String? _cachedToken;

  // Broadcast Controllers
  final _messageController = StreamController<Map<String, dynamic>>.broadcast();
  final _statusController = StreamController<WsConnectionState>.broadcast();
  final _rawMessageController = StreamController<dynamic>.broadcast();

  WebSocketClient({
    required SecureStorageService storageService,
  }) : _storageService = storageService;

  // ---------------------------------------------------------------------------
  // Public Getters & Streams
  // ---------------------------------------------------------------------------

  WsConnectionState get state => _state;
  bool get isConnected => _state == WsConnectionState.connected;

  /// Stream of parsed JSON WebSocket messages (chat, typing, presence, ack)
  Stream<Map<String, dynamic>> get messageStream => _messageController.stream;

  /// Stream of WebSocket connection lifecycle changes
  Stream<WsConnectionState> get statusStream => _statusController.stream;

  /// Stream of raw WebSocket payloads
  Stream<dynamic> get rawStream => _rawMessageController.stream;

  // ---------------------------------------------------------------------------
  // Connection Lifecycle
  // ---------------------------------------------------------------------------

  /// Connects to WebSocket server using stored or provided JWT token
  Future<void> connect([String? explicitToken]) async {
    if (_state == WsConnectionState.connected ||
        _state == WsConnectionState.connecting) {
      return;
    }

    _isManuallyClosed = false;
    _updateState(WsConnectionState.connecting);

    final token = explicitToken ?? await _storageService.getAccessToken();
    if (token == null || token.isEmpty) {
      _updateState(WsConnectionState.disconnected);
      throw const UnauthorizedException(
        message: 'Cannot connect to WebSocket without a valid JWT token.',
      );
    }

    _cachedToken = token;
    _establishConnection(token);
  }

  void _establishConnection(String token) {
    try {
      final uri = Uri.parse('${ApiConstants.wsBaseUrl}?token=$token');

      _channel = WebSocketChannel.connect(
        uri,
        protocols: ['orbit-chat-v1'],
      );

      _channelSubscription = _channel!.stream.listen(
        _onMessageReceived,
        onDone: _onConnectionClosed,
        onError: _onConnectionError,
        cancelOnError: true,
      );

      _reconnectAttempts = 0;
      _updateState(WsConnectionState.connected);
      _startHeartbeat();

      if (kDebugMode) {
        debugPrint('[WebSocket] Connected successfully to $uri');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[WebSocket] Connect error: $e');
      }
      _onConnectionError(e);
    }
  }

  // ---------------------------------------------------------------------------
  // Heartbeat (Ping/Pong)
  // ---------------------------------------------------------------------------

  void _startHeartbeat() {
    _stopHeartbeat();
    _heartbeatTimer = Timer.periodic(AppConstants.wsHeartbeatInterval, (timer) {
      if (_state == WsConnectionState.connected) {
        sendPing();
      }
    });
  }

  void _stopHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }

  /// Sends standard ping payload to keep connection alive
  void sendPing() {
    sendMessage({
      'type': 'ping',
      'timestamp': DateTime.now().toUtc().toIso8601String(),
    });
  }

  // ---------------------------------------------------------------------------
  // Message Handlers
  // ---------------------------------------------------------------------------

  void _onMessageReceived(dynamic rawData) {
    _rawMessageController.add(rawData);

    try {
      if (rawData is String) {
        final decoded = jsonDecode(rawData);
        if (decoded is Map<String, dynamic>) {
          // Handle heartbeat pong response
          if (decoded['type'] == 'pong') {
            return;
          }
          _messageController.add(decoded);
        }
      } else if (rawData is Map<String, dynamic>) {
        _messageController.add(rawData);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[WebSocket] Message decode error: $e | Raw: $rawData');
      }
    }
  }

  void _onConnectionClosed() {
    _stopHeartbeat();
    if (kDebugMode) {
      debugPrint('[WebSocket] Connection closed.');
    }

    if (!_isManuallyClosed) {
      _scheduleReconnect();
    } else {
      _updateState(WsConnectionState.disconnected);
    }
  }

  void _onConnectionError(dynamic error) {
    _stopHeartbeat();
    if (kDebugMode) {
      debugPrint('[WebSocket] Error occurred: $error');
    }

    if (!_isManuallyClosed) {
      _scheduleReconnect();
    } else {
      _updateState(WsConnectionState.failed);
    }
  }

  // ---------------------------------------------------------------------------
  // Auto-Reconnection (Exponential Backoff)
  // ---------------------------------------------------------------------------

  void _scheduleReconnect() {
    if (_isManuallyClosed) return;

    _reconnectTimer?.cancel();

    if (_reconnectAttempts >= AppConstants.wsMaxReconnectAttempts) {
      if (kDebugMode) {
        debugPrint('[WebSocket] Max reconnect attempts reached.');
      }
      _updateState(WsConnectionState.failed);
      return;
    }

    _reconnectAttempts++;
    _updateState(WsConnectionState.reconnecting);

    // Calculate exponential delay with jitter: 2s, 4s, 8s, 16s, up to 32s
    final baseSeconds = min(
      AppConstants.wsMaxReconnectDelay.inSeconds,
      pow(2, _reconnectAttempts).toInt(),
    );
    final jitter = Random().nextInt(1000);
    final delay = Duration(milliseconds: (baseSeconds * 1000) + jitter);

    if (kDebugMode) {
      debugPrint(
          '[WebSocket] Reconnecting in ${delay.inSeconds}s (attempt $_reconnectAttempts)');
    }

    _reconnectTimer = Timer(delay, () async {
      final token = _cachedToken ?? await _storageService.getAccessToken();
      if (token != null && token.isNotEmpty && !_isManuallyClosed) {
        _establishConnection(token);
      } else {
        _updateState(WsConnectionState.disconnected);
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Messaging Actions
  // ---------------------------------------------------------------------------

  /// Sends a structured JSON object over the WebSocket channel
  bool sendMessage(Map<String, dynamic> data) {
    if (_state != WsConnectionState.connected || _channel == null) {
      if (kDebugMode) {
        debugPrint('[WebSocket] Cannot send message: client is not connected.');
      }
      return false;
    }

    try {
      final jsonString = jsonEncode(data);
      _channel!.sink.add(jsonString);
      return true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[WebSocket] Send failed: $e');
      }
      return false;
    }
  }

  /// Sends raw text string over the WebSocket channel
  bool sendText(String text) {
    if (_state != WsConnectionState.connected || _channel == null) return false;
    try {
      _channel!.sink.add(text);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Sends chat message payload
  bool sendChatMessage({
    required String conversationId,
    required String content,
    String? clientMessageId,
    List<String>? attachmentUrls,
  }) {
    return sendMessage({
      'type': 'chat_message',
      'conversation_id': conversationId,
      'client_id':
          clientMessageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
      'content': content,
      'attachments': attachmentUrls ?? [],
      'sent_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  /// Sends real-time typing indicator
  bool sendTypingStatus({
    required String conversationId,
    required bool isTyping,
  }) {
    return sendMessage({
      'type': 'typing_status',
      'conversation_id': conversationId,
      'is_typing': isTyping,
    });
  }

  /// Marks a specific conversation's incoming messages as read
  bool markConversationRead({
    required String conversationId,
    required String lastMessageId,
  }) {
    return sendMessage({
      'type': 'mark_read',
      'conversation_id': conversationId,
      'last_message_id': lastMessageId,
    });
  }

  // ---------------------------------------------------------------------------
  // Disconnect & Cleanup
  // ---------------------------------------------------------------------------

  void _updateState(WsConnectionState newState) {
    if (_state != newState) {
      _state = newState;
      _statusController.add(newState);
    }
  }

  /// Manually disconnects and disables auto-reconnection
  Future<void> disconnect() async {
    _isManuallyClosed = true;
    _stopHeartbeat();
    _reconnectTimer?.cancel();
    await _channelSubscription?.cancel();
    await _channel?.sink.close();
    _channel = null;
    _updateState(WsConnectionState.disconnected);
  }

  /// Releases all stream controllers and active timers
  void dispose() {
    disconnect();
    _messageController.close();
    _statusController.close();
    _rawMessageController.close();
  }
}
