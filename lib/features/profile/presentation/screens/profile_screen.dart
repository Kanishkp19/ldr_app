import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../pairing/presentation/providers/pairing_provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/widgets/app_avatar.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user   = ref.watch(authStateProvider).value;
    final couple = ref.watch(coupleProvider).value;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(children: [
              const SizedBox(height: 24),
              Row(children: [
                Text('Profile', style: AppTextStyles.display3),
                const Spacer(),
                IconButton(
                  onPressed: () => context.push('/profile/settings'),
                  icon: const Icon(Icons.settings_rounded, color: AppColors.textSecondary),
                ),
              ]),
              const SizedBox(height: 24),
              AppAvatar(imageUrl: user?.avatarUrl, name: user?.name, radius: 48,
                  borderColor: AppColors.primaryLight, borderWidth: 3),
              const SizedBox(height: 14),
              Text(user?.name ?? '...', style: AppTextStyles.heading1),
              Text(user?.email ?? '', style: AppTextStyles.body2),
              const SizedBox(height: 8),
              if (couple?.anniversaryDate != null)
                Text('${AppDateUtils.daysTogether(couple!.anniversaryDate!)} days together 💕',
                    style: AppTextStyles.body2.copyWith(color: AppColors.primaryDark)),
              const SizedBox(height: 28),
              // Menu items
              _MenuItem(icon: Icons.edit_rounded, label: 'Edit Profile', onTap: () => context.push('/profile/edit')),
              _MenuItem(icon: Icons.palette_rounded, label: 'Theme', onTap: () => context.push('/profile/theme')),
              _MenuItem(icon: Icons.settings_rounded, label: 'Settings', onTap: () => context.push('/profile/settings')),
              _MenuItem(icon: Icons.logout_rounded, label: 'Sign Out', color: AppColors.error,
                  onTap: () async {
                    await ref.read(authNotifierProvider.notifier).signOut();
                  }),
              const SizedBox(height: 40),
            ]),
          ),
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({required this.icon, required this.label, required this.onTap, this.color});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppColors.softShadow,
        ),
        child: Row(children: [
          Icon(icon, color: color ?? AppColors.primary, size: 22),
          const SizedBox(width: 14),
          Text(label, style: AppTextStyles.body1.copyWith(
            color: color ?? AppColors.textPrimary, fontWeight: FontWeight.w600)),
          const Spacer(),
          Icon(Icons.chevron_right_rounded, color: color ?? AppColors.textMuted, size: 20),
        ]),
      ),
    );
  }
}
