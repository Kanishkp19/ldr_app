import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:giphy_get/giphy_get.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_text_styles.dart';
import '../../../../../core/constants/app_constants.dart';

/// Opens the Giphy picker and returns the selected GIF URL.
/// Call from chat_input_bar or wherever GIF support is needed.
Future<String?> pickGif(BuildContext context) async {
  final gif = await GiphyGet.getGif(
    context: context,
    apiKey: AppConstants.giphyApiKey,
    lang: GiphyLanguage.english,
    tabColor: AppColors.primary,
    searchText: 'Search GIFs',
    showEmojis: false,
  );
  if (gif == null) return null;
  return gif.images?.original?.url;
}

/// A message bubble for displaying GIFs
class GifMessageBubble extends StatelessWidget {
  const GifMessageBubble({
    super.key,
    required this.gifUrl,
    required this.isMine,
    required this.timestamp,
    this.onLongPress,
  });

  final String gifUrl;
  final bool isMine;
  final String timestamp;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: onLongPress,
        child: Padding(
          padding: EdgeInsets.only(
            left: isMine ? 60 : 0,
            right: isMine ? 0 : 60,
            bottom: 4,
          ),
          child: Column(
            crossAxisAlignment: isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isMine ? 16 : 4),
                  bottomRight: Radius.circular(isMine ? 4 : 16),
                ),
                child: Image.network(
                  gifUrl,
                  width: 200,
                  height: 150,
                  fit: BoxFit.cover,
                  loadingBuilder: (_, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      width: 200, height: 150,
                      color: AppColors.primaryXLight,
                      child: const Center(child: CircularProgressIndicator()),
                    );
                  },
                  errorBuilder: (_, __, ___) => Container(
                    width: 200, height: 150,
                    color: AppColors.primaryXLight,
                    child: const Center(child: Icon(Icons.broken_image_rounded, color: AppColors.textMuted, size: 32)),
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Text(timestamp, style: AppTextStyles.chatTimestamp),
            ],
          ),
        ),
      ),
    );
  }
}
