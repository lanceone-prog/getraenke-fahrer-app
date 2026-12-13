package com.example.getraenke_zustellung

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.content.ActivityNotFoundException

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "getraenke_zustellung/whatsapp")
            .setMethodCallHandler { call, result ->
                if (call.method != "open") {
                    result.notImplemented()
                } else {
                    val intent = listOf("com.whatsapp", "com.whatsapp.w4b")
                        .firstNotNullOfOrNull { packageManager.getLaunchIntentForPackage(it) }
                    if (intent == null) {
                        result.success(false)
                    } else {
                        try {
                            startActivity(intent)
                            result.success(true)
                        } catch (error: ActivityNotFoundException) {
                            result.error("launch_failed", error.message, null)
                        } catch (error: SecurityException) {
                            result.error("launch_failed", error.message, null)
                        }
                    }
                }
            }
    }
}
