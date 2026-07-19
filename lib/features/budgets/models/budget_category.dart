import 'package:flutter/material.dart';

class BudgetCategory {
  const BudgetCategory({
    required this.name,
    required this.spent,
    required this.budget,
    required this.icon,
    required this.color,
  });
  final String name;
  final double spent;
  final double budget;
  final IconData icon;
  final Color color;
  double get progress => (spent / budget).clamp(0, 1);
}
