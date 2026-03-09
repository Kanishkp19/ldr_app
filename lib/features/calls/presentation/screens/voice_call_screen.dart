import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/call_provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../pairing/presentation/providers/pairing_provider.dart';

class VoiceCallScreen extends ConsumerStatefulWidget {
  const VoiceCallScreen({super.key});

  @override
  ConsumerState<VoiceCallScreen> createState() => _VoiceCallScreenState();
}

class _VoiceCallScreenState extends ConsumerState<VoiceCallScreen>
    with TickerProviderStateMixin {
  late final AnimationController _waveCtrl;
  Timer? _durationTimer;
  int _durationSec = 0;

  @override
  void initState() {
    super.initState();
    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _durationSec++);
    });
  }

  @override
  void dispose() {
    _waveCtrl.dispose();
    _durationTimer?.cancel();
    super.dispose();
  }

  String get _durationLabel {
    final m = (_durationSec ~/ 60).toString().padLeft(2, '0');
    final s = (_durationSec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _endCall() async {
    await ref.read(callNotifierProvider.notifier).endCall();
    if (mounted) context.go('/chat');
  }

  @override
  Widget build(BuildContext context) {
    final partner = ref.watch(partnerProvider).value;
    final controls = ref.watch(callControlsProvider);
    final n = ref.read(callControlsProvider.notifier);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 60),

              // Partner avatar
              AppAvatar(
                imageUrl: partner?.avatarUrl,
                name: partner?.name ?? 'Partner',
                radius: 50,
                borderColor: Colors.white,
                borderWidth: 3,
              ),
              const SizedBox(height: 16),
              Text(partner?.name ?? 'Partner', style: AppTextStyles.display2),
              const SizedBox(height: 6),
              const Text('Voice Call 🎙️', style: AppTextStyles.body2),
              const SizedBox(height: 8),
              Text(_durationLabel, style: AppTextStyles.heading2.copyWith(color: AppColors.primary)),

              const Spacer(),

              // Waveform
              _WaveformVisualiser(controller: _waveCtrl, isMuted: controls.isMuted),

              const Spacer(),

              // Controls
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _VoiceControlBtn(
                      icon: controls.isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
                      label: controls.isMuted ? 'Unmute' : 'Mute',
                      active: controls.isMuted,
                      onTap: n.toggleMute,
                    ),
                    GestureDetector(
                      onTap: _endCall,
                      child: Column(
                        children: [
                          Container(
                            width: 68, height: 68,
                            decoration: const BoxDecoration(
                              color: Color(0xFFE05A5A),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.call_end_rounded, color: Colors.white, size: 30),
                          ),
                          const SizedBox(height: 8),
                          Text('End', style: AppTextStyles.caption),
                        ],
                      ),
                    ),
                    _VoiceControlBtn(
                      icon: controls.isSpeakerOn ? Icons.volume_up_rounded : Icons.volume_down_rounded,
                      label: controls.isSpeakerOn ? 'Speaker' : 'Earpiece',
                      active: controls.isSpeakerOn,
                      onTap: n.toggleSpeaker,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }
}

class _WaveformVisualiser extends StatelessWidget {
  const _WaveformVisualiser({required this.controller, required this.isMuted});
  final AnimationController controller;
  final bool isMuted;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        final rng = Random(42);
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(4, (i) {
            final baseHeight = 12.0;
            final maxHeight = 40.0;
            final height = isMuted
                ? baseHeight
                : baseHeight + (maxHeight - baseHeight) * ((controller.value + i * 0.25) % 1.0);
            return Container(
              width: 6,
              height: height,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: isMuted ? AppColors.primaryLight : AppColors.primary,
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        );
      },
    );
  }
}

class _VoiceControlBtn extends StatelessWidget {
  const _VoiceControlBtn({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60, height: 60,
            decoration: BoxDecoration(
              color: active ? AppColors.primaryLight : AppColors.bgCard,
              shape: BoxShape.circle,
              boxShadow: AppColors.softShadow,
            ),
            child: Icon(icon, color: active ? AppColors.primaryDark : AppColors.textPrimary, size: 24),
          ),
          const SizedBox(height: 8),
          Text(label, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}
