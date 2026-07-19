import 'package:flutter/material.dart';

enum GoalType {
  emergencyFund('Emergency fund', Icons.health_and_safety_outlined, Color(0xFF147D73)),
  travel('Travel', Icons.flight_takeoff_rounded, Color(0xFF3B6FD8)),
  house('Home', Icons.home_outlined, Color(0xFF8B5BB7)),
  car('Car', Icons.directions_car_outlined, Color(0xFFE07A3F)),
  education('Education', Icons.school_outlined, Color(0xFF397C4A)),
  wedding('Wedding', Icons.favorite_outline_rounded, Color(0xFFC45B7C)),
  retirement('Retirement', Icons.beach_access_outlined, Color(0xFF546E7A)),
  custom('Other', Icons.flag_outlined, Color(0xFF6B7280));

  const GoalType(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;
}

class FinancialGoal {
  const FinancialGoal({
    required this.id,
    required this.name,
    required this.currentSen,
    required this.targetSen,
    required this.type,
    required this.createdAt,
    this.targetDate,
  });

  final String id;
  final String name;
  final int currentSen;
  final int targetSen;
  final GoalType type;
  final DateTime createdAt;
  final DateTime? targetDate;

  double get current => currentSen / 100;
  double get target => targetSen / 100;
  double get progress => targetSen <= 0 ? 0 : (currentSen / targetSen).clamp(0, 1);
  bool get isCompleted => currentSen >= targetSen;
  IconData get icon => type.icon;
  Color get color => type.color;

  FinancialGoal copyWith({
    String? name,
    int? currentSen,
    int? targetSen,
    GoalType? type,
    DateTime? targetDate,
    bool clearTargetDate = false,
  }) => FinancialGoal(
    id: id,
    name: name ?? this.name,
    currentSen: currentSen ?? this.currentSen,
    targetSen: targetSen ?? this.targetSen,
    type: type ?? this.type,
    createdAt: createdAt,
    targetDate: clearTargetDate ? null : targetDate ?? this.targetDate,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'currentSen': currentSen,
    'targetSen': targetSen,
    'type': type.name,
    'createdAt': createdAt.toIso8601String(),
    'targetDate': targetDate?.toIso8601String(),
  };

  factory FinancialGoal.fromJson(Map<String, dynamic> json) => FinancialGoal(
    id: json['id'] as String,
    name: json['name'] as String,
    currentSen: json['currentSen'] as int,
    targetSen: json['targetSen'] as int,
    type: GoalType.values.byName(json['type'] as String),
    createdAt: DateTime.parse(json['createdAt'] as String),
    targetDate: json['targetDate'] == null
        ? null
        : DateTime.parse(json['targetDate'] as String),
  );
}
