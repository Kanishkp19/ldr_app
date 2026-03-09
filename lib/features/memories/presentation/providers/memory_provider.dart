import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/memory_model.dart';
import '../../data/repositories/firebase_memory_repository.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

final memoryRepositoryProvider = Provider<MemoryRepository>((ref) {
  return MemoryRepository();
});

final memoriesProvider = StreamProvider<List<MemoryModel>>((ref) {
  final coupleId = ref.watch(authStateProvider).value?.coupleId;
  if (coupleId == null) return const Stream.empty();
  return ref.watch(memoryRepositoryProvider).streamMemories(coupleId);
});

// Filtered / searched memories
final memorySearchQueryProvider = StateProvider<String>((ref) => '');

final filteredMemoriesProvider = Provider<List<MemoryModel>>((ref) {
  final memories = ref.watch(memoriesProvider).value ?? [];
  final query = ref.watch(memorySearchQueryProvider).toLowerCase();
  if (query.isEmpty) return memories;
  return memories.where((m) {
    return m.title.toLowerCase().contains(query) ||
        (m.caption?.toLowerCase().contains(query) ?? false);
  }).toList();
});

class MemoryNotifier extends StateNotifier<AsyncValue<void>> {
  MemoryNotifier(this._repo, this._coupleId)
      : super(const AsyncValue.data(null));

  final MemoryRepository _repo;
  final String _coupleId;

  Future<void> add({
    required String title,
    String? caption,
    required File imageFile,
    required DateTime memoryDate,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _repo.addMemory(
        coupleId: _coupleId,
        title: title,
        caption: caption,
        imageFile: imageFile,
        memoryDate: memoryDate,
      ),
    );
  }

  // Method named 'deleteMemory' for external callers
  Future<void> deleteMemory(String memoryId, String? imageUrl) async {
    state = await AsyncValue.guard(
      () => _repo.deleteMemory(
        coupleId: _coupleId,
        memoryId: memoryId,
        imageUrl: imageUrl,
      ),
    );
  }

  // Alias for backward compat
  Future<void> delete(String memoryId, String? imageUrl) =>
      deleteMemory(memoryId, imageUrl);
}

final memoryNotifierProvider =
    StateNotifierProvider.autoDispose<MemoryNotifier, AsyncValue<void>>((ref) {
  final coupleId = ref.watch(authStateProvider).value?.coupleId ?? '';
  return MemoryNotifier(ref.watch(memoryRepositoryProvider), coupleId);
});
