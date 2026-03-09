import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_text_styles.dart';

/// Animated swipeable card used across all game screens
class GameCardWidget extends StatefulWidget {
  const GameCardWidget({
    super.key,
    required this.content,
    this.altContent,
    this.badge,
    this.isMyTurn = true,
    this.onSwipeLeft,
    this.onSwipeRight,
    this.onTap,
  });

  final String content;
  final String? altContent;   // WYR alternative
  final String? badge;         // e.g. "TRUTH" / "DARE"
  final bool isMyTurn;
  final VoidCallback? onSwipeLeft;
  final VoidCallback? onSwipeRight;
  final VoidCallback? onTap;

  @override
  State<GameCardWidget> createState() => _GameCardWidgetState();
}

class _GameCardWidgetState extends State<GameCardWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scaleAnim;
  double _dragX = 0;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _scaleAnim = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack),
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
    final isWyr = widget.altContent != null;

    return ScaleTransition(
      scale: _scaleAnim,
      child: GestureDetector(
        onTap: widget.onTap,
        onHorizontalDragUpdate: (d) {
          if (!widget.isMyTurn) return;
          setState(() => _dragX = d.globalPosition.dx - MediaQuery.of(context).size.width / 2);
        },
        onHorizontalDragEnd: (d) {
          if (!widget.isMyTurn) return;
          if (_dragX > 80) {
            HapticFeedback.mediumImpact();
            widget.onSwipeRight?.call();
          } else if (_dragX < -80) {
            HapticFeedback.mediumImpact();
            widget.onSwipeLeft?.call();
          }
          setState(() => _dragX = 0);
        },
        child: Transform.translate(
          offset: Offset(_dragX * 0.2, 0),
          child: Transform.rotate(
            angle: _dragX * 0.002,
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: widget.isMyTurn ? AppColors.bgCard : AppColors.bgCard.withOpacity(0.7),
                borderRadius: BorderRadius.circular(24),
                boxShadow: widget.isMyTurn ? AppColors.cardShadow : AppColors.softShadow,
                border: widget.isMyTurn
                    ? Border.all(color: AppColors.primaryLight, width: 1.5)
                    : null,
              ),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.badge != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                        decoration: BoxDecoration(
                          color: widget.badge == 'TRUTH'
                              ? const Color(0xFF5ABFA0)
                              : widget.badge == 'DARE'
                                  ? const Color(0xFFE07050)
                                  : AppColors.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          widget.badge!,
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    Text(
                      widget.content,
                      style: AppTextStyles.body1,
                      textAlign: TextAlign.center,
                    ),

                    if (isWyr) ...[
                      const SizedBox(height: 20),
                      Row(children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text('OR', style: AppTextStyles.label.copyWith(color: AppColors.textMuted)),
                        ),
                        const Expanded(child: Divider()),
                      ]),
                      const SizedBox(height: 20),
                      Text(
                        widget.altContent!,
                        style: AppTextStyles.body1,
                        textAlign: TextAlign.center,
                      ),
                    ],

                    if (!widget.isMyTurn) ...[
                      const SizedBox(height: 16),
                      Text(
                        "Partner's turn",
                        style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
