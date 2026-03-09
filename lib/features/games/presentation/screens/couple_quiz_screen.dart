import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:confetti/confetti.dart';
import '../providers/game_provider.dart';
import '../../domain/models/game_model.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/gradient_scaffold.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../pairing/presentation/providers/pairing_provider.dart';

class CoupleQuizScreen extends ConsumerStatefulWidget {
  const CoupleQuizScreen({super.key});

  @override
  ConsumerState<CoupleQuizScreen> createState() => _CoupleQuizScreenState();
}

class _CoupleQuizScreenState extends ConsumerState<CoupleQuizScreen> {
  final _answerCtrl = TextEditingController();
  bool _submitted = false;
  late final ConfettiController _confettiCtrl;

  @override
  void initState() {
    super.initState();
    _confettiCtrl = ConfettiController(duration: const Duration(seconds: 3));
  }

  @override
  void dispose() {
    _answerCtrl.dispose();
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
        title: const Text('Couple Quiz 💝'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () async {
            final s = sessionAsync.value;
            if (s != null) await ref.read(gameNotifierProvider.notifier).endGame(s.id);
            if (context.mounted) context.go('/games');
          },
        ),
      ),
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          sessionAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('$e')),
            data: (session) {
              if (session == null) {
                return Center(child: AppButton(label: 'Back to Games', onPressed: () => context.go('/games')));
              }
              if (session.status == GameStatus.waiting) {
                return _QuizWaiting();
              }
              if (session.status == GameStatus.finished) {
                _confettiCtrl.play();
                return _QuizResults(session: session, myUid: myUid, partner: partner);
              }

              final question = ref.read(gameNotifierProvider.notifier).currentQuestion(session);
              if (question == null) return const Center(child: CircularProgressIndicator());

              final answersAsync = ref.watch(quizAnswersProvider(session.id));
              final answers = answersAsync.value ?? [];
              final myAnswer = answers.where((a) => a.uid == myUid).firstOrNull;
              final partnerAnswer = answers.where((a) => a.uid != myUid).firstOrNull;
              final bothAnswered = myAnswer != null && partnerAnswer != null;

              if (bothAnswered) {
                // Show comparison and advance after a delay
                Future.delayed(const Duration(seconds: 2), () {
                  if (mounted) {
                    _submitted = false;
                    _answerCtrl.clear();
                    ref.read(gameNotifierProvider.notifier).nextQuestion(session);
                  }
                });
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(children: [
                  // Progress
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (session.currentQuestionIndex + 1) / session.questionIds.length,
                      backgroundColor: AppColors.primaryXLight,
                      color: const Color(0xFFE07050),
                      minHeight: 6,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text('Question ${session.currentQuestionIndex + 1} of ${session.questionIds.length}', style: AppTextStyles.caption),
                  ),
                  const SizedBox(height: 16),

                  // Question card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: AppColors.cardShadow,
                    ),
                    child: Column(children: [
                      const Text('💝', style: TextStyle(fontSize: 32)),
                      const SizedBox(height: 12),
                      Text(question.text, style: AppTextStyles.body1, textAlign: TextAlign.center),
                    ]),
                  ),
                  const SizedBox(height: 24),

                  if (bothAnswered) ...[
                    // Reveal comparison
                    _ComparisonCard(
                      myAnswer: myAnswer.answer,
                      partnerAnswer: partnerAnswer.answer,
                      partnerName: partner?.name ?? 'Partner',
                    ),
                  ] else if (!_submitted) ...[
                    AppTextField(
                      controller: _answerCtrl,
                      hint: 'Type your answer about your partner...',
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    AppButton(
                      label: 'Lock in my answer 🔒',
                      onPressed: () async {
                        if (_answerCtrl.text.trim().isEmpty) return;
                        await ref.read(gameNotifierProvider.notifier).submitAnswer(
                          session.id, question.id, _answerCtrl.text.trim(),
                        );
                        setState(() => _submitted = true);
                      },
                    ),
                  ] else ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.primaryXLight,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(children: [
                        const Icon(Icons.lock_rounded, color: AppColors.primary, size: 28),
                        const SizedBox(height: 8),
                        Text('Your answer is locked in!\nWaiting for ${partner?.name ?? "partner"}...', style: AppTextStyles.body2, textAlign: TextAlign.center),
                      ]),
                    ),
                  ],
                ]),
              );
            },
          ),
          ConfettiWidget(
            confettiController: _confettiCtrl,
            blastDirectionality: BlastDirectionality.explosive,
            numberOfParticles: 40,
            colors: const [Color(0xFFE07050), AppColors.primary, Color(0xFF7A5AC4), Colors.white],
          ),
        ],
      ),
    );
  }
}

class _ComparisonCard extends StatelessWidget {
  const _ComparisonCard({required this.myAnswer, required this.partnerAnswer, required this.partnerName});
  final String myAnswer;
  final String partnerAnswer;
  final String partnerName;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(children: [
        const Text('✨ Both answered!', style: TextStyle(fontFamily: 'Nunito', fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
        const SizedBox(height: 16),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(children: [
              const Text('You said:', style: TextStyle(fontFamily: 'Nunito', fontSize: 11, color: Colors.white70)),
              const SizedBox(height: 4),
              Text(myAnswer, style: const TextStyle(fontFamily: 'Nunito', fontSize: 14, color: Colors.white, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
            ]),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(children: [
              Text('$partnerName said:', style: const TextStyle(fontFamily: 'Nunito', fontSize: 11, color: Colors.white70)),
              const SizedBox(height: 4),
              Text(partnerAnswer, style: const TextStyle(fontFamily: 'Nunito', fontSize: 14, color: Colors.white, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        const Text('Next question in 2s...', style: TextStyle(fontFamily: 'Nunito', fontSize: 11, color: Colors.white54)),
      ]),
    );
  }
}

class _QuizWaiting extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('💝', style: TextStyle(fontSize: 64)),
          SizedBox(height: 20),
          Text('Waiting for your partner to join...', style: AppTextStyles.heading2, textAlign: TextAlign.center),
          SizedBox(height: 24),
          CircularProgressIndicator(),
        ]),
      ),
    );
  }
}

class _QuizResults extends StatelessWidget {
  const _QuizResults({required this.session, required this.myUid, required this.partner});
  final GameSession session;
  final String myUid;
  final dynamic partner;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('💝', style: TextStyle(fontSize: 72)),
          const SizedBox(height: 20),
          const Text('Quiz Complete!', style: AppTextStyles.display2),
          const SizedBox(height: 12),
          const Text('You two know each other so well 💞\nCheck out how your answers compared!', style: AppTextStyles.body2, textAlign: TextAlign.center),
          const SizedBox(height: 32),
          AppButton(label: 'Play Again 💝', onPressed: () => context.go('/games')),
          const SizedBox(height: 12),
          TextButton(onPressed: () => context.go('/home'), child: const Text('Back to Home', style: AppTextStyles.body3)),
        ]),
      ),
    );
  }
}
