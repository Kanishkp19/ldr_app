import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:photo_view/photo_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/date_utils.dart';
import '../../domain/models/memory_model.dart';
import '../providers/memory_provider.dart';

class MemoryDetailScreen extends ConsumerWidget {
  const MemoryDetailScreen({super.key, required this.memoryId});
  final String memoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memories = ref.watch(memoriesProvider).value ?? [];
    final memory = memories.firstWhere(
      (m) => m.id == memoryId,
      orElse: () => MemoryModel(
        id: memoryId,
        coupleId: '',
        createdBy: '',
        title: 'Memory',
        createdAt: DateTime.now(),
        memoryDate: DateTime.now(),
      ),
    );

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Hero image (full bleed)
          if (memory.imageUrl != null)
            Positioned.fill(
              child: Hero(
                tag: 'memory_${memory.id}',
                child: GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => _FullScreenPhoto(url: memory.imageUrl!),
                    ),
                  ),
                  child: Image.network(
                    memory.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: AppColors.primaryXLight,
                      child: const Center(
                        child: Icon(Icons.broken_image_rounded, color: AppColors.textMuted, size: 48),
                      ),
                    ),
                  ),
                ),
              ),
            )
          else
            Container(
              decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
            ),

          // Gradient overlay bottom
          if (memory.imageUrl != null)
            Positioned(
              left: 0, right: 0, bottom: 0,
              child: Container(
                height: 280,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black87, Colors.transparent],
                  ),
                ),
              ),
            ),

          // Top bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(children: [
                GestureDetector(
                  onTap: () => context.pop(),
                  child: Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(color: Colors.black38, shape: BoxShape.circle),
                    child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => _confirmDelete(context, ref, memory),
                  child: Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(color: Colors.black38, shape: BoxShape.circle),
                    child: const Icon(Icons.delete_outline_rounded, color: Colors.white70, size: 20),
                  ),
                ),
              ]),
            ),
          ),

          // Bottom info
          Positioned(
            left: 0, right: 0, bottom: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppDateUtils.formatMemoryDate(memory.memoryDate),
                      style: TextStyle(
                        fontFamily: 'Nunito', fontSize: 12,
                        color: memory.imageUrl != null ? Colors.white60 : AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      memory.title,
                      style: TextStyle(
                        fontFamily: 'DMSerifDisplay', fontSize: 28,
                        color: memory.imageUrl != null ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                    if (memory.caption != null && memory.caption!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        memory.caption!,
                        style: TextStyle(
                          fontFamily: 'Nunito', fontSize: 14,
                          color: memory.imageUrl != null ? Colors.white.withOpacity(0.8) : AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, MemoryModel memory) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete memory?', style: AppTextStyles.heading3),
        content: const Text(
          'This memory will be permanently deleted for both of you.',
          style: AppTextStyles.body2,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await ref.read(memoryNotifierProvider.notifier).deleteMemory(memory.id, memory.imageUrl);
      if (context.mounted) context.pop();
    }
  }
}

class _FullScreenPhoto extends StatelessWidget {
  const _FullScreenPhoto({required this.url});
  final String url;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PhotoView(imageProvider: NetworkImage(url)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(color: Colors.black45, shape: BoxShape.circle),
                  child: const Icon(Icons.close_rounded, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
