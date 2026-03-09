import 'package:cloud_firestore/cloud_firestore.dart';

enum GameType { truthOrDare, wouldYouRather, coupleQuiz }

enum GameStatus { waiting, active, finished }

class GameQuestion {
  const GameQuestion({
    required this.id,
    required this.text,
    this.altText,        // For WYR: alternative option
    this.category,
    this.isAdult = false,
  });

  final String id;
  final String text;
  final String? altText;
  final String? category;
  final bool isAdult;
}

class QuizAnswer {
  const QuizAnswer({
    required this.uid,
    required this.questionId,
    required this.answer,
    required this.answeredAt,
  });

  final String uid;
  final String questionId;
  final String answer;
  final DateTime answeredAt;

  factory QuizAnswer.fromMap(Map<String, dynamic> m) => QuizAnswer(
    uid: m['uid'] as String,
    questionId: m['questionId'] as String,
    answer: m['answer'] as String,
    answeredAt: (m['answeredAt'] as Timestamp).toDate(),
  );

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'questionId': questionId,
    'answer': answer,
    'answeredAt': Timestamp.fromDate(answeredAt),
  };
}

class GameSession {
  const GameSession({
    required this.id,
    required this.coupleId,
    required this.gameType,
    required this.status,
    required this.currentQuestionIndex,
    required this.questionIds,
    required this.scores,
    required this.createdAt,
    this.currentTurnUid,
    this.finishedAt,
  });

  final String id;
  final String coupleId;
  final GameType gameType;
  final GameStatus status;
  final int currentQuestionIndex;
  final List<String> questionIds;
  final Map<String, int> scores; // uid -> score
  final DateTime createdAt;
  final String? currentTurnUid;
  final DateTime? finishedAt;

  factory GameSession.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return GameSession(
      id: doc.id,
      coupleId: d['coupleId'] as String,
      gameType: GameType.values.firstWhere(
        (g) => g.name == (d['gameType'] as String? ?? 'truthOrDare'),
      ),
      status: GameStatus.values.firstWhere(
        (s) => s.name == (d['status'] as String? ?? 'waiting'),
      ),
      currentQuestionIndex: d['currentQuestionIndex'] as int? ?? 0,
      questionIds: List<String>.from(d['questionIds'] as List? ?? []),
      scores: Map<String, int>.from(d['scores'] as Map? ?? {}),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      currentTurnUid: d['currentTurnUid'] as String?,
      finishedAt: (d['finishedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'coupleId': coupleId,
    'gameType': gameType.name,
    'status': status.name,
    'currentQuestionIndex': currentQuestionIndex,
    'questionIds': questionIds,
    'scores': scores,
    'createdAt': Timestamp.fromDate(createdAt),
    if (currentTurnUid != null) 'currentTurnUid': currentTurnUid,
    if (finishedAt != null) 'finishedAt': Timestamp.fromDate(finishedAt!),
  };

  GameSession copyWith({
    GameStatus? status,
    int? currentQuestionIndex,
    Map<String, int>? scores,
    String? currentTurnUid,
    DateTime? finishedAt,
  }) {
    return GameSession(
      id: id,
      coupleId: coupleId,
      gameType: gameType,
      status: status ?? this.status,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      questionIds: questionIds,
      scores: scores ?? this.scores,
      createdAt: createdAt,
      currentTurnUid: currentTurnUid ?? this.currentTurnUid,
      finishedAt: finishedAt ?? this.finishedAt,
    );
  }
}
