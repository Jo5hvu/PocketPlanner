import 'package:flutter/material.dart';
import 'package:pocket_planner/core/widgets/placeholder_screen.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Transactions',
      message: 'Income, expenses, and transfers will be listed here.',
      icon: Icons.receipt_long_outlined,
    );
  }
}
