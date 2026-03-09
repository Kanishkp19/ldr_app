import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  final _storage = FirebaseStorage.instance;
  final _uuid = const Uuid();

  /// Upload avatar image, returns download URL
  Future<String> uploadAvatar(String userId, File file) async {
    final ext = p.extension(file.path);
    final ref = _storage.ref('avatars/$userId/avatar$ext');
    final task = await ref.putFile(
      file,
      SettableMetadata(contentType: 'image/${ext.replaceFirst('.', '')}'),
    );
    return await task.ref.getDownloadURL();
  }

  /// Upload a chat media file (image/video/voice), returns download URL
  Future<String> uploadChatMedia({
    required String coupleId,
    required File file,
    required String type, // 'image' | 'video' | 'voice'
  }) async {
    final ext = p.extension(file.path);
    final id = _uuid.v4();
    final ref = _storage.ref('messages/$coupleId/$type/$id$ext');
    final meta = SettableMetadata(
      contentType: switch (type) {
        'image' => 'image/${ext.replaceFirst('.', '')}',
        'video' => 'video/${ext.replaceFirst('.', '')}',
        'voice' => 'audio/m4a',
        _ => 'application/octet-stream',
      },
    );
    final task = await ref.putFile(file, meta);
    return await task.ref.getDownloadURL();
  }

  /// Upload a memory image, returns download URL
  Future<String> uploadMemoryImage({
    required String coupleId,
    required File file,
  }) async {
    final ext = p.extension(file.path);
    final id = _uuid.v4();
    final ref = _storage.ref('memories/$coupleId/$id$ext');
    final task = await ref.putFile(
      file,
      SettableMetadata(
        contentType: 'image/${ext.replaceFirst('.', '')}',
      ),
    );
    return await task.ref.getDownloadURL();
  }

  /// Delete a file by its full download URL
  Future<void> deleteByUrl(String url) async {
    try {
      final ref = _storage.refFromURL(url);
      await ref.delete();
    } catch (_) {
      // File may already be deleted — ignore
    }
  }
}
