import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_text_styles.dart';

class WatchChatOverlay extends ConsumerStatefulWidget {
  const WatchChatOverlay({super.key, required this.coupleId});
  final String coupleId;

  @override
  ConsumerState<WatchChatOverlay> createState() => _WatchChatOverlayState();
}

class _WatchChatOverlayState extends ConsumerState<WatchChatOverlay> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  final _msgs = <_WatchMsg>[];
  StreamSubscription? _sub;

  @override
  void initState() {
    super.initState();
    _sub = FirebaseFirestore.instance
        .collection('watch_sessions')
        .doc(widget.coupleId)
        .collection('chat')
        .orderBy('ts')
        .limitToLast(60)
        .snapshots()
        .listen((snap) {
      if (!mounted) return;
      setState(() {
        _msgs.clear();
        for (final d in snap.docs) {
          final data = d.data();
          _msgs.add(_WatchMsg(
            text: data['text'] as String,
            senderName: data['senderName'] as String,
            isMine: data['uid'] == FirebaseAuth.instance.currentUser?.uid,
          ));
        }
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.animateTo(_scroll.position.maxScrollExtent,
              duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
        }
      });
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    _ctrl.clear();
    final user = FirebaseAuth.instance.currentUser;
    await FirebaseFirestore.instance
        .collection('watch_sessions')
        .doc(widget.coupleId)
        .collection('chat')
        .add({
      'text': text,
      'uid': user?.uid,
      'senderName': user?.displayName ?? 'Me',
      'ts': FieldValue.serverTimestamp(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xCC1A1A1A),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          bottomLeft: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(children: [
              const Icon(Icons.chat_bubble_outline_rounded, color: Colors.white70, size: 16),
              const SizedBox(width: 6),
              Text('Watch Chat', style: AppTextStyles.label.copyWith(color: Colors.white70)),
            ]),
          ),
          const Divider(color: Colors.white12, height: 1),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: _msgs.length,
              itemBuilder: (_, i) {
                final m = _msgs[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Align(
                    alignment: m.isMine ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      constraints: const BoxConstraints(maxWidth: 180),
                      decoration: BoxDecoration(
                        color: m.isMine ? AppColors.primary.withOpacity(0.85) : Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(m.text, style: const TextStyle(fontFamily: 'Nunito', fontSize: 12, color: Colors.white)),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  style: const TextStyle(fontFamily: 'Nunito', fontSize: 13, color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Message...',
                    hintStyle: const TextStyle(fontFamily: 'Nunito', fontSize: 13, color: Colors.white38),
                    filled: true,
                    fillColor: Colors.white10,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onSubmitted: (_) => _send(),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _send,
                child: Container(
                  width: 36, height: 36,
                  decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                  child: const Icon(Icons.send_rounded, color: Colors.white, size: 16),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

class _WatchMsg {
  const _WatchMsg({required this.text, required this.senderName, required this.isMine});
  final String text;
  final String senderName;
  final bool isMine;
}
