package com.bhaktimarg.bhakti_marg

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/** Today's deity, mantra and verse; data is pushed from HomeWidgetService. */
class DailyDarshanWidget : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.daily_darshan_widget).apply {
                setTextViewText(R.id.darshan_tithi, widgetData.getString("tithi", "") ?: "")
                setTextViewText(R.id.darshan_deity, widgetData.getString("deity_name", "🙏 Bhakti Marg") ?: "")
                setTextViewText(R.id.darshan_mantra, widgetData.getString("mantra", "ॐ") ?: "")
                setTextViewText(R.id.darshan_verse, widgetData.getString("verse", context.getString(R.string.widget_open_app)) ?: "")
                setOnClickPendingIntent(R.id.darshan_root, HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java))
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
