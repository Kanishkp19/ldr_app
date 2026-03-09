import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/watch_session_provider.dart';
import '../../domain/models/watch_session.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/gradient_scaffold.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class WatchTogetherHomeScreen extends ConsumerStatefulWidget {
  const WatchTogetherHomeScreen({super.key});

  @override
  ConsumerState<WatchTogetherHomeScreen> createState() =>
      _WatchTogetherHomeScreenState();
}

class _WatchTogetherHomeScreenState
    extends ConsumerState<WatchTogetherHomeScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;
  final _urlCtrl = TextEditingController();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _urlCtrl.dispose();
    super.dispose();
  }

  Future<void> _startSession(VideoSource source, String url, {String? videoId, String? title}) async {
    setState(() => _loading = true);
    try {
      final coupleId = ref.read(authStateProvider).value?.coupleId ?? '';
      await ref.read(watchRepositoryProvider).createSession(
        coupleId: coupleId,
        source: source,
        url: url,
        videoId: videoId,
        videoTitle: title,
      );
      if (mounted) context.go('/watch/player');
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBar(
        title: const Text('Watch Together 🎬'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 8),
          // Tab bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.bgInput,
                borderRadius: BorderRadius.circular(14),
              ),
              child: TabBar(
                controller: _tabCtrl,
                indicator: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: AppColors.softShadow,
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelColor: AppColors.textPrimary,
                unselectedLabelColor: AppColors.textMuted,
                labelStyle: const TextStyle(fontFamily: 'Nunito', fontSize: 13, fontWeight: FontWeight.w600),
                tabs: const [Tab(text: 'YouTube 📺'), Tab(text: 'Video URL 🔗')],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _YouTubeTab(loading: _loading, onStart: _startSession),
                _UrlTab(controller: _urlCtrl, loading: _loading, onStart: (url) {
                  _startSession(VideoSource.url, url);
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _YouTubeTab extends StatefulWidget {
  const _YouTubeTab({required this.loading, required this.onStart});
  final bool loading;
  final Function(VideoSource, String, {String? videoId, String? title}) onStart;

  @override
  State<_YouTubeTab> createState() => _YouTubeTabState();
}

class _YouTubeTabState extends State<_YouTubeTab> {
  final _ctrl = TextEditingController();
  String? _extractedId;

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  String? _extractYoutubeId(String url) {
    final regExp = RegExp(
      r'(?:youtube\.com\/watch\?v=|youtu\.be\/|youtube\.com\/embed\/)([a-zA-Z0-9_-]{11})',
    );
    final match = regExp.firstMatch(url);
    return match?.group(1);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          AppTextField(
            controller: _ctrl,
            hint: 'Paste YouTube link...',
            onChanged: (v) => setState(() => _extractedId = _extractYoutubeId(v)),
            prefixIcon: const Icon(Icons.link_rounded, color: AppColors.textMuted, size: 20),
          ),
          if (_extractedId != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(16),
                boxShadow: AppColors.softShadow,
              ),
              child: Row(children: [
                Container(
                  width: 64, height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primaryXLight,
                    borderRadius: BorderRadius.circular(10),
                    image: DecorationImage(
                      image: NetworkImage('https://img.youtube.com/vi/$_extractedId/mqdefault.jpg'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(child: Text('YouTube Video', style: AppTextStyles.body2)),
                const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 20),
              ]),
            ),
          ],
          const SizedBox(height: 24),
          AppButton(
            label: 'Start Watching',
            enabled: _extractedId != null,
            isLoading: widget.loading,
            onPressed: _extractedId != null ? () => widget.onStart(
              VideoSource.youtube,
              _ctrl.text.trim(),
              videoId: _extractedId,
            ) : null,
          ),
        ],
      ),
    );
  }
}

class _UrlTab extends StatelessWidget {
  const _UrlTab({required this.controller, required this.loading, required this.onStart});
  final TextEditingController controller;
  final bool loading;
  final void Function(String url) onStart;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          AppTextField(
            controller: controller,
            hint: 'Paste any video URL (.mp4, .webm...)',
            keyboardType: TextInputType.url,
            prefixIcon: const Icon(Icons.link_rounded, color: AppColors.textMuted, size: 20),
          ),
          const SizedBox(height: 24),
          AppButton(
            label: 'Start Watching',
            isLoading: loading,
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                onStart(controller.text.trim());
              }
            },
          ),
        ],
      ),
    );
  }
}
