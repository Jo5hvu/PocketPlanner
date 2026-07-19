import 'package:flutter/material.dart';

enum CategoryType { income, expense, savings, investment, debt, financialGoal }

extension CategoryTypeX on CategoryType {
  String get databaseValue => switch (this) {
    CategoryType.financialGoal => 'financial_goal',
    _ => name,
  };
  String get label => switch (this) {
    CategoryType.financialGoal => 'Financial goal',
    _ => '${name[0].toUpperCase()}${name.substring(1)}',
  };
  static CategoryType parse(String value) => value == 'financial_goal'
      ? CategoryType.financialGoal
      : CategoryType.values.byName(value);
}

class FinancialCategory {
  const FinancialCategory({
    required this.id,
    required this.name,
    required this.type,
    required this.icon,
    required this.colorHex,
    required this.sortOrder,
    this.userId,
    this.parentCategoryId,
    this.monthlyLimitSen,
    this.targetAmountSen,
    this.isArchived = false,
  });

  final String id;
  final String? userId;
  final String name;
  final CategoryType type;
  final String icon;
  final String colorHex;
  final String? parentCategoryId;
  final int? monthlyLimitSen;
  final int? targetAmountSen;
  final int sortOrder;
  final bool isArchived;

  Color get color => Color(int.parse(colorHex.replaceFirst('#', '0xFF')));
  IconData get iconData => categoryIcons[icon] ?? Icons.category_outlined;

  FinancialCategory copyWith({
    String? name, CategoryType? type, String? icon, String? colorHex,
    String? parentCategoryId, bool clearParent = false, int? monthlyLimitSen,
    bool clearMonthlyLimit = false, int? targetAmountSen,
    bool clearTarget = false, int? sortOrder, bool? isArchived,
  }) => FinancialCategory(
    id: id, userId: userId, name: name ?? this.name, type: type ?? this.type,
    icon: icon ?? this.icon, colorHex: colorHex ?? this.colorHex,
    parentCategoryId: clearParent ? null : parentCategoryId ?? this.parentCategoryId,
    monthlyLimitSen: clearMonthlyLimit ? null : monthlyLimitSen ?? this.monthlyLimitSen,
    targetAmountSen: clearTarget ? null : targetAmountSen ?? this.targetAmountSen,
    sortOrder: sortOrder ?? this.sortOrder, isArchived: isArchived ?? this.isArchived,
  );

  factory FinancialCategory.fromJson(Map<String, dynamic> json) => FinancialCategory(
    id: json['id'] as String, userId: json['user_id'] as String?, name: json['name'] as String,
    type: CategoryTypeX.parse(json['category_type'] as String),
    icon: (json['icon'] ?? json['icon_name'] ?? 'category') as String,
    colorHex: (json['color'] ?? json['colour_hex'] ?? '#247B73') as String,
    parentCategoryId: json['parent_category_id'] as String?,
    monthlyLimitSen: _moneyToSen(json['monthly_limit']), targetAmountSen: _moneyToSen(json['target_amount']),
    sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
    isArchived: json['is_archived'] as bool? ?? false,
  );

  Map<String, Object?> toJson({bool database = false}) => {
    'id': id, if (userId != null) 'user_id': userId, 'name': name,
    'category_type': type.databaseValue, 'icon': icon, 'color': colorHex,
    'parent_category_id': parentCategoryId,
    'monthly_limit': monthlyLimitSen == null ? null : monthlyLimitSen! / 100,
    'target_amount': targetAmountSen == null ? null : targetAmountSen! / 100,
    'sort_order': sortOrder, 'is_archived': isArchived,
  };
}

int? _moneyToSen(Object? value) => value == null ? null : ((value as num) * 100).round();

const categoryIcons = <String, IconData>{
  'category': Icons.category_outlined, 'home': Icons.home_outlined,
  'cart': Icons.shopping_cart_outlined, 'car': Icons.directions_car_outlined,
  'food': Icons.restaurant_outlined, 'salary': Icons.payments_outlined,
  'savings': Icons.savings_outlined, 'investment': Icons.trending_up_rounded,
  'debt': Icons.credit_card_outlined, 'goal': Icons.flag_outlined,
  'health': Icons.medical_services_outlined, 'entertainment': Icons.movie_outlined,
};

const categoryColors = ['#247B73', '#3B6FD8', '#8B5BB7', '#E07A3F', '#C94C4C', '#607D8B'];
