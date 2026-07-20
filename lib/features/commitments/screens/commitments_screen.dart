import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/core/design/app_tokens.dart';
import 'package:pocket_planner/core/utils/currency_formatter.dart';
import 'package:pocket_planner/core/widgets/finance_card.dart';
import 'package:pocket_planner/core/widgets/state_views.dart';
import 'package:pocket_planner/features/commitments/models/monthly_commitment.dart';
import 'package:pocket_planner/features/commitments/providers/commitments_provider.dart';
import 'package:pocket_planner/features/commitments/widgets/commitment_tile.dart';

class CommitmentsScreen extends ConsumerStatefulWidget {
  const CommitmentsScreen({this.openAddOnStart = false, super.key});

  final bool openAddOnStart;

  @override
  ConsumerState<CommitmentsScreen> createState() => _CommitmentsScreenState();
}

class _CommitmentsScreenState extends ConsumerState<CommitmentsScreen> {
  bool _hasOpenedInitialDialog = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.openAddOnStart || _hasOpenedInitialDialog) return;
    _hasOpenedInitialDialog = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showCommitmentDialog(context, ref);
    });
  }

  Future<void> _showCommitmentDialog(
    BuildContext context,
    WidgetRef ref, {
    MonthlyCommitment? commitment,
  }) async {
    final result = await showDialog<_CommitmentFormValue>(
      context: context,
      builder: (context) => _CommitmentDialog(commitment: commitment),
    );
    if (result == null) return;
    final notifier = ref.read(commitmentsProvider.notifier);
    if (commitment == null) {
      await notifier.add(
        name: result.name,
        amountSen: result.amountSen,
        dueDay: result.dueDay,
        category: result.category,
      );
    } else {
      await notifier.updateCommitment(
        commitment: commitment,
        name: result.name,
        amountSen: result.amountSen,
        dueDay: result.dueDay,
        category: result.category,
      );
    }
    if (context.mounted && ref.read(commitmentsProvider).hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save the commitment.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final commitments = ref.watch(commitmentsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Monthly Commitments')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: !commitments.hasValue
            ? null
            : () => _showCommitmentDialog(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add commitment'),
      ),
      body: SafeArea(
        top: false,
        child: commitments.when(
          loading: () => const LoadingState(),
          error: (error, stack) => Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const EmptyState(
                    title: 'Could not load commitments',
                    message: 'Your saved commitments could not be read.',
                    icon: Icons.error_outline_rounded,
                  ),
                  FilledButton(
                    onPressed: () => ref.invalidate(commitmentsProvider),
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          ),
          data: (items) {
            final active = items.where((item) => item.isActive).toList();
            final totalSen = active.fold<int>(
              0,
              (sum, item) => sum + item.amountSen,
            );
            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                100,
              ),
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primaryDark, AppColors.primary],
                    ),
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total monthly commitments',
                        style: TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        formatRinggit(totalSen / 100),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        '${active.length} active • ${items.length - active.length} paused',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Your commitments',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => _showCommitmentDialog(context, ref),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                if (items.isEmpty)
                  FinanceCard(
                    child: Column(
                      children: [
                        const EmptyState(
                          title: 'No monthly commitments',
                          message:
                              'Add rent, utilities, loans, subscriptions, or other regular payments.',
                          icon: Icons.event_repeat_outlined,
                        ),
                        FilledButton.icon(
                          onPressed: () => _showCommitmentDialog(context, ref),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Add your first commitment'),
                        ),
                      ],
                    ),
                  )
                else
                  FinanceCard(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xs,
                    ),
                    child: Column(
                      children: [
                        for (var index = 0; index < items.length; index++) ...[
                          CommitmentTile(
                            commitment: items[index],
                            isPaid: items[index].isPaidFor(DateTime.now()),
                            onPaidChanged: () => ref
                                .read(commitmentsProvider.notifier)
                                .togglePaid(items[index], DateTime.now()),
                            onEdit: () => _showCommitmentDialog(
                              context,
                              ref,
                              commitment: items[index],
                            ),
                            onToggle: () => ref
                                .read(commitmentsProvider.notifier)
                                .toggle(items[index]),
                            onDelete: () => ref
                                .read(commitmentsProvider.notifier)
                                .remove(items[index]),
                          ),
                          if (index < items.length - 1)
                            const Divider(height: 1),
                        ],
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CommitmentFormValue {
  const _CommitmentFormValue(
    this.name,
    this.amountSen,
    this.dueDay,
    this.category,
  );
  final String name;
  final int amountSen;
  final int dueDay;
  final CommitmentCategory category;
}

class _CommitmentDialog extends StatefulWidget {
  const _CommitmentDialog({this.commitment});

  final MonthlyCommitment? commitment;

  @override
  State<_CommitmentDialog> createState() => _CommitmentDialogState();
}

class _CommitmentDialogState extends State<_CommitmentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _amount = TextEditingController();
  final _dueDay = TextEditingController();
  CommitmentCategory _category = CommitmentCategory.housing;

  @override
  void initState() {
    super.initState();
    final commitment = widget.commitment;
    if (commitment == null) return;
    _name.text = commitment.name;
    _amount.text = (commitment.amountSen / 100).toStringAsFixed(2);
    _dueDay.text = commitment.dueDay.toString();
    _category = commitment.category;
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _dueDay.dispose();
    super.dispose();
  }

  int? _parseSen(String input) {
    final normalized = input.replaceAll(',', '').trim();
    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(normalized)) return null;
    final parts = normalized.split('.');
    final ringgit = int.tryParse(parts.first);
    if (ringgit == null) return null;
    final fraction = parts.length == 1 ? '00' : parts.last.padRight(2, '0');
    return ringgit * 100 + int.parse(fraction);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      _CommitmentFormValue(
        _name.text.trim(),
        _parseSen(_amount.text)!,
        int.parse(_dueDay.text),
        _category,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      widget.commitment == null ? 'Add commitment' : 'Edit commitment',
    ),
    content: SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Name',
                prefixIcon: Icon(Icons.edit_outlined),
              ),
              maxLength: 80,
              validator: (value) =>
                  (value?.trim().isEmpty ?? true) ? 'Enter a name.' : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Monthly amount',
                prefixText: 'RM ',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
              validator: (value) {
                final sen = _parseSen(value ?? '');
                return sen == null || sen <= 0
                    ? 'Enter a valid amount above RM 0.00.'
                    : null;
              },
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _dueDay,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Due day',
                hintText: '1–31',
                prefixIcon: Icon(Icons.calendar_today_outlined),
              ),
              validator: (value) {
                final day = int.tryParse(value ?? '');
                return day == null || day < 1 || day > 31
                    ? 'Enter a day from 1 to 31.'
                    : null;
              },
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<CommitmentCategory>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Category',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: CommitmentCategory.values
                  .map(
                    (item) =>
                        DropdownMenuItem(value: item, child: Text(item.label)),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _category = value!),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _submit, child: const Text('Save')),
    ],
  );
}
