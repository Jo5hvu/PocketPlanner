package com.pocketplanner.pocket_planner.widget

import android.content.Context
import android.content.Intent
import android.net.Uri
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.LocalSize
import androidx.glance.action.actionStartActivity
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.SizeMode
import androidx.glance.appwidget.provideContent
import androidx.glance.background
import androidx.glance.clickable
import androidx.glance.currentState
import androidx.glance.layout.Column
import androidx.glance.layout.Row
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.height
import androidx.glance.layout.padding
import androidx.glance.layout.width
import androidx.glance.state.GlanceStateDefinition
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextStyle
import androidx.glance.unit.ColorProvider
import es.antonborri.home_widget.HomeWidgetGlanceState
import es.antonborri.home_widget.HomeWidgetGlanceStateDefinition
import java.text.DateFormat
import java.text.NumberFormat
import java.util.Currency
import java.util.Date
import java.util.Locale

class MonthlyBudgetWidget : GlanceAppWidget() {
    override val stateDefinition: GlanceStateDefinition<*>?
        get() = HomeWidgetGlanceStateDefinition()

    override val sizeMode = SizeMode.Exact

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        provideContent { Content(context, currentState()) }
    }

    @Composable
    private fun Content(context: Context, state: HomeWidgetGlanceState) {
        val preferences = state.preferences
        val month = preferences.getString("month_label", null) ?: "Monthly Budget"
        val currency = preferences.getString("currency_code", "MYR") ?: "MYR"
        val budget = (preferences.all["monthly_budget_sen"] as? Number)?.toLong() ?: 0L
        val spent = (preferences.all["monthly_spent_sen"] as? Number)?.toLong() ?: 0L
        val remaining = (preferences.all["remaining_budget_sen"] as? Number)?.toLong() ?: 0L
        val overspent = (preferences.all["overspent_amount_sen"] as? Number)?.toLong() ?: 0L
        val percentage = (preferences.all["percentage_used"] as? Number)?.toInt() ?: 0
        val overBudget = preferences.getBoolean("is_over_budget", false)
        val hasBudget = preferences.getBoolean("has_budget", false)
        val hideAmounts = preferences.getBoolean("hide_amounts", false)
        val authenticated = preferences.getBoolean("is_authenticated", true)
        val updatedAt = preferences.getLong("updated_at_millis", 0L)
        val stale = preferences.getBoolean("is_stale", false) ||
            updatedAt == 0L || System.currentTimeMillis() - updatedAt > STALE_AFTER_MILLIS
        val isWide = LocalSize.current.width >= 250.dp
        val route = when {
            !authenticated -> "login"
            else -> "budgets"
        }
        val intent = Intent(Intent.ACTION_VIEW, Uri.parse("pocketplanner://$route")).apply {
            setPackage(context.packageName)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }

        Column(
            modifier = GlanceModifier.fillMaxSize()
                .background(ColorProvider(Color(0xFFF4F8F6), Color(0xFF17211F)))
                .padding(16.dp)
                .clickable(actionStartActivity(intent)),
        ) {
            Row {
                Text(
                    text = month,
                    style = TextStyle(
                        color = ColorProvider(Color(0xFF18201E), Color(0xFFF1F7F4)),
                        fontSize = 16.sp,
                        fontWeight = FontWeight.Bold,
                    ),
                )
                if (stale) {
                    Spacer(GlanceModifier.width(8.dp))
                    Text(
                        text = "Out of date",
                        style = TextStyle(
                            color = ColorProvider(Color(0xFF8A4B08), Color(0xFFFFC778)),
                            fontSize = 11.sp,
                        ),
                    )
                }
            }
            Spacer(GlanceModifier.height(12.dp))
            when {
                !authenticated -> Message("Sign in to view your budget", "Tap to open Pocket Planner")
                !hasBudget -> Message("No monthly budget", "Tap to create one")
                hideAmounts -> Hidden(overBudget, percentage)
                isWide -> Wide(currency, budget, spent, remaining, overspent, percentage, overBudget)
                else -> Compact(currency, remaining, overspent, percentage, overBudget)
            }
            if (updatedAt > 0L) {
                Spacer(GlanceModifier.height(8.dp))
                Text(
                    text = "Updated ${DateFormat.getDateTimeInstance(DateFormat.SHORT, DateFormat.SHORT).format(Date(updatedAt))}",
                    style = TextStyle(
                        color = ColorProvider(Color(0xFF56645F), Color(0xFFB9C8C3)),
                        fontSize = 10.sp,
                    ),
                )
            }
        }
    }

    @Composable
    private fun Message(title: String, subtitle: String) {
        Text(title, style = primaryText(20))
        Spacer(GlanceModifier.height(5.dp))
        Text(subtitle, style = secondaryText())
    }

    @Composable
    private fun Hidden(overBudget: Boolean, percentage: Int) {
        Text("RM ••••", style = primaryText(24))
        Text(if (overBudget) "over budget" else "remaining", style = secondaryText())
        Spacer(GlanceModifier.height(6.dp))
        Text("$percentage% used · Tap to view", style = secondaryText())
    }

    @Composable
    private fun Compact(
        currency: String,
        remaining: Long,
        overspent: Long,
        percentage: Int,
        overBudget: Boolean,
    ) {
        Text(formatMoney(if (overBudget) overspent else remaining, currency), style = amountText(overBudget))
        Text(if (overBudget) "over budget" else "remaining", style = secondaryText())
        Spacer(GlanceModifier.height(7.dp))
        Text("$percentage% used", style = secondaryText())
    }

    @Composable
    private fun Wide(
        currency: String,
        budget: Long,
        spent: Long,
        remaining: Long,
        overspent: Long,
        percentage: Int,
        overBudget: Boolean,
    ) {
        Row {
            Column {
                Text("Spent", style = secondaryText())
                Text(formatMoney(spent, currency), style = primaryText(18))
            }
            Spacer(GlanceModifier.width(28.dp))
            Column {
                Text(if (overBudget) "Over budget" else "Remaining", style = secondaryText())
                Text(formatMoney(if (overBudget) overspent else remaining, currency), style = amountText(overBudget, 18))
            }
        }
        Spacer(GlanceModifier.height(9.dp))
        Text("$percentage% of ${formatMoney(budget, currency)} used", style = secondaryText())
    }

    private fun primaryText(size: Int) = TextStyle(
        color = ColorProvider(Color(0xFF18201E), Color(0xFFF1F7F4)),
        fontSize = size.sp,
        fontWeight = FontWeight.Bold,
    )

    private fun secondaryText() = TextStyle(
        color = ColorProvider(Color(0xFF56645F), Color(0xFFB9C8C3)),
        fontSize = 12.sp,
    )

    private fun amountText(overBudget: Boolean, size: Int = 24) = TextStyle(
        color = if (overBudget) {
            ColorProvider(Color(0xFFB42318), Color(0xFFFFB4AB))
        } else {
            ColorProvider(Color(0xFF146C60), Color(0xFF75D6C5))
        },
        fontSize = size.sp,
        fontWeight = FontWeight.Bold,
    )

    private fun formatMoney(amountSen: Long, currencyCode: String): String = try {
        NumberFormat.getCurrencyInstance(Locale("en", "MY")).apply {
            currency = Currency.getInstance(currencyCode)
            maximumFractionDigits = 0
        }.format(amountSen / 100.0)
    } catch (_: Exception) {
        "RM ${amountSen / 100}"
    }

    companion object {
        private const val STALE_AFTER_MILLIS = 24L * 60L * 60L * 1000L
    }
}
