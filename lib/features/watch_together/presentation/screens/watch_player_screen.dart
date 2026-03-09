import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:video_player/video_player.dart';
import '../providers/watch_session_provider.dart';
import '../../domain/models/watch_session.dart';
import 'widgets/watch_chat_overlay.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class WatchPlayerScreen extends ConsumerStatefulWidget {
  const WatchPlayerScreen({super.key});

  @override
  ConsumerState<WatchPlayerScreen> createState() => _WatchPlayerScreenState();
}

class _WatchPlayerScreenState extends ConsumerState<WatchPlayerScreen> {
  YoutubePlayerController? _ytCtrl;
  VideoPlayerController? _vpCtrl;
  bool _playerReady = false;
  bool _isApplyingRemote = false;
  String? _coupleId;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
      DeviceOrientation.portraitUp,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    WidgetsBinding.instance.addPostFrameCallback((_) => _initPlayer());
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _ytCtrl?.dispose();
    _vpCtrl?.dispose();
    super.dispose();
  }

  Future<void> _initPlayer() async {
    _coupleId = ref.read(authStateProvider).value?.coupleId;
    if (_coupleId == null) return;

    final session = await ref.read(watchRepositoryProvider).getSession(_coupleId!);
    if (session == null || !mounted) return;

    if (session.videoSource == VideoSource.youtube && session.videoId != null) {
      _ytCtrl = YoutubePlayerController(
        initialVideoId: session.videoId!,
        flags: YoutubePlayerFlags(
          autoPlay: false,
          startAt: session.playbackPosition.toInt(),
          mute: false,
        ),
      )..addListener(_onYtPlayerUpdate);
    } else {
      _vpCtrl = VideoPlayerController.networkUrl(Uri.parse(session.videoUrl));
      await _vpCtrl!.initialize();
      await _vpCtrl!.seekTo(Duration(seconds: session.playbackPosition.toInt()));
      _vpCtrl!.addListener(_onVpPlayerUpdate);
    }

    await ref.read(watchRepositoryProvider).setPartnerReady(_coupleId!);
    if (mounted) setState(() => _playerReady = true);
  }

  void _onYtPlayerUpdate() {
    if (_isApplyingRemote) return;
    final ctrl = _ytCtrl;
    if (ctrl == null) return;
    final pos = ctrl.value.position.inSeconds.toDouble();
    final playing = ctrl.value.isPlaying;
    final notifier = ref.read(watchPlayerProvider(_coupleId!).notifier);
    notifier.onPositionUpdate(pos);
    // Only write on state changes, not every tick
  }

  void _onVpPlayerUpdate() {
    if (_isApplyingRemote) return;
    final ctrl = _vpCtrl;
    if (ctrl == null) return;
    final pos = ctrl.value.position.inSeconds.toDouble();
    ref.read(watchPlayerProvider(_coupleId!).notifier).onPositionUpdate(pos);
  }

  Future<void> _syncToRemote(WatchSession session) async {
    _isApplyingRemote = true;
    final target = Duration(seconds: session.playbackPosition.toInt());
    if (_ytCtrl != null) {
      if (session.isPlaying) {
        _ytCtrl!.seekTo(target);
        _ytCtrl!.play();
      } else {
        _ytCtrl!.seekTo(target);
        _ytCtrl!.pause();
      }
    } else if (_vpCtrl != null) {
      await _vpCtrl!.seekTo(target);
      if (session.isPlaying) {
        await _vpCtrl!.play();
      } else {
        await _vpCtrl!.pause();
      }
    }
    await Future.delayed(const Duration(milliseconds: 300));
    _isApplyingRemote = false;
  }

  Widget _buildPlayer(WatchSession session, String coupleId) {
    if (session.videoSource == VideoSource.youtube && _ytCtrl != null) {
      return YoutubePlayer(
        controller: _ytCtrl!,
        showVideoProgressIndicator: true,
        progressIndicatorColor: AppColors.primary,
        onReady: () {
          ref.read(watchPlayerProvider(coupleId).notifier).onPositionUpdate(0);
        },
      );
    } else if (_vpCtrl != null && _vpCtrl!.value.isInitialized) {
      return AspectRatio(
        aspectRatio: _vpCtrl!.value.aspectRatio,
        child: VideoPlayer(_vpCtrl!),
      );
    }
    return const Center(child: CircularProgressIndicator());
  }

  @override
  Widget build(BuildContext context) {
    final coupleId = _coupleId;
    if (coupleId == null) return const SizedBox();

    final sessionAsync = ref.watch(watchSessionProvider);
    final playerState = ref.watch(watchPlayerProvider(coupleId));

    // Sync from remote
    ref.listen(watchSessionProvider, (_, next) {
      final session = next.value;
      if (session != null && _playerReady && !_isApplyingRemote) {
        ref.read(watchPlayerProvider(coupleId).notifier).onRemoteUpdate(session);
        _syncToRemote(session);
      }
    });

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () => ref.read(watchPlayerProvider(coupleId).notifier).showControls(),
        child: sessionAsync.when(
          loading: () => const Center(child: CircularProgressIndicator(color: Colors.white)),
          error: (e, _) => Center(child: Text('Error: $e', style: const TextStyle(color: Colors.white))),
          data: (session) {
            if (session == null) {
              // Session ended by partner
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) context.go('/home');
              });
              return const Center(child: CircularProgressIndicator(color: Colors.white));
            }

            return Row(
              children: [
                // Video area
                Expanded(
                  flex: playerState.chatOpen ? 6 : 10,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      _playerReady
                          ? _buildPlayer(session, coupleId)
                          : Column(mainAxisSize: MainAxisSize.min, children: [
                              const CircularProgressIndicator(color: Colors.white),
                              const SizedBox(height: 12),
                              const Text('Loading video...', style: TextStyle(fontFamily: 'Nunito', color: Colors.white70)),
                              if (!session.partnerReady) ...[
                                const SizedBox(height: 8),
                                const Text('Waiting for partner...', style: TextStyle(fontFamily: 'Nunito', color: Colors.white38, fontSize: 12)),
                              ],
                            ]),

                      // Sync indicator
                      if (playerState.isSyncing)
                        Positioned(
                          top: 16, left: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(10)),
                            child: const Row(mainAxisSize: MainAxisSize.min, children: [
                              SizedBox(width: 10, height: 10, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
                              SizedBox(width: 6),
                              Text('Syncing...', style: TextStyle(fontFamily: 'Nunito', fontSize: 11, color: Colors.white)),
                            ]),
                          ),
                        ),

                      // Controls overlay
                      AnimatedOpacity(
                        opacity: playerState.controlsVisible ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 250),
                        child: _WatchControls(
                          coupleId: coupleId,
                          session: session,
                          ytCtrl: _ytCtrl,
                          vpCtrl: _vpCtrl,
                          onEnd: () async {
                            await ref.read(watchPlayerProvider(coupleId).notifier).endSession();
                            if (mounted) context.go('/home');
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // Chat sidebar
                if (playerState.chatOpen)
                  SizedBox(
                    width: 240,
                    child: WatchChatOverlay(coupleId: coupleId),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _WatchControls extends ConsumerWidget {
  const _WatchControls({
    required this.coupleId,
    required this.session,
    required this.onEnd,
    this.ytCtrl,
    this.vpCtrl,
  });

  final String coupleId;
  final WatchSession session;
  final VoidCallback onEnd;
  final YoutubePlayerController? ytCtrl;
  final VideoPlayerController? vpCtrl;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(watchPlayerProvider(coupleId));
    final notifier = ref.read(watchPlayerProvider(coupleId).notifier);

    Future<void> togglePlay() async {
      final pos = state.localPosition;
      if (state.isPlaying) {
        ytCtrl?.pause();
        vpCtrl?.pause();
        await notifier.onUserPause(pos);
      } else {
        ytCtrl?.play();
        vpCtrl?.play();
        await notifier.onUserPlay(pos);
      }
    }

    return Container(
      color: Colors.black45,
      child: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(children: [
                GestureDetector(
                  onTap: onEnd,
                  child: const Icon(Icons.close_rounded, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    session.videoTitle ?? 'Watch Together 🎬',
                    style: const TextStyle(fontFamily: 'Nunito', fontSize: 14, color: Colors.white, fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(Icons.sync_rounded, color: Colors.white54, size: 18),
                const SizedBox(width: 4),
                Text(
                  state.isSynced ? 'Synced' : 'Syncing...',
                  style: TextStyle(fontFamily: 'Nunito', fontSize: 11, color: state.isSynced ? Colors.greenAccent : Colors.amber),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () => notifier.toggleChat(),
                  child: Icon(state.chatOpen ? Icons.chat_rounded : Icons.chat_bubble_outline_rounded, color: Colors.white, size: 22),
                ),
              ]),
            ),

            // Center play button
            GestureDetector(
              onTap: togglePlay,
              child: Container(
                width: 60, height: 60,
                decoration: BoxDecoration(color: Colors.black45, shape: BoxShape.circle),
                child: Icon(
                  state.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: Colors.white, size: 36,
                ),
              ),
            ),

            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }
}
