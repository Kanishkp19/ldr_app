import '../../domain/models/game_model.dart';

class GameQuestions {
  GameQuestions._();

  // ── Truth or Dare ──────────────────────────────────────────────────────────

  static const List<GameQuestion> truths = [
    GameQuestion(id: 't01', text: 'What was your first impression of me?', category: 'memories'),
    GameQuestion(id: 't02', text: 'What\'s one thing you wish you could change about our relationship?', category: 'deep'),
    GameQuestion(id: 't03', text: 'What\'s your biggest fear about long-distance?', category: 'feelings'),
    GameQuestion(id: 't04', text: 'When did you realize you were falling for me?', category: 'love'),
    GameQuestion(id: 't05', text: 'What\'s a secret you\'ve never told anyone?', category: 'personal'),
    GameQuestion(id: 't06', text: 'What do you miss most about me right now?', category: 'longing'),
    GameQuestion(id: 't07', text: 'If we could spend one perfect day together, what would it look like?', category: 'dreams'),
    GameQuestion(id: 't08', text: 'What song reminds you of me and why?', category: 'love'),
    GameQuestion(id: 't09', text: 'What\'s something small I do that makes you incredibly happy?', category: 'love'),
    GameQuestion(id: 't10', text: 'What\'s your guilty pleasure you\'ve never told me about?', category: 'personal'),
    GameQuestion(id: 't11', text: 'Describe me in three words. Go!', category: 'love'),
    GameQuestion(id: 't12', text: 'What\'s a dream you\'ve given up on? Do you still wish for it?', category: 'deep'),
    GameQuestion(id: 't13', text: 'When was the last time you cried, and why?', category: 'feelings'),
    GameQuestion(id: 't14', text: 'What\'s something you want us to do together once we\'re not long-distance?', category: 'dreams'),
    GameQuestion(id: 't15', text: 'If you could read my mind right now, what do you hope you\'d find?', category: 'love'),
    GameQuestion(id: 't16', text: 'What\'s the most embarrassing thing you\'ve ever done?', category: 'funny'),
    GameQuestion(id: 't17', text: 'What\'s the weirdest thing you find attractive about me?', category: 'love'),
    GameQuestion(id: 't18', text: 'What\'s one argument you think we\'d have if we lived together?', category: 'real'),
    GameQuestion(id: 't19', text: 'What\'s the biggest lie you\'ve ever told?', category: 'personal'),
    GameQuestion(id: 't20', text: 'If you could change one moment in your past, what would it be?', category: 'deep'),
  ];

  static const List<GameQuestion> dares = [
    GameQuestion(id: 'd01', text: 'Send me your most unflattering selfie right now 📸', category: 'fun'),
    GameQuestion(id: 'd02', text: 'Sing the first verse of our song and send a voice message', category: 'romantic'),
    GameQuestion(id: 'd03', text: 'Do your best impression of me for 30 seconds on video', category: 'fun'),
    GameQuestion(id: 'd04', text: 'Write me a cheesy love poem (at least 4 lines!) right now', category: 'romantic'),
    GameQuestion(id: 'd05', text: 'Screenshot your camera roll and send me the 10th photo without looking first', category: 'brave'),
    GameQuestion(id: 'd06', text: 'Do a dramatic reading of the last text you sent to someone else', category: 'fun'),
    GameQuestion(id: 'd07', text: 'Change your phone wallpaper to a silly selfie for 24 hours', category: 'fun'),
    GameQuestion(id: 'd08', text: 'Send me a voice message saying three things you love about me in a funny voice', category: 'romantic'),
    GameQuestion(id: 'd09', text: 'Draw me a portrait in 60 seconds and send a photo', category: 'creative'),
    GameQuestion(id: 'd10', text: 'Do 20 jumping jacks on video — go!', category: 'active'),
    GameQuestion(id: 'd11', text: 'Send a voice note where you describe our first date from memory in as much detail as possible', category: 'memories'),
    GameQuestion(id: 'd12', text: 'Text a mutual friend: "Just wanted to say you\'re amazing" — screenshot their reaction', category: 'kind'),
    GameQuestion(id: 'd13', text: 'Video yourself lip-syncing our favourite song', category: 'fun'),
    GameQuestion(id: 'd14', text: 'Send me a paragraph about why you think we\'re perfect for each other', category: 'romantic'),
    GameQuestion(id: 'd15', text: 'Show me your most embarrassing photo that\'s still on your phone', category: 'brave'),
  ];

  // ── Would You Rather ──────────────────────────────────────────────────────

  static const List<GameQuestion> wouldYouRather = [
    GameQuestion(id: 'w01', text: 'Always be 10 minutes late', altText: 'Always be 20 minutes early'),
    GameQuestion(id: 'w02', text: 'Live in a city you love with a job you hate', altText: 'Live in a place you hate with a dream job'),
    GameQuestion(id: 'w03', text: 'Talk every day but never video call', altText: 'Video call once a week but never text'),
    GameQuestion(id: 'w04', text: 'Take a year-long trip around the world together', altText: 'Build your dream home right now'),
    GameQuestion(id: 'w05', text: 'Know exactly when you\'ll die', altText: 'Know exactly how you\'ll die'),
    GameQuestion(id: 'w06', text: 'Have the ability to pause time', altText: 'Have the ability to rewind time (once)'),
    GameQuestion(id: 'w07', text: 'Meet my family for the first time again', altText: 'Have me meet your family for the first time again'),
    GameQuestion(id: 'w08', text: 'Have a movie made about your life', altText: 'Have a book written about your life'),
    GameQuestion(id: 'w09', text: 'Only be able to whisper for the rest of your life', altText: 'Only be able to shout for the rest of your life'),
    GameQuestion(id: 'w10', text: 'Eat your least favourite meal every day for a year', altText: 'Never eat your favourite food again'),
    GameQuestion(id: 'w11', text: 'Wake up in a random country every morning', altText: 'Never leave your home country again'),
    GameQuestion(id: 'w12', text: 'Be able to fly', altText: 'Be able to become invisible'),
    GameQuestion(id: 'w13', text: 'Forget every happy memory you have', altText: 'Never make a new happy memory'),
    GameQuestion(id: 'w14', text: 'Always say what you\'re thinking', altText: 'Never share your feelings with anyone'),
    GameQuestion(id: 'w15', text: 'Have our first kiss back', altText: 'Have our first conversation back'),
    GameQuestion(id: 'w16', text: 'Close the distance tomorrow in a city I choose', altText: 'Close the distance in 1 year in the city you choose'),
    GameQuestion(id: 'w17', text: 'Have pets but no kids', altText: 'Have kids but no pets'),
    GameQuestion(id: 'w18', text: 'Be famous but always misunderstood', altText: 'Be unknown but fully understood'),
    GameQuestion(id: 'w19', text: 'Go to the past and meet your grandparents young', altText: 'Go to the future and meet your grandchildren'),
    GameQuestion(id: 'w20', text: 'Find your soulmate but lose all your friends', altText: 'Have the best friends but never find romantic love'),
  ];

  // ── Couple Quiz ───────────────────────────────────────────────────────────
  // Questions where partners answer about each other — answers are compared

  static const List<GameQuestion> coupleQuiz = [
    GameQuestion(id: 'q01', text: 'What would my partner say is their biggest personal flaw?', category: 'self-awareness'),
    GameQuestion(id: 'q02', text: 'What is my partner\'s favourite comfort food?', category: 'basics'),
    GameQuestion(id: 'q03', text: 'What would my partner choose: beach or mountains?', category: 'preferences'),
    GameQuestion(id: 'q04', text: 'What is my partner most afraid of?', category: 'deep'),
    GameQuestion(id: 'q05', text: 'What is my partner\'s love language?', category: 'love'),
    GameQuestion(id: 'q06', text: 'What does my partner do when they\'re stressed?', category: 'habits'),
    GameQuestion(id: 'q07', text: 'What would be my partner\'s dream job if money was no object?', category: 'dreams'),
    GameQuestion(id: 'q08', text: 'What song does my partner know every word to?', category: 'music'),
    GameQuestion(id: 'q09', text: 'What would my partner choose as their last meal on earth?', category: 'fun'),
    GameQuestion(id: 'q10', text: 'What is my partner\'s most-used emoji?', category: 'fun'),
    GameQuestion(id: 'q11', text: 'What does my partner think our kids would look like?', category: 'future'),
    GameQuestion(id: 'q12', text: 'What is the one word my partner uses to describe me?', category: 'love'),
    GameQuestion(id: 'q13', text: 'What country does my partner most want to visit with me?', category: 'dreams'),
    GameQuestion(id: 'q14', text: 'What is something my partner does that I find secretly adorable?', category: 'love'),
    GameQuestion(id: 'q15', text: 'What would my partner say is the best moment of our relationship so far?', category: 'memories'),
  ];

  static List<String> getShuffledIds(GameType type, {int count = 10}) {
    final list = switch (type) {
      GameType.truthOrDare  => [...truths.map((q) => q.id), ...dares.map((q) => q.id)],
      GameType.wouldYouRather => wouldYouRather.map((q) => q.id).toList(),
      GameType.coupleQuiz   => coupleQuiz.map((q) => q.id).toList(),
    };
    list.shuffle();
    return list.take(count).toList();
  }

  static GameQuestion? getById(String id) {
    final all = [...truths, ...dares, ...wouldYouRather, ...coupleQuiz];
    try {
      return all.firstWhere((q) => q.id == id);
    } catch (_) {
      return null;
    }
  }

  static bool isTruth(String id) => id.startsWith('t');
  static bool isDare(String id) => id.startsWith('d');
}
