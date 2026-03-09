import 'package:flutter/material.dart';

class AppThemeModel {
  const AppThemeModel({
    required this.id,
    required this.name,
    required this.emoji,
    required this.primaryColor,
    required this.primaryDarkColor,
    required this.backgroundStart,
    required this.backgroundEnd,
    required this.cardColor,
    required this.bubbleSelfColor,
    required this.bubblePartnerColor,
    this.isPremium = false,
  });

  final String id;
  final String name;
  final String emoji;
  final Color primaryColor;
  final Color primaryDarkColor;
  final Color backgroundStart;
  final Color backgroundEnd;
  final Color cardColor;
  final Color bubbleSelfColor;
  final Color bubblePartnerColor;
  final bool isPremium;

  static const List<AppThemeModel> all = [
    AppThemeModel(
      id: 'rose',
      name: 'Rose Garden',
      emoji: '🌹',
      primaryColor: Color(0xFFE8A0BF),
      primaryDarkColor: Color(0xFFD4607A),
      backgroundStart: Color(0xFFF8D7E8),
      backgroundEnd: Color(0xFFFDF0F5),
      cardColor: Colors.white,
      bubbleSelfColor: Color(0xFFE8A0BF),
      bubblePartnerColor: Colors.white,
    ),
    AppThemeModel(
      id: 'lavender',
      name: 'Lavender Dream',
      emoji: '💜',
      primaryColor: Color(0xFFB48ADE),
      primaryDarkColor: Color(0xFF7A5AC4),
      backgroundStart: Color(0xFFEAD8F8),
      backgroundEnd: Color(0xFFF5EEFF),
      cardColor: Colors.white,
      bubbleSelfColor: Color(0xFFB48ADE),
      bubblePartnerColor: Colors.white,
    ),
    AppThemeModel(
      id: 'ocean',
      name: 'Deep Ocean',
      emoji: '🌊',
      primaryColor: Color(0xFF5AB8DE),
      primaryDarkColor: Color(0xFF2A78A4),
      backgroundStart: Color(0xFFD8EEF8),
      backgroundEnd: Color(0xFFEEF7FD),
      cardColor: Colors.white,
      bubbleSelfColor: Color(0xFF5AB8DE),
      bubblePartnerColor: Colors.white,
    ),
    AppThemeModel(
      id: 'midnight',
      name: 'Midnight',
      emoji: '🌙',
      primaryColor: Color(0xFF8A9BE8),
      primaryDarkColor: Color(0xFF4A5AC4),
      backgroundStart: Color(0xFF1A1A2E),
      backgroundEnd: Color(0xFF16213E),
      cardColor: Color(0xFF0F3460),
      bubbleSelfColor: Color(0xFF8A9BE8),
      bubblePartnerColor: Color(0xFF1A2A4A),
      isPremium: true,
    ),
    AppThemeModel(
      id: 'sakura',
      name: 'Sakura Bloom',
      emoji: '🌸',
      primaryColor: Color(0xFFF4A8C0),
      primaryDarkColor: Color(0xFFD46888),
      backgroundStart: Color(0xFFFDE8F0),
      backgroundEnd: Color(0xFFFFF5F8),
      cardColor: Colors.white,
      bubbleSelfColor: Color(0xFFF4A8C0),
      bubblePartnerColor: Colors.white,
    ),
    AppThemeModel(
      id: 'forest',
      name: 'Enchanted Forest',
      emoji: '🌿',
      primaryColor: Color(0xFF6ABF8A),
      primaryDarkColor: Color(0xFF3A8F5A),
      backgroundStart: Color(0xFFD8F0E4),
      backgroundEnd: Color(0xFFEEF8F2),
      cardColor: Colors.white,
      bubbleSelfColor: Color(0xFF6ABF8A),
      bubblePartnerColor: Colors.white,
      isPremium: true,
    ),
  ];

  static AppThemeModel fromId(String id) {
    return all.firstWhere((t) => t.id == id, orElse: () => all.first);
  }

  LinearGradient get backgroundGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [backgroundStart, backgroundEnd],
  );

  LinearGradient get primaryGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryColor, primaryDarkColor],
  );
}
