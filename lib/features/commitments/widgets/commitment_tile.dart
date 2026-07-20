import 'package:flutter/material.dart';
import 'package:pocket_planner/core/design/app_tokens.dart';
import 'package:pocket_planner/core/utils/currency_formatter.dart';
import 'package:pocket_planner/features/commitments/models/monthly_commitment.dart';

class CommitmentTile extends StatelessWidget {
  const CommitmentTile({
    required this.commitment,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
    required this.isPaid,
    required this.onPaidChanged,
    super.key,
  });

  final MonthlyCommitment commitment;
  final VoidCallback onEdit;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final bool isPaid;
  final VoidCallback onPaidChanged;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: commitment.isActive ? 1 : 0.55,
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      leading: Checkbox(
        value: isPaid,
        onChanged: commitment.isActive ? (_) => onPaidChanged() : null,
      ),
      title: Text(
        commitment.name,
        style: TextStyle(
          decoration: isPaid ? TextDecoration.lineThrough : null,
        ),
      ),
      subtitle: Text(
        '${commitment.category.label} - Due day ${commitment.dueDay}',
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatRinggit(commitment.amount),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(commitment.isActive ? 'Monthly' : 'Paused'),
            ],
          ),
          PopupMenuButton<String>(
            tooltip: 'Commitment actions',
            onSelected: (value) {
              if (value == 'edit') onEdit();
              if (value == 'toggle') onToggle();
              if (value == 'delete') onDelete();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(
                value: 'toggle',
                child: Text(commitment.isActive ? 'Pause' : 'Resume'),
              ),
              const PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
    ),
  );
}
