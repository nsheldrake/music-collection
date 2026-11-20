
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_theme.dart';

class ThemeController extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark;
  Color _accentColor = AppTheme.purple;

  ThemeMode get themeMode => _themeMode;
  Color get accentColor => _accentColor;

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;

    _themeMode = mode;
    notifyListeners();
  }

  void setAccentColor(Color color) {
    if (_accentColor == color) return;

    _accentColor = color;
    notifyListeners();
  }

  // Load saved theme preferences from Supabase.
  Future<void> loadPreferences() async {
    final user = Supabase.instance.client.auth.currentUser;

    if (user == null) return;

    final data = await Supabase.instance.client
        .from('user_preferences')
        .select('theme_mode, accent_color')
        .eq('user_id', user.id)
        .maybeSingle();

    if (data == null) return;

    final mode = data['theme_mode'] as String?;
    final colorName = data['accent_color'] as String?;

    switch (mode) {
      case 'light':
        setThemeMode(ThemeMode.light);
        break;
      case 'dark':
        setThemeMode(ThemeMode.dark);
        break;
      case 'system':
        setThemeMode(ThemeMode.system);
        break;
    }

    final color = AppTheme.accentColors[colorName];

    if (color != null) {
      setAccentColor(color);
    }
  }

  // Save theme preferences to Supabase.
  Future<void> savePreferences() async {
    final user = Supabase.instance.client.auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    }

    final mode = switch (_themeMode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };

    final colorName = AppTheme.accentColors.entries
        .firstWhere((entry) => entry.value == _accentColor)
        .key;

    await Supabase.instance.client.from('user_preferences').upsert({
      'user_id': user.id,
      'theme_mode': mode,
      'accent_color': colorName,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }
}

final themeController = ThemeController();
