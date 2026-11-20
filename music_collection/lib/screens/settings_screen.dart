
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../theme/app_theme.dart';
import '../theme/theme_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Original theme before opening settings
  late ThemeMode _originalMode;
  late Color _originalColor;

  // Currently selected theme
  late ThemeMode _selectedMode;
  late Color _selectedColor;


  @override
  void initState() {
    super.initState();

    _originalMode = themeController.themeMode;
    _originalColor = themeController.accentColor;

    _selectedMode = _originalMode;
    _selectedColor = _originalColor;
  }

  void _updatePreview() {
    themeController.setThemeMode(_selectedMode);
    themeController.setAccentColor(_selectedColor);
  }

  void _exit() {
    // Restore the settings that were active when this screen opened.
    themeController.setThemeMode(_originalMode);
    themeController.setAccentColor(_originalColor);
    Navigator.pop(context);
  }



  Future<void> _save() async {
    try {
      // Save selected theme preferences to Supabase.
      await themeController.savePreferences();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Theme preferences saved successfully!'),
        ),
      );

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save preferences: $error'),
        ),
      );
    }
  }


  Future<void> _logout() async {
    await Supabase.instance.client.auth.signOut();
    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _exit,
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    'Appearance',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    'Theme Mode',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),

                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text('Light'),
                        icon: Icon(Icons.light_mode),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text('Dark'),
                        icon: Icon(Icons.dark_mode),
                      ),
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text('System'),
                        icon: Icon(Icons.settings_brightness),
                      ),
                    ],
                    selected: {_selectedMode},
                    onSelectionChanged: (selection) {
                      setState(() {
                        _selectedMode = selection.first;
                      });
                      _updatePreview();
                    },
                  ),

                  const SizedBox(height: 30),

                  Text(
                    'Accent Color',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),

                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: AppTheme.accentColors.entries.map((entry) {
                      final selected = _selectedColor == entry.value;

                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          InkWell(
                            onTap: () {
                              setState(() {
                                _selectedColor = entry.value;
                              });
                              _updatePreview();
                            },
                            borderRadius: BorderRadius.circular(30),
                            child: CircleAvatar(
                              radius: 25,
                              backgroundColor: entry.value,
                              child: selected
                                  ? const Icon(
                                Icons.check,
                                color: Colors.white,
                              )
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            entry.key,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 30),

                  Text(
                    'Theme Preview',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Music Collection',
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Preview your selected theme and accent color.',
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.music_note),
                            label: const Text('Sample Button'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _exit,
                      child: const Text('Exit'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _save,
                      child: const Text('Save'),
                    ),
                  ),
                ],
              ),
            ),

            TextButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
