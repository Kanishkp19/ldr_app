import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../auth/domain/models/user_model.dart';
import '../../domain/models/couple_model.dart';

class PairingRepository {
  PairingRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _couples =>
      _firestore.collection('couples');
  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  // ── Generate invite code ──────────────────────────────────────────────────

  Future<String> generateInviteCode() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    // Check for existing pending invite
    final existing = await _couples
        .where('members', arrayContains: uid)
        .where('inviteStatus', isEqualTo: 'pending')
        .limit(1)
        .get();

    if (existing.docs.isNotEmpty) {
      final existingCouple = CoupleModel.fromFirestore(existing.docs.first);
      // Still valid?
      final expiry = existingCouple.createdAt.add(const Duration(hours: 48));
      if (DateTime.now().isBefore(expiry)) {
        return existingCouple.inviteCode;
      }
      // Expired — delete it
      await existing.docs.first.reference.delete();
    }

    // Generate unique 6-char alphanumeric code
    final code = _generateCode();

    final couple = CoupleModel(
      id: _firestore.collection('couples').doc().id,
      members: [uid],
      anniversaryDate: DateTime.now(),
      inviteCode: code,
      inviteStatus: InviteStatus.pending,
      createdAt: DateTime.now(),
    );

    await _couples.doc(couple.id).set(couple.toFirestore());
    return code;
  }

  // ── Redeem invite code ────────────────────────────────────────────────────

  Future<CoupleModel> redeemInviteCode(String code) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final upperCode = code.toUpperCase().trim();

    return _firestore.runTransaction((txn) async {
      // Find couple with this code
      final query = await _couples
          .where('inviteCode', isEqualTo: upperCode)
          .where('inviteStatus', isEqualTo: 'pending')
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        throw Exception('Invalid or expired invite code.');
      }

      final doc = query.docs.first;
      final couple = CoupleModel.fromFirestore(doc);

      // Check not expired
      final expiry = couple.createdAt.add(const Duration(hours: 48));
      if (DateTime.now().isAfter(expiry)) {
        throw Exception('This invite code has expired.');
      }

      // Cannot pair with yourself
      if (couple.members.contains(uid)) {
        throw Exception('You cannot pair with yourself.');
      }

      // Update couple: add second member, mark used
      final updatedCouple = couple.copyWith(
        members: [...couple.members, uid],
        inviteStatus: InviteStatus.used,
      );

      txn.update(doc.reference, {
        'members': FieldValue.arrayUnion([uid]),
        'inviteStatus': 'used',
      });

      // Update both users' coupleId
      txn.update(_users.doc(couple.members.first), {'coupleId': couple.id});
      txn.update(_users.doc(uid), {'coupleId': couple.id});

      return updatedCouple;
    });
  }

  // ── Stream couple data ────────────────────────────────────────────────────

  Stream<CoupleModel?> streamCouple(String coupleId) {
    return _couples.doc(coupleId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return CoupleModel.fromFirestore(doc);
    });
  }

  Future<CoupleModel?> getCouple(String coupleId) async {
    final doc = await _couples.doc(coupleId).get();
    if (!doc.exists) return null;
    return CoupleModel.fromFirestore(doc);
  }

  // ── Stream partner user ───────────────────────────────────────────────────

  Stream<UserModel?> streamPartner(String partnerUid) {
    return _users.doc(partnerUid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    });
  }

  // ── Update couple settings ────────────────────────────────────────────────

  Future<void> updateCoupleName(String coupleId, String name) =>
      _couples.doc(coupleId).update({'coupleName': name});

  Future<void> updateAnniversaryDate(String coupleId, DateTime date) =>
      _couples.doc(coupleId).update({
        'anniversaryDate': Timestamp.fromDate(date),
      });

  // ── Private helpers ───────────────────────────────────────────────────────

  String _generateCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rand = Random.secure();
    return List.generate(6, (_) => chars[rand.nextInt(chars.length)]).join();
  }
}
