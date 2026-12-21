import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/core/services/storage_service.dart';

/// Persisted Light / Warm Dark theme mode controller using [ChangeNotifier].
class ThemeController extends ChangeNotifier {
  /// Creates a [ThemeController].
  ThemeController({
    required this._storage,
    ThemeMode initialMode = ThemeMode.light,
  }) : _themeMode = initialMode;

  final StorageService _storage;
  ThemeMode _themeMode;
  bool _disposed = false;

  /// Active theme mode (`ThemeMode.light` or `ThemeMode.dark`).
  ThemeMode get themeMode => _themeMode;

  /// Whether Warm Dark Mode is currently active.
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  /// Loads any previously persisted theme choice from [StorageService].
  Future<void> restoreTheme() async {
    final stored = await _storage.readString(AppConstants.themeModeStorageKey);
    if (stored == 'dark') {
      _setMode(ThemeMode.dark);
    } else if (stored == 'light') {
      _setMode(ThemeMode.light);
    }
  }

  /// Switches between Light Mode and Warm Dark Mode and persists the choice.
  Future<void> toggleTheme() async {
    final next = isDarkMode ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(next);
  }

  /// Explicitly sets [mode] and persists it in [StorageService].
  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _setMode(mode);
    await _storage.writeString(
      AppConstants.themeModeStorageKey,
      mode == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  void _setMode(ThemeMode mode) {
    if (_disposed || _themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
