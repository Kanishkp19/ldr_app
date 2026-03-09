import 'package:cloud_functions/cloud_functions.dart';

/// Calls a Firebase Cloud Function to generate an Agora RTC token.
/// Function name: generateAgoraToken
/// Input:  { channelName: string, uid: number }
/// Output: { token: string, expiresAt: number }
class AgoraTokenService {
  AgoraTokenService._();
  static final AgoraTokenService instance = AgoraTokenService._();

  final _functions = FirebaseFunctions.instance;

  Future<String> getToken({
    required String channelName,
    required int uid,
  }) async {
    final callable = _functions.httpsCallable('generateAgoraToken');
    final result = await callable.call<Map<String, dynamic>>({
      'channelName': channelName,
      'uid': uid,
    });
    return result.data['token'] as String;
  }

  /// Convert a Firebase UID string to a stable integer for Agora
  static int uidFromString(String uid) {
    int hash = 0;
    for (int i = 0; i < uid.length && i < 8; i++) {
      hash = (hash * 31 + uid.codeUnitAt(i)) & 0x7FFFFFFF;
    }
    return hash == 0 ? 1 : hash;
  }
}
