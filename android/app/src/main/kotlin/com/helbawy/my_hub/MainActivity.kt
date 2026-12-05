package com.helbawy.my_hub

import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException

private const val PRIVACY_CHANNEL = "com.helbawy.my_hub/privacy"
private const val DEVICE_CHANNEL = "com.helbawy.my_hub/device"
private const val INSTALL_MARKER = "install_marker"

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
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, DEVICE_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasInstallMarker" -> result.success(installMarker().exists())
                    "createInstallMarker" -> createInstallMarker(result)
                    else -> result.notImplemented()
                }
            }
    }

    // Backups never carry this directory, so the marker proves the data was not restored.
    private fun installMarker() = File(noBackupFilesDir, INSTALL_MARKER)

    private fun createInstallMarker(result: MethodChannel.Result) {
        try {
            installMarker().createNewFile()
            result.success(null)
        } catch (error: IOException) {
            result.error("install_marker", error.message, null)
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
