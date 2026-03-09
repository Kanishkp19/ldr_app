import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../../domain/models/call_state.dart';
import '../services/agora_rtc_service.dart';
import '../services/agora_token_service.dart';

class CallRepository {
  CallRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  String get _myUid => FirebaseAuth.instance.currentUser!.uid;

  DocumentReference<Map<String, dynamic>> _coupleDoc(String coupleId) =>
      _firestore.collection('couples').doc(coupleId);

  // ── Initiate call ─────────────────────────────────────────────────────────

  Future<String> initiateCall({
    required String coupleId,
    required String partnerUid,
    required CallType callType,
    required String callerName,
    String? callerAvatarUrl,
  }) async {
    final channelName = 'call_$coupleId';
    final uid = AgoraTokenService.uidFromString(_myUid);
    final token = await AgoraTokenService.instance.getToken(
      channelName: channelName,
      uid: uid,
    );

    // Write active call to couple doc
    await _coupleDoc(coupleId).update({
      'activeCallType': callType == CallType.video ? 'video' : 'voice',
      'callInitiatorId': _myUid,
      'callChannelName': channelName,
    });

    // Send FCM notification to partner
    final partnerDoc = await _firestore.collection('users').doc(partnerUid).get();
    final fcmToken = partnerDoc.data()?['fcmToken'] as String?;
    if (fcmToken != null) {
      // FCM send is done via Firebase Functions trigger on couple doc write
      // The cloud function watches for activeCallType changes and sends FCM
    }

    return token;
  }

  // ── Accept call ───────────────────────────────────────────────────────────

  Future<String> acceptCall({
    required String coupleId,
    required String channelName,
  }) async {
    final uid = AgoraTokenService.uidFromString(_myUid);
    final token = await AgoraTokenService.instance.getToken(
      channelName: channelName,
      uid: uid,
    );
    await _coupleDoc(coupleId).update({'callStatus': 'accepted'});
    return token;
  }

  // ── Reject call ───────────────────────────────────────────────────────────

  Future<void> rejectCall(String coupleId) async {
    await _coupleDoc(coupleId).update({
      'activeCallType': null,
      'callInitiatorId': null,
      'callChannelName': null,
      'callStatus': 'rejected',
    });
  }

  // ── End call ──────────────────────────────────────────────────────────────

  Future<void> endCall({
    required String coupleId,
    required int durationSeconds,
    required CallType callType,
  }) async {
    await AgoraRtcService.instance.leaveChannel();

    // Clear couple doc
    await _coupleDoc(coupleId).update({
      'activeCallType': null,
      'callInitiatorId': null,
      'callChannelName': null,
      'callStatus': null,
    });

    // Write call log to messages
    final durationStr = _formatDuration(durationSeconds);
    final emoji = callType == CallType.video ? '📹' : '🎙️';
    final typeStr = callType == CallType.video ? 'Video call' : 'Voice call';
    await _firestore
        .collection('couples')
        .doc(coupleId)
        .collection('messages')
        .add({
      'senderId': _myUid,
      'type': 'text',
      'content': '$emoji $typeStr · $durationStr',
      'isRead': false,
      'reactions': {},
      'isDeleted': false,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // ── Stream incoming call ──────────────────────────────────────────────────

  Stream<CallInvite?> streamIncomingCall(String coupleId) {
    return _coupleDoc(coupleId).snapshots().map((doc) {
      if (!doc.exists) return null;
      final data = doc.data()!;
      final callType = data['activeCallType'] as String?;
      final initiatorId = data['callInitiatorId'] as String?;
      final channelName = data['callChannelName'] as String?;

      if (callType == null || initiatorId == null || channelName == null) {
        return null;
      }
      // Only surface to the non-initiator
      if (initiatorId == _myUid) return null;

      return CallInvite(
        callType: callType == 'video' ? CallType.video : CallType.voice,
        callerUid: initiatorId,
        callerName: data['callerName'] as String? ?? 'Partner',
        callerAvatarUrl: data['callerAvatarUrl'] as String?,
        channelName: channelName,
        timestamp: DateTime.now(),
      );
    });
  }

  String _formatDuration(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}
