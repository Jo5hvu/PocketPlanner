import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/core/design/app_tokens.dart';
import 'package:pocket_planner/core/theme/providers/theme_mode_provider.dart';
import 'package:pocket_planner/core/utils/currency_formatter.dart';
import 'package:pocket_planner/core/widgets/finance_card.dart';
import 'package:pocket_planner/features/profile/providers/profile_settings_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(profileSettingsProvider);
    final themeMode = ref.watch(themeModeProvider);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            110,
          ),
          children: [
            Text('Profile', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.lg),
            FinanceCard(
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 32,
                    backgroundColor: AppColors.primaryLight,
                    foregroundColor: AppColors.primaryDark,
                    child: Icon(Icons.person_outline_rounded),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your profile',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Profile details not set',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.edit_outlined),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'Financial preferences',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            FinanceCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _SettingTile(
                    icon: Icons.currency_exchange_rounded,
                    title: 'Currency',
                    subtitle: settings.currency,
                    onTap: () {},
                  ),
                  _SettingTile(
                    icon: Icons.account_balance_wallet_outlined,
                    title: 'Opening balance',
                    subtitle: formatRinggit(settings.openingBalance),
                    onTap: () => _editAmount(
                      context,
                      title: 'Opening balance',
                      initialValue: settings.openingBalance,
                      onSave: ref
                          .read(profileSettingsProvider.notifier)
                          .setOpeningBalance,
                    ),
                  ),
                  _SettingTile(
                    icon: Icons.payments_outlined,
                    title: 'Monthly income',
                    subtitle: formatRinggit(settings.monthlyIncome),
                    onTap: () => _editAmount(
                      context,
                      title: 'Expected monthly income',
                      initialValue: settings.monthlyIncome,
                      onSave: ref
                          .read(profileSettingsProvider.notifier)
                          .setMonthlyIncome,
                    ),
                  ),
                  Material(
                    type: MaterialType.transparency,
                    child: SwitchListTile(
                      value: settings.notificationsEnabled,
                      onChanged: ref
                          .read(profileSettingsProvider.notifier)
                          .toggleNotifications,
                      secondary: const Icon(Icons.notifications_outlined),
                      title: const Text('Notifications'),
                      subtitle: const Text('Budget alerts and goal reminders'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text('App settings', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            FinanceCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _SettingTile(
                    icon: Icons.dark_mode_outlined,
                    title: 'Theme',
                    subtitle: themeMode == ThemeMode.dark
                        ? 'Dark'
                        : themeMode == ThemeMode.light
                        ? 'Light'
                        : 'System',
                    onTap: () => ref
                        .read(themeModeProvider.notifier)
                        .setMode(
                          Theme.of(context).brightness == Brightness.dark
                              ? ThemeMode.light
                              : ThemeMode.dark,
                        ),
                  ),
                  _SettingTile(
                    icon: Icons.shield_outlined,
                    title: 'Security',
                    subtitle: 'PIN and biometric settings',
                    onTap: () {},
                  ),
                  _SettingTile(
                    icon: Icons.privacy_tip_outlined,
                    title: 'Privacy',
                    subtitle: 'Manage your financial data',
                    onTap: () {},
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.expense,
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: () {},
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Log out'),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _editAmount(
  BuildContext context, {
  required String title,
  required double initialValue,
  required Future<void> Function(double value) onSave,
}) async {
  final controller = TextEditingController(
    text: initialValue.toStringAsFixed(2),
  );
  final formKey = GlobalKey<FormState>();
  final value = await showDialog<double>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Form(
        key: formKey,
        child: TextFormField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            prefixText: 'RM ',
            labelText: 'Amount',
          ),
          validator: (text) {
            final amount = double.tryParse((text ?? '').replaceAll(',', ''));
            return amount == null || amount < 0
                ? 'Enter a valid amount.'
                : null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              double.parse(controller.text.replaceAll(',', '')),
            );
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );
  controller.dispose();
  if (value != null) await onSave(value);
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    ),
  );
}
