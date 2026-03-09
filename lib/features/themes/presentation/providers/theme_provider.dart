import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/app_theme_model.dart';

const _kThemeKey = 'selected_theme_id';

final sharedPreferencesProvider = FutureProvider<SharedPreferences>((ref) async {
  return SharedPreferences.getInstance();
});

class ThemeNotifier extends StateNotifier<AppThemeModel> {
  ThemeNotifier(this._prefs) : super(_loadInitial(_prefs));

  final SharedPreferences _prefs;

  static AppThemeModel _loadInitial(SharedPreferences prefs) {
    final id = prefs.getString(_kThemeKey) ?? 'rose';
    return AppThemeModel.fromId(id);
  }

  Future<void> setTheme(AppThemeModel theme) async {
    state = theme;
    await _prefs.setString(_kThemeKey, theme.id);
  }
}

final themeProvider = StateNotifierProvider<ThemeNotifier, AppThemeModel>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider).value;
  if (prefs == null) return ThemeNotifier(_FallbackPrefs());
  return ThemeNotifier(prefs);
});

// Fallback in case prefs not yet loaded
class _FallbackPrefs implements SharedPreferences {
  @override
  String? getString(String key) => null;
  @override
  Future<bool> setString(String key, String value) async => false;
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}
