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
    extendBody: true,
    body: navigationShell,
    floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    floatingActionButton: Semantics(
      label: 'Add',
      button: true,
      child: SizedBox.square(
        dimension: 62,
        child: FloatingActionButton(
          onPressed: () => _showAddOptions(context),
          elevation: 5,
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: const CircleBorder(),
          child: const Icon(Icons.add_rounded, size: 31),
        ),
      ),
    ),
    bottomNavigationBar: _PrimaryBottomNavigation(
      selectedIndex: navigationShell.currentIndex,
      onSelected: _select,
    ),
  );
}

class _PrimaryBottomNavigation extends StatelessWidget {
  const _PrimaryBottomNavigation({
    required this.selectedIndex,
    required this.onSelected,
  });
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  @override
  Widget build(BuildContext context) => BottomAppBar(
    height: 78,
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
    notchMargin: 9,
    shape: const CircularNotchedRectangle(),
    color: Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF17243B)
        : Colors.white,
    elevation: 14,
    child: Row(
      children: [
        _item(context, 0, Icons.home_outlined, Icons.home_rounded, 'Home'),
        _item(
          context,
          1,
          Icons.receipt_long_outlined,
          Icons.receipt_long_rounded,
          'Transactions',
        ),
        const Spacer(),
        _item(
          context,
          3,
          Icons.track_changes_outlined,
          Icons.track_changes_rounded,
          'Goals',
        ),
        _item(
          context,
          4,
          Icons.person_outline_rounded,
          Icons.person_rounded,
          'Profile',
        ),
      ],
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
              Icon(
                selected ? selectedIcon : icon,
                size: 22,
                color: selected ? AppColors.primary : AppColors.muted,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? AppColors.primary : AppColors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
