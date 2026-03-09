import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/call_provider.dart';
import '../../domain/models/call_state.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_avatar.dart';

class IncomingCallScreen extends ConsumerStatefulWidget {
  const IncomingCallScreen({super.key, required this.invite});
  final CallInvite invite;

  @override
  ConsumerState<IncomingCallScreen> createState() => _IncomingCallScreenState();
}

class _IncomingCallScreenState extends ConsumerState<IncomingCallScreen>
    with TickerProviderStateMixin {
  late final AnimationController _ring1;
  late final AnimationController _ring2;
  late final AnimationController _ring3;
  Timer? _autoDeclineTimer;

  @override
  void initState() {
    super.initState();
    _ring1 = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();
    _ring2 = AnimationController(vsync: this, duration: const Duration(seconds: 2))
      ..forward(from: 0.3)
      ..addStatusListener((s) { if (s == AnimationStatus.completed) _ring2.repeat(); });
    _ring3 = AnimationController(vsync: this, duration: const Duration(seconds: 2))
      ..forward(from: 0.6)
      ..addStatusListener((s) { if (s == AnimationStatus.completed) _ring3.repeat(); });

    // Auto-decline after 45 seconds
    _autoDeclineTimer = Timer(const Duration(seconds: 45), _decline);
  }

  @override
  void dispose() {
    _ring1.dispose();
    _ring2.dispose();
    _ring3.dispose();
    _autoDeclineTimer?.cancel();
    super.dispose();
  }

  Future<void> _accept() async {
    _autoDeclineTimer?.cancel();
    await ref.read(callNotifierProvider.notifier).acceptCall(widget.invite);
    if (mounted) {
      final route = widget.invite.callType == CallType.video
          ? '/call/video'
          : '/call/voice';
      context.go(route);
    }
  }

  Future<void> _decline() async {
    _autoDeclineTimer?.cancel();
    await ref.read(callNotifierProvider.notifier).rejectCall();
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final isVideo = widget.invite.callType == CallType.video;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 2),

              // Pulsing rings + avatar
              SizedBox(
                width: 220,
                height: 220,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    _PulsingRing(controller: _ring3, maxScale: 1.6, opacity: 0.10),
                    _PulsingRing(controller: _ring2, maxScale: 1.4, opacity: 0.18),
                    _PulsingRing(controller: _ring1, maxScale: 1.2, opacity: 0.28),
                    AppAvatar(
                      imageUrl: widget.invite.callerAvatarUrl,
                      name: widget.invite.callerName,
                      radius: 60,
                      borderColor: Colors.white,
                      borderWidth: 3,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),
              Text(widget.invite.callerName, style: AppTextStyles.display1),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isVideo ? Icons.videocam_rounded : Icons.mic_rounded,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isVideo ? 'Incoming Video Call 🎥' : 'Incoming Voice Call 🎙️',
                    style: AppTextStyles.body2,
                  ),
                ],
              ),

              const Spacer(flex: 3),

              // Accept / Decline buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 60),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _CallButton(
                      icon: Icons.call_end_rounded,
                      color: const Color(0xFFE05A5A),
                      label: 'Decline',
                      onTap: _decline,
                    ),
                    _CallButton(
                      icon: Icons.call_rounded,
                      color: const Color(0xFF5ABF8A),
                      label: 'Accept',
                      onTap: _accept,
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

class _PulsingRing extends StatelessWidget {
  const _PulsingRing({
    required this.controller,
    required this.maxScale,
    required this.opacity,
  });
  final AnimationController controller;
  final double maxScale;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) => Transform.scale(
        scale: 1.0 + (maxScale - 1.0) * controller.value,
        child: Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.primary.withOpacity(
                opacity * (1.0 - controller.value),
              ),
              width: 2,
            ),
          ),
        ),
      ),
    );
  }
}

class _CallButton extends StatelessWidget {
  const _CallButton({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: color.withOpacity(0.4), blurRadius: 16, offset: const Offset(0, 6))],
            ),
            child: Icon(icon, color: Colors.white, size: 32),
          ),
          const SizedBox(height: 10),
          Text(label, style: AppTextStyles.body3),
        ],
      ),
    );
  }
}
