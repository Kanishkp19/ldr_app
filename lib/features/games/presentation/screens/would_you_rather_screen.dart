import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:confetti/confetti.dart';
import '../providers/game_provider.dart';
import '../../domain/models/game_model.dart';
import 'widgets/game_card_widget.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/gradient_scaffold.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../pairing/presentation/providers/pairing_provider.dart';

class WouldYouRatherScreen extends ConsumerStatefulWidget {
  const WouldYouRatherScreen({super.key});

  @override
  ConsumerState<WouldYouRatherScreen> createState() => _WouldYouRatherScreenState();
}

class _WouldYouRatherScreenState extends ConsumerState<WouldYouRatherScreen> {
  String? _myChoice; // 'A' or 'B'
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
        title: const Text('Would You Rather 🤔'),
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
              if (session == null || session.status == GameStatus.finished) {
                if (session?.status == GameStatus.finished) _confettiCtrl.play();
                return _WyrResultsView(onPlayAgain: () => context.go('/games'));
              }
              if (session.status == GameStatus.waiting) {
                return const _WyrWaiting();
              }

              final question = ref.read(gameNotifierProvider.notifier).currentQuestion(session);
              if (question == null) return const Center(child: CircularProgressIndicator());

              return Column(children: [
                // Progress
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('${session.currentQuestionIndex + 1} / ${session.questionIds.length}', style: AppTextStyles.caption),
                  ]),
                ),
                LinearProgressIndicator(
                  value: (session.currentQuestionIndex + 1) / session.questionIds.length,
                  backgroundColor: AppColors.primaryXLight,
                  color: const Color(0xFF7A5AC4),
                  minHeight: 4,
                ),
                const SizedBox(height: 24),

                // A option
                _WyrOption(
                  label: 'A',
                  text: question.text,
                  color: const Color(0xFF7A5AC4),
                  selected: _myChoice == 'A',
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _myChoice = 'A');
                  },
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      shape: BoxShape.circle,
                      boxShadow: AppColors.softShadow,
                    ),
                    child: const Center(
                      child: Text('OR', style: TextStyle(fontFamily: 'Nunito', fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white)),
                    ),
                  ),
                ),

                // B option
                _WyrOption(
                  label: 'B',
                  text: question.altText ?? '...',
                  color: const Color(0xFFE07050),
                  selected: _myChoice == 'B',
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _myChoice = 'B');
                  },
                ),

                const Spacer(),

                if (_myChoice != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    child: Column(children: [
                      Text(
                        _myChoice == 'A' ? '📘 You chose: ${question.text}' : '📙 You chose: ${question.altText}',
                        style: AppTextStyles.caption,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      AppButton(
                        label: 'Submit & Next →',
                        onPressed: () async {
                          await ref.read(gameNotifierProvider.notifier).submitAnswer(
                            session.id, question.id, _myChoice!,
                          );
                          await ref.read(gameNotifierProvider.notifier).nextQuestion(session);
                          if (mounted) setState(() => _myChoice = null);
                        },
                      ),
                    ]),
                  ),
                const SizedBox(height: 16),
              ]);
            },
          ),
          ConfettiWidget(
            confettiController: _confettiCtrl,
            blastDirectionality: BlastDirectionality.explosive,
            numberOfParticles: 30,
            colors: const [Color(0xFF7A5AC4), AppColors.primary, Color(0xFFE07050), Colors.white],
          ),
        ],
      ),
    );
  }
}

class _WyrOption extends StatelessWidget {
  const _WyrOption({
    required this.label,
    required this.text,
    required this.color,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final String text;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.12) : AppColors.bgCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? color : AppColors.primaryXLight,
            width: selected ? 2 : 1.5,
          ),
          boxShadow: selected ? [BoxShadow(color: color.withOpacity(0.25), blurRadius: 16, offset: const Offset(0, 6))] : AppColors.softShadow,
        ),
        child: Row(children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Center(child: Text(label, style: const TextStyle(fontFamily: 'Nunito', fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white))),
          ),
          const SizedBox(width: 14),
          Expanded(child: Text(text, style: AppTextStyles.body2)),
          if (selected) Icon(Icons.check_circle_rounded, color: color, size: 22),
        ]),
      ),
    );
  }
}

class _WyrWaiting extends StatelessWidget {
  const _WyrWaiting();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('🤔', style: TextStyle(fontSize: 64)),
          SizedBox(height: 20),
          Text('Waiting for your partner to join...', style: AppTextStyles.heading2, textAlign: TextAlign.center),
          SizedBox(height: 24),
          CircularProgressIndicator(),
        ]),
      ),
    );
  }
}

class _WyrResultsView extends StatelessWidget {
  const _WyrResultsView({required this.onPlayAgain});
  final VoidCallback onPlayAgain;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('✨', style: TextStyle(fontSize: 72)),
          const SizedBox(height: 20),
          const Text('All done!', style: AppTextStyles.display2),
          const SizedBox(height: 12),
          const Text('You learned a little more about each other today 💞', style: AppTextStyles.body2, textAlign: TextAlign.center),
          const SizedBox(height: 32),
          AppButton(label: 'Play Again 🤔', onPressed: onPlayAgain),
          const SizedBox(height: 12),
          TextButton(onPressed: () => context.go('/home'), child: const Text('Back to Home', style: AppTextStyles.body3)),
        ]),
      ),
    );
  }
}
