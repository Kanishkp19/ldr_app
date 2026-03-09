import 'package:cloud_firestore/cloud_firestore.dart';

enum VideoSource { youtube, url, local }

class WatchSession {
  const WatchSession({
    required this.coupleId,
    required this.initiatorId,
    required this.videoSource,
    required this.videoUrl,
    this.videoId,
    this.videoTitle,
    required this.playbackPosition,
    required this.isPlaying,
    required this.lastSyncTimestamp,
    this.partnerReady = false,
    required this.createdAt,
  });

  final String coupleId;
  final String initiatorId;
  final VideoSource videoSource;
  final String videoUrl;
  final String? videoId;       // YouTube video ID
  final String? videoTitle;
  final double playbackPosition; // seconds
  final bool isPlaying;
  final DateTime lastSyncTimestamp;
  final bool partnerReady;
  final DateTime createdAt;

  factory WatchSession.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return WatchSession(
      coupleId: d['coupleId'] as String,
      initiatorId: d['initiatorId'] as String,
      videoSource: VideoSource.values.firstWhere(
        (s) => s.name == (d['videoSource'] as String? ?? 'url'),
        orElse: () => VideoSource.url,
      ),
      videoUrl: d['videoUrl'] as String? ?? '',
      videoId: d['videoId'] as String?,
      videoTitle: d['videoTitle'] as String?,
      playbackPosition: (d['playbackPosition'] as num?)?.toDouble() ?? 0.0,
      isPlaying: d['isPlaying'] as bool? ?? false,
      lastSyncTimestamp: (d['lastSyncTimestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      partnerReady: d['partnerReady'] as bool? ?? false,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'coupleId': coupleId,
        'initiatorId': initiatorId,
        'videoSource': videoSource.name,
        'videoUrl': videoUrl,
        if (videoId != null) 'videoId': videoId,
        if (videoTitle != null) 'videoTitle': videoTitle,
        'playbackPosition': playbackPosition,
        'isPlaying': isPlaying,
        'lastSyncTimestamp': Timestamp.fromDate(lastSyncTimestamp),
        'partnerReady': partnerReady,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}
