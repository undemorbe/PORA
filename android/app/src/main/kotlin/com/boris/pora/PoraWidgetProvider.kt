package com.boris.pora

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONObject

/**
 * Home-screen widget. Данные и все строки (уже локализованные) пишет Dart —
 * `HomeWidgetService`, ключ `pora_widget`:
 * `{"empty": "...", "lists": [{"id", "name", "items"}]}`.
 */
class PoraWidgetProvider : HomeWidgetProvider() {
    private data class Row(val root: Int, val name: Int, val items: Int)

    private val rows = listOf(
        Row(R.id.widget_row_1, R.id.widget_row_1_name, R.id.widget_row_1_items),
        Row(R.id.widget_row_2, R.id.widget_row_2_name, R.id.widget_row_2_items),
        Row(R.id.widget_row_3, R.id.widget_row_3_name, R.id.widget_row_3_items),
        Row(R.id.widget_row_4, R.id.widget_row_4_name, R.id.widget_row_4_items),
    )

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val data = try {
            JSONObject(widgetData.getString("pora_widget", null) ?: "{}")
        } catch (_: Exception) {
            JSONObject()
        }
        appWidgetIds.forEach { appWidgetManager.updateAppWidget(it, render(context, data)) }
    }

    private fun render(context: Context, data: JSONObject): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.pora_widget)
        val lists = data.optJSONArray("lists")
        val count = lists?.length() ?: 0

        views.setTextViewText(R.id.widget_empty, data.optString("empty"))
        views.setViewVisibility(R.id.widget_empty, if (count == 0) View.VISIBLE else View.GONE)
        views.setOnClickPendingIntent(android.R.id.background, open(context, "pora://widget"))

        rows.forEachIndexed { i, row ->
            val list = if (i < count) lists?.optJSONObject(i) else null
            views.setViewVisibility(row.root, if (list == null) View.GONE else View.VISIBLE)
            if (list == null) return@forEachIndexed
            val items = list.optString("items")
            views.setTextViewText(row.name, list.optString("name"))
            views.setTextViewText(row.items, items)
            views.setViewVisibility(row.items, if (items.isEmpty()) View.GONE else View.VISIBLE)
            val id = Uri.encode(list.optString("id"))
            views.setOnClickPendingIntent(row.root, open(context, "pora://widget?list-id=$id"))
        }
        return views
    }

    private fun open(context: Context, uri: String) =
        HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, Uri.parse(uri))
}
