import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../pairing/presentation/providers/pairing_provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/widgets/app_avatar.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user    = ref.watch(authStateProvider).value;
    final couple  = ref.watch(coupleProvider).value;
    final partner = ref.watch(partnerProvider).value;

    final daysCount = couple?.anniversaryDate != null
        ? AppDateUtils.daysTogether(couple!.anniversaryDate!)
        : 0;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 20),
              Row(children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Hello, ${user?.name.split(' ').first ?? '...'} 👋',
                      style: AppTextStyles.display3),
                  Text(couple?.coupleName ?? 'Just the two of you',
                      style: AppTextStyles.body2),
                ]),
                const Spacer(),
                AppAvatar(imageUrl: user?.avatarUrl, name: user?.name, radius: 22),
              ]),

              const SizedBox(height: 28),

              // Days Together Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: AppColors.cardShadow,
                ),
                child: Column(children: [
                  Text('$daysCount',
                      style: AppTextStyles.counterHeroNumber.copyWith(color: Colors.white)),
                  const SizedBox(height: 4),
                  const Text('DAYS TOGETHER',
                      style: TextStyle(fontFamily: 'Nunito', fontSize: 12,
                          fontWeight: FontWeight.w600, color: Colors.white70, letterSpacing: 2)),
                  if (couple?.anniversaryDate != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      AppDateUtils.daysUntilAnniversary(couple!.anniversaryDate!) == 0
                          ? '🎉 Happy Anniversary!'
                          : '${AppDateUtils.daysUntilAnniversary(couple.anniversaryDate!)} days until your anniversary',
                      style: const TextStyle(fontFamily: 'Nunito', fontSize: 13, color: Colors.white70),
                    ),
                  ],
                ]),
              ),

              const SizedBox(height: 24),

              // Partner card
              if (partner != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: AppColors.softShadow,
                  ),
                  child: Row(children: [
                    AppAvatar(imageUrl: partner.avatarUrl, name: partner.name, radius: 26,
                        borderColor: partner.isOnline ? AppColors.success : null, borderWidth: 2),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(partner.name, style: AppTextStyles.heading3),
                      Text(partner.isOnline ? '💚 Online now' : 'Offline',
                          style: AppTextStyles.caption.copyWith(
                              color: partner.isOnline ? AppColors.success : AppColors.textMuted)),
                    ])),
                    GestureDetector(
                      onTap: () => context.push('/call/lobby?type=voice'),
                      child: Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(color: AppColors.primaryXLight, borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.call_rounded, color: AppColors.primaryDark, size: 20),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => context.push('/call/lobby?type=video'),
                      child: Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(color: AppColors.primaryXLight, borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.videocam_rounded, color: AppColors.primaryDark, size: 20),
                      ),
                    ),
                  ]),
                ),

              const SizedBox(height: 24),

              Text('Quick Access', style: AppTextStyles.heading3),
              const SizedBox(height: 14),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.35,
                children: [
                  _QuickCard(emoji: '💬', label: 'Chat', onTap: () => context.go('/chat')),
                  _QuickCard(emoji: '📸', label: 'Memories', onTap: () => context.go('/memories')),
                  _QuickCard(emoji: '🎮', label: 'Games', onTap: () => context.push('/games')),
                  _QuickCard(emoji: '🎬', label: 'Watch Together', onTap: () => context.push('/watch')),
                ],
              ),
              const SizedBox(height: 24),
            ]),
          ),
        ),
      ),
    );
  }
}

class _QuickCard extends StatelessWidget {
  const _QuickCard({required this.emoji, required this.label, required this.onTap});
  final String emoji;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(18),
          boxShadow: AppColors.softShadow,
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(emoji, style: const TextStyle(fontSize: 32)),
          const SizedBox(height: 8),
          Text(label, style: AppTextStyles.heading3),
        ]),
      ),
    );
  }
}
