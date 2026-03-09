import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/models/memory_model.dart';
import '../../../../core/services/storage_service.dart';

class MemoryRepository {
  MemoryRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _memories(String coupleId) =>
      _firestore.collection('couples').doc(coupleId).collection('memories');

  Stream<List<MemoryModel>> streamMemories(String coupleId) {
    return _memories(coupleId)
        .orderBy('memoryDate', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(MemoryModel.fromFirestore).toList());
  }

  Future<MemoryModel> addMemory({
    required String coupleId,
    required String title,
    String? caption,
    required File imageFile,
    required DateTime memoryDate,
  }) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final imageUrl = await StorageService.instance.uploadMemoryImage(
      coupleId: coupleId,
      file: imageFile,
    );

    final data = {
      'coupleId': coupleId,
      'title': title.trim(),
      if (caption != null && caption.isNotEmpty) 'caption': caption.trim(),
      'imageUrl': imageUrl,
      'memoryDate': Timestamp.fromDate(memoryDate),
      'createdBy': uid,
      'createdAt': FieldValue.serverTimestamp(),
    };

    final ref = await _memories(coupleId).add(data);
    final doc = await ref.get();
    return MemoryModel.fromFirestore(doc);
  }

  Future<void> updateMemory({
    required String coupleId,
    required String memoryId,
    String? title,
    String? caption,
  }) async {
    final updates = <String, dynamic>{
      if (title != null) 'title': title.trim(),
      if (caption != null) 'caption': caption.trim(),
    };
    await _memories(coupleId).doc(memoryId).update(updates);
  }

  Future<void> deleteMemory({
    required String coupleId,
    required String memoryId,
    String? imageUrl,
  }) async {
    await _memories(coupleId).doc(memoryId).delete();
    if (imageUrl != null && imageUrl.isNotEmpty) {
      await StorageService.instance.deleteByUrl(imageUrl);
    }
  }
}
