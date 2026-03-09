import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_text_styles.dart';
import '../../../../../core/utils/date_utils.dart';
import 'sticker_picker.dart';
import '../../../domain/models/message_model.dart';
import 'gif_picker.dart';

class ChatInputBar extends StatefulWidget {
  const ChatInputBar({
    super.key,
    required this.onSendText,
    required this.onSendImage,
    required this.onSendVoice,
    required this.onSendSticker,
    required this.onSendGif,
    required this.onTypingChanged,
  });

  final void Function(String text) onSendText;
  final void Function(File file) onSendImage;
  final void Function(File file, int duration) onSendVoice;
  final void Function(String emoji) onSendSticker;
  final void Function(String gifUrl) onSendGif;
  final void Function(bool typing) onTypingChanged;

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar>
    with SingleTickerProviderStateMixin {
  final _textCtrl = TextEditingController();
  final _recorder = FlutterSoundRecorder();
  bool _hasText = false;
  bool _recording = false;
  bool _recorderInited = false;
  bool _showExtras = false;
  Duration _recordDuration = Duration.zero;
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _textCtrl.addListener(_onTextChanged);
    _initRecorder();
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    _pulseCtrl.dispose();
    _recorder.closeRecorder();
    super.dispose();
  }

  Future<void> _initRecorder() async {
    await _recorder.openRecorder();
    if (mounted) setState(() => _recorderInited = true);
  }

  void _onTextChanged() {
    final hasText = _textCtrl.text.trim().isNotEmpty;
    if (hasText != _hasText) {
      setState(() => _hasText = hasText);
      widget.onTypingChanged(hasText);
    }
  }

  void _send() {
    final text = _textCtrl.text.trim();
    if (text.isEmpty) return;
    widget.onSendText(text);
    _textCtrl.clear();
    widget.onTypingChanged(false);
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked != null) widget.onSendImage(File(picked.path));
  }

  Future<void> _takePhoto() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.camera, imageQuality: 85);
    if (picked != null) widget.onSendImage(File(picked.path));
  }

  Future<void> _startRecording() async {
    final micStatus = await Permission.microphone.request();
    if (!micStatus.isGranted || !_recorderInited) return;

    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.aac';

    await _recorder.startRecorder(toFile: path, codec: Codec.aacADTS);
    setState(() {
      _recording = true;
      _recordDuration = Duration.zero;
    });

    // Update duration every second
    _recorder.onProgress!.listen((e) {
      if (mounted) setState(() => _recordDuration = e.duration ?? Duration.zero);
    });
    await _recorder.setSubscriptionDuration(const Duration(seconds: 1));
  }

  Future<void> _stopRecording() async {
    final path = await _recorder.stopRecorder();
    setState(() => _recording = false);
    if (path != null) {
      widget.onSendVoice(File(path), _recordDuration.inSeconds);
    }
  }

  Future<void> _cancelRecording() async {
    await _recorder.stopRecorder();
    setState(() => _recording = false);
  }

  void _showStickerPicker() {
    setState(() => _showExtras = false);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => StickerPicker(
        onStickerSelected: (sticker) {
          Navigator.pop(context);
          widget.onSendSticker(sticker.emoji);
        },
      ),
    );
  }

  Future<void> _showGifPicker() async {
    setState(() => _showExtras = false);
    final gifUrl = await pickGif(context);
    if (gifUrl != null) widget.onSendGif(gifUrl);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Extra actions row (stickers, GIF, camera)
        if (_showExtras && !_recording) _ExtrasRow(
          onCamera: () { setState(() => _showExtras = false); _takePhoto(); },
          onSticker: _showStickerPicker,
          onGif: _showGifPicker,
        ),

        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.divider, width: 1)),
          ),
          padding: EdgeInsets.only(
            left: 8, right: 8, top: 8,
            bottom: MediaQuery.of(context).padding.bottom + 8,
          ),
          child: _recording ? _RecordingBar(
            duration: _recordDuration,
            pulseCtrl: _pulseCtrl,
            onStop: _stopRecording,
            onCancel: _cancelRecording,
          ) : Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Plus / extras toggle
              GestureDetector(
                onTap: () => setState(() => _showExtras = !_showExtras),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: AnimatedRotation(
                    turns: _showExtras ? 0.125 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.add_circle_rounded,
                      color: _showExtras ? AppColors.primaryDark : AppColors.textMuted,
                      size: 26,
                    ),
                  ),
                ),
              ),

              // Gallery
              GestureDetector(
                onTap: _pickImage,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                  child: Icon(Icons.photo_rounded, color: AppColors.textMuted, size: 24),
                ),
              ),

              // Text field
              Expanded(
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 120),
                  decoration: BoxDecoration(
                    color: AppColors.bgInput,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: TextField(
                    controller: _textCtrl,
                    maxLines: null,
                    textInputAction: TextInputAction.newline,
                    style: AppTextStyles.chatMessage.copyWith(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Message...',
                      hintStyle: AppTextStyles.chatMessage.copyWith(color: AppColors.textMuted),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 6),

              // Send or mic
              GestureDetector(
                onTap: _hasText ? _send : null,
                onLongPress: _hasText ? null : _startRecording,
                child: Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    shape: BoxShape.circle,
                    boxShadow: AppColors.softShadow,
                  ),
                  child: Icon(
                    _hasText ? Icons.send_rounded : Icons.mic_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RecordingBar extends StatelessWidget {
  const _RecordingBar({
    required this.duration,
    required this.pulseCtrl,
    required this.onStop,
    required this.onCancel,
  });

  final Duration duration;
  final AnimationController pulseCtrl;
  final VoidCallback onStop;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      GestureDetector(
        onTap: onCancel,
        child: const Padding(
          padding: EdgeInsets.all(8),
          child: Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 24),
        ),
      ),
      const SizedBox(width: 8),
      AnimatedBuilder(
        animation: pulseCtrl,
        builder: (_, __) => Container(
          width: 8, height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.error.withOpacity(0.5 + 0.5 * pulseCtrl.value),
          ),
        ),
      ),
      const SizedBox(width: 8),
      Text(AppDateUtils.formatDuration(duration), style: AppTextStyles.label),
      const Spacer(),
      GestureDetector(
        onTap: onStop,
        child: Container(
          width: 40, height: 40,
          decoration: const BoxDecoration(color: AppColors.error, shape: BoxShape.circle),
          child: const Icon(Icons.stop_rounded, color: Colors.white, size: 20),
        ),
      ),
    ]);
  }
}

class _ExtrasRow extends StatelessWidget {
  const _ExtrasRow({required this.onCamera, required this.onSticker, required this.onGif});
  final VoidCallback onCamera;
  final VoidCallback onSticker;
  final VoidCallback onGif;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(children: [
        _ExtraBtn(icon: Icons.camera_alt_rounded, label: 'Camera', color: const Color(0xFF5AB8DE), onTap: onCamera),
        const SizedBox(width: 16),
        _ExtraBtn(icon: Icons.emoji_emotions_rounded, label: 'Stickers', color: AppColors.primary, onTap: onSticker),
        const SizedBox(width: 16),
        _ExtraBtn(icon: Icons.gif_box_rounded, label: 'GIF', color: const Color(0xFF7A5AC4), onTap: onGif),
      ]),
    );
  }
}

class _ExtraBtn extends StatelessWidget {
  const _ExtraBtn({required this.icon, required this.label, required this.color, required this.onTap});
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 52, height: 52,
          decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(14)),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 4),
        Text(label, style: AppTextStyles.caption),
      ]),
    );
  }
}
