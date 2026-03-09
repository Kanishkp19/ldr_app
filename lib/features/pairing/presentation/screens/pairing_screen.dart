import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/pairing_provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/utils/validators.dart';

class PairingScreen extends ConsumerStatefulWidget {
  const PairingScreen({super.key});

  @override
  ConsumerState<PairingScreen> createState() => _PairingScreenState();
}

class _PairingScreenState extends ConsumerState<PairingScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _codeCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  String? _myCode;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadMyCode();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadMyCode() async {
    try {
      final code =
          await ref.read(pairingNotifierProvider.notifier).generateCode();
      if (mounted) setState(() => _myCode = code);
    } catch (_) {}
  }

  Future<void> _redeemCode() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await ref
          .read(pairingNotifierProvider.notifier)
          .redeemCode(_codeCtrl.text.trim().toUpperCase());
      if (mounted) context.go('/home');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _copyCode() {
    if (_myCode == null) return;
    Clipboard.setData(ClipboardData(text: _myCode!));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Code copied to clipboard!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              children: [
                const SizedBox(height: 40),

                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.primaryGradient,
                    boxShadow: AppColors.cardShadow,
                  ),
                  child: const Icon(
                    Icons.favorite_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(height: 20),
                const Text('Find your person', style: AppTextStyles.display2),
                const SizedBox(height: 8),
                const Text(
                  'Share a code to connect with your partner',
                  style: AppTextStyles.body2,
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 32),

                // Tab bar
                Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.bgInput,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicator: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius: BorderRadius.circular(11),
                      boxShadow: AppColors.softShadow,
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    dividerColor: Colors.transparent,
                    labelColor: AppColors.textPrimary,
                    unselectedLabelColor: AppColors.textMuted,
                    labelStyle: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    tabs: const [
                      Tab(text: 'Share My Code'),
                      Tab(text: 'Enter Code'),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _ShareCodeTab(
                        code: _myCode,
                        onCopy: _copyCode,
                        onRefresh: _loadMyCode,
                      ),
                      _EnterCodeTab(
                        formKey: _formKey,
                        controller: _codeCtrl,
                        loading: _loading,
                        onRedeem: _redeemCode,
                      ),
                    ],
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

class _ShareCodeTab extends StatelessWidget {
  const _ShareCodeTab({
    required this.code,
    required this.onCopy,
    required this.onRefresh,
  });

  final String? code;
  final VoidCallback onCopy;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Code display
        Container(
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(24),
            boxShadow: AppColors.cardShadow,
          ),
          child: Column(
            children: [
              Text(
                'Your invite code',
                style: AppTextStyles.body3,
              ),
              const SizedBox(height: 16),
              code != null
                  ? _CodeDisplay(code: code!)
                  : const SizedBox(
                      height: 60,
                      child: Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
              const SizedBox(height: 16),
              Text(
                'Expires in 48 hours · Single use',
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        AppButton(
          label: 'Copy Code',
          onPressed: onCopy,
          icon: const Icon(Icons.copy_rounded, color: Colors.white, size: 18),
        ),

        const SizedBox(height: 12),

        TextButton.icon(
          onPressed: onRefresh,
          icon: const Icon(Icons.refresh_rounded, size: 16),
          label: const Text('Generate new code'),
        ),

        const Spacer(),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primaryXLight,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                color: AppColors.primaryDark,
                size: 18,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Share this code with your partner. Once they enter it, you\'ll be connected forever.',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _CodeDisplay extends StatelessWidget {
  const _CodeDisplay({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: code.split('').asMap().entries.map((entry) {
        return Padding(
          padding: EdgeInsets.only(right: entry.key < code.length - 1 ? 8 : 0),
          child: Container(
            width: 42,
            height: 52,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Center(
              child: Text(
                entry.value,
                style: const TextStyle(
                  fontFamily: 'DMSerifDisplay',
                  fontSize: 22,
                  color: Colors.white,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _EnterCodeTab extends StatelessWidget {
  const _EnterCodeTab({
    required this.formKey,
    required this.controller,
    required this.loading,
    required this.onRedeem,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController controller;
  final bool loading;
  final VoidCallback onRedeem;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(24),
              boxShadow: AppColors.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Enter partner\'s code',
                  style: AppTextStyles.body2,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: controller,
                  hint: 'ABC123',
                  maxLength: 6,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.done,
                  validator: Validators.inviteCode,
                  onSubmitted: (_) => onRedeem(),
                  prefixIcon: const Icon(
                    Icons.link_rounded,
                    color: AppColors.textMuted,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          AppButton(
            label: 'Connect with Partner',
            onPressed: onRedeem,
            isLoading: loading,
            icon: const Icon(
              Icons.favorite_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),

          const Spacer(),

          Text(
            'Ask your partner to share their 6-character code from the "Share My Code" tab.',
            style: AppTextStyles.caption,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
