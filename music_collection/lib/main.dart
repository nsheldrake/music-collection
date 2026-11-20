import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'screens/auth_screen.dart';
import 'screens/app_shell.dart';

import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Connect to Supabase.
  await Supabase.initialize(
    url: 'https://jlxcidfnttmphwabsfoo.supabase.co',
    publishableKey: 'sb_publishable_PdZlIA4cXzR4nuC0hDNjEg_G1kewSBd',
  );

  runApp(const MusicCollectionApp());
}

// Main widget.
// (set title, theme, and starting screen).
class MusicCollectionApp extends StatelessWidget {
  const MusicCollectionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeController,
      builder: (context, child) {
        return MaterialApp(
          title: 'Music Collection',
          debugShowCheckedModeBanner: false,

          // Light theme
          theme: AppTheme.createTheme(
            accentColor: themeController.accentColor,
            brightness: Brightness.light,
          ),

          // Dark theme
          darkTheme: AppTheme.createTheme(
            accentColor: themeController.accentColor,
            brightness: Brightness.dark,
          ),

          // Selected theme mode
          themeMode: themeController.themeMode,

          // Keep Nathan's authentication flow
          home: const AuthGate(),
        );
      },
    );
  }
}

// Handles authentication state and screen navigation.
// Loads saved theme preferences from Supabase after login.

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  String? _loadedUserId;

  Future<void> _loadUserPreferences(String userId) async {
    try {
      await themeController.loadPreferences();
    } catch (error) {
      debugPrint('Failed to load theme preferences: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;

    return StreamBuilder<AuthState>(
      stream: supabase.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = supabase.auth.currentSession;

        if (session != null) {
          final userId = session.user.id;

          // Load preferences once for each login session.
          if (_loadedUserId != userId) {
            _loadedUserId = userId;

            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted &&
                  supabase.auth.currentUser?.id == userId) {
                _loadUserPreferences(userId);
              }
            });
          }

          return const AppShell();
        }

        // Reset when user logs out.
        _loadedUserId = null;

        return const AuthScreen();
      },
    );
  }
}

