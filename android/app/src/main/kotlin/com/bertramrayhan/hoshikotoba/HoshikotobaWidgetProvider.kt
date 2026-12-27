package com.bertramrayhan.hoshikotoba

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.view.View
import android.widget.RemoteViews
import java.io.File
import kotlin.random.Random
import org.json.JSONObject
import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Intent
import android.os.Build
import android.os.SystemClock

class HoshikotobaWidgetProvider : AppWidgetProvider() {
    companion object {
        private const val INTERVAL_MINUTES = 10L
        private const val BACKUP_DELAY_MINUTES = 2L
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        val file = File(context.dataDir, "app_flutter/hoshikotoba.json")
        if (!file.exists()) return
        val words = JSONObject(file.readText()).getJSONArray("words")
        if (words.length() == 0) return

        val prefs = context.getSharedPreferences("hoshikotoba_widget", Context.MODE_PRIVATE)
        val shownIds = HashSet(prefs.getStringSet("shown_ids", emptySet()) ?: emptySet())

        var candidates = (0 until words.length())
            .map { words.getJSONObject(it) }
            .filter { it.getInt("id").toString() !in shownIds }

        if (candidates.isEmpty()) {
            shownIds.clear()
            candidates = (0 until words.length()).map { words.getJSONObject(it) }
        }

        val word = candidates[Random.nextInt(candidates.size)]
        shownIds.add(word.getInt("id").toString())
        prefs.edit().putStringSet("shown_ids", shownIds).apply()

        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_hoshikotoba)

            val kanji = if (word.isNull("kanji")) "" else word.getString("kanji")
            val text = word.getString("word")
            val meaning = word.getString("meaning")
            val chapter = word.getInt("chapter")
            val isTarget = word.getBoolean("is_target")

            if (kanji.isNotEmpty()) {
                views.setTextViewText(R.id.widget_title, kanji)
                views.setTextViewText(R.id.widget_kana, text)
            } else {
                views.setTextViewText(R.id.widget_title, text)
                views.setViewVisibility(R.id.widget_kana, View.GONE)
            }
            views.setTextViewText(R.id.widget_meaning, meaning)
            views.setTextViewText(R.id.widget_chapter, "BAB $chapter")
            views.setViewVisibility(
                R.id.widget_target_dot,
                if (isTarget) View.VISIBLE else View.GONE
            )
            views.setChronometer(
                R.id.widget_timer,
                SystemClock.elapsedRealtime() + INTERVAL_MINUTES * 60 * 1000,
                null,
                true
            )

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
        scheduleNextUpdate(context, appWidgetIds)
    }

    private fun createUpdatePendingIntent(
        context: Context,
        appWidgetIds: IntArray,
        requestCode: Int
    ): PendingIntent {
        val intent = Intent(context, HoshikotobaWidgetProvider::class.java).apply {
            action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
            putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, appWidgetIds)
        }

        return PendingIntent.getBroadcast(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    private fun scheduleNextUpdate(context: Context, appWidgetIds: IntArray) {
        val alarmManager =
            context.getSystemService(Context.ALARM_SERVICE) as AlarmManager

        val now = System.currentTimeMillis()
        val triggerAt = now + INTERVAL_MINUTES * 60 * 1000
        val pendingIntent = createUpdatePendingIntent(context, appWidgetIds, 0)

        if (
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
            alarmManager.canScheduleExactAlarms()
        ) {
            val showIntent = PendingIntent.getActivity(
                context,
                1,
                Intent(context, MainActivity::class.java),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            alarmManager.setAlarmClock(
                AlarmManager.AlarmClockInfo(triggerAt, showIntent),
                pendingIntent
            )
        } else {
            alarmManager.setAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP,
                triggerAt,
                pendingIntent
            )
        }

        val backupTriggerAt =
            now + (INTERVAL_MINUTES + BACKUP_DELAY_MINUTES) * 60 * 1000

        alarmManager.setAndAllowWhileIdle(
            AlarmManager.RTC_WAKEUP,
            backupTriggerAt,
            createUpdatePendingIntent(context, appWidgetIds, 2)
        )
    }
}