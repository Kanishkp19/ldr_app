import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../../../domain/models/message_model.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/date_utils.dart';

class VoiceMessageBubble extends StatefulWidget {
  const VoiceMessageBubble({
    super.key,
    required this.message,
    required this.isMine,
  });

  final MessageModel message;
  final bool isMine;

  @override
  State<VoiceMessageBubble> createState() => _VoiceMessageBubbleState();
}

class _VoiceMessageBubbleState extends State<VoiceMessageBubble> {
  late final AudioPlayer _player;
  bool _playing = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _init();
  }

  Future<void> _init() async {
    try {
      await _player.setUrl(widget.message.mediaUrl ?? '');
      _duration = _player.duration ?? Duration.zero;
      _player.positionStream.listen((pos) {
        if (mounted) setState(() => _position = pos);
      });
      _player.playingStream.listen((playing) {
        if (mounted) setState(() => _playing = playing);
      });
      _player.playerStateStream.listen((state) {
        if (state.processingState == ProcessingState.completed) {
          _player.seek(Duration.zero);
        }
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  void _togglePlay() {
    if (_playing) {
      _player.pause();
    } else {
      _player.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalSecs = widget.message.mediaDuration ?? _duration.inSeconds;
    final remainSecs = totalSecs - _position.inSeconds;
    final progress = totalSecs > 0 ? _position.inSeconds / totalSecs : 0.0;

    return Container(
      width: 220,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: widget.isMine ? AppColors.bubbleSelf : AppColors.bubblePartner,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(20),
          topRight: const Radius.circular(20),
          bottomLeft: Radius.circular(widget.isMine ? 20 : 4),
          bottomRight: Radius.circular(widget.isMine ? 4 : 20),
        ),
        boxShadow: widget.isMine ? null : AppColors.softShadow,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: _togglePlay,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: widget.isMine
                    ? Colors.white.withOpacity(0.3)
                    : AppColors.primaryXLight,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: widget.isMine ? Colors.white : AppColors.primaryDark,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    backgroundColor: widget.isMine
                        ? Colors.white.withOpacity(0.3)
                        : AppColors.primaryLight.withOpacity(0.4),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      widget.isMine ? Colors.white : AppColors.primary,
                    ),
                    minHeight: 3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppDateUtils.formatDuration(
                    Duration(seconds: remainSecs.clamp(0, totalSecs)),
                  ),
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 10,
                    color: widget.isMine
                        ? Colors.white.withOpacity(0.8)
                        : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
