package com.pocketplanner.pocket_planner.widget

import es.antonborri.home_widget.HomeWidgetGlanceWidgetReceiver

class MonthlyBudgetWidgetReceiver :
    HomeWidgetGlanceWidgetReceiver<MonthlyBudgetWidget>() {
    override val glanceAppWidget = MonthlyBudgetWidget()
}
