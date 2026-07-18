import 'package:flutter/material.dart';
import 'package:pocket_planner/core/widgets/placeholder_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Pocket Planner',
      message: 'Your financial overview will appear here.',
      icon: Icons.account_balance_wallet_outlined,
    );
  }
}
