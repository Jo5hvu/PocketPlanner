import 'package:flutter/material.dart';

class FinancialGoal {
  const FinancialGoal({
    required this.name,
    required this.current,
    required this.target,
    required this.icon,
    required this.color,
  });
  final String name;
  final double current;
  final double target;
  final IconData icon;
  final Color color;
  double get progress => (current / target).clamp(0, 1);
}
