import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/utils/validators.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey  = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  File? _newAvatar;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authStateProvider).value;
    _nameCtrl  = TextEditingController(text: user?.name ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final f = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (f != null) setState(() => _newAvatar = File(f.path));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await ref.read(authNotifierProvider.notifier).updateProfile(
        name: _nameCtrl.text.trim(),
        avatarFile: _newAvatar,
      );
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).value;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Edit Profile')),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(children: [
              GestureDetector(
                onTap: _pickPhoto,
                child: Stack(children: [
                  AppAvatar(
                    imageUrl: _newAvatar != null ? null : user?.avatarUrl,
                    name: user?.name,
                    radius: 52,
                    borderColor: AppColors.primaryLight,
                    borderWidth: 3,
                  ),
                  if (_newAvatar != null)
                    CircleAvatar(radius: 52, backgroundImage: FileImage(_newAvatar!)),
                  Positioned(
                    right: 0, bottom: 0,
                    child: Container(
                      width: 32, height: 32,
                      decoration: BoxDecoration(gradient: AppColors.primaryGradient, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                      child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 16),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 32),
              AppTextField(
                controller: _nameCtrl,
                label: 'Name',
                validator: Validators.name,
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 32),
              AppButton(label: 'Save Changes', onPressed: _save, isLoading: _loading),
            ]),
          ),
        ),
      ),
    );
  }
}
