import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../../domain/models/call_state.dart';
import '../../data/repositories/agora_call_repository.dart';
import '../../data/services/agora_rtc_service.dart';
import '../../data/services/agora_token_service.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../pairing/presentation/providers/pairing_provider.dart';

final callRepositoryProvider = Provider<CallRepository>((ref) {
  return CallRepository();
});

// ── Incoming call stream (keepAlive — must catch from any screen) ──────────

final incomingCallProvider = StreamProvider<CallInvite?>((ref) {
  final coupleId = ref.watch(authStateProvider).value?.coupleId;
  if (coupleId == null) return const Stream.empty();
  return ref.watch(callRepositoryProvider).streamIncomingCall(coupleId);
});

// ── Active call state ─────────────────────────────────────────────────────

class CallNotifier extends StateNotifier<CallState> {
  CallNotifier(this._repo, this._ref) : super(const CallIdle());

  final CallRepository _repo;
  final Ref _ref;
  Timer? _durationTimer;
  int _durationSeconds = 0;

  String get _coupleId =>
      _ref.read(authStateProvider).value?.coupleId ?? '';
  String get _myUid =>
      _ref.read(authStateProvider).value?.uid ?? '';

  Future<void> startCall({
    required String partnerUid,
    required CallType callType,
    required String callerName,
    String? callerAvatarUrl,
  }) async {
    state = CallConnecting(callType: callType);
    await WakelockPlus.enable();
    try {
      final channelName = 'call_$_coupleId';
      final token = await _repo.initiateCall(
        coupleId: _coupleId,
        partnerUid: partnerUid,
        callType: callType,
        callerName: callerName,
        callerAvatarUrl: callerAvatarUrl,
      );
      await AgoraRtcService.instance.init();
      final uid = AgoraTokenService.uidFromString(_myUid);
      if (callType == CallType.video) {
        await AgoraRtcService.instance.joinVideoCall(
          channelName: channelName,
          token: token,
          uid: uid,
        );
      } else {
        await AgoraRtcService.instance.joinVoiceCall(
          channelName: channelName,
          token: token,
          uid: uid,
        );
      }
      state = CallConnected(
        callType: callType,
        channelName: channelName,
        token: token,
        startTime: DateTime.now(),
      );
      _startTimer();
    } catch (e) {
      state = CallFailed(reason: e.toString());
      await WakelockPlus.disable();
    }
  }

  Future<void> acceptCall(CallInvite invite) async {
    state = CallConnecting(callType: invite.callType);
    await WakelockPlus.enable();
    try {
      final token = await _repo.acceptCall(
        coupleId: _coupleId,
        channelName: invite.channelName,
      );
      await AgoraRtcService.instance.init();
      final uid = AgoraTokenService.uidFromString(_myUid);
      if (invite.callType == CallType.video) {
        await AgoraRtcService.instance.joinVideoCall(
          channelName: invite.channelName,
          token: token,
          uid: uid,
        );
      } else {
        await AgoraRtcService.instance.joinVoiceCall(
          channelName: invite.channelName,
          token: token,
          uid: uid,
        );
      }
      state = CallConnected(
        callType: invite.callType,
        channelName: invite.channelName,
        token: token,
        startTime: DateTime.now(),
      );
      _startTimer();
    } catch (e) {
      state = CallFailed(reason: e.toString());
      await WakelockPlus.disable();
    }
  }

  Future<void> rejectCall() async {
    await _repo.rejectCall(_coupleId);
    state = const CallIdle();
  }

  Future<void> endCall() async {
    _durationTimer?.cancel();
    final callType = state is CallConnected
        ? (state as CallConnected).callType
        : CallType.voice;

    await _repo.endCall(
      coupleId: _coupleId,
      durationSeconds: _durationSeconds,
      callType: callType,
    );
    await AgoraRtcService.instance.destroy();
    await WakelockPlus.disable();
    state = CallEnded(durationSeconds: _durationSeconds);
    _durationSeconds = 0;
  }

  void _startTimer() {
    _durationSeconds = 0;
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _durationSeconds++;
    });
  }

  int get durationSeconds => _durationSeconds;
}

final callNotifierProvider =
    StateNotifierProvider<CallNotifier, CallState>((ref) {
  return CallNotifier(ref.watch(callRepositoryProvider), ref);
});

// ── Local call controls state ─────────────────────────────────────────────

class CallControlsState {
  const CallControlsState({
    this.isMuted = false,
    this.isCameraOff = false,
    this.isSpeakerOn = false,
    this.isScreenSharing = false,
    this.controlsVisible = true,
    this.remoteUid,
  });

  final bool isMuted;
  final bool isCameraOff;
  final bool isSpeakerOn;
  final bool isScreenSharing;
  final bool controlsVisible;
  final int? remoteUid;

  CallControlsState copyWith({
    bool? isMuted,
    bool? isCameraOff,
    bool? isSpeakerOn,
    bool? isScreenSharing,
    bool? controlsVisible,
    int? remoteUid,
  }) {
    return CallControlsState(
      isMuted: isMuted ?? this.isMuted,
      isCameraOff: isCameraOff ?? this.isCameraOff,
      isSpeakerOn: isSpeakerOn ?? this.isSpeakerOn,
      isScreenSharing: isScreenSharing ?? this.isScreenSharing,
      controlsVisible: controlsVisible ?? this.controlsVisible,
      remoteUid: remoteUid ?? this.remoteUid,
    );
  }
}

class CallControlsNotifier extends StateNotifier<CallControlsState> {
  CallControlsNotifier() : super(const CallControlsState());

  Timer? _hideTimer;

  void showControls() {
    state = state.copyWith(controlsVisible: true);
    _resetHideTimer();
  }

  void _resetHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) state = state.copyWith(controlsVisible: false);
    });
  }

  Future<void> toggleMute() async {
    final muted = !state.isMuted;
    await AgoraRtcService.instance.toggleMute(muted);
    state = state.copyWith(isMuted: muted);
  }

  Future<void> toggleCamera() async {
    final off = !state.isCameraOff;
    await AgoraRtcService.instance.toggleCamera(off);
    state = state.copyWith(isCameraOff: off);
  }

  Future<void> switchCamera() async {
    await AgoraRtcService.instance.switchCamera();
  }

  Future<void> toggleSpeaker() async {
    final on = !state.isSpeakerOn;
    await AgoraRtcService.instance.toggleSpeaker(on);
    state = state.copyWith(isSpeakerOn: on);
  }

  Future<void> toggleScreenShare() async {
    if (state.isScreenSharing) {
      await AgoraRtcService.instance.stopScreenShare();
    } else {
      await AgoraRtcService.instance.startScreenShare();
    }
    state = state.copyWith(isScreenSharing: !state.isScreenSharing);
  }

  void setRemoteUid(int? uid) {
    state = state.copyWith(remoteUid: uid);
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }
}

final callControlsProvider =
    StateNotifierProvider.autoDispose<CallControlsNotifier, CallControlsState>(
        (ref) => CallControlsNotifier());
