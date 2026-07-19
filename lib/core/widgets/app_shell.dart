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
                title: const Text('Transaction'),
                subtitle: const Text('Record income or an expense'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.pop(context, 'transaction'),
              ),
              ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.event_repeat_outlined),
                ),
                title: const Text('Monthly commitment'),
                subtitle: const Text('Add a recurring monthly payment'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.pop(context, 'commitment'),
              ),
            ],
          ),
        ),
      ),
    );
    if (!context.mounted || destination == null) return;
    if (destination == 'transaction') {
      _select(2);
    } else {
      context.push('/commitments/add');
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
          child: _PrimaryBottomNavigation(
            selectedIndex: navigationShell.currentIndex,
            onSelected: _select,
            onAdd: () => _showAddOptions(context),
          ),
        ),
      ],
    ),
  );
}

class _PrimaryBottomNavigation extends StatelessWidget {
  const _PrimaryBottomNavigation({
    required this.selectedIndex,
    required this.onSelected,
    required this.onAdd,
  });
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final VoidCallback onAdd;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(14, 0, 14, 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: dark ? .28 : .10),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.surface.withValues(alpha: dark ? .34 : .28),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: scheme.outline.withValues(alpha: dark ? .38 : .22),
                  width: .8,
                ),
              ),
              child: Material(
                type: MaterialType.transparency,
                child: SizedBox(
                  height: 68,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Row(
                      children: [
                        _item(context, 0, Icons.home_outlined, Icons.home_rounded, 'Home'),
                        _item(context, 1, Icons.receipt_long_outlined, Icons.receipt_long_rounded, 'Transactions'),
                        Expanded(child: _addButton(context)),
                        _item(context, 3, Icons.track_changes_outlined, Icons.track_changes_rounded, 'Goals'),
                        _item(context, 4, Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _addButton(BuildContext context) => Semantics(
    label: 'Add',
    button: true,
    child: Center(
      child: SizedBox.square(
        dimension: 46,
        child: Material(
          color: Theme.of(context).colorScheme.primary,
          shape: const CircleBorder(),
          elevation: 1,
          child: InkWell(
            onTap: onAdd,
            customBorder: const CircleBorder(),
            child: Icon(
              Icons.add_rounded,
              size: 25,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
          ),
        ),
      ),
    ),
  );
  Widget _item(
    BuildContext context,
    int index,
    IconData icon,
    IconData selectedIcon,
    String label,
  ) {
    final selected = selectedIndex == index;
    return Expanded(
      child: InkResponse(
        onTap: () => onSelected(index),
        radius: 30,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 3),
                decoration: BoxDecoration(
                  color: selected
                      ? Theme.of(context).colorScheme.primaryContainer.withValues(alpha: .65)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Icon(
                  selected ? selectedIcon : icon,
                  size: 21,
                  color: selected
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
