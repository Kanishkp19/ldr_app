import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/call_provider.dart';
import '../../data/services/agora_rtc_service.dart';
import '../../domain/models/call_state.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';

class VideoCallScreen extends ConsumerStatefulWidget {
  const VideoCallScreen({super.key});

  @override
  ConsumerState<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends ConsumerState<VideoCallScreen> {
  StreamSubscription? _remoteUidSub;
  StreamSubscription? _networkSub;
  bool _poorConnection = false;
  Timer? _durationTimer;
  int _durationSec = 0;

  @override
  void initState() {
    super.initState();
    _remoteUidSub = AgoraRtcService.instance.remoteUidStream.listen((uid) {
      ref.read(callControlsProvider.notifier).setRemoteUid(uid);
    });
    _networkSub = AgoraRtcService.instance.networkQualityStream.listen((q) {
      if (mounted) setState(() => _poorConnection = q >= 4);
    });
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _durationSec++);
    });
  }

  @override
  void dispose() {
    _remoteUidSub?.cancel();
    _networkSub?.cancel();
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
    final controls = ref.watch(callControlsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: GestureDetector(
        onTap: () => ref.read(callControlsProvider.notifier).showControls(),
        child: Stack(
          children: [
            // Remote video (full screen)
            if (controls.remoteUid != null)
              Positioned.fill(
                child: AgoraRtcService.instance.remoteVideoView(controls.remoteUid!),
              )
            else
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 32, height: 32,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white.withOpacity(0.6)),
                    ),
                    const SizedBox(height: 14),
                    Text('Connecting...', style: AppTextStyles.body2.copyWith(color: Colors.white70)),
                  ],
                ),
              ),

            // Top overlay
            AnimatedOpacity(
              opacity: controls.controlsVisible ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 300),
              child: _TopOverlay(
                durationLabel: _durationLabel,
                poorConnection: _poorConnection,
                screenSharing: controls.isScreenSharing,
                onBack: _endCall,
              ),
            ),

            // Local PiP
            _DraggablePip(cameraOff: controls.isCameraOff),

            // Bottom controls
            AnimatedOpacity(
              opacity: controls.controlsVisible ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 300),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: _VideoControls(onEnd: _endCall),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopOverlay extends StatelessWidget {
  const _TopOverlay({
    required this.durationLabel,
    required this.poorConnection,
    required this.screenSharing,
    required this.onBack,
  });

  final String durationLabel;
  final bool poorConnection;
  final bool screenSharing;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0, left: 0, right: 0,
      child: Container(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 8,
          left: 16, right: 16, bottom: 60,
        ),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x99000000), Colors.transparent],
          ),
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: onBack,
              child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            ),
            const Spacer(),
            Column(
              children: [
                Text(durationLabel, style: const TextStyle(fontFamily: 'Nunito', fontSize: 14, color: Colors.white, fontWeight: FontWeight.w600)),
                if (poorConnection)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.warning_amber_rounded, color: Colors.amber, size: 12),
                        SizedBox(width: 4),
                        Text('Poor connection', style: TextStyle(fontFamily: 'Nunito', fontSize: 11, color: Colors.white)),
                      ],
                    ),
                  ),
              ],
            ),
            const Spacer(),
            if (screenSharing)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE05A5A),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text('Sharing screen', style: TextStyle(fontFamily: 'Nunito', fontSize: 11, color: Colors.white)),
              )
            else
              const SizedBox(width: 40),
          ],
        ),
      ),
    );
  }
}

class _DraggablePip extends ConsumerStatefulWidget {
  const _DraggablePip({required this.cameraOff});
  final bool cameraOff;

  @override
  ConsumerState<_DraggablePip> createState() => _DraggablePipState();
}

class _DraggablePipState extends ConsumerState<_DraggablePip> {
  Offset _position = const Offset(16, 60);

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: _position.dx,
      top: _position.dy,
      child: GestureDetector(
        onPanUpdate: (d) => setState(() {
          _position = Offset(
            (_position.dx + d.delta.dx).clamp(0, MediaQuery.of(context).size.width - 94),
            (_position.dy + d.delta.dy).clamp(0, MediaQuery.of(context).size.height - 124),
          );
        }),
        child: Container(
          width: 90,
          height: 120,
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: widget.cameraOff
                ? const Center(child: Icon(Icons.videocam_off_rounded, color: Colors.white54, size: 28))
                : AgoraRtcService.instance.localVideoView(),
          ),
        ),
      ),
    );
  }
}

class _VideoControls extends ConsumerWidget {
  const _VideoControls({required this.onEnd});
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.watch(callControlsProvider);
    final n = ref.read(callControlsProvider.notifier);

    return Container(
      padding: EdgeInsets.only(
        left: 20, right: 20, top: 20,
        bottom: MediaQuery.of(context).padding.bottom + 20,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Color(0xB3000000), Colors.transparent],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ControlBtn(icon: c.isMuted ? Icons.mic_off_rounded : Icons.mic_rounded, active: c.isMuted, onTap: n.toggleMute),
          _ControlBtn(icon: c.isCameraOff ? Icons.videocam_off_rounded : Icons.videocam_rounded, active: c.isCameraOff, onTap: n.toggleCamera),
          _ControlBtn(icon: Icons.cameraswitch_rounded, onTap: n.switchCamera),
          _ControlBtn(icon: Icons.screen_share_rounded, active: c.isScreenSharing, onTap: n.toggleScreenShare),
          // End call
          GestureDetector(
            onTap: onEnd,
            child: Container(
              width: 64, height: 64,
              decoration: const BoxDecoration(color: Color(0xFFE05A5A), shape: BoxShape.circle),
              child: const Icon(Icons.call_end_rounded, color: Colors.white, size: 28),
            ),
          ),
        ],
      ),
    );
  }
}

class _ControlBtn extends StatelessWidget {
  const _ControlBtn({required this.icon, required this.onTap, this.active = false});
  final IconData icon;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52, height: 52,
        decoration: BoxDecoration(
          color: active ? const Color(0xFFE05A5A) : Colors.white.withOpacity(0.20),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}
