import 'package:flutter/material.dart';
import 'package:pocket_planner/core/utils/currency_formatter.dart';
import 'package:pocket_planner/features/accounts/models/financial_account.dart';

class AccountCard extends StatelessWidget {
  const AccountCard({required this.account, required this.onTap, super.key});
  final FinancialAccount account;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      leading: CircleAvatar(
        child: Icon(switch (account.type) {
          FinancialAccountType.bank => Icons.account_balance_outlined,
          FinancialAccountType.eWallet => Icons.account_balance_wallet_outlined,
          FinancialAccountType.investment => Icons.show_chart_rounded,
        }),
      ),
      title: Text(
        account.name,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        account.type == FinancialAccountType.investment
            ? 'Current value'
            : 'Current balance',
      ),
      trailing: Text(
        formatRinggit(account.balanceSen / 100),
        style: Theme.of(context).textTheme.titleMedium,
      ),
      onTap: onTap,
    ),
  );
}
