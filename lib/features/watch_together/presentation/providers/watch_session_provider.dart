import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../../domain/models/watch_session.dart';
import '../../data/repositories/firebase_watch_session_repository.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

final watchRepositoryProvider = Provider<WatchSessionRepository>((ref) {
  return WatchSessionRepository();
});

final watchSessionProvider = StreamProvider.autoDispose<WatchSession?>((ref) {
  final coupleId = ref.watch(authStateProvider).value?.coupleId;
  if (coupleId == null) return const Stream.empty();
  return ref.watch(watchRepositoryProvider).streamSession(coupleId);
});

// ── Watch player sync state ────────────────────────────────────────────────

class WatchPlayerState {
  const WatchPlayerState({
    this.localPosition = 0,
    this.isPlaying = false,
    this.isSynced = true,
    this.isSyncing = false,
    this.chatOpen = false,
    this.controlsVisible = true,
  });

  final double localPosition;
  final bool isPlaying;
  final bool isSynced;
  final bool isSyncing;
  final bool chatOpen;
  final bool controlsVisible;

  WatchPlayerState copyWith({
    double? localPosition,
    bool? isPlaying,
    bool? isSynced,
    bool? isSyncing,
    bool? chatOpen,
    bool? controlsVisible,
  }) {
    return WatchPlayerState(
      localPosition: localPosition ?? this.localPosition,
      isPlaying: isPlaying ?? this.isPlaying,
      isSynced: isSynced ?? this.isSynced,
      isSyncing: isSyncing ?? this.isSyncing,
      chatOpen: chatOpen ?? this.chatOpen,
      controlsVisible: controlsVisible ?? this.controlsVisible,
    );
  }
}

class WatchPlayerNotifier extends StateNotifier<WatchPlayerState> {
  WatchPlayerNotifier(this._repo, this._coupleId) : super(const WatchPlayerState()) {
    WakelockPlus.enable();
    _startHideTimer();
  }

  final WatchSessionRepository _repo;
  final String _coupleId;
  Timer? _writeDebounce;
  Timer? _hideTimer;
  bool _isLocalAction = false;

  // Called by player widget when remote session updates arrive
  Future<void> onRemoteUpdate(WatchSession session) async {
    if (_isLocalAction) return; // Ignore our own writes echoing back

    final now = DateTime.now();
    final latency = now.difference(session.lastSyncTimestamp).inMilliseconds / 1000.0;
    final corrected = session.playbackPosition + latency;

    final drift = (state.localPosition - corrected).abs();
    final needsSeek = drift > 2.0;

    state = state.copyWith(
      isPlaying: session.isPlaying,
      isSyncing: needsSeek,
      isSynced: !needsSeek,
    );

    if (needsSeek) {
      // Player widget observes isSyncing to trigger seekTo
      state = state.copyWith(localPosition: corrected);
      // After seek, mark synced
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) state = state.copyWith(isSyncing: false, isSynced: true);
      });
    }
  }

  Future<void> onUserPlay(double position) async {
    state = state.copyWith(isPlaying: true, localPosition: position);
    _writeToFirestore(position: position, isPlaying: true);
  }

  Future<void> onUserPause(double position) async {
    state = state.copyWith(isPlaying: false, localPosition: position);
    _writeToFirestore(position: position, isPlaying: false);
  }

  void onUserSeek(double position) {
    state = state.copyWith(localPosition: position);
    // Debounce seek writes — only write 500ms after seek ends
    _writeDebounce?.cancel();
    _writeDebounce = Timer(const Duration(milliseconds: 500), () {
      _writeToFirestore(position: position, isPlaying: state.isPlaying);
    });
  }

  void onPositionUpdate(double position) {
    state = state.copyWith(localPosition: position);
  }

  void toggleChat() {
    state = state.copyWith(chatOpen: !state.chatOpen);
  }

  void showControls() {
    state = state.copyWith(controlsVisible: true);
    _startHideTimer();
  }

  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) state = state.copyWith(controlsVisible: false);
    });
  }

  void _writeToFirestore({required double position, required bool isPlaying}) {
    _isLocalAction = true;
    _repo.updatePlayback(
      coupleId: _coupleId,
      position: position,
      isPlaying: isPlaying,
    ).then((_) {
      Future.delayed(const Duration(milliseconds: 200), () => _isLocalAction = false);
    });
  }

  Future<void> endSession() async {
    await _repo.endSession(_coupleId);
    await WakelockPlus.disable();
  }

  @override
  void dispose() {
    _writeDebounce?.cancel();
    _hideTimer?.cancel();
    WakelockPlus.disable();
    super.dispose();
  }
}

final watchPlayerProvider = StateNotifierProvider.autoDispose
    .family<WatchPlayerNotifier, WatchPlayerState, String>((ref, coupleId) {
  return WatchPlayerNotifier(ref.watch(watchRepositoryProvider), coupleId);
});
