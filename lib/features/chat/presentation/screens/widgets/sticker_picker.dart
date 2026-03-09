import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_text_styles.dart';

// Sticker packs — asset paths referenced here will be SVG/PNG in assets/stickers/
class StickerPack {
  const StickerPack({required this.name, required this.emoji, required this.stickers});
  final String name;
  final String emoji;
  final List<Sticker> stickers;
}

class Sticker {
  const Sticker({required this.id, required this.emoji, this.assetPath});
  final String id;
  final String emoji;
  final String? assetPath; // Optional custom asset; if null, render emoji as text
}

// ── Built-in sticker packs (emoji-based, no asset file needed) ─────────────
const _packTwoHearts = StickerPack(
  name: 'TwoHearts',
  emoji: '💞',
  stickers: [
    Sticker(id: 'th1', emoji: '💞'),
    Sticker(id: 'th2', emoji: '💌'),
    Sticker(id: 'th3', emoji: '🥰'),
    Sticker(id: 'th4', emoji: '💘'),
    Sticker(id: 'th5', emoji: '💑'),
    Sticker(id: 'th6', emoji: '💏'),
    Sticker(id: 'th7', emoji: '🫶'),
    Sticker(id: 'th8', emoji: '💝'),
    Sticker(id: 'th9', emoji: '🌹'),
    Sticker(id: 'th10', emoji: '✨'),
    Sticker(id: 'th11', emoji: '🦋'),
    Sticker(id: 'th12', emoji: '🌙'),
  ],
);

const _packMoods = StickerPack(
  name: 'Moods',
  emoji: '😊',
  stickers: [
    Sticker(id: 'm1', emoji: '🥺'),
    Sticker(id: 'm2', emoji: '😂'),
    Sticker(id: 'm3', emoji: '🤩'),
    Sticker(id: 'm4', emoji: '😒'),
    Sticker(id: 'm5', emoji: '🥹'),
    Sticker(id: 'm6', emoji: '😭'),
    Sticker(id: 'm7', emoji: '🫠'),
    Sticker(id: 'm8', emoji: '😤'),
    Sticker(id: 'm9', emoji: '🤗'),
    Sticker(id: 'm10', emoji: '😴'),
    Sticker(id: 'm11', emoji: '🤔'),
    Sticker(id: 'm12', emoji: '😌'),
  ],
);

const _packFun = StickerPack(
  name: 'Fun',
  emoji: '🎉',
  stickers: [
    Sticker(id: 'f1', emoji: '🎉'),
    Sticker(id: 'f2', emoji: '🥳'),
    Sticker(id: 'f3', emoji: '🎊'),
    Sticker(id: 'f4', emoji: '🎁'),
    Sticker(id: 'f5', emoji: '🍕'),
    Sticker(id: 'f6', emoji: '☕'),
    Sticker(id: 'f7', emoji: '🍦'),
    Sticker(id: 'f8', emoji: '🌮'),
    Sticker(id: 'f9', emoji: '🎮'),
    Sticker(id: 'f10', emoji: '🎬'),
    Sticker(id: 'f11', emoji: '🎵'),
    Sticker(id: 'f12', emoji: '🌈'),
  ],
);

const _allPacks = [_packTwoHearts, _packMoods, _packFun];

// ── Widget ─────────────────────────────────────────────────────────────────

class StickerPicker extends StatefulWidget {
  const StickerPicker({super.key, required this.onStickerSelected});
  final void Function(Sticker sticker) onStickerSelected;

  @override
  State<StickerPicker> createState() => _StickerPickerState();
}

class _StickerPickerState extends State<StickerPicker> with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _allPacks.length, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle
          Center(
            child: Container(
              width: 36, height: 4,
              margin: const EdgeInsets.only(top: 10, bottom: 6),
              decoration: BoxDecoration(color: AppColors.primaryXLight, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          // Pack tabs
          TabBar(
            controller: _tabCtrl,
            indicatorSize: TabBarIndicatorSize.label,
            indicatorColor: AppColors.primary,
            dividerColor: AppColors.primaryXLight,
            tabs: _allPacks.map((p) => Tab(text: '${p.emoji} ${p.name}')).toList(),
            labelStyle: const TextStyle(fontFamily: 'Nunito', fontSize: 12, fontWeight: FontWeight.w600),
            unselectedLabelStyle: const TextStyle(fontFamily: 'Nunito', fontSize: 12),
            labelColor: AppColors.textPrimary,
            unselectedLabelColor: AppColors.textMuted,
          ),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: _allPacks.map((pack) {
                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: pack.stickers.length,
                  itemBuilder: (_, i) {
                    final sticker = pack.stickers[i];
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        widget.onStickerSelected(sticker);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.bgInput,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: Text(sticker.emoji, style: const TextStyle(fontSize: 32)),
                        ),
                      ),
                    );
                  },
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
