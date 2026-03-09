import 'dart:io';
import '../models/user_model.dart';

abstract interface class AuthRepository {
  Stream<UserModel?> get authStateChanges;
  Future<UserModel?> get currentUser;

  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  });

  Future<UserModel> signUpWithEmail({
    required String email,
    required String password,
    required String name,
  });

  Future<UserModel> signInWithGoogle();
  Future<UserModel> signInWithApple();

  Future<void> signOut();
  Future<void> sendPasswordResetEmail(String email);

  Future<UserModel> updateProfile({
    String? name,
    DateTime? birthdate,
    File? avatarFile,
  });

  Future<void> updateOnlineStatus(bool isOnline);
  Future<void> deleteAccount();
}
