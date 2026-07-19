import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/features/goals/models/financial_goal.dart';

final goalsProvider = Provider<List<FinancialGoal>>((ref) => const []);
