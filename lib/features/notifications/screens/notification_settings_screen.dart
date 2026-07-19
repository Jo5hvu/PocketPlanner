import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/core/design/app_tokens.dart';
import 'package:pocket_planner/core/widgets/finance_card.dart';
import 'package:pocket_planner/features/notifications/data/notification_service.dart';
import 'package:pocket_planner/features/notifications/providers/notification_preferences_provider.dart';

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(notificationPreferencesProvider);
    final notifier = ref.read(notificationPreferencesProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        children: [
          FinanceCard(
            padding: EdgeInsets.zero,
            child: SwitchListTile(
              value: settings.enabled,
              secondary: const Icon(Icons.notifications_outlined),
              title: const Text('Allow notifications'),
              subtitle: const Text('Enable Pocket Planner reminders and alerts'),
              onChanged: (value) async {
                final success = await notifier.setEnabled(value);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? value
                                ? 'Notifications enabled.'
                                : 'Notifications disabled.'
                          : 'Notification permission was not granted.',
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Alert types', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          FinanceCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _PreferenceSwitch(
                  value: settings.budgetAlerts,
                  enabled: settings.enabled,
                  icon: Icons.pie_chart_outline_rounded,
                  title: 'Budget alerts',
                  subtitle: 'Warnings at 80%, 100%, and over budget',
                  onChanged: notifier.setBudgetAlerts,
                ),
                const Divider(height: 1),
                _PreferenceSwitch(
                  value: settings.commitmentReminders,
                  enabled: settings.enabled,
                  icon: Icons.event_repeat_outlined,
                  title: 'Commitment reminders',
                  subtitle: 'Three days before and on the due date',
                  onChanged: notifier.setCommitmentReminders,
                ),
                const Divider(height: 1),
                _PreferenceSwitch(
                  value: settings.goalUpdates,
                  enabled: settings.enabled,
                  icon: Icons.flag_outlined,
                  title: 'Goal updates',
                  subtitle: 'Milestones and target-date reminders',
                  onChanged: notifier.setGoalUpdates,
                ),
                const Divider(height: 1),
                _PreferenceSwitch(
                  value: settings.systemAlerts,
                  enabled: settings.enabled,
                  icon: Icons.info_outline_rounded,
                  title: 'System alerts',
                  subtitle: 'Important security and synchronization notices',
                  onChanged: notifier.setSystemAlerts,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton.icon(
            onPressed: settings.enabled
                ? () async {
                    await NotificationService.instance.show(
                      id: stableNotificationId('test-notification'),
                      title: 'Pocket Planner notifications are ready',
                      body: "You'll receive the financial alerts you selected.",
                      payload: 'system:test',
                    );
                  }
                : null,
            icon: const Icon(Icons.notifications_active_outlined),
            label: const Text('Send test notification'),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            "Reminders use Malaysia time. Delivery timing can be adjusted by battery-saving and notification settings on your phone.",
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _PreferenceSwitch extends StatelessWidget {
  const _PreferenceSwitch({
    required this.value,
    required this.enabled,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onChanged,
  });
  final bool value;
  final bool enabled;
  final IconData icon;
  final String title;
  final String subtitle;
  final Future<void> Function(bool) onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    value: value,
    onChanged: enabled ? onChanged : null,
    secondary: Icon(icon),
    title: Text(title),
    subtitle: Text(subtitle),
  );
}
