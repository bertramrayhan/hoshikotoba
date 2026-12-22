package com.example.hoshikotoba

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.widget.RemoteViews
import java.io.File
import org.json.JSONObject
import kotlin.random.Random
import android.view.View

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
        val word = words.getJSONObject(Random.nextInt(words.length()))
        
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_hoshikotoba)

            val text = word.getString("word")
            val meaning = word.getString("meaning")
            val chapter = word.getInt("chapter")
            val isTarget = word.getBoolean("is_target")

            views.setTextViewText(R.id.widget_word, text)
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