import 'package:flutter/material.dart';
import 'package:pocket_planner/core/design/app_tokens.dart';

class FinanceCard extends StatelessWidget {
  const FinanceCard({required this.child, this.padding, this.onTap, super.key});

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadii.lg),
      side: BorderSide(
        color: dark ? const Color(0xFF263650) : AppColors.border,
      ),
    );
    final content = Padding(
      padding: padding ?? const EdgeInsets.all(AppSpacing.md),
      child: child,
    );

    return Material(
      color: dark ? const Color(0xFF17243B) : AppColors.surface,
      shape: shape,
      elevation: dark ? 0 : 2,
      shadowColor: const Color(0x1F15213A),
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? content
          : InkWell(onTap: onTap, customBorder: shape, child: content),
    );
  }
}
