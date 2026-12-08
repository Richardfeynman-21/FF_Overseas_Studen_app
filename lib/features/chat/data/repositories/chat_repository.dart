import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/models.dart';
import '../../../../core/storage/mock_data_store.dart';
import '../../../../core/storage/mock_data_store_provider.dart';

/// Provider for [ChatRepository].
final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  final dataStore = ref.watch(mockDataStoreProvider);
  return ChatRepository(dataStore: dataStore);
});

/// Repository managing dual-thread messaging operations (AI and Counselor).
class ChatRepository {
  final IMockDataStore _dataStore;

  const ChatRepository({required IMockDataStore dataStore})
      : _dataStore = dataStore;

  /// Fetches message transcript for a specific thread type ('ai' or 'counselor').
  Future<List<ChatMessage>> getMessages({required String threadType}) async {
    return await _dataStore.getMessages(threadType: threadType);
  }

  /// Sends a message into the specified thread and triggers AI/Counselor reply logic.
  Future<ChatMessage> sendMessage({
    required String threadType,
    required String content,
  }) async {
    return await _dataStore.sendMessage(
      threadType: threadType,
      content: content,
    );
  }

  /// Marks all messages in the specified thread as read.
  Future<void> markMessagesRead(String threadType) async {
    await _dataStore.markMessagesRead(threadType);
  }

  /// Registers an immediate advisor callback request into MockDataStore.
  Future<ConsultationBooking> requestAdvisorCallback({
    required String counselorName,
    required String phone,
  }) async {
    return await _dataStore.bookConsultation(
      date: DateTime.now().add(const Duration(hours: 2)),
      slotTime: 'Direct Callback',
      counselorId: 'counselor-sarah-01',
      topic: 'Urgent Callback Request ($counselorName, Phone: $phone)',
    );
  }
}
