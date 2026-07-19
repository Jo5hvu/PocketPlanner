import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/features/budgets/models/budget_category.dart';

final budgetsProvider = Provider<List<BudgetCategory>>((ref) => const []);
