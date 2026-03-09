class AppConstants {
  AppConstants._();

  // ── Firestore Collections ──────────────────────────────────────────────────
  static const String colUsers = 'users';
  static const String colCouples = 'couples';
  static const String colMessages = 'messages';
  static const String colMemories = 'memories';
  static const String colGameSessions = 'game_sessions';
  static const String colGameAnswers = 'answers';
  static const String colWatchSessions = 'watch_sessions';
  static const String colWatchChat = 'chat';

  // Backward-compatible aliases (used in Phase 1 repository files)
  static const String couplesCollection = colCouples;
  static const String memoriesCollection = colMemories;
  static const String usersCollection = colUsers;
  static const String messagesCollection = colMessages;

  // ── Message Types ────────────────────────────────────────────────────────────
  static const String msgTypeText = 'text';
  static const String msgTypeImage = 'image';
  static const String msgTypeVideo = 'video';
  static const String msgTypeVoice = 'voice';
  static const String msgTypeSticker = 'sticker';
  static const String msgTypeGif = 'gif';

  // ── Reactions ────────────────────────────────────────────────────────────────
  static const List<String> baseReactions = ['❤️', '😂', '😍', '😮', '😢', '🔥', '👏', '🥺'];

  // ── Invite Code ─────────────────────────────────────────────────────────────
  static const int inviteCodeLength = 6;
  static const Duration inviteCodeExpiry = Duration(hours: 48);

  // ── Message Limits ──────────────────────────────────────────────────────────
  static const int messagesPageSize = 30;
  static const int maxMessageLength = 2000;
  static const int maxVoiceDurationSeconds = 120;
  static const int maxVideoSizeMb = 25;
  static const int maxImageSizeMb = 10;

  // ── Media Storage Paths ─────────────────────────────────────────────────────
  static const String storageAvatars = 'avatars';
  static const String storageMessages = 'messages';
  static const String storageMemories = 'memories';

  // ── Animation Durations ──────────────────────────────────────────────────────
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 350);
  static const Duration longAnimation = Duration(milliseconds: 600);

  // ── API Keys ──────────────────────────────────────────────────────────────────
  static const String giphyApiKey = String.fromEnvironment(
    'GIPHY_API_KEY',
    defaultValue: 'YOUR_GIPHY_API_KEY',
  );

  // ── Games ─────────────────────────────────────────────────────────────────────
  static const int defaultGameQuestionCount = 10;
  static const Duration gameInviteTimeout = Duration(minutes: 5);

  // ── Watch Together ────────────────────────────────────────────────────────────
  static const double watchSyncThresholdSeconds = 2.0;
  static const Duration watchSyncDebounce = Duration(milliseconds: 500);

  // ── Notifications ─────────────────────────────────────────────────────────────
  static const String notifChannelId = 'twohearts_main';
  static const String notifChannelName = 'TwoHearts';
  static const String notifChannelDesc = 'Messages, calls, and anniversary reminders';
  static const String notifCallChannelId = 'twohearts_calls';
  static const String notifCallChannelName = 'TwoHearts Calls';
}
