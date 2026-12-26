package com.boris.pora

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterFragmentActivity() {
    private var pendingBought: PendingBoughtNotifier? = null
    private var sounds: InterfaceSounds? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        pendingBought = PendingBoughtNotifier(this, flutterEngine.dartExecutor.binaryMessenger)
        sounds = InterfaceSounds(this, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        pendingBought?.dispose()
        pendingBought = null
        sounds?.dispose()
        sounds = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
