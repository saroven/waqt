package com.waqt.app.waqt

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Color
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

            when (prefs.getString("theme", "emerald")) {
                "light" -> {
                    views.setInt(R.id.widget_root, "setBackgroundResource", R.drawable.widget_bg_light)
                    views.setTextColor(R.id.widget_label, Color.parseColor("#FF5C6B66"))
                    views.setTextColor(R.id.widget_location, Color.parseColor("#FF0E5A4C"))
                    views.setTextColor(R.id.widget_prayer, Color.parseColor("#FF14241F"))
                    views.setTextColor(R.id.widget_time, Color.parseColor("#FF0E5A4C"))
                    views.setTextColor(R.id.widget_jamat, Color.parseColor("#FF9A6F1C"))
                    views.setTextColor(R.id.widget_next, Color.parseColor("#FF5C6B66"))
                }
                "dark" -> {
                    views.setInt(R.id.widget_root, "setBackgroundResource", R.drawable.widget_bg_dark)
                    views.setTextColor(R.id.widget_label, Color.parseColor("#FF8DA199"))
                    views.setTextColor(R.id.widget_location, Color.parseColor("#FF4DC9A8"))
                    views.setTextColor(R.id.widget_prayer, Color.parseColor("#FFFFFFFF"))
                    views.setTextColor(R.id.widget_time, Color.parseColor("#FFE0B462"))
                    views.setTextColor(R.id.widget_jamat, Color.parseColor("#FFE0B462"))
                    views.setTextColor(R.id.widget_next, Color.parseColor("#FFB5C2BD"))
                }
                else -> {
                    views.setInt(R.id.widget_root, "setBackgroundResource", R.drawable.widget_bg)
                    views.setTextColor(R.id.widget_label, Color.parseColor("#B8FFFFFF"))
                    views.setTextColor(R.id.widget_location, Color.parseColor("#D9FFFFFF"))
                    views.setTextColor(R.id.widget_prayer, Color.parseColor("#FFFFFFFF"))
                    views.setTextColor(R.id.widget_time, Color.parseColor("#FFF3CF87"))
                    views.setTextColor(R.id.widget_jamat, Color.parseColor("#FFF3CF87"))
                    views.setTextColor(R.id.widget_next, Color.parseColor("#CCFFFFFF"))
                }
            }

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
