import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:confetti/confetti.dart';
import '../providers/game_provider.dart';
import '../../domain/models/game_model.dart';
import '../../data/sources/game_questions.dart';
import 'widgets/game_card_widget.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/gradient_scaffold.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../pairing/presentation/providers/pairing_provider.dart';

class TruthOrDareScreen extends ConsumerStatefulWidget {
  const TruthOrDareScreen({super.key});

  @override
  ConsumerState<TruthOrDareScreen> createState() => _TruthOrDareScreenState();
}

class _TruthOrDareScreenState extends ConsumerState<TruthOrDareScreen> {
  late final ConfettiController _confettiCtrl;

  @override
  void initState() {
    super.initState();
    _confettiCtrl = ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _confettiCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final myUid = ref.watch(authStateProvider).value?.uid ?? '';
    final partner = ref.watch(partnerProvider).value;
    final sessionAsync = ref.watch(activeGameSessionProvider);

    return GradientScaffold(
      appBar: AppBar(
        title: const Text('Truth or Dare 🎭'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () async {
            final session = sessionAsync.value;
            if (session != null) await ref.read(gameNotifierProvider.notifier).endGame(session.id);
            if (context.mounted) context.go('/games');
          },
        ),
      ),
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          sessionAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
            data: (session) {
              if (session == null) {
                return Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Text('No active game', style: AppTextStyles.body1),
                    const SizedBox(height: 16),
                    AppButton(label: 'Back to Games', onPressed: () => context.go('/games')),
                  ]),
                );
              }

              if (session.status == GameStatus.finished) {
                _confettiCtrl.play();
                return _ResultsView(session: session, myUid: myUid, partner: partner);
              }

              if (session.status == GameStatus.waiting) {
                return _WaitingView(session: session);
              }

              final question = ref.read(gameNotifierProvider.notifier).currentQuestion(session);
              final isMyTurn = session.currentTurnUid == myUid;
              final isTruth = question != null && GameQuestions.isTruth(question.id);

              return Column(
                children: [
                  // Score bar
                  _ScoreBar(session: session, myUid: myUid, partnerName: partner?.name ?? 'Partner'),
                  const SizedBox(height: 8),

                  // Progress
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (session.currentQuestionIndex + 1) / session.questionIds.length,
                        backgroundColor: AppColors.primaryXLight,
                        color: AppColors.primary,
                        minHeight: 6,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text(
                        isMyTurn ? 'Your turn! 🎯' : '${partner?.name ?? "Partner"}\'s turn...',
                        style: AppTextStyles.label,
                      ),
                      Text(
                        '${session.currentQuestionIndex + 1} / ${session.questionIds.length}',
                        style: AppTextStyles.caption,
                      ),
                    ]),
                  ),

                  const Spacer(),

                  // Card
                  if (question != null)
                    GameCardWidget(
                      content: question.text,
                      badge: isTruth ? 'TRUTH' : 'DARE',
                      isMyTurn: isMyTurn,
                    )
                  else
                    const Center(child: Text('Loading question...', style: AppTextStyles.body2)),

                  const Spacer(),

                  // Actions
                  if (isMyTurn)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      child: Column(children: [
                        AppButton(
                          label: isTruth ? '✅ I answered truthfully!' : '💪 Dare completed!',
                          onPressed: () async {
                            await ref.read(gameNotifierProvider.notifier).awardPoint(session, myUid);
                            await ref.read(gameNotifierProvider.notifier).nextQuestion(session);
                          },
                        ),
                        const SizedBox(height: 10),
                        TextButton(
                          onPressed: () => ref.read(gameNotifierProvider.notifier).nextQuestion(session),
                          child: Text(isTruth ? 'Skip this truth' : 'Refuse dare (no point)',
                              style: AppTextStyles.body3.copyWith(color: AppColors.textMuted)),
                        ),
                      ]),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        decoration: BoxDecoration(
                          color: AppColors.primaryXLight,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(children: [
                          const Text('⏳'),
                          const SizedBox(width: 10),
                          Text('Waiting for ${partner?.name ?? "partner"}...', style: AppTextStyles.body3),
                        ]),
                      ),
                    ),
                ],
              );
            },
          ),

          ConfettiWidget(
            confettiController: _confettiCtrl,
            blastDirectionality: BlastDirectionality.explosive,
            numberOfParticles: 30,
            colors: const [AppColors.primary, AppColors.primaryDark, Color(0xFFF4A56A), Colors.white],
          ),
        ],
      ),
    );
  }
}

class _ScoreBar extends StatelessWidget {
  const _ScoreBar({required this.session, required this.myUid, required this.partnerName});
  final GameSession session;
  final String myUid;
  final String partnerName;

  @override
  Widget build(BuildContext context) {
    final myScore = session.scores[myUid] ?? 0;
    final partnerScore = session.scores.entries.firstWhere((e) => e.key != myUid, orElse: () => MapEntry('', 0)).value;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        _ScorePill(label: 'You', score: myScore, color: AppColors.primary),
        const Icon(Icons.favorite_rounded, color: AppColors.primary, size: 18),
        _ScorePill(label: partnerName, score: partnerScore, color: const Color(0xFF7A5AC4)),
      ]),
    );
  }
}

class _ScorePill extends StatelessWidget {
  const _ScorePill({required this.label, required this.score, required this.color});
  final String label;
  final int score;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(children: [
        Text(label, style: AppTextStyles.label),
        const SizedBox(width: 8),
        Text('$score', style: AppTextStyles.heading3.copyWith(color: color)),
      ]),
    );
  }
}

class _WaitingView extends StatelessWidget {
  const _WaitingView({required this.session});
  final GameSession session;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('🎭', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 20),
          const Text('Waiting for your partner\nto join the game...', style: AppTextStyles.heading2, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          const Text('They\'ll get a notification to join!', style: AppTextStyles.body2),
          const SizedBox(height: 24),
          const CircularProgressIndicator(),
        ]),
      ),
    );
  }
}

class _ResultsView extends StatelessWidget {
  const _ResultsView({required this.session, required this.myUid, required this.partner});
  final GameSession session;
  final String myUid;
  final dynamic partner;

  @override
  Widget build(BuildContext context) {
    final myScore = session.scores[myUid] ?? 0;
    final partnerScore = session.scores.entries.firstWhere((e) => e.key != myUid, orElse: () => MapEntry('', 0)).value;
    final iWon = myScore > partnerScore;
    final tied = myScore == partnerScore;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(tied ? '🤝' : (iWon ? '🏆' : '💝'), style: const TextStyle(fontSize: 72)),
          const SizedBox(height: 20),
          Text(
            tied ? 'It\'s a tie!' : (iWon ? 'You won!' : '${partner?.name ?? "Partner"} won!'),
            style: AppTextStyles.display2,
          ),
          const SizedBox(height: 12),
          Text(
            tied ? 'You\'re evenly matched 💞' : (iWon ? 'You were the most honest! 🎉' : 'They really showed up! 👏'),
            style: AppTextStyles.body2,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _ScorePill(label: 'You', score: myScore, color: AppColors.primary),
            const SizedBox(width: 20),
            _ScorePill(label: partner?.name ?? 'Partner', score: partnerScore, color: const Color(0xFF7A5AC4)),
          ]),
          const SizedBox(height: 32),
          AppButton(label: 'Play Again 🎭', onPressed: () => context.go('/games')),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => context.go('/home'),
            child: const Text('Back to Home', style: AppTextStyles.body3),
          ),
        ]),
      ),
    );
  }
}
