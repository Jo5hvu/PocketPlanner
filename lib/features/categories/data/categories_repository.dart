import 'dart:convert';

import 'package:pocket_planner/core/config/app_environment.dart';
import 'package:pocket_planner/features/categories/models/financial_category.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CategoriesRepository {
  CategoriesRepository(this._preferences);
  final SharedPreferences _preferences;
  static const _key = 'financial_categories_v2';

  bool get _remote => AppEnvironment.hasSupabaseConfig && Supabase.instance.client.auth.currentUser != null;

  Future<List<FinancialCategory>> load() async {
    if (_remote) {
      final rows = await Supabase.instance.client.from('categories').select().order('sort_order');
      return rows.map(FinancialCategory.fromJson).toList();
    }
    final stored = _preferences.getString(_key);
    if (stored != null) {
      try { return (jsonDecode(stored) as List).cast<Map<String, dynamic>>().map(FinancialCategory.fromJson).toList(); } on Object { /* use defaults */ }
    }
    final defaults = _defaults();
    await _saveLocal(defaults);
    return defaults;
  }

  Future<FinancialCategory> save(FinancialCategory category) async {
    if (_remote) {
      final userId = Supabase.instance.client.auth.currentUser!.id;
      final payload = category.toJson(database: true)..['user_id'] = userId;
      if (category.id.startsWith('local-')) payload.remove('id');
      final row = await Supabase.instance.client.from('categories').upsert(payload).select().single();
      return FinancialCategory.fromJson(row);
    }
    final items = await load();
    final next = [...items.where((item) => item.id != category.id), category];
    await _saveLocal(next);
    return category;
  }

  Future<void> saveOrder(List<FinancialCategory> categories) async {
    if (_remote) {
      for (final category in categories) {
        await Supabase.instance.client.from('categories').update({'sort_order': category.sortOrder}).eq('id', category.id);
      }
    } else { await _saveLocal(categories); }
  }

  Future<void> _saveLocal(List<FinancialCategory> value) => _preferences.setString(_key, jsonEncode(value.map((e) => e.toJson()).toList()));

  List<FinancialCategory> _defaults() => const [
    FinancialCategory(id: 'local-salary', name: 'Salary', type: CategoryType.income, icon: 'salary', colorHex: '#247B73', sortOrder: 0),
    FinancialCategory(id: 'local-housing', name: 'Housing', type: CategoryType.expense, icon: 'home', colorHex: '#3B6FD8', sortOrder: 1),
    FinancialCategory(id: 'local-groceries', name: 'Groceries', type: CategoryType.expense, icon: 'cart', colorHex: '#E07A3F', sortOrder: 2),
    FinancialCategory(id: 'local-savings', name: 'Savings', type: CategoryType.savings, icon: 'savings', colorHex: '#8B5BB7', sortOrder: 3),
  ];
}
