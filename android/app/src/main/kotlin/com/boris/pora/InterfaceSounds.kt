package com.boris.pora

import android.content.Context
import android.media.AudioAttributes
import android.media.SoundPool
import io.flutter.FlutterInjector
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.IOException

/**
 * Звуки интерфейса из Flutter-ассетов (`NativeSoundPlayer` в Dart).
 * SONIFICATION: молчат в беззвучном режиме и не прерывают музыку.
 */
class InterfaceSounds(private val context: Context, messenger: BinaryMessenger) :
    MethodChannel.MethodCallHandler {
    private val channel = MethodChannel(messenger, "pora/sounds")
    private val pool = SoundPool.Builder()
        .setMaxStreams(3)
        .setAudioAttributes(
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()
        )
        .build()
    private val ids = mutableMapOf<String, Int>()

    init {
        // Первый раз звук играет, как только загрузится.
        pool.setOnLoadCompleteListener { _, id, status -> if (status == 0) play(id) }
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val asset = call.arguments as? String
        if (call.method != "play" || asset == null) return result.notImplemented()
        try {
            val id = ids[asset]
            if (id == null) ids[asset] = load(asset) else play(id)
            result.success(null)
        } catch (e: IOException) {
            result.error("sound", e.message, asset)
        }
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        pool.release()
    }

    private fun load(asset: String): Int {
        val key = FlutterInjector.instance().flutterLoader().getLookupKeyForAsset(asset)
        return context.assets.openFd(key).use { pool.load(it, 1) }
    }

    private fun play(id: Int) {
        pool.play(id, 1f, 1f, 1, 0, 1f)
    }
}
