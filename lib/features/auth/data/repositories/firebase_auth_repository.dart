import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../../domain/models/user_model.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../../core/services/storage_service.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  @override
  Stream<UserModel?> get authStateChanges {
    return _auth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) return null;
      return _getOrCreateUser(firebaseUser);
    });
  }

  @override
  Future<UserModel?> get currentUser async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _getOrCreateUser(user);
  }

  @override
  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _getOrCreateUser(cred.user!);
  }

  @override
  Future<UserModel> signUpWithEmail({
    required String email,
    required String password,
    required String name,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await cred.user!.updateDisplayName(name);
    return _createUserDoc(cred.user!, name: name);
  }

  @override
  Future<UserModel> signInWithGoogle() async {
    final googleUser = await GoogleSignIn().signIn();
    if (googleUser == null) throw Exception('Google sign-in cancelled');
    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    final cred = await _auth.signInWithCredential(credential);
    return _getOrCreateUser(cred.user!);
  }

  @override
  Future<UserModel> signInWithApple() async {
    final appleCredential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
    );
    final oauthCredential = OAuthProvider('apple.com').credential(
      idToken: appleCredential.identityToken,
      accessToken: appleCredential.authorizationCode,
    );
    final cred = await _auth.signInWithCredential(oauthCredential);
    final name = [
      appleCredential.givenName,
      appleCredential.familyName,
    ].whereType<String>().join(' ');
    return _getOrCreateUser(cred.user!, fallbackName: name.isNotEmpty ? name : null);
  }

  @override
  Future<void> signOut() async {
    await updateOnlineStatus(false);
    await GoogleSignIn().signOut();
    await _auth.signOut();
  }

  @override
  Future<void> sendPasswordResetEmail(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  @override
  Future<UserModel> updateProfile({
    String? name,
    DateTime? birthdate,
    File? avatarFile,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Not authenticated');

    String? avatarUrl;
    if (avatarFile != null) {
      avatarUrl = await StorageService.instance.uploadAvatar(user.uid, avatarFile);
    }

    final updates = <String, dynamic>{
      if (name != null) 'name': name,
      if (birthdate != null) 'birthdate': Timestamp.fromDate(birthdate),
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
    };

    await _users.doc(user.uid).update(updates);
    if (name != null) await user.updateDisplayName(name);

    final doc = await _users.doc(user.uid).get();
    return UserModel.fromFirestore(doc);
  }

  @override
  Future<void> updateOnlineStatus(bool isOnline) async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _users.doc(user.uid).update({
      'isOnline': isOnline,
      'lastSeen': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) return;
    // Remove from couple if paired
    final doc = await _users.doc(user.uid).get();
    final data = doc.data();
    if (data != null && data['coupleId'] != null) {
      final coupleId = data['coupleId'] as String;
      await _firestore.collection('couples').doc(coupleId).update({
        'members': FieldValue.arrayRemove([user.uid]),
      });
    }
    await _users.doc(user.uid).delete();
    await user.delete();
  }

  // ── Private helpers ────────────────────────────────────────────────────────

  Future<UserModel> _getOrCreateUser(
    User firebaseUser, {
    String? fallbackName,
  }) async {
    final doc = await _users.doc(firebaseUser.uid).get();
    if (doc.exists) return UserModel.fromFirestore(doc);
    return _createUserDoc(firebaseUser, fallbackName: fallbackName);
  }

  Future<UserModel> _createUserDoc(
    User firebaseUser, {
    String? name,
    String? fallbackName,
  }) async {
    final resolvedName = name ??
        fallbackName ??
        firebaseUser.displayName ??
        firebaseUser.email?.split('@').first ??
        'User';

    final model = UserModel(
      uid: firebaseUser.uid,
      name: resolvedName,
      email: firebaseUser.email ?? '',
      avatarUrl: firebaseUser.photoURL,
      createdAt: DateTime.now(),
    );
    await _users.doc(firebaseUser.uid).set(model.toFirestore());
    return model;
  }
}
