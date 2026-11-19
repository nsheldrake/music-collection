import 'package:flutter/material.dart';

// This is the applications home screen,
// users are directed here after logging in.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: ListView(
        children: [
          // Welcome message.
          const Text(
            'Welcome to Music Collection!',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          // Application introduction.
          const Text(
            'Your personal music collection, all in one place.',
          ),

          const SizedBox(height: 32),

          const Text(
            'Recently Saved Songs',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          // This section will display the five most recently saved songs.
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'Your five most recently saved songs will appear here.',
                ),
              ),
            ),
          ),

          const SizedBox(height: 32),

          const Text(
            'Quick Access',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          const Text(
            'Library, Playlists, and Statistics shortcuts '
            'will be added next.',
          ),
        ],
      ),
    );
  }
}