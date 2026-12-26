package com.boris.pora

import android.content.Context
import android.content.SharedPreferences
import es.antonborri.home_widget.HomeWidgetPlugin
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * «Куплено» вне приложения. Очередь разбирает Dart (`PendingBoughtQueue`):
 * id через `\n`, тот же формат у `PendingBought.swift`.
 */
object PendingBought {
    const val KEY = "pora_pending_bought"

    fun add(prefs: SharedPreferences, itemId: String) {
        val ids = prefs.getString(KEY, null).orEmpty().split("\n").filter { it.isNotEmpty() }
        if (itemId in ids) return
        prefs.edit().putString(KEY, (ids + itemId).joinToString("\n")).apply()
    }
}

/** Говорит открытому приложению, что в [PendingBought] что-то появилось. */
class PendingBoughtNotifier(context: Context, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "pora/pending_bought")
    private val prefs = HomeWidgetPlugin.getData(context)

    // SharedPreferences держит слушателя слабой ссылкой — нужно поле.
    private val listener = SharedPreferences.OnSharedPreferenceChangeListener { prefs, key ->
        if (key == PendingBought.KEY && !prefs.getString(key, null).isNullOrEmpty()) {
            channel.invokeMethod("changed", null)
        }
    }

    init {
        prefs.registerOnSharedPreferenceChangeListener(listener)
    }

    fun dispose() = prefs.unregisterOnSharedPreferenceChangeListener(listener)
}
