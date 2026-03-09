import 'package:cloud_firestore/cloud_firestore.dart';

enum MessageType { text, image, video, voice, sticker, gif }

class MessageModel {
  const MessageModel({
    required this.id,
    required this.senderId,
    required this.type,
    this.content,
    this.mediaUrl,
    this.mediaDuration,
    this.thumbnailUrl,
    this.reactions = const {},
    this.isRead = false,
    required this.timestamp,
    this.isDeleted = false,
  });

  final String id;
  final String senderId;
  final MessageType type;
  final String? content;   // text / sticker emoji / gif URL
  final String? mediaUrl;  // image / video / voice URL
  final int? mediaDuration;
  final String? thumbnailUrl;
  final Map<String, String> reactions;
  final bool isRead;
  final DateTime timestamp;
  final bool isDeleted;

  bool isMine(String myUid) => senderId == myUid;

  factory MessageModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MessageModel(
      id: doc.id,
      senderId: data['senderId'] as String? ?? '',
      type: MessageType.values.firstWhere(
        (t) => t.name == (data['type'] as String? ?? 'text'),
        orElse: () => MessageType.text,
      ),
      content: data['content'] as String?,
      mediaUrl: data['mediaUrl'] as String?,
      mediaDuration: data['mediaDuration'] as int?,
      thumbnailUrl: data['thumbnailUrl'] as String?,
      reactions: Map<String, String>.from(data['reactions'] as Map? ?? {}),
      isRead: data['isRead'] as bool? ?? false,
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isDeleted: data['isDeleted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'senderId': senderId,
        'type': type.name,
        if (content != null) 'content': content,
        if (mediaUrl != null) 'mediaUrl': mediaUrl,
        if (mediaDuration != null) 'mediaDuration': mediaDuration,
        if (thumbnailUrl != null) 'thumbnailUrl': thumbnailUrl,
        'reactions': reactions,
        'isRead': isRead,
        'timestamp': FieldValue.serverTimestamp(),
        'isDeleted': isDeleted,
      };

  MessageModel copyWith({
    Map<String, String>? reactions,
    bool? isRead,
    bool? isDeleted,
  }) {
    return MessageModel(
      id: id,
      senderId: senderId,
      type: type,
      content: content,
      mediaUrl: mediaUrl,
      mediaDuration: mediaDuration,
      thumbnailUrl: thumbnailUrl,
      reactions: reactions ?? this.reactions,
      isRead: isRead ?? this.isRead,
      timestamp: timestamp,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }
}
