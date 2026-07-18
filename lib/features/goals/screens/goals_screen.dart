import 'package:flutter/material.dart';
import 'package:pocket_planner/core/widgets/placeholder_screen.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Goals',
      message: 'Create and track your financial goals here.',
      icon: Icons.flag_outlined,
    );
  }
}
