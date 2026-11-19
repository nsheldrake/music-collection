import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'screens/auth_screen.dart';
import 'screens/app_shell.dart';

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
    return MaterialApp(
      title: 'Music Collection',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
        ),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

// Check if user is logged in.
// Switch between Login and Home screen depending on login status.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;

    // Check user login status.
    return StreamBuilder<AuthState>(
      stream: supabase.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = supabase.auth.currentSession;

        // Navigate to home screen if user is logged in.
        if (session != null) {
          return const AppShell();
        }

        // Navigate to login/register screen if user is not logged in.
        return const AuthScreen();
      },
    );
  }
}
