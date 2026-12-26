package com.bertramrayhan.hoshikotoba

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.view.View
import android.widget.RemoteViews
import java.io.File
import kotlin.random.Random
import org.json.JSONObject

class HoshikotobaWidgetProvider : AppWidgetProvider() {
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
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}