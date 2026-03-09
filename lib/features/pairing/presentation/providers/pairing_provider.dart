import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/firebase_pairing_repository.dart';
import '../../domain/models/couple_model.dart';
import '../../../auth/domain/models/user_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

final pairingRepositoryProvider = Provider<PairingRepository>((ref) {
  return PairingRepository();
});

// ── Active couple stream ───────────────────────────────────────────────────

final coupleProvider = StreamProvider<CoupleModel?>((ref) {
  final userAsync = ref.watch(authStateProvider);
  return userAsync.when(
    data: (user) {
      if (user?.coupleId == null) return const Stream.empty();
      return ref
          .watch(pairingRepositoryProvider)
          .streamCouple(user!.coupleId!);
    },
    loading: () => const Stream.empty(),
    error: (_, __) => const Stream.empty(),
  );
});

// ── Partner stream ────────────────────────────────────────────────────────

final partnerProvider = StreamProvider<UserModel?>((ref) {
  final coupleAsync = ref.watch(coupleProvider);
  final userAsync = ref.watch(authStateProvider);
  return coupleAsync.when(
    data: (couple) {
      if (couple == null) return const Stream.empty();
      return userAsync.when(
        data: (user) {
          if (user == null) return const Stream.empty();
          final partnerUid = couple.partnerUid(user.uid);
          if (partnerUid.isEmpty) return const Stream.empty();
          return ref
              .watch(pairingRepositoryProvider)
              .streamPartner(partnerUid);
        },
        loading: () => const Stream.empty(),
        error: (_, __) => const Stream.empty(),
      );
    },
    loading: () => const Stream.empty(),
    error: (_, __) => const Stream.empty(),
  );
});

// ── Pairing notifier ───────────────────────────────────────────────────────

class PairingNotifier extends StateNotifier<AsyncValue<String?>> {
  PairingNotifier(this._repo) : super(const AsyncValue.data(null));

  final PairingRepository _repo;

  Future<String> generateCode() async {
    state = const AsyncValue.loading();
    try {
      final code = await _repo.generateInviteCode();
      state = AsyncValue.data(code);
      return code;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<CoupleModel> redeemCode(String code) async {
    state = const AsyncValue.loading();
    try {
      final couple = await _repo.redeemInviteCode(code);
      state = const AsyncValue.data(null);
      return couple;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}

final pairingNotifierProvider =
    StateNotifierProvider<PairingNotifier, AsyncValue<String?>>((ref) {
  return PairingNotifier(ref.watch(pairingRepositoryProvider));
});
