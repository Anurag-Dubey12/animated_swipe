package com.bhaktimarg.bhakti_marg

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/** Today's jaap count and streak; one tap opens the mala. */
class JaapCounterWidget : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val today = readInt(widgetData, "jaap_today")
        val streak = readInt(widgetData, "jaap_streak")
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.jaap_counter_widget).apply {
                setTextViewText(R.id.jaap_count, today.toString())
                setTextViewText(R.id.jaap_streak, context.getString(R.string.widget_streak, streak))
                setTextViewText(R.id.jaap_mantra, widgetData.getString("jaap_mantra", "राम") ?: "")
                setOnClickPendingIntent(
                    R.id.jaap_root,
                    HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, Uri.parse("bhaktimarg://jaap")),
                )
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }

    // home_widget stores Dart ints as Long; older versions used Int.
    private fun readInt(prefs: SharedPreferences, key: String): Long =
        try { prefs.getLong(key, 0L) } catch (e: ClassCastException) { prefs.getInt(key, 0).toLong() }
}
