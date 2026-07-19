import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';
import 'package:pocket_planner/features/home_widget/models/monthly_budget_widget_data.dart';

class MonthlyBudgetHomeWidgetService {
  const MonthlyBudgetHomeWidgetService._();

  static const receiverName =
      'com.pocketplanner.pocket_planner.widget.MonthlyBudgetWidgetReceiver';

  static Future<void> update(MonthlyBudgetWidgetData data) async {
    try {
      await Future.wait<bool?>([
        HomeWidget.saveWidgetData('month_label', data.monthLabel),
        HomeWidget.saveWidgetData('currency_code', data.currencyCode),
        HomeWidget.saveWidgetData('monthly_budget_sen', data.monthlyBudgetSen),
        HomeWidget.saveWidgetData('monthly_spent_sen', data.monthlySpentSen),
        HomeWidget.saveWidgetData(
          'remaining_budget_sen',
          data.remainingBudgetSen,
        ),
        HomeWidget.saveWidgetData(
          'overspent_amount_sen',
          data.overspentAmountSen,
        ),
        HomeWidget.saveWidgetData('percentage_used', data.percentageUsed),
        HomeWidget.saveWidgetData('is_over_budget', data.isOverBudget),
        HomeWidget.saveWidgetData('has_budget', data.hasBudget),
        HomeWidget.saveWidgetData('hide_amounts', data.hideAmounts),
        HomeWidget.saveWidgetData('is_authenticated', data.isAuthenticated),
        HomeWidget.saveWidgetData('is_stale', data.isStale),
        HomeWidget.saveWidgetData(
          'updated_at_millis',
          data.updatedAt.millisecondsSinceEpoch,
        ),
      ]);
      await HomeWidget.updateWidget(qualifiedAndroidName: receiverName);
    } on MissingPluginException catch (error, stackTrace) {
      debugPrint('Monthly Budget widget is unavailable: $error');
      debugPrintStack(stackTrace: stackTrace);
    } on PlatformException catch (error, stackTrace) {
      debugPrint('Monthly Budget widget update failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }
}
