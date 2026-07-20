import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pocket_planner/core/design/app_tokens.dart';

class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});
  final StatefulNavigationShell navigationShell;

  void _select(int index) => navigationShell.goBranch(
    index,
    initialLocation: index == navigationShell.currentIndex,
  );

  Future<void> _showAddOptions(BuildContext context) async {
    final destination = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'What would you like to add?',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.receipt_long_outlined),
                ),
                title: const Text('Expense or income'),
                subtitle: const Text('Record money in or money out'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.pop(context, 'transaction'),
              ),
              ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.event_repeat_outlined),
                ),
                title: const Text('Monthly commitment'),
                subtitle: const Text('Track a recurring monthly payment'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.pop(context, 'commitment'),
              ),
              ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.account_balance_wallet_outlined),
                ),
                title: const Text('Account'),
                subtitle: const Text('Add or update an account balance'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.pop(context, 'account'),
              ),
            ],
          ),
        ),
      ),
    );
    if (!context.mounted || destination == null) return;
    if (destination == 'transaction') {
      _select(2);
    } else if (destination == 'commitment') {
      context.push('/commitments/add');
    } else {
      context.push('/accounts');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Stack(
      children: [
        Positioned.fill(child: navigationShell),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: _BottomBar(
            selectedIndex: navigationShell.currentIndex,
            onSelected: _select,
            onAdd: () => _showAddOptions(context),
          ),
        ),
      ],
    ),
  );
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.selectedIndex,
    required this.onSelected,
    required this.onAdd,
  });
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => SafeArea(
    minimum: const EdgeInsets.fromLTRB(14, 0, 14, 12),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Material(
          color: Theme.of(context).colorScheme.surface.withValues(alpha: .88),
          child: SizedBox(
            height: 68,
            child: Row(
              children: [
                _item(context, 0, Icons.home_outlined, 'Home'),
                _item(context, 1, Icons.receipt_long_outlined, 'Transactions'),
                Expanded(
                  child: Center(
                    child: FloatingActionButton.small(
                      heroTag: 'primary-add',
                      onPressed: onAdd,
                      child: const Icon(Icons.add_rounded),
                    ),
                  ),
                ),
                _item(context, 3, Icons.track_changes_outlined, 'Goals'),
                _item(context, 4, Icons.person_outline_rounded, 'Profile'),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _item(BuildContext context, int index, IconData icon, String label) {
    final selected = selectedIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => onSelected(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: selected
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
