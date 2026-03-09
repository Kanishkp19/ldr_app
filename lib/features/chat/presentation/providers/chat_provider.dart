import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/message_model.dart';
import '../../data/repositories/firebase_chat_repository.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository();
});

// Current couple ID shorthand
final _coupleIdProvider = Provider<String?>((ref) {
  return ref.watch(authStateProvider).value?.coupleId;
});

// ── Messages stream ────────────────────────────────────────────────────────

final messagesProvider = StreamProvider<List<MessageModel>>((ref) {
  final coupleId = ref.watch(_coupleIdProvider);
  if (coupleId == null) return const Stream.empty();
  return ref.watch(chatRepositoryProvider).streamMessages(coupleId);
});

// ── Chat actions notifier ──────────────────────────────────────────────────

class ChatNotifier extends StateNotifier<bool> {
  ChatNotifier(this._repo, this._coupleId) : super(false);

  final ChatRepository _repo;
  final String _coupleId;

  Future<void> sendText(String text) => _repo.sendText(_coupleId, text);

  Future<void> sendImage(File file) => _repo.sendImage(_coupleId, file);

  Future<void> sendVoice(File file, int duration) =>
      _repo.sendVoice(_coupleId, file, duration);

  Future<void> sendVideo(File file, {String? thumbnail}) =>
      _repo.sendVideo(_coupleId, file, thumbnailUrl: thumbnail);

  Future<void> sendSticker(String emoji) =>
      _repo.sendSticker(_coupleId, emoji);

  Future<void> sendGif(String gifUrl) =>
      _repo.sendGif(_coupleId, gifUrl);

  Future<void> addReaction(String messageId, String emoji) =>
      _repo.addReaction(_coupleId, messageId, emoji);

  Future<void> removeReaction(String messageId) =>
      _repo.removeReaction(_coupleId, messageId);

  Future<void> markRead(String myUid) =>
      _repo.markAsRead(_coupleId, myUid);

  Future<void> setTyping(String uid, bool typing) =>
      _repo.setTyping(_coupleId, uid, typing);

  Future<void> deleteMessage(String messageId) =>
      _repo.deleteMessage(_coupleId, messageId);
}

final chatNotifierProvider =
    StateNotifierProvider.autoDispose<ChatNotifier, bool>((ref) {
  final coupleId = ref.watch(_coupleIdProvider) ?? '';
  return ChatNotifier(ref.watch(chatRepositoryProvider), coupleId);
});
