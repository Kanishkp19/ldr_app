import 'package:cloud_firestore/cloud_firestore.dart';

class MemoryModel {
  const MemoryModel({
    required this.id,
    required this.coupleId,
    required this.title,
    this.caption,
    this.imageUrl,        // nullable: text-only memories allowed
    required this.memoryDate,
    required this.createdBy,
    required this.createdAt,
  });

  final String id;
  final String coupleId;
  final String title;
  final String? caption;
  final String? imageUrl;
  final DateTime memoryDate;
  final String createdBy;
  final DateTime createdAt;

  factory MemoryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MemoryModel(
      id: doc.id,
      coupleId: data['coupleId'] as String? ?? '',
      title: data['title'] as String? ?? '',
      caption: data['caption'] as String?,
      imageUrl: data['imageUrl'] as String?,
      memoryDate: (data['memoryDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdBy: data['createdBy'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'coupleId': coupleId,
        'title': title,
        if (caption != null) 'caption': caption,
        if (imageUrl != null) 'imageUrl': imageUrl,
        'memoryDate': Timestamp.fromDate(memoryDate),
        'createdBy': createdBy,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  MemoryModel copyWith({
    String? title,
    String? caption,
    String? imageUrl,
    DateTime? memoryDate,
  }) {
    return MemoryModel(
      id: id,
      coupleId: coupleId,
      title: title ?? this.title,
      caption: caption ?? this.caption,
      imageUrl: imageUrl ?? this.imageUrl,
      memoryDate: memoryDate ?? this.memoryDate,
      createdBy: createdBy,
      createdAt: createdAt,
    );
  }
}
