import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/memory_provider.dart';
import '../../domain/models/memory_model.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/widgets/app_text_field.dart';

class MemoriesScreen extends ConsumerStatefulWidget {
  const MemoriesScreen({super.key});

  @override
  ConsumerState<MemoriesScreen> createState() => _MemoriesScreenState();
}

class _MemoriesScreenState extends ConsumerState<MemoriesScreen> {
  final _searchCtrl = TextEditingController();
  bool _gridView = true;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final memories = ref.watch(filteredMemoriesProvider);
    final memAsync = ref.watch(memoriesProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: Column(
            children: [
              // App bar
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('Memories 📸', style: AppTextStyles.display3),
                    ),
                    IconButton(
                      onPressed: () => setState(() => _gridView = !_gridView),
                      icon: Icon(
                        _gridView ? Icons.view_list_rounded : Icons.grid_view_rounded,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    IconButton(
                      onPressed: () => context.push('/memories/add'),
                      icon: Container(
                        width: 36, height: 36,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.add_rounded, color: Colors.white, size: 20),
                      ),
                    ),
                  ],
                ),
              ),

              // Search bar
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: AppTextField(
                  controller: _searchCtrl,
                  hint: 'Search memories...',
                  prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textMuted, size: 20),
                  onChanged: (v) => ref.read(memorySearchQueryProvider.notifier).state = v,
                ),
              ),

              const SizedBox(height: 12),

              // List/Grid
              Expanded(
                child: memAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                  ),
                  error: (e, _) => Center(child: Text('Error: $e', style: AppTextStyles.body2)),
                  data: (_) {
                    if (memories.isEmpty) {
                      return _EmptyMemories(onAdd: () => context.push('/memories/add'));
                    }
                    return _gridView
                        ? _MemoryGrid(memories: memories)
                        : _MemoryList(memories: memories);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MemoryGrid extends StatelessWidget {
  const _MemoryGrid({required this.memories});
  final List<MemoryModel> memories;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.8,
      ),
      itemCount: memories.length,
      itemBuilder: (_, i) => _MemoryCard(memory: memories[i]),
    );
  }
}

class _MemoryList extends StatelessWidget {
  const _MemoryList({required this.memories});
  final List<MemoryModel> memories;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      itemCount: memories.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) => _MemoryListTile(memory: memories[i]),
    );
  }
}

class _MemoryCard extends StatelessWidget {
  const _MemoryCard({required this.memory});
  final MemoryModel memory;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/memories/${memory.id}'),
      child: Hero(
        tag: 'memory_${memory.id}',
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(16),
            boxShadow: AppColors.softShadow,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (memory.imageUrl != null)
                  CachedNetworkImage(
                    imageUrl: memory.imageUrl!,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => Container(
                      color: AppColors.primaryXLight,
                      child: const Icon(Icons.broken_image_rounded, color: AppColors.textMuted),
                    ),
                  )
                else
                  Container(
                    decoration: BoxDecoration(gradient: AppColors.backgroundGradient),
                    child: const Center(child: Text('📝', style: TextStyle(fontSize: 36))),
                  ),
                Positioned(
                  left: 0, right: 0, bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [Colors.black.withOpacity(0.7), Colors.transparent],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(memory.title, style: const TextStyle(fontFamily: 'Nunito', fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white), maxLines: 2, overflow: TextOverflow.ellipsis),
                        Text(AppDateUtils.formatMemoryDate(memory.memoryDate), style: const TextStyle(fontFamily: 'Nunito', fontSize: 10, color: Colors.white60)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MemoryListTile extends StatelessWidget {
  const _MemoryListTile({required this.memory});
  final MemoryModel memory;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/memories/${memory.id}'),
      child: Container(
        height: 90,
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppColors.softShadow,
        ),
        child: Row(children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), bottomLeft: Radius.circular(16)),
            child: SizedBox(
              width: 90, height: 90,
              child: memory.imageUrl != null
                  ? CachedNetworkImage(imageUrl: memory.imageUrl!, fit: BoxFit.cover)
                  : Container(color: AppColors.primaryXLight, child: const Center(child: Text('📝', style: TextStyle(fontSize: 28)))),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(memory.title, style: AppTextStyles.heading3, maxLines: 1, overflow: TextOverflow.ellipsis),
              if (memory.caption != null) ...[
                const SizedBox(height: 2),
                Text(memory.caption!, style: AppTextStyles.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
              const SizedBox(height: 4),
              Text(AppDateUtils.formatMemoryDate(memory.memoryDate), style: AppTextStyles.caption),
            ]),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 18),
          const SizedBox(width: 12),
        ]),
      ),
    );
  }
}

class _EmptyMemories extends StatelessWidget {
  const _EmptyMemories({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(shape: BoxShape.circle, gradient: AppColors.primaryGradient, boxShadow: AppColors.cardShadow),
            child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 36),
          ),
          const SizedBox(height: 20),
          const Text('Your memories live here', style: AppTextStyles.heading2),
          const SizedBox(height: 8),
          const Text('Capture special moments with your partner 💞', style: AppTextStyles.body2, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: onAdd,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(14), boxShadow: AppColors.softShadow),
              child: const Text('Add First Memory', style: AppTextStyles.button),
            ),
          ),
        ]),
      ),
    );
  }
}
