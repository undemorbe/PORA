package com.boris.pora

import android.os.Bundle
import android.view.WindowManager
import androidx.activity.enableEdgeToEdge
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private var pendingBought: PendingBoughtNotifier? = null
    private var sounds: InterfaceSounds? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        enableEdgeToEdge()
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        pendingBought = PendingBoughtNotifier(this, flutterEngine.dartExecutor.binaryMessenger)
        sounds = InterfaceSounds(this, flutterEngine.dartExecutor.binaryMessenger)
        // `KeepScreenOn` в Dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "pora/screen")
            .setMethodCallHandler { call, result ->
                val on = call.arguments as? Boolean
                if (call.method != "keepOn" || on == null) {
                    result.notImplemented()
                } else {
                    keepScreenOn(on)
                    result.success(null)
                }
            }
    }

    private fun keepScreenOn(on: Boolean) {
        val flag = WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
        if (on) window.addFlags(flag) else window.clearFlags(flag)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        pendingBought?.dispose()
        pendingBought = null
        sounds?.dispose()
        sounds = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
