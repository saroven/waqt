package com.waqt.app.waqt

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.waqt.app/widget"
        ).setMethodCallHandler { call, result ->
            if (call.method == "updateWidget") {
                val raw = call.arguments as? Map<*, *> ?: emptyMap<String, Any>()
                val stringMap = raw.entries.associate { (k, v) ->
                    k.toString() to (v?.toString() ?: "")
                }
                WaqtWidgetProvider.saveAndRefresh(this, stringMap)
                result.success(true)
            } else {
                result.notImplemented()
            }
        }
    }
}
