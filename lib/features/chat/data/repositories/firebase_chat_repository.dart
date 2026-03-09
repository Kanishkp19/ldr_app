import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/models/message_model.dart';
import '../../../../core/services/storage_service.dart';

class ChatRepository {
  ChatRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _messages(String coupleId) =>
      _firestore.collection('couples').doc(coupleId).collection('messages');

  // ── Stream messages ─────────────────────────────────────────────────────
  Stream<List<MessageModel>> streamMessages(String coupleId, {int limit = 30}) {
    return _messages(coupleId)
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs
            .map(MessageModel.fromFirestore)
            .where((m) => !m.isDeleted)
            .toList());
  }

  // ── Send text ────────────────────────────────────────────────────────────
  Future<void> sendText(String coupleId, String text) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    await _messages(coupleId).add(MessageModel(
      id: '', senderId: uid, type: MessageType.text,
      content: text.trim(), timestamp: DateTime.now(),
    ).toFirestore());
    await _updateLastMessage(coupleId, text.trim());
  }

  // ── Send image ───────────────────────────────────────────────────────────
  Future<void> sendImage(String coupleId, File file) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final url = await StorageService.instance.uploadChatMedia(
      coupleId: coupleId, file: file, type: 'image',
    );
    await _messages(coupleId).add(MessageModel(
      id: '', senderId: uid, type: MessageType.image,
      mediaUrl: url, timestamp: DateTime.now(),
    ).toFirestore());
    await _updateLastMessage(coupleId, '📷 Photo');
  }

  // ── Send voice ───────────────────────────────────────────────────────────
  Future<void> sendVoice(String coupleId, File file, int durationSeconds) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final url = await StorageService.instance.uploadChatMedia(
      coupleId: coupleId, file: file, type: 'voice',
    );
    await _messages(coupleId).add(MessageModel(
      id: '', senderId: uid, type: MessageType.voice,
      mediaUrl: url, mediaDuration: durationSeconds, timestamp: DateTime.now(),
    ).toFirestore());
    await _updateLastMessage(coupleId, '🎤 Voice message');
  }

  // ── Send video ───────────────────────────────────────────────────────────
  Future<void> sendVideo(String coupleId, File file, {String? thumbnailUrl}) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final url = await StorageService.instance.uploadChatMedia(
      coupleId: coupleId, file: file, type: 'video',
    );
    await _messages(coupleId).add(MessageModel(
      id: '', senderId: uid, type: MessageType.video,
      mediaUrl: url, thumbnailUrl: thumbnailUrl, timestamp: DateTime.now(),
    ).toFirestore());
    await _updateLastMessage(coupleId, '🎬 Video');
  }

  // ── Send sticker ─────────────────────────────────────────────────────────
  Future<void> sendSticker(String coupleId, String emoji) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    await _messages(coupleId).add(MessageModel(
      id: '', senderId: uid, type: MessageType.sticker,
      content: emoji, timestamp: DateTime.now(),
    ).toFirestore());
    await _updateLastMessage(coupleId, emoji);
  }

  // ── Send GIF ─────────────────────────────────────────────────────────────
  Future<void> sendGif(String coupleId, String gifUrl) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    await _messages(coupleId).add(MessageModel(
      id: '', senderId: uid, type: MessageType.gif,
      content: gifUrl, timestamp: DateTime.now(),
    ).toFirestore());
    await _updateLastMessage(coupleId, '🎞️ GIF');
  }

  // ── Reactions ────────────────────────────────────────────────────────────
  Future<void> addReaction(String coupleId, String messageId, String emoji) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    await _messages(coupleId).doc(messageId).update({'reactions.$uid': emoji});
  }

  Future<void> removeReaction(String coupleId, String messageId) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    await _messages(coupleId).doc(messageId).update({'reactions.$uid': FieldValue.delete()});
  }

  // ── Mark read ────────────────────────────────────────────────────────────
  Future<void> markAsRead(String coupleId, String myUid) async {
    final unread = await _messages(coupleId)
        .where('senderId', isNotEqualTo: myUid)
        .where('isRead', isEqualTo: false)
        .get();
    final batch = _firestore.batch();
    for (final doc in unread.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  // ── Typing indicator ─────────────────────────────────────────────────────
  Future<void> setTyping(String coupleId, String uid, bool isTyping) =>
      _firestore.collection('couples').doc(coupleId).update({'typing.$uid': isTyping});

  // ── Delete (soft) ────────────────────────────────────────────────────────
  Future<void> deleteMessage(String coupleId, String messageId) =>
      _messages(coupleId).doc(messageId).update({'isDeleted': true});

  // ── Private ──────────────────────────────────────────────────────────────
  Future<void> _updateLastMessage(String coupleId, String preview) =>
      _firestore.collection('couples').doc(coupleId).update({
        'lastMessage': preview,
        'lastMessageAt': FieldValue.serverTimestamp(),
      });
}
