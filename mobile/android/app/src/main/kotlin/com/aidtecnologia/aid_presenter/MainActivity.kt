package com.aidtecnologia.aid_presenter

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler {
            call, result ->
            when (call.method) {
                "startLocalServer" -> {
                    startForegroundService(Intent(this, LocalServerService::class.java))
                    result.success(null)
                }
                "stopLocalServer" -> {
                    stopService(Intent(this, LocalServerService::class.java))
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private companion object {
        const val CHANNEL = "com.aidtecnologia.aid_presenter/lifecycle"
    }
}
