package com.expensetracker.kharcha

import android.content.Intent
import android.os.Bundle
import android.provider.Settings
import androidx.activity.enableEdgeToEdge
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// FragmentActivity: required by local_auth for the fingerprint / face prompt.
class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // Edge to edge on every Android version, as Android 15 does by
        // default; Flutter pads the screens for the system bars.
        enableEdgeToEdge()
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Kharcha's page in the phone's notification settings, for when
        // Android no longer shows its permission dialog (refused twice).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kharcha/settings")
            .setMethodCallHandler { call, result ->
                if (call.method == "notifications") {
                    startActivity(
                        Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                            .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                    )
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }
}
