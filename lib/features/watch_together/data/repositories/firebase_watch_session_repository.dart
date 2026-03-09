import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/models/watch_session.dart';

class WatchSessionRepository {
  WatchSessionRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _doc(String coupleId) =>
      _firestore.collection('watch_sessions').doc(coupleId);

  Future<void> createSession({
    required String coupleId,
    required VideoSource source,
    required String url,
    String? videoId,
    String? videoTitle,
  }) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final session = WatchSession(
      coupleId: coupleId,
      initiatorId: uid,
      videoSource: source,
      videoUrl: url,
      videoId: videoId,
      videoTitle: videoTitle,
      playbackPosition: 0,
      isPlaying: false,
      lastSyncTimestamp: DateTime.now(),
      createdAt: DateTime.now(),
    );
    await _doc(coupleId).set(session.toFirestore());
  }

  Future<void> updatePlayback({
    required String coupleId,
    required double position,
    required bool isPlaying,
  }) async {
    await _doc(coupleId).update({
      'playbackPosition': position,
      'isPlaying': isPlaying,
      'lastSyncTimestamp': FieldValue.serverTimestamp(),
    });
  }

  Future<void> setPartnerReady(String coupleId) async {
    await _doc(coupleId).update({'partnerReady': true});
  }

  Future<void> endSession(String coupleId) async {
    await _doc(coupleId).delete();
  }

  Stream<WatchSession?> streamSession(String coupleId) {
    return _doc(coupleId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return WatchSession.fromFirestore(doc);
    });
  }

  Future<WatchSession?> getSession(String coupleId) async {
    final doc = await _doc(coupleId).get();
    if (!doc.exists) return null;
    return WatchSession.fromFirestore(doc);
  }
}
