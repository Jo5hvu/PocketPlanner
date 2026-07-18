import 'package:flutter/material.dart';
import 'package:pocket_planner/core/widgets/placeholder_screen.dart';

class AddTransactionScreen extends StatelessWidget {
  const AddTransactionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Add',
      message:
          'Add income, an expense, savings, an investment, or a debt payment.',
      icon: Icons.add_rounded,
    );
  }
}
