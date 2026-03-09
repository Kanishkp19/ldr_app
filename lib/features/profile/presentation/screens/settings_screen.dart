import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../pairing/presentation/providers/pairing_provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final couple = ref.watch(coupleProvider).value;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Settings')),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _Section(title: 'Relationship', children: [
              _Tile(
                label: 'Couple Name',
                subtitle: couple?.coupleName ?? 'Set a couple name',
                icon: Icons.favorite_rounded,
                onTap: () => _editCoupleName(context, ref, couple?.coupleName),
              ),
              _Tile(
                label: 'Anniversary Date',
                subtitle: couple?.anniversaryDate != null
                    ? '${couple!.anniversaryDate!.day}/${couple.anniversaryDate!.month}/${couple.anniversaryDate!.year}'
                    : 'Set your anniversary',
                icon: Icons.cake_rounded,
                onTap: () => _editAnniversary(context, ref, couple?.anniversaryDate),
              ),
            ]),
            const SizedBox(height: 20),
            _Section(title: 'App', children: [
              _Tile(label: 'Theme', icon: Icons.palette_rounded, onTap: () => context.push('/profile/theme')),
            ]),
            const SizedBox(height: 20),
            _Section(title: 'Account', children: [
              _Tile(
                label: 'Sign Out',
                icon: Icons.logout_rounded,
                color: AppColors.error,
                onTap: () => ref.read(authNotifierProvider.notifier).signOut(),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Future<void> _editCoupleName(BuildContext context, WidgetRef ref, String? current) async {
    final ctrl = TextEditingController(text: current);
    final result = await showDialog<String>(context: context, builder: (_) => AlertDialog(
      title: const Text('Couple Name'),
      content: TextField(controller: ctrl, decoration: const InputDecoration(hintText: 'e.g. Team ❤️')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.pop(context, ctrl.text.trim()), child: const Text('Save')),
      ],
    ));
    if (result != null && result.isNotEmpty) {
      await ref.read(pairingRepositoryProvider).updateCoupleName(
        ref.read(coupleProvider).value!.id, result);
    }
  }

  Future<void> _editAnniversary(BuildContext context, WidgetRef ref, DateTime? current) async {
    final date = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      await ref.read(pairingRepositoryProvider).updateAnniversaryDate(
        ref.read(coupleProvider).value!.id, date);
    }
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 10),
        child: Text(title, style: AppTextStyles.label.copyWith(letterSpacing: 1.5, fontWeight: FontWeight.w700)),
      ),
      Container(
        decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(18), boxShadow: AppColors.softShadow),
        child: Column(children: children),
      ),
    ]);
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.label, required this.icon, required this.onTap, this.subtitle, this.color});
  final String label;
  final String? subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppColors.primary),
      title: Text(label, style: AppTextStyles.body1.copyWith(color: color)),
      subtitle: subtitle != null ? Text(subtitle!, style: AppTextStyles.caption) : null,
      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
      onTap: onTap,
    );
  }
}
