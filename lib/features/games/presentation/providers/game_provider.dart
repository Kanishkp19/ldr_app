import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/game_model.dart';
import '../../data/repositories/firebase_game_repository.dart';
import '../../data/sources/game_questions.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../pairing/presentation/providers/pairing_provider.dart';

final gameRepositoryProvider = Provider<GameRepository>((ref) => GameRepository());

// ── Active game session stream ─────────────────────────────────────────────
final activeGameSessionProvider = StreamProvider.autoDispose<GameSession?>((ref) {
  final coupleId = ref.watch(authStateProvider).value?.coupleId;
  if (coupleId == null) return const Stream.empty();
  return ref.watch(gameRepositoryProvider).streamActiveSession(coupleId);
});

// ── Quiz answers stream ────────────────────────────────────────────────────
final quizAnswersProvider =
    StreamProvider.autoDispose.family<List<QuizAnswer>, String>((ref, sessionId) {
  final coupleId = ref.watch(authStateProvider).value?.coupleId;
  if (coupleId == null) return const Stream.empty();
  return ref.watch(gameRepositoryProvider).streamAnswers(coupleId, sessionId);
});

// ── Game session state notifier ────────────────────────────────────────────
class GameNotifier extends StateNotifier<AsyncValue<void>> {
  GameNotifier(this._repo, this._ref) : super(const AsyncData(null));

  final GameRepository _repo;
  final Ref _ref;

  String get _coupleId => _ref.read(authStateProvider).value?.coupleId ?? '';
  String get _myUid => _ref.read(authStateProvider).value?.uid ?? '';
  String get _partnerUid {
    final couple = _ref.read(coupleProvider).value;
    return couple?.partnerUid(_myUid) ?? '';
  }

  Future<GameSession?> startGame(GameType type) async {
    state = const AsyncLoading();
    try {
      final session = await _repo.createSession(
        coupleId: _coupleId,
        partnerUid: _partnerUid,
        gameType: type,
      );
      state = const AsyncData(null);
      return session;
    } catch (e, st) {
      state = AsyncError(e, st);
      return null;
    }
  }

  Future<void> acceptSession(String sessionId) async {
    await _repo.acceptSession(_coupleId, sessionId);
  }

  Future<void> nextQuestion(GameSession session) async {
    final nextIndex = session.currentQuestionIndex + 1;
    final isLastQuestion = nextIndex >= session.questionIds.length;

    if (isLastQuestion) {
      await _repo.endSession(_coupleId, session.id);
    } else {
      // Alternate turn
      final nextTurn = session.currentTurnUid == _myUid ? _partnerUid : _myUid;
      await _repo.nextQuestion(_coupleId, session.id, nextIndex, nextTurn);
    }
  }

  Future<void> submitAnswer(String sessionId, String questionId, String answer) async {
    await _repo.submitAnswer(
      coupleId: _coupleId,
      sessionId: sessionId,
      questionId: questionId,
      answer: answer,
    );
  }

  Future<void> awardPoint(GameSession session, String uid) async {
    await _repo.awardPoint(_coupleId, session.id, uid, session.scores);
  }

  Future<void> endGame(String sessionId) async {
    await _repo.endSession(_coupleId, sessionId);
  }

  // Convenience: get current question
  GameQuestion? currentQuestion(GameSession session) {
    if (session.currentQuestionIndex >= session.questionIds.length) return null;
    return GameQuestions.getById(session.questionIds[session.currentQuestionIndex]);
  }

  bool isMyTurn(GameSession session) => session.currentTurnUid == _myUid;
}

final gameNotifierProvider =
    StateNotifierProvider.autoDispose<GameNotifier, AsyncValue<void>>((ref) {
  return GameNotifier(ref.watch(gameRepositoryProvider), ref);
});
