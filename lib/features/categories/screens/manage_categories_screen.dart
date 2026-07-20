import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pocket_planner/features/categories/models/financial_category.dart';
import 'package:pocket_planner/features/categories/providers/categories_provider.dart';
import 'package:pocket_planner/features/categories/widgets/category_form_sheet.dart';

class ManageCategoriesScreen extends ConsumerWidget {
  const ManageCategoriesScreen({super.key});

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    List<FinancialCategory> all, [
    FinancialCategory? item,
  ]) async {
    final result = await showModalBottomSheet<FinancialCategory>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => CategoryFormSheet(categories: all, category: item),
    );
    if (result == null || !context.mounted) return;
    try {
      await ref.read(categoriesProvider.notifier).save(result);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              item == null ? 'Category created.' : 'Category updated.',
            ),
          ),
        );
      }
    } on Object catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is ArgumentError
                  ? error.message.toString()
                  : 'Could not save the category. Please try again.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(categoriesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Categories')),
      floatingActionButton: state.value == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _edit(context, ref, state.value!),
              icon: const Icon(Icons.add),
              label: const Text('New Category'),
            ),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_outlined, size: 48),
                const SizedBox(height: 12),
                const Text('Categories could not be loaded.'),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => ref.invalidate(categoriesProvider),
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
        ),
        data: (all) {
          final active = all.where((e) => !e.isArchived).toList();
          final archived = all.where((e) => e.isArchived).toList();
          if (all.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.category_outlined, size: 56),
                    const SizedBox(height: 12),
                    const Text('No categories yet'),
                    const Text(
                      'Create a category to organise your financial records.',
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => _edit(context, ref, all),
                      icon: const Icon(Icons.add),
                      label: const Text('Create category'),
                    ),
                  ],
                ),
              ),
            );
          }
          return LayoutBuilder(
            builder: (context, constraints) => Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: constraints.maxWidth > 760 ? 720 : null,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                  children: [
                    Text(
                      'Drag to reorder. Categories with records are kept safely when archived.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    ReorderableListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: active.length,
                      onReorderItem: ref
                          .read(categoriesProvider.notifier)
                          .reorder,
                      itemBuilder: (context, index) {
                        final item = active[index];
                        final children = all
                            .where(
                              (e) =>
                                  e.parentCategoryId == item.id &&
                                  !e.isArchived,
                            )
                            .length;
                        return Card(
                          key: ValueKey(item.id),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: item.color.withValues(
                                alpha: .15,
                              ),
                              foregroundColor: item.color,
                              child: Icon(item.iconData),
                            ),
                            title: Text(item.name),
                            subtitle: Text(
                              [
                                item.type.label,
                                if (children > 0) '$children subcategories',
                                if (item.monthlyLimitSen != null)
                                  'RM ${NumberFormat('#,##0.00').format(item.monthlyLimitSen! / 100)} / month',
                              ].join(' · '),
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _edit(context, ref, all, item);
                                }
                                if (value == 'archive') {
                                  ref
                                      .read(categoriesProvider.notifier)
                                      .archive(item);
                                }
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                PopupMenuItem(
                                  value: 'archive',
                                  child: Text('Archive'),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    if (archived.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      Text(
                        'Archived',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      ...archived.map(
                        (item) => Card(
                          child: ListTile(
                            enabled: false,
                            leading: Icon(item.iconData),
                            title: Text(item.name),
                            subtitle: Text(item.type.label),
                            trailing: TextButton(
                              onPressed: () => ref
                                  .read(categoriesProvider.notifier)
                                  .archive(item),
                              child: const Text('Restore'),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
