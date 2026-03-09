import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/theme_provider.dart';
import '../../domain/models/app_theme_model.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/gradient_scaffold.dart';

class ThemeSelectionScreen extends ConsumerWidget {
  const ThemeSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTheme = ref.watch(themeProvider);

    return GradientScaffold(
      appBar: AppBar(
        title: const Text('App Themes 🎨'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text('Choose your vibe', style: AppTextStyles.heading2),
            const SizedBox(height: 4),
            Text('Your partner will see the same theme 💞', style: AppTextStyles.body3),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 0.85,
                ),
                itemCount: AppThemeModel.all.length,
                itemBuilder: (_, i) {
                  final theme = AppThemeModel.all[i];
                  final isSelected = theme.id == currentTheme.id;
                  return _ThemeCard(
                    theme: theme,
                    isSelected: isSelected,
                    onTap: () {
                      ref.read(themeProvider.notifier).setTheme(theme);
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _ThemeCard extends StatelessWidget {
  const _ThemeCard({
    required this.theme,
    required this.isSelected,
    required this.onTap,
  });

  final AppThemeModel theme;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected
              ? [BoxShadow(color: theme.primaryColor.withOpacity(0.4), blurRadius: 16, offset: const Offset(0, 6))]
              : AppColors.softShadow,
          border: isSelected
              ? Border.all(color: theme.primaryDarkColor, width: 2.5)
              : Border.all(color: Colors.transparent, width: 2.5),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Gradient bg preview
              Container(
                decoration: BoxDecoration(gradient: theme.backgroundGradient),
              ),

              // Mini chat preview
              Positioned(
                left: 12, right: 12, top: 14, bottom: 52,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Partner bubble
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      constraints: const BoxConstraints(maxWidth: 90),
                      decoration: BoxDecoration(
                        color: theme.bubblePartnerColor,
                        borderRadius: const BorderRadius.only(
                          topRight: Radius.circular(12),
                          bottomLeft: Radius.circular(12),
                          bottomRight: Radius.circular(12),
                        ),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 4)],
                      ),
                      child: Container(height: 6, width: 60, color: theme.primaryColor.withOpacity(0.3), margin: const EdgeInsets.symmetric(vertical: 2)),
                    ),
                    // Self bubble
                    Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        constraints: const BoxConstraints(maxWidth: 80),
                        decoration: BoxDecoration(
                          gradient: theme.primaryGradient,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(12),
                            topRight: Radius.circular(12),
                            bottomLeft: Radius.circular(12),
                          ),
                        ),
                        child: Container(height: 6, width: 50, color: Colors.white.withOpacity(0.5), margin: const EdgeInsets.symmetric(vertical: 2)),
                      ),
                    ),
                  ],
                ),
              ),

              // Bottom label
              Positioned(
                left: 0, right: 0, bottom: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: theme.cardColor.withOpacity(0.95),
                  ),
                  child: Row(children: [
                    Text(theme.emoji, style: const TextStyle(fontSize: 16)),
                    const SizedBox(width: 6),
                    Expanded(child: Text(theme.name, style: AppTextStyles.label, overflow: TextOverflow.ellipsis)),
                    if (theme.isPremium)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFFFFD700), Color(0xFFFFA500)]),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text('✦', style: TextStyle(fontSize: 9, color: Colors.white)),
                      ),
                    if (isSelected)
                      Icon(Icons.check_circle_rounded, color: theme.primaryDarkColor, size: 18),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
