/// ChatMessage domain model for dual-thread communication (AI Assistant & Counselor).
class ChatMessage {
  final String id;
  final String threadType; // 'counselor' or 'ai'
  final String senderId;
  final String senderName;
  final String senderRole; // 'student', 'counselor', 'ai'
  final String content;
  final DateTime timestamp;
  final bool isRead;
  final String?
      embeddedWidgetType; // 'advisor_card', 'shortlist_timeline', 'vault_shortcut', 'scholarship_calculator'
  final Map<String, dynamic>? widgetPayload;

  const ChatMessage({
    required this.id,
    required this.threadType,
    required this.senderId,
    required this.senderName,
    required this.senderRole,
    required this.content,
    required this.timestamp,
    this.isRead = true,
    this.embeddedWidgetType,
    this.widgetPayload,
  });

  bool get isFromStudent => senderRole == 'student';

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: json['id'] as String,
        threadType: json['threadType'] as String? ?? 'counselor',
        senderId: json['senderId'] as String,
        senderName: json['senderName'] as String,
        senderRole: json['senderRole'] as String,
        content: json['content'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        isRead: json['isRead'] as bool? ?? true,
        embeddedWidgetType: json['embeddedWidgetType'] as String?,
        widgetPayload: json['widgetPayload'] as Map<String, dynamic>?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'threadType': threadType,
        'senderId': senderId,
        'senderName': senderName,
        'senderRole': senderRole,
        'content': content,
        'timestamp': timestamp.toIso8601String(),
        'isRead': isRead,
        'embeddedWidgetType': embeddedWidgetType,
        'widgetPayload': widgetPayload,
      };

  ChatMessage copyWith({
    String? id,
    String? threadType,
    String? senderId,
    String? senderName,
    String? senderRole,
    String? content,
    DateTime? timestamp,
    bool? isRead,
    String? embeddedWidgetType,
    Map<String, dynamic>? widgetPayload,
  }) =>
      ChatMessage(
        id: id ?? this.id,
        threadType: threadType ?? this.threadType,
        senderId: senderId ?? this.senderId,
        senderName: senderName ?? this.senderName,
        senderRole: senderRole ?? this.senderRole,
        content: content ?? this.content,
        timestamp: timestamp ?? this.timestamp,
        isRead: isRead ?? this.isRead,
        embeddedWidgetType: embeddedWidgetType ?? this.embeddedWidgetType,
        widgetPayload: widgetPayload ?? this.widgetPayload,
      );
}
