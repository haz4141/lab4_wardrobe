// Persists the user's Light/Dark theme choice as an encrypted key-value pair,
// backed by the Android Keystore via flutter_secure_storage.
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ThemePrefs {
  ThemePrefs._();

  static const _key = 'app_theme_mode';

  // On Android the value is encrypted with a key held in the Android Keystore,
  // so the saved preference is encrypted at rest (the default in v11+).
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions.defaultOptions,
  );

  /// Loads the saved theme. Defaults to dark on first run.
  /// Returns true for dark mode, false for light mode.
  static Future<bool> loadThemeMode() async {
    final value = await _storage.read(key: _key);
    return value != 'light'; // anything but 'light' (incl. null) => dark
  }

  /// Saves the theme choice as the encrypted string 'dark' or 'light'.
  static Future<void> saveThemeMode(bool isDarkMode) async {
    await _storage.write(key: _key, value: isDarkMode ? 'dark' : 'light');
  }
}
