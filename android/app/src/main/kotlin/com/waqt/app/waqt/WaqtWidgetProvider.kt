package com.waqt.app.waqt

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.os.Build
import android.widget.RemoteViews
import org.json.JSONArray

class WaqtWidgetProvider : AppWidgetProvider() {
    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        val action = intent.action ?: return
        if (action == ACTION_REFRESH ||
            action == Intent.ACTION_BOOT_COMPLETED ||
            action == Intent.ACTION_TIME_CHANGED ||
            action == Intent.ACTION_TIMEZONE_CHANGED ||
            action == Intent.ACTION_MY_PACKAGE_REPLACED
        ) {
            refreshAllAndScheduleNext(context)
        }
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateWidget(context, appWidgetManager, appWidgetId)
        }
        scheduleNextBoundary(context)
    }

    override fun onDisabled(context: Context) {
        super.onDisabled(context)
        cancelScheduledRefresh(context)
    }

    companion object {
        private const val PREFS_NAME = "waqt_widget_prefs"
        private const val ACTION_REFRESH = "com.waqt.app.action.REFRESH_WIDGET"
        private const val ALARM_REQ_CODE = 5102

        fun saveAndRefresh(context: Context, data: Map<String, String>) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            prefs.edit().apply {
                data.forEach { (k, v) -> putString(k, v) }
                apply()
            }
            refreshAllAndScheduleNext(context)
        }

        private fun refreshAllAndScheduleNext(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(
                ComponentName(context, WaqtWidgetProvider::class.java)
            )
            if (ids.isEmpty()) {
                cancelScheduledRefresh(context)
                return
            }
            for (id in ids) {
                updateWidget(context, manager, id)
            }
            scheduleNextBoundary(context)
        }

        private fun resolveSnapshot(
            context: Context
        ): Map<String, String> {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val nowMs = System.currentTimeMillis()
            val rawSchedule = prefs.getString("scheduleJson", null)

            if (!rawSchedule.isNullOrEmpty()) {
                try {
                    val arr = JSONArray(rawSchedule)
                    var activeIdx = -1
                    for (i in 0 until arr.length()) {
                        val obj = arr.getJSONObject(i)
                        val atMs = obj.optLong("atMillis", Long.MAX_VALUE)
                        if (atMs <= nowMs) {
                            activeIdx = i
                        } else {
                            break
                        }
                    }
                    if (activeIdx >= 0) {
                        val obj = arr.getJSONObject(activeIdx)
                        return mapOf(
                            "label" to obj.optString("label", "CURRENT WAQT"),
                            "prayer" to obj.optString("prayer", "Waqt"),
                            "time" to obj.optString("time", ""),
                            "jamat" to obj.optString("jamat", ""),
                            "nextLine" to obj.optString("nextLine", "")
                        )
                    }
                } catch (_: Exception) {
                }
            }

            return mapOf(
                "label" to (prefs.getString("label", "CURRENT WAQT") ?: "CURRENT WAQT"),
                "prayer" to (prefs.getString("prayer", "Waqt") ?: "Waqt"),
                "time" to (prefs.getString("time", "Tap to open") ?: "Tap to open"),
                "jamat" to (prefs.getString("jamat", "") ?: ""),
                "nextLine" to (prefs.getString("nextLine", "") ?: "")
            )
        }

        private fun scheduleNextBoundary(context: Context) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val rawSchedule = prefs.getString("scheduleJson", null) ?: return
            val nowMs = System.currentTimeMillis()
            var nextMs = -1L
            try {
                val arr = JSONArray(rawSchedule)
                for (i in 0 until arr.length()) {
                    val atMs = arr.getJSONObject(i).optLong("atMillis", -1L)
                    if (atMs > nowMs + 1000L) {
                        nextMs = atMs
                        break
                    }
                }
            } catch (_: Exception) {
                return
            }
            if (nextMs <= 0L) return

            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val pendingIntent = refreshPendingIntent(context)
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    if (alarmManager.canScheduleExactAlarms()) {
                        alarmManager.setExactAndAllowWhileIdle(
                            AlarmManager.RTC_WAKEUP,
                            nextMs,
                            pendingIntent
                        )
                    } else {
                        alarmManager.setAndAllowWhileIdle(
                            AlarmManager.RTC_WAKEUP,
                            nextMs,
                            pendingIntent
                        )
                    }
                } else {
                    alarmManager.setExactAndAllowWhileIdle(
                        AlarmManager.RTC_WAKEUP,
                        nextMs,
                        pendingIntent
                    )
                }
            } catch (_: SecurityException) {
                alarmManager.setAndAllowWhileIdle(
                    AlarmManager.RTC_WAKEUP,
                    nextMs,
                    pendingIntent
                )
            }
        }

        private fun cancelScheduledRefresh(context: Context) {
            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            alarmManager.cancel(refreshPendingIntent(context))
        }

        private fun refreshPendingIntent(context: Context): PendingIntent {
            val intent = Intent(context, WaqtWidgetProvider::class.java).apply {
                action = ACTION_REFRESH
            }
            return PendingIntent.getBroadcast(
                context,
                ALARM_REQ_CODE,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        }

        fun updateWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val snap = resolveSnapshot(context)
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

            views.setTextViewText(R.id.widget_label, snap["label"])
            views.setTextViewText(
                R.id.widget_location,
                prefs.getString("location", "Dhaka")
            )
            views.setTextViewText(R.id.widget_prayer, snap["prayer"])
            views.setTextViewText(R.id.widget_time, snap["time"])
            views.setTextViewText(R.id.widget_jamat, snap["jamat"])
            views.setTextViewText(R.id.widget_next, snap["nextLine"])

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
