import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/core/design/app_tokens.dart';
import 'package:pocket_planner/core/widgets/finance_card.dart';
import 'package:pocket_planner/features/security/providers/security_provider.dart';

class SecurityScreen extends ConsumerWidget {
  const SecurityScreen({super.key});

  Future<void> _toggleLock(
    BuildContext context,
    WidgetRef ref,
    bool enabled,
  ) async {
    try {
      final notifier = ref.read(securitySettingsProvider.notifier);
      final success = enabled
          ? await notifier.enableAppLock()
          : await notifier.disableAppLock().then((_) => true);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? enabled
                      ? 'App lock enabled.'
                      : 'App lock disabled.'
                : 'Authentication was not completed.',
          ),
        ),
      );
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Security settings could not be changed.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(securitySettingsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Security')),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.gpp_bad_outlined, size: 52),
                const SizedBox(height: AppSpacing.md),
                const Text('Security settings could not be loaded.'),
                const SizedBox(height: AppSpacing.md),
                OutlinedButton(
                  onPressed: () => ref.invalidate(securitySettingsProvider),
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
        ),
        data: (settings) => ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.xl,
          ),
          children: [
            FinanceCard(
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.primaryContainer,
                    foregroundColor: Theme.of(
                      context,
                    ).colorScheme.onPrimaryContainer,
                    child: Icon(
                      settings.biometricsEnrolled
                          ? Icons.fingerprint_rounded
                          : Icons.lock_outline_rounded,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          settings.deviceAuthenticationSupported
                              ? 'Device security available'
                              : 'Device security unavailable',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          settings.biometricsEnrolled
                              ? 'Biometrics are enrolled. Device PIN or passcode can also be used.'
                              : settings.deviceAuthenticationSupported
                              ? 'Your device PIN, pattern or passcode will be used.'
                              : 'Set a device screen lock before enabling Pocket Planner lock.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            FinanceCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  SwitchListTile(
                    value: settings.appLockEnabled,
                    onChanged: settings.deviceAuthenticationSupported
                        ? (value) => _toggleLock(context, ref, value)
                        : null,
                    secondary: const Icon(Icons.shield_outlined),
                    title: const Text('Lock Pocket Planner'),
                    subtitle: const Text(
                      'Require device authentication to open the app',
                    ),
                  ),
                  if (settings.appLockEnabled) ...[
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.timer_outlined),
                      title: const Text('Lock after'),
                      subtitle: Text(_delayLabel(settings.lockDelaySeconds)),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () =>
                          _chooseDelay(context, ref, settings.lockDelaySeconds),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.verified_user_outlined),
                      title: const Text('Test device authentication'),
                      subtitle: const Text('Show the native security prompt'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () async {
                        final success = await ref
                            .read(securitySettingsProvider.notifier)
                            .authenticate();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                success
                                    ? 'Authentication successful.'
                                    : 'Authentication was not completed.',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Pocket Planner never receives or stores your fingerprint, face data, device PIN, pattern or passcode. Authentication is handled by your operating system.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _chooseDelay(
    BuildContext context,
    WidgetRef ref,
    int current,
  ) async {
    final selected = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: RadioGroup<int>(
          groupValue: current,
          onChanged: (value) => Navigator.pop(context, value),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final seconds in const [0, 30, 60, 300])
                RadioListTile<int>(
                  value: seconds,
                  title: Text(_delayLabel(seconds)),
                ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
    if (selected != null) {
      await ref.read(securitySettingsProvider.notifier).setLockDelay(selected);
    }
  }
}

String _delayLabel(int seconds) => switch (seconds) {
  0 => 'Immediately',
  30 => 'After 30 seconds',
  60 => 'After 1 minute',
  300 => 'After 5 minutes',
  _ => 'Immediately',
};
