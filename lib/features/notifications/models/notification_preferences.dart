class NotificationPreferences {
  const NotificationPreferences({
    this.enabled = false,
    this.budgetAlerts = true,
    this.commitmentReminders = true,
    this.goalUpdates = true,
    this.systemAlerts = true,
  });

  final bool enabled;
  final bool budgetAlerts;
  final bool commitmentReminders;
  final bool goalUpdates;
  final bool systemAlerts;

  NotificationPreferences copyWith({
    bool? enabled,
    bool? budgetAlerts,
    bool? commitmentReminders,
    bool? goalUpdates,
    bool? systemAlerts,
  }) => NotificationPreferences(
    enabled: enabled ?? this.enabled,
    budgetAlerts: budgetAlerts ?? this.budgetAlerts,
    commitmentReminders: commitmentReminders ?? this.commitmentReminders,
    goalUpdates: goalUpdates ?? this.goalUpdates,
    systemAlerts: systemAlerts ?? this.systemAlerts,
  );
}
