import '../../../../core/models/models.dart';

/// Immutable UI state for the Dual Chat System.
class ChatState {
  final String activeThread; // 'ai' or 'counselor'
  final List<ChatMessage> aiMessages;
  final List<ChatMessage> counselorMessages;
  final bool isLoading;
  final bool isTyping;
  final String? errorMessage;
  final String? successMessage;

  const ChatState({
    this.activeThread = 'ai',
    this.aiMessages = const [],
    this.counselorMessages = const [],
    this.isLoading = false,
    this.isTyping = false,
    this.errorMessage,
    this.successMessage,
  });

  bool get isAIMode => activeThread == 'ai';
  bool get isCounselorMode => activeThread == 'counselor';

  List<ChatMessage> get currentMessages =>
      isAIMode ? aiMessages : counselorMessages;

  int get aiUnreadCount => aiMessages.where((m) => !m.isRead).length;
  int get counselorUnreadCount =>
      counselorMessages.where((m) => !m.isRead).length;

  ChatState copyWith({
    String? activeThread,
    List<ChatMessage>? aiMessages,
    List<ChatMessage>? counselorMessages,
    bool? isLoading,
    bool? isTyping,
    String? errorMessage,
    String? successMessage,
  }) {
    return ChatState(
      activeThread: activeThread ?? this.activeThread,
      aiMessages: aiMessages ?? this.aiMessages,
      counselorMessages: counselorMessages ?? this.counselorMessages,
      isLoading: isLoading ?? this.isLoading,
      isTyping: isTyping ?? this.isTyping,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }
}
