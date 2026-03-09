import 'package:cloud_firestore/cloud_firestore.dart';

enum InviteStatus { pending, used, expired }

class CoupleModel {
  const CoupleModel({
    required this.id,
    required this.members,
    this.coupleName,
    required this.anniversaryDate,
    required this.inviteCode,
    required this.inviteStatus,
    required this.createdAt,
  });

  final String id;
  final List<String> members;
  final String? coupleName;
  final DateTime anniversaryDate;
  final String inviteCode;
  final InviteStatus inviteStatus;
  final DateTime createdAt;

  String partnerUid(String myUid) =>
      members.firstWhere((id) => id != myUid, orElse: () => '');

  factory CoupleModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CoupleModel(
      id: doc.id,
      members: List<String>.from(data['members'] as List? ?? []),
      coupleName: data['coupleName'] as String?,
      anniversaryDate:
          (data['anniversaryDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      inviteCode: data['inviteCode'] as String? ?? '',
      inviteStatus: InviteStatus.values.firstWhere(
        (s) => s.name == (data['inviteStatus'] as String? ?? 'pending'),
        orElse: () => InviteStatus.pending,
      ),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'members': members,
        if (coupleName != null) 'coupleName': coupleName,
        'anniversaryDate': Timestamp.fromDate(anniversaryDate),
        'inviteCode': inviteCode,
        'inviteStatus': inviteStatus.name,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  CoupleModel copyWith({
    String? coupleName,
    DateTime? anniversaryDate,
    InviteStatus? inviteStatus,
    List<String>? members,
  }) {
    return CoupleModel(
      id: id,
      members: members ?? this.members,
      coupleName: coupleName ?? this.coupleName,
      anniversaryDate: anniversaryDate ?? this.anniversaryDate,
      inviteCode: inviteCode,
      inviteStatus: inviteStatus ?? this.inviteStatus,
      createdAt: createdAt,
    );
  }
}
