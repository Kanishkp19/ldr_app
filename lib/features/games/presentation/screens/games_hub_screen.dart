import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/game_provider.dart';
import '../../domain/models/game_model.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/gradient_scaffold.dart';

class GamesHubScreen extends ConsumerWidget {
  const GamesHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeSession = ref.watch(activeGameSessionProvider);

    return GradientScaffold(
      appBar: AppBar(
        title: const Text('Games 🎮'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),

            // Active session banner
            activeSession.when(
              loading: () => const SizedBox(),
              error: (_, __) => const SizedBox(),
              data: (session) {
                if (session == null) return const SizedBox();
                return _ActiveSessionBanner(session: session);
              },
            ),

            const SizedBox(height: 20),
            Text('Choose a Game', style: AppTextStyles.heading2),
            const SizedBox(height: 16),

            _GameCard(
              emoji: '🎭',
              title: 'Truth or Dare',
              subtitle: 'Take turns — reveal secrets or complete dares',
              gradient: const LinearGradient(
                colors: [Color(0xFFE8A0BF), Color(0xFFD4607A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              onTap: () => _startGame(context, ref, GameType.truthOrDare),
            ),
            const SizedBox(height: 14),

            _GameCard(
              emoji: '🤔',
              title: 'Would You Rather',
              subtitle: 'Discover how you think — and how different you are',
              gradient: const LinearGradient(
                colors: [Color(0xFFB48ADE), Color(0xFF7A5AC4)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              onTap: () => _startGame(context, ref, GameType.wouldYouRather),
            ),
            const SizedBox(height: 14),

            _GameCard(
              emoji: '💝',
              title: 'Couple Quiz',
              subtitle: 'How well do you really know each other? Find out!',
              gradient: const LinearGradient(
                colors: [Color(0xFFF4A56A), Color(0xFFE07050)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              onTap: () => _startGame(context, ref, GameType.coupleQuiz),
            ),

            const Spacer(),

            // Footer tip
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primaryXLight,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(children: [
                const Text('💡', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Your partner will be notified when you start a game and can join from this screen.',
                    style: AppTextStyles.caption,
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Future<void> _startGame(BuildContext context, WidgetRef ref, GameType type) async {
    final session = await ref.read(gameNotifierProvider.notifier).startGame(type);
    if (session != null && context.mounted) {
      final route = switch (type) {
        GameType.truthOrDare   => '/games/truth-or-dare',
        GameType.wouldYouRather => '/games/would-you-rather',
        GameType.coupleQuiz    => '/games/couple-quiz',
      };
      context.go(route);
    }
  }
}

class _GameCard extends StatelessWidget {
  const _GameCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final LinearGradient gradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppColors.softShadow,
        ),
        child: Row(children: [
          Text(emoji, style: const TextStyle(fontSize: 36)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: AppTextStyles.heading3.copyWith(color: Colors.white)),
              const SizedBox(height: 4),
              Text(subtitle, style: AppTextStyles.caption.copyWith(color: Colors.white.withOpacity(0.85))),
            ]),
          ),
          const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white70, size: 16),
        ]),
      ),
    );
  }
}

class _ActiveSessionBanner extends ConsumerWidget {
  const _ActiveSessionBanner({required this.session});
  final GameSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameLabel = switch (session.gameType) {
      GameType.truthOrDare   => 'Truth or Dare',
      GameType.wouldYouRather => 'Would You Rather',
      GameType.coupleQuiz    => 'Couple Quiz',
    };

    return GestureDetector(
      onTap: () {
        final route = switch (session.gameType) {
          GameType.truthOrDare   => '/games/truth-or-dare',
          GameType.wouldYouRather => '/games/would-you-rather',
          GameType.coupleQuiz    => '/games/couple-quiz',
        };
        context.go(route);
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.primaryXLight,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.primaryLight, width: 1.5),
        ),
        child: Row(children: [
          const Text('🎮', style: TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Game in progress: $gameLabel', style: AppTextStyles.label),
              Text(
                session.status == GameStatus.waiting ? 'Waiting for partner...' : 'Question ${session.currentQuestionIndex + 1}',
                style: AppTextStyles.caption,
              ),
            ]),
          ),
          Text('Continue →', style: AppTextStyles.label.copyWith(color: AppColors.primary)),
        ]),
      ),
    );
  }
}
