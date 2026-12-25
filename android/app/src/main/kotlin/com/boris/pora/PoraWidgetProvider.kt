package com.boris.pora

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray
import org.json.JSONObject

/**
 * Home-screen widget. Данные и все строки (уже локализованные) пишет Dart —
 * `HomeWidgetService`, ключ `pora_widget`:
 * `{"empty", "lists": [{"id", "name", "left", "products": [{"id", "name"}]}]}`.
 */
class PoraWidgetProvider : HomeWidgetProvider() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != ACTION_CHECK) return super.onReceive(context, intent)
        val itemId = intent.data?.lastPathSegment ?: return
        val prefs = HomeWidgetPlugin.getData(context)
        PendingBought.add(prefs, itemId)
        prefs.edit().putString(KEY, removeProduct(read(prefs), itemId).toString()).apply()

        val manager = AppWidgetManager.getInstance(context)
        val ids = manager.getAppWidgetIds(ComponentName(context, PoraWidgetProvider::class.java))
        onUpdate(context, manager, ids, prefs)
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val data = read(widgetData)
        appWidgetIds.forEach { id ->
            // MAX_HEIGHT — высота в портретной ориентации; 0, если лаунчер молчит.
            val height = appWidgetManager.getAppWidgetOptions(id)
                .getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT)
                .takeIf { it > 0 } ?: DEFAULT_HEIGHT
            appWidgetManager.updateAppWidget(id, render(context, data, height - PADDING))
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) = onUpdate(
        context, appWidgetManager, intArrayOf(appWidgetId), HomeWidgetPlugin.getData(context),
    )

    private fun read(prefs: SharedPreferences): JSONObject = try {
        JSONObject(prefs.getString(KEY, null) ?: "{}")
    } catch (_: Exception) {
        JSONObject()
    }

    /** Убирает отмеченный товар, не дожидаясь приложения. */
    private fun removeProduct(data: JSONObject, itemId: String): JSONObject {
        for (list in data.optJSONArray("lists").objects()) {
            val products = list.optJSONArray("products") ?: continue
            val index = products.objects().indexOfFirst { it.optString("id") == itemId }
            if (index < 0) continue
            products.remove(index)
            list.put("left", maxOf(list.optInt("left") - 1, 0))
        }
        return data
    }

    private fun render(context: Context, data: JSONObject, height: Int): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.pora_widget)
        val all = data.optJSONArray("lists").objects()

        views.setTextViewText(R.id.widget_empty_text, data.optString("empty"))
        views.setViewVisibility(R.id.widget_empty, if (all.isEmpty()) View.VISIBLE else View.GONE)
        views.setOnClickPendingIntent(android.R.id.background, open(context, "pora://widget"))

        views.removeAllViews(R.id.widget_rows)
        // Списков столько, чтобы под каждым поместился хотя бы один товар.
        val lists = all.take(maxOf(height / (HEADER + ITEM), 1))
        var free = height
        lists.forEachIndexed { i, list ->
            val share = free / (lists.size - i)
            val products = list.optJSONArray("products").objects()
                .take(maxOf((share - HEADER) / ITEM, 0))
            views.addView(R.id.widget_rows, header(context, list))
            products.forEach { views.addView(R.id.widget_rows, item(context, it)) }
            free -= HEADER + products.size * ITEM
        }
        return views
    }

    private fun header(context: Context, list: JSONObject): RemoteViews {
        val left = list.optInt("left")
        return RemoteViews(context.packageName, R.layout.pora_widget_list).apply {
            setTextViewText(R.id.widget_list_name, list.optString("name"))
            setTextViewText(R.id.widget_list_left, if (left > 0) "$left" else "")
            val id = Uri.encode(list.optString("id"))
            setOnClickPendingIntent(R.id.widget_list, open(context, "pora://widget?list-id=$id"))
        }
    }

    private fun item(context: Context, product: JSONObject) =
        RemoteViews(context.packageName, R.layout.pora_widget_item).apply {
            setTextViewText(R.id.widget_item_name, product.optString("name"))
            setOnClickPendingIntent(R.id.widget_item, check(context, product.optString("id")))
        }

    private fun open(context: Context, uri: String) =
        HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, Uri.parse(uri))

    /** id — в data, а не в extra: иначе PendingIntent разных товаров совпадут. */
    private fun check(context: Context, itemId: String) = PendingIntent.getBroadcast(
        context,
        0,
        Intent(context, PoraWidgetProvider::class.java)
            .setAction(ACTION_CHECK)
            .setData(Uri.parse("pora://check/${Uri.encode(itemId)}")),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    private fun JSONArray?.objects(): List<JSONObject> =
        if (this == null) emptyList() else (0 until length()).mapNotNull { optJSONObject(it) }

    private companion object {
        const val KEY = "pora_widget"
        const val ACTION_CHECK = "com.boris.pora.WIDGET_CHECK"

        // dp, как в layout'ах pora_widget*.xml.
        const val HEADER = 32
        const val ITEM = 36
        const val PADDING = 20
        const val DEFAULT_HEIGHT = 110
    }
}
