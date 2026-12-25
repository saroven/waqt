package com.waqt.app.waqt

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

class WaqtWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateWidget(context, appWidgetManager, appWidgetId)
        }
    }

    companion object {
        private const val PREFS_NAME = "waqt_widget_prefs"

        fun saveAndRefresh(context: Context, data: Map<String, String>) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            prefs.edit().apply {
                data.forEach { (k, v) -> putString(k, v) }
                apply()
            }
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(
                ComponentName(context, WaqtWidgetProvider::class.java)
            )
            for (id in ids) {
                updateWidget(context, manager, id)
            }
        }

        fun updateWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val views = RemoteViews(context.packageName, R.layout.waqt_widget)

            views.setTextViewText(
                R.id.widget_label,
                prefs.getString("label", "CURRENT WAQT")
            )
            views.setTextViewText(
                R.id.widget_location,
                prefs.getString("location", "Dhaka")
            )
            views.setTextViewText(
                R.id.widget_prayer,
                prefs.getString("prayer", "Waqt")
            )
            views.setTextViewText(
                R.id.widget_time,
                prefs.getString("time", "Tap to open")
            )
            views.setTextViewText(
                R.id.widget_jamat,
                prefs.getString("jamat", "")
            )
            views.setTextViewText(
                R.id.widget_next,
                prefs.getString("nextLine", "")
            )

            val launchIntent = Intent(context, MainActivity::class.java)
            val pendingIntent = PendingIntent.getActivity(
                context,
                0,
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
