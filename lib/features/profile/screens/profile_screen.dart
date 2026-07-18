import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/core/theme/providers/theme_mode_provider.dart';
import 'package:pocket_planner/core/widgets/placeholder_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PlaceholderScreen(
      title: 'Profile',
      message: 'Your preferences and account settings will live here.',
      icon: Icons.person_outline_rounded,
      actions: [
        IconButton(
          tooltip: isDark ? 'Use light theme' : 'Use dark theme',
          onPressed: () => ref
              .read(themeModeProvider.notifier)
              .setMode(isDark ? ThemeMode.light : ThemeMode.dark),
          icon: Icon(
            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}
