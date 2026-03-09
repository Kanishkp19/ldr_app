import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.avatarUrl,
    this.birthdate,
    this.coupleId,
    this.fcmToken,
    this.isOnline = false,
    this.lastSeen,
    required this.createdAt,
  });

  final String uid;
  final String name;
  final String email;
  final String? avatarUrl;
  final DateTime? birthdate;
  final String? coupleId;
  final String? fcmToken;
  final bool isOnline;
  final DateTime? lastSeen;
  final DateTime createdAt;

  bool get isPaired => coupleId != null && coupleId!.isNotEmpty;

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      avatarUrl: data['avatarUrl'] as String?,
      birthdate: (data['birthdate'] as Timestamp?)?.toDate(),
      coupleId: data['coupleId'] as String?,
      fcmToken: data['fcmToken'] as String?,
      isOnline: data['isOnline'] as bool? ?? false,
      lastSeen: (data['lastSeen'] as Timestamp?)?.toDate(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
      if (birthdate != null) 'birthdate': Timestamp.fromDate(birthdate!),
      if (coupleId != null) 'coupleId': coupleId,
      if (fcmToken != null) 'fcmToken': fcmToken,
      'isOnline': isOnline,
      if (lastSeen != null) 'lastSeen': Timestamp.fromDate(lastSeen!),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? avatarUrl,
    DateTime? birthdate,
    String? coupleId,
    String? fcmToken,
    bool? isOnline,
    DateTime? lastSeen,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      birthdate: birthdate ?? this.birthdate,
      coupleId: coupleId ?? this.coupleId,
      fcmToken: fcmToken ?? this.fcmToken,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
      createdAt: createdAt,
    );
  }
}
