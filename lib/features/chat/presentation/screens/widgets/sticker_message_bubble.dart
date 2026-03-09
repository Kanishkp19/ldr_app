import 'package:flutter/material.dart';
import '../../../../../core/constants/app_text_styles.dart';

/// A chat bubble for sticker messages (emoji stickers)
class StickerMessageBubble extends StatefulWidget {
  const StickerMessageBubble({
    super.key,
    required this.emoji,
    required this.isMine,
    required this.timestamp,
    this.onLongPress,
  });

  final String emoji;
  final bool isMine;
  final String timestamp;
  final VoidCallback? onLongPress;

  @override
  State<StickerMessageBubble> createState() => _StickerMessageBubbleState();
}

class _StickerMessageBubbleState extends State<StickerMessageBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
    _scaleAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut),
    );
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: widget.isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: widget.onLongPress,
        child: Padding(
          padding: EdgeInsets.only(
            left: widget.isMine ? 80 : 0,
            right: widget.isMine ? 0 : 80,
            bottom: 4,
          ),
          child: ScaleTransition(
            scale: _scaleAnim,
            child: Column(
              crossAxisAlignment: widget.isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Text(widget.emoji, style: const TextStyle(fontSize: 64)),
                const SizedBox(height: 2),
                Text(widget.timestamp, style: AppTextStyles.chatTimestamp),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
