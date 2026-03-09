import 'package:cloud_firestore/cloud_firestore.dart';

enum CallType { video, voice }

sealed class CallState {
  const CallState();
}

class CallIdle extends CallState {
  const CallIdle();
}

class CallRinging extends CallState {
  const CallRinging({
    required this.invite,
  });
  final CallInvite invite;
}

class CallConnecting extends CallState {
  const CallConnecting({required this.callType});
  final CallType callType;
}

class CallConnected extends CallState {
  const CallConnected({
    required this.callType,
    required this.channelName,
    required this.token,
    required this.startTime,
  });
  final CallType callType;
  final String channelName;
  final String token;
  final DateTime startTime;
}

class CallEnded extends CallState {
  const CallEnded({this.durationSeconds = 0});
  final int durationSeconds;
}

class CallFailed extends CallState {
  const CallFailed({required this.reason});
  final String reason;
}

// RTM signalling message
class CallInvite {
  const CallInvite({
    required this.callType,
    required this.callerUid,
    required this.callerName,
    this.callerAvatarUrl,
    required this.channelName,
    required this.timestamp,
  });

  final CallType callType;
  final String callerUid;
  final String callerName;
  final String? callerAvatarUrl;
  final String channelName;
  final DateTime timestamp;

  factory CallInvite.fromMap(Map<String, dynamic> map) {
    return CallInvite(
      callType: map['callType'] == 'video' ? CallType.video : CallType.voice,
      callerUid: map['callerUid'] as String,
      callerName: map['callerName'] as String,
      callerAvatarUrl: map['callerAvatarUrl'] as String?,
      channelName: map['channelName'] as String,
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int),
    );
  }

  Map<String, dynamic> toMap() => {
        'type': 'CALL_INVITE',
        'callType': callType == CallType.video ? 'video' : 'voice',
        'callerUid': callerUid,
        'callerName': callerName,
        if (callerAvatarUrl != null) 'callerAvatarUrl': callerAvatarUrl,
        'channelName': channelName,
        'timestamp': timestamp.millisecondsSinceEpoch,
      };
}

enum RtmSignal { callInvite, callAccept, callReject, callEnd }

extension RtmSignalX on RtmSignal {
  String get key => switch (this) {
        RtmSignal.callInvite => 'CALL_INVITE',
        RtmSignal.callAccept => 'CALL_ACCEPT',
        RtmSignal.callReject => 'CALL_REJECT',
        RtmSignal.callEnd   => 'CALL_END',
      };

  static RtmSignal? fromKey(String key) => switch (key) {
        'CALL_INVITE' => RtmSignal.callInvite,
        'CALL_ACCEPT' => RtmSignal.callAccept,
        'CALL_REJECT' => RtmSignal.callReject,
        'CALL_END'    => RtmSignal.callEnd,
        _ => null,
      };
}
