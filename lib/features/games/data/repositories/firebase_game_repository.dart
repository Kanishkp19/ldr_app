import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/models/game_model.dart';
import '../sources/game_questions.dart';

class GameRepository {
  GameRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;
  String get _myUid => FirebaseAuth.instance.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> _sessions(String coupleId) =>
      _firestore.collection('couples').doc(coupleId).collection('game_sessions');

  CollectionReference<Map<String, dynamic>> _answers(String coupleId, String sessionId) =>
      _sessions(coupleId).doc(sessionId).collection('answers');

  // ── Create session ─────────────────────────────────────────────────────────
  Future<GameSession> createSession({
    required String coupleId,
    required String partnerUid,
    required GameType gameType,
  }) async {
    final questionIds = GameQuestions.getShuffledIds(gameType);
    final scores = {_myUid: 0, partnerUid: 0};
    final data = GameSession(
      id: '',
      coupleId: coupleId,
      gameType: gameType,
      status: GameStatus.waiting,
      currentQuestionIndex: 0,
      questionIds: questionIds,
      scores: scores,
      createdAt: DateTime.now(),
      currentTurnUid: _myUid,
    );
    final ref = await _sessions(coupleId).add(data.toFirestore());
    return GameSession.fromFirestore(await ref.get());
  }

  // ── Join / accept session ─────────────────────────────────────────────────
  Future<void> acceptSession(String coupleId, String sessionId) async {
    await _sessions(coupleId).doc(sessionId).update({'status': GameStatus.active.name});
  }

  // ── Advance to next question ───────────────────────────────────────────────
  Future<void> nextQuestion(String coupleId, String sessionId, int nextIndex, String nextTurnUid) async {
    await _sessions(coupleId).doc(sessionId).update({
      'currentQuestionIndex': nextIndex,
      'currentTurnUid': nextTurnUid,
    });
  }

  // ── Submit answer (for quiz) ───────────────────────────────────────────────
  Future<void> submitAnswer({
    required String coupleId,
    required String sessionId,
    required String questionId,
    required String answer,
  }) async {
    await _answers(coupleId, sessionId).add(QuizAnswer(
      uid: _myUid,
      questionId: questionId,
      answer: answer,
      answeredAt: DateTime.now(),
    ).toMap());
  }

  // ── Award point ───────────────────────────────────────────────────────────
  Future<void> awardPoint(String coupleId, String sessionId, String uid, Map<String, int> currentScores) async {
    final updated = Map<String, int>.from(currentScores);
    updated[uid] = (updated[uid] ?? 0) + 1;
    await _sessions(coupleId).doc(sessionId).update({'scores': updated});
  }

  // ── End session ───────────────────────────────────────────────────────────
  Future<void> endSession(String coupleId, String sessionId) async {
    await _sessions(coupleId).doc(sessionId).update({
      'status': GameStatus.finished.name,
      'finishedAt': FieldValue.serverTimestamp(),
    });
  }

  // ── Streams ───────────────────────────────────────────────────────────────
  Stream<GameSession?> streamActiveSession(String coupleId) {
    return _sessions(coupleId)
        .where('status', whereIn: [GameStatus.waiting.name, GameStatus.active.name])
        .orderBy('createdAt', descending: true)
        .limit(1)
        .snapshots()
        .map((snap) => snap.docs.isEmpty ? null : GameSession.fromFirestore(snap.docs.first));
  }

  Stream<List<QuizAnswer>> streamAnswers(String coupleId, String sessionId) {
    return _answers(coupleId, sessionId).orderBy('answeredAt').snapshots().map(
          (snap) => snap.docs.map((d) => QuizAnswer.fromMap(d.data())).toList(),
        );
  }

  Future<List<GameSession>> getRecentSessions(String coupleId, {int limit = 10}) async {
    final snap = await _sessions(coupleId)
        .where('status', isEqualTo: GameStatus.finished.name)
        .orderBy('finishedAt', descending: true)
        .limit(limit)
        .get();
    return snap.docs.map(GameSession.fromFirestore).toList();
  }
}
