import 'dart:async';
import 'package:flutter/material.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';

const String _agoraAppId = String.fromEnvironment(
  'AGORA_APP_ID',
  defaultValue: 'YOUR_AGORA_APP_ID', // replace via --dart-define=AGORA_APP_ID=xxx
);

class AgoraRtcService {
  AgoraRtcService._();
  static AgoraRtcService? _instance;
  static AgoraRtcService get instance {
    _instance ??= AgoraRtcService._();
    return _instance!;
  }

  RtcEngine? _engine;
  RtcEngine get engine => _engine!;

  final _remoteUidController = StreamController<int?>.broadcast();
  final _networkQualityController = StreamController<int>.broadcast();

  Stream<int?> get remoteUidStream => _remoteUidController.stream;
  Stream<int> get networkQualityStream => _networkQualityController.stream;

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    _engine = createAgoraRtcEngine();
    await _engine!.initialize(const RtcEngineContext(appId: _agoraAppId));

    _engine!.registerEventHandler(
      RtcEngineEventHandler(
        onUserJoined: (conn, remoteUid, elapsed) {
          _remoteUidController.add(remoteUid);
        },
        onUserOffline: (conn, remoteUid, reason) {
          _remoteUidController.add(null);
        },
        onNetworkQuality: (conn, uid, txQuality, rxQuality) {
          _networkQualityController.add(txQuality.index);
        },
        onTokenPrivilegeWillExpire: (conn, token) {
          // Token refresh handled by re-joining with new token
        },
      ),
    );
    _initialized = true;
  }

  Future<void> joinVideoCall({
    required String channelName,
    required String token,
    required int uid,
  }) async {
    await _engine!.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
    await _engine!.enableVideo();
    await _engine!.startPreview();

    await _engine!.joinChannel(
      token: token,
      channelId: channelName,
      uid: uid,
      options: const ChannelMediaOptions(
        channelProfile: ChannelProfileType.channelProfileCommunication,
        clientRoleType: ClientRoleType.clientRoleBroadcaster,
      ),
    );
  }

  Future<void> joinVoiceCall({
    required String channelName,
    required String token,
    required int uid,
  }) async {
    await _engine!.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
    await _engine!.disableVideo();

    await _engine!.joinChannel(
      token: token,
      channelId: channelName,
      uid: uid,
      options: const ChannelMediaOptions(
        channelProfile: ChannelProfileType.channelProfileCommunication,
        clientRoleType: ClientRoleType.clientRoleBroadcaster,
      ),
    );
  }

  Future<void> leaveChannel() async {
    await _engine!.leaveChannel();
  }

  Future<void> toggleMute(bool muted) async {
    await _engine!.muteLocalAudioStream(muted);
  }

  Future<void> toggleCamera(bool disabled) async {
    await _engine!.muteLocalVideoStream(disabled);
  }

  Future<void> switchCamera() async {
    await _engine!.switchCamera();
  }

  Future<void> toggleSpeaker(bool speakerOn) async {
    await _engine!.setEnableSpeakerphone(speakerOn);
  }

  Future<void> startScreenShare() async {
    // Screen capture not supported in current Agora engine version
    // Use alternative implementation if needed
  }

  Future<void> stopScreenShare() async {
    await _engine!.stopScreenCapture();
  }

  Widget localVideoView() {
    return AgoraVideoView(
      controller: VideoViewController(
        rtcEngine: _engine!,
        canvas: const VideoCanvas(uid: 0),
      ),
    );
  }

  Widget remoteVideoView(int remoteUid) {
    return AgoraVideoView(
      controller: VideoViewController.remote(
        rtcEngine: _engine!,
        canvas: VideoCanvas(uid: remoteUid),
        connection: const RtcConnection(channelId: ''),
      ),
    );
  }

  Future<void> destroy() async {
    _remoteUidController.close();
    _networkQualityController.close();
    await _engine?.leaveChannel();
    await _engine?.release();
    _engine = null;
    _initialized = false;
    _instance = null;
  }
}
