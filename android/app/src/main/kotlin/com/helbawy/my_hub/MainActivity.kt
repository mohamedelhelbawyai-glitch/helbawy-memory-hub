package com.helbawy.my_hub

import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

private const val PRIVACY_CHANNEL = "com.helbawy.my_hub/privacy"

// A FragmentActivity is required by the biometric prompt.
class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, PRIVACY_CHANNEL)
            .setMethodCallHandler { call, result ->
                val isHidden = call.arguments as? Boolean
                if (call.method == "setPreviewHidden" && isHidden != null) {
                    setPreviewHidden(isHidden)
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }

    // FLAG_SECURE blanks the recent-apps preview and also blocks screenshots.
    private fun setPreviewHidden(isHidden: Boolean) {
        if (isHidden) {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        } else {
            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
    }
}
