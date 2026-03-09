import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import '../providers/call_provider.dart';
import '../../domain/models/call_state.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../pairing/presentation/providers/pairing_provider.dart';

class CallLobbyScreen extends ConsumerStatefulWidget {
  const CallLobbyScreen({super.key, required this.callType});
  final CallType callType;

  @override
  ConsumerState<CallLobbyScreen> createState() => _CallLobbyScreenState();
}

class _CallLobbyScreenState extends ConsumerState<CallLobbyScreen>
    with TickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  bool _starting = false;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _startCall() async {
    // Request permissions
    if (widget.callType == CallType.video) {
      await [Permission.camera, Permission.microphone].request();
    } else {
      await Permission.microphone.request();
    }

    final user = ref.read(authStateProvider).value;
    final partner = ref.read(partnerProvider).value;
    if (user == null || partner == null) return;

    setState(() => _starting = true);
    try {
      await ref.read(callNotifierProvider.notifier).startCall(
            partnerUid: partner.uid,
            callType: widget.callType,
            callerName: user.name,
            callerAvatarUrl: user.avatarUrl,
          );
      if (mounted) {
        context.go(widget.callType == CallType.video ? '/call/video' : '/call/voice');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not start call: $e')),
        );
        setState(() => _starting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final partner = ref.watch(partnerProvider).value;
    final isVideo = widget.callType == CallType.video;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: Stack(
        children: [
          // Placeholder camera preview bg
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF1A0A14), Color(0xFF0D0D0D)],
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 24),

                // Top label
                AnimatedBuilder(
                  animation: _pulseCtrl,
                  builder: (_, __) => Opacity(
                    opacity: 0.6 + 0.4 * _pulseCtrl.value,
                    child: Text(
                      'Calling ${partner?.name ?? '...'}...',
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),

                const Spacer(),

                // Partner avatar
                AppAvatar(
                  imageUrl: partner?.avatarUrl,
                  name: partner?.name,
                  radius: 42,
                  borderColor: AppColors.primaryLight,
                  borderWidth: 3,
                ),
                const SizedBox(height: 12),
                Text(
                  partner?.name ?? '...',
                  style: const TextStyle(fontFamily: 'Nunito', fontSize: 20, color: Colors.white, fontWeight: FontWeight.w600),
                ),

                const Spacer(),

                // Controls
                Padding(
                  padding: EdgeInsets.only(
                    left: 40, right: 40,
                    bottom: MediaQuery.of(context).padding.bottom + 32,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Cancel
                      GestureDetector(
                        onTap: () async {
                          await ref.read(callNotifierProvider.notifier).endCall();
                          if (context.mounted) context.pop();
                        },
                        child: Column(children: [
                          Container(
                            width: 64, height: 64,
                            decoration: const BoxDecoration(color: Color(0xFFE05A5A), shape: BoxShape.circle),
                            child: const Icon(Icons.call_end_rounded, color: Colors.white, size: 28),
                          ),
                          const SizedBox(height: 8),
                          const Text('Cancel', style: TextStyle(fontFamily: 'Nunito', fontSize: 12, color: Colors.white70)),
                        ]),
                      ),

                      if (!_starting)
                        GestureDetector(
                          onTap: _startCall,
                          child: Column(children: [
                            Container(
                              width: 64, height: 64,
                              decoration: const BoxDecoration(color: Color(0xFF5ABF8A), shape: BoxShape.circle),
                              child: Icon(isVideo ? Icons.videocam_rounded : Icons.call_rounded, color: Colors.white, size: 28),
                            ),
                            const SizedBox(height: 8),
                            Text('Start ${isVideo ? 'Video' : 'Voice'}', style: const TextStyle(fontFamily: 'Nunito', fontSize: 12, color: Colors.white70)),
                          ]),
                        )
                      else
                        const SizedBox(
                          width: 32, height: 32,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
