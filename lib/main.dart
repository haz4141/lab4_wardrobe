import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'aesthetic_screen.dart';
import 'auth_screen.dart';
import 'database.dart';
import 'models.dart';
import 'theme.dart';
import 'theme_prefs.dart';
import 'wardrobe_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  db = await AppDatabase.open();
  // Load the saved Light/Dark choice from the Android Keystore.
  final isDark = await ThemePrefs.loadThemeMode();
  runApp(StyleApp(isDark: isDark));
}

class StyleApp extends StatefulWidget {
  const StyleApp({super.key, this.isDark = true});
  final bool isDark;
  @override
  State<StyleApp> createState() => _StyleAppState();
}

class _StyleAppState extends State<StyleApp> {
  User? _user;
  bool _changingStyle = false;
  late bool _isDarkMode = widget.isDark;

  // Flip the theme and persist the new choice in the Android Keystore.
  void _toggleTheme() {
    setState(() => _isDarkMode = !_isDarkMode);
    ThemePrefs.saveThemeMode(_isDarkMode);
  }

  void _onLogin(User u) => setState(() {
    _user = u;
    _changingStyle = false;
  });

  void _onAestheticSaved(String id) => setState(() {
    _user = User(_user!.id, _user!.email, id);
    _changingStyle = false;
  });

  void _logout() => setState(() => _user = null);

  @override
  Widget build(BuildContext context) {
    final a = aestheticById(_user?.aesthetic);
    final accent = a == null ? AppColors.brand : Color(a.color);

    // Which screen to show: login -> picker -> wardrobe.
    Widget screen;
    if (_user == null) {
      screen = AuthScreen(onLogin: _onLogin);
    } else if (_user!.aesthetic == null || _changingStyle) {
      screen = AestheticPickerScreen(
        user: _user!,
        onSaved: _onAestheticSaved,
        onCancel: _user!.aesthetic == null
            ? null
            : () => setState(() => _changingStyle = false),
        onLogout: _logout,
      );
    } else {
      screen = WardrobeScreen(
        // New key when the style changes, so the wardrobe reloads.
        key: ValueKey('${_user!.id}-${_user!.aesthetic}'),
        user: _user!,
        onChangeStyle: () => setState(() => _changingStyle = true),
        onLogout: _logout,
        isDark: _isDarkMode,
        onToggleTheme: _toggleTheme,
      );
    }

    return MaterialApp(
      title: 'StyleTS',
      debugShowCheckedModeBanner: false,
      theme: _isDarkMode ? appTheme(accent) : appThemeLight(accent),
      // Light status-bar icons on the dark background (Android).
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: AppColors.bg,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        child: child!,
      ),
      // Screens fade and slide in when they change.
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.03),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: screen,
      ),
    );
  }
}
