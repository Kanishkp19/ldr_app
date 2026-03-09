import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/chat_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../pairing/presentation/providers/pairing_provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/widgets/app_avatar.dart';
import 'widgets/message_bubble.dart';
import 'widgets/chat_input_bar.dart';
import 'dart:io';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen>
    with WidgetsBindingObserver {
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _markRead();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollCtrl.dispose();
    _setOffline();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(authRepositoryProvider).updateOnlineStatus(true);
    } else if (state == AppLifecycleState.paused) {
      _setOffline();
    }
  }

  void _setOffline() =>
      ref.read(authRepositoryProvider).updateOnlineStatus(false);

  void _markRead() {
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null) return;
    ref.read(chatNotifierProvider.notifier).markRead(uid);
  }

  void _scrollToBottom() {
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).value;
    final partner = ref.watch(partnerProvider).value;
    final messagesAsync = ref.watch(messagesProvider);
    final myUid = user?.uid ?? '';

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: Column(
          children: [
            // App bar
            _ChatAppBar(partner: partner),

            // Messages
            Expanded(
              child: messagesAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                ),
                error: (e, __) => Center(
                  child: Text('Error loading messages', style: AppTextStyles.body2),
                ),
                data: (messages) {
                  if (messages.isEmpty) {
                    return _EmptyChat(partnerName: partner?.name ?? 'your partner');
                  }
                  return ListView.builder(
                    controller: _scrollCtrl,
                    reverse: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 0,
                      vertical: 16,
                    ),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final msg = messages[index];
                      final prev =
                          index < messages.length - 1 ? messages[index + 1] : null;
                      final showTimestamp = prev == null ||
                          msg.timestamp.difference(prev.timestamp).inMinutes > 5;

                      // Date separator
                      final showDate = prev == null ||
                          !_isSameDay(msg.timestamp, prev.timestamp);

                      return Column(
                        children: [
                          if (showDate)
                            _DateSeparator(date: msg.timestamp),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 2,
                            ),
                            child: MessageBubble(
                              message: msg,
                              myUid: myUid,
                              partnerName: partner?.name ?? '',
                              showTimestamp: showTimestamp,
                              onReact: (id, emoji) => ref
                                  .read(chatNotifierProvider.notifier)
                                  .addReaction(id, emoji),
                              onDelete: (id) => ref
                                  .read(chatNotifierProvider.notifier)
                                  .deleteMessage(id),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),

            // Input bar
            ChatInputBar(
              onSendText: (text) {
                ref.read(chatNotifierProvider.notifier).sendText(text);
                _scrollToBottom();
              },
              onSendImage: (file) =>
                  ref.read(chatNotifierProvider.notifier).sendImage(file),
              onSendVoice: (file, dur) =>
                  ref.read(chatNotifierProvider.notifier).sendVoice(file, dur),
              onSendSticker: (emoji) {
                ref.read(chatNotifierProvider.notifier).sendSticker(emoji);
                _scrollToBottom();
              },
              onSendGif: (gifUrl) {
                ref.read(chatNotifierProvider.notifier).sendGif(gifUrl);
                _scrollToBottom();
              },
              onTypingChanged: (typing) {
                final uid = user?.uid;
                if (uid != null) {
                  ref.read(chatNotifierProvider.notifier).setTyping(uid, typing);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

// ── App bar ───────────────────────────────────────────────────────────────

class _ChatAppBar extends StatelessWidget {
  const _ChatAppBar({this.partner});

  final dynamic partner;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.85),
          border: const Border(
            bottom: BorderSide(color: AppColors.divider, width: 1),
          ),
        ),
        child: Row(
          children: [
            AppAvatar(
              imageUrl: partner?.avatarUrl,
              name: partner?.name,
              radius: 20,
              borderColor: AppColors.primaryLight,
              borderWidth: 2,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    partner?.name ?? '...',
                    style: AppTextStyles.heading3,
                  ),
                  Text(
                    partner?.isOnline == true
                        ? 'Online'
                        : partner?.lastSeen != null
                            ? 'Last seen ${AppDateUtils.formatRelativeDate(partner!.lastSeen!)}'
                            : '',
                    style: AppTextStyles.caption.copyWith(
                      color: partner?.isOnline == true
                          ? AppColors.success
                          : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Empty chat ────────────────────────────────────────────────────────────

class _EmptyChat extends StatelessWidget {
  const _EmptyChat({required this.partnerName});

  final String partnerName;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryGradient,
              boxShadow: AppColors.cardShadow,
            ),
            child: const Icon(
              Icons.favorite_rounded,
              color: Colors.white,
              size: 36,
            ),
          ),
          const SizedBox(height: 20),
          Text('Say hello to $partnerName 👋',
              style: AppTextStyles.heading2),
          const SizedBox(height: 8),
          const Text('Send your first message', style: AppTextStyles.body2),
        ],
      ),
    );
  }
}

// ── Date separator ────────────────────────────────────────────────────────

class _DateSeparator extends StatelessWidget {
  const _DateSeparator({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          const Expanded(child: Divider()),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(10),
                boxShadow: AppColors.softShadow,
              ),
              child: Text(
                AppDateUtils.formatDateSeparator(date),
                style: AppTextStyles.caption,
              ),
            ),
          ),
          const Expanded(child: Divider()),
        ],
      ),
    );
  }
}
