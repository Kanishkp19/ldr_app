import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../domain/models/message_model.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_text_styles.dart';
import '../../../../../core/utils/date_utils.dart';
import 'reaction_picker.dart';
import 'voice_message_bubble.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.myUid,
    required this.partnerName,
    this.showTimestamp = false,
    required this.onReact,
    required this.onDelete,
  });

  final MessageModel message;
  final String myUid;
  final String partnerName;
  final bool showTimestamp;
  final void Function(String messageId, String emoji) onReact;
  final void Function(String messageId) onDelete;

  bool get _isMine => message.isMine(myUid);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          _isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onLongPress: () => _showOptions(context),
          child: Row(
            mainAxisAlignment:
                _isMine ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!_isMine) ...[
                const SizedBox(width: 12),
              ],
              _buildBubble(context),
              if (_isMine) ...[
                const SizedBox(width: 12),
              ],
            ],
          ),
        ),

        // Reactions
        if (message.reactions.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(
              left: _isMine ? 0 : 12,
              right: _isMine ? 12 : 0,
              top: 4,
            ),
            child: _ReactionRow(reactions: message.reactions),
          ),

        // Timestamp
        if (showTimestamp)
          Padding(
            padding: EdgeInsets.only(
              left: _isMine ? 0 : 12,
              right: _isMine ? 12 : 0,
              top: 4,
              bottom: 2,
            ),
            child: Text(
              AppDateUtils.formatMessageTime(message.timestamp),
              style: AppTextStyles.chatTimestamp,
            ),
          ),
      ],
    );
  }

  Widget _buildBubble(BuildContext context) {
    switch (message.type) {
      case MessageType.text:
        return _TextBubble(message: message, isMine: _isMine);
      case MessageType.image:
        return _ImageBubble(message: message, isMine: _isMine);
      case MessageType.voice:
        return VoiceMessageBubble(message: message, isMine: _isMine);
      case MessageType.video:
        return _VideoBubble(message: message, isMine: _isMine);
      case MessageType.sticker:
        return _StickerBubble(message: message, isMine: _isMine);
      case MessageType.gif:
        return _GifBubble(message: message, isMine: _isMine);
    }
  }

  void _showOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => ReactionPicker(
        onReact: (emoji) {
          Navigator.pop(context);
          onReact(message.id, emoji);
        },
        onDelete: _isMine
            ? () {
                Navigator.pop(context);
                onDelete(message.id);
              }
            : null,
      ),
    );
  }
}

// ── Text bubble ───────────────────────────────────────────────────────────

class _TextBubble extends StatelessWidget {
  const _TextBubble({required this.message, required this.isMine});

  final MessageModel message;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.72,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isMine ? AppColors.bubbleSelf : AppColors.bubblePartner,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(20),
          topRight: const Radius.circular(20),
          bottomLeft: Radius.circular(isMine ? 20 : 4),
          bottomRight: Radius.circular(isMine ? 4 : 20),
        ),
        boxShadow: isMine ? null : AppColors.softShadow,
      ),
      child: Text(
        message.content ?? '',
        style: AppTextStyles.chatMessage.copyWith(
          color: isMine
              ? AppColors.bubbleSelfText
              : AppColors.bubblePartnerText,
        ),
      ),
    );
  }
}

// ── Image bubble ──────────────────────────────────────────────────────────

class _ImageBubble extends StatelessWidget {
  const _ImageBubble({required this.message, required this.isMine});

  final MessageModel message;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.only(
        topLeft: const Radius.circular(20),
        topRight: const Radius.circular(20),
        bottomLeft: Radius.circular(isMine ? 20 : 4),
        bottomRight: Radius.circular(isMine ? 4 : 20),
      ),
      child: CachedNetworkImage(
        imageUrl: message.mediaUrl ?? '',
        width: 220,
        height: 200,
        fit: BoxFit.cover,
        placeholder: (_, __) => Container(
          width: 220,
          height: 200,
          color: AppColors.bgInput,
          child: const Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
        ),
        errorWidget: (_, __, ___) => Container(
          width: 220,
          height: 200,
          color: AppColors.bgInput,
          child: const Icon(Icons.broken_image_outlined, color: AppColors.textMuted),
        ),
      ),
    );
  }
}

// ── Video bubble ──────────────────────────────────────────────────────────

class _VideoBubble extends StatelessWidget {
  const _VideoBubble({required this.message, required this.isMine});

  final MessageModel message;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: message.thumbnailUrl != null
              ? CachedNetworkImage(
                  imageUrl: message.thumbnailUrl!,
                  width: 220,
                  height: 160,
                  fit: BoxFit.cover,
                )
              : Container(
                  width: 220,
                  height: 160,
                  color: AppColors.bgInput,
                ),
        ),
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.55),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.play_arrow_rounded,
              color: Colors.white, size: 28),
        ),
      ],
    );
  }
}

// ── Reaction row ──────────────────────────────────────────────────────────

class _ReactionRow extends StatelessWidget {
  const _ReactionRow({required this.reactions});

  final Map<String, String> reactions;

  Map<String, int> get _grouped {
    final map = <String, int>{};
    for (final emoji in reactions.values) {
      map[emoji] = (map[emoji] ?? 0) + 1;
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 4,
      children: _grouped.entries.map((e) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.divider),
          ),
          child: Text(
            '${e.key} ${e.value > 1 ? e.value : ""}',
            style: const TextStyle(fontSize: 13),
          ),
        );
      }).toList(),
    );
  }
}

// ── Sticker Bubble ────────────────────────────────────────────────────────

class _StickerBubble extends StatelessWidget {
  const _StickerBubble({required this.message, required this.isMine});

  final MessageModel message;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(
        message.content ?? '😊',
        style: const TextStyle(fontSize: 48),
      ),
    );
  }
}

// ── GIF Bubble ────────────────────────────────────────────────────────

class _GifBubble extends StatelessWidget {
  const _GifBubble({required this.message, required this.isMine});

  final MessageModel message;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        message.content ?? '',
        fit: BoxFit.cover,
        width: 200,
        height: 200,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: 200,
            height: 200,
            color: AppColors.bgCard,
            child: const Icon(Icons.broken_image, color: Colors.grey),
          );
        },
      ),
    );
  }
}
