import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/chat_repository.dart';
import 'chat_state.dart';

/// Provider for [ChatNotifier].
final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  final repository = ref.watch(chatRepositoryProvider);
  return ChatNotifier(repository: repository)..loadMessages();
});

/// StateNotifier managing dual-chat conversation streams, typing simulation, and widget actions.
class ChatNotifier extends StateNotifier<ChatState> {
  final ChatRepository _repository;

  ChatNotifier({required ChatRepository repository})
      : _repository = repository,
        super(const ChatState());

  /// Loads both AI Assistant and Assigned Counselor message histories.
  Future<void> loadMessages() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final aiList = await _repository.getMessages(threadType: 'ai');
      final counselorList =
          await _repository.getMessages(threadType: 'counselor');

      state = state.copyWith(
        isLoading: false,
        aiMessages: aiList,
        counselorMessages: counselorList,
      );

      await _repository.markMessagesRead(state.activeThread);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load messages: $e',
      );
    }
  }

  /// Switches active conversation thread between 'ai' and 'counselor'.
  Future<void> switchThread(String threadType) async {
    if (state.activeThread == threadType) return;
    state = state.copyWith(activeThread: threadType, isTyping: false);
    try {
      await _repository.markMessagesRead(threadType);
      final updatedList = await _repository.getMessages(threadType: threadType);
      if (threadType == 'ai') {
        state = state.copyWith(aiMessages: updatedList);
      } else {
        state = state.copyWith(counselorMessages: updatedList);
      }
    } catch (_) {}
  }

  /// Sends a student message into the active thread and handles bot/counselor replies.
  Future<void> sendMessage(String text) async {
    final cleanText = text.trim();
    if (cleanText.isEmpty) return;

    final currentThread = state.activeThread;

    // Set typing state to simulate intelligence response
    state = state.copyWith(isTyping: true, errorMessage: null);

    try {
      // 1. Send student message into MockDataStore (generates student msg + reply)
      await _repository.sendMessage(
        threadType: currentThread,
        content: cleanText,
      );

      // 2. Fetch updated conversation history
      final updatedMessages =
          await _repository.getMessages(threadType: currentThread);

      if (currentThread == 'ai') {
        state = state.copyWith(
          isTyping: false,
          aiMessages: updatedMessages,
        );
      } else {
        state = state.copyWith(
          isTyping: false,
          counselorMessages: updatedMessages,
        );
      }
    } catch (e) {
      state = state.copyWith(
        isTyping: false,
        errorMessage: 'Failed to send message: $e',
      );
    }
  }

  /// Requests an urgent callback from the counselor.
  Future<bool> requestCallback({
    required String counselorName,
    required String phone,
  }) async {
    try {
      await _repository.requestAdvisorCallback(
        counselorName: counselorName,
        phone: phone,
      );
      state = state.copyWith(
        successMessage:
            'Callback requested! $counselorName will call you shortly.',
      );
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to request callback: $e');
      return false;
    }
  }

  void clearMessages() {
    state = state.copyWith(errorMessage: null, successMessage: null);
  }
}
