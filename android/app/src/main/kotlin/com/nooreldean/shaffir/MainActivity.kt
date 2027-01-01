package com.nooreldean.shaffir

import android.content.Context
import android.content.Intent
import android.provider.Settings
import android.view.inputmethod.InputMethodManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.nooreldean.shaffir/ime"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isKeyboardEnabled" -> result.success(isShaffirEnabled())
                    "isKeyboardSelected" -> result.success(isShaffirSelected())
                    "openInputMethodSettings" -> {
                        val intent = Intent(Settings.ACTION_INPUT_METHOD_SETTINGS).apply {
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                        startActivity(intent)
                        result.success(null)
                    }
                    "showInputMethodPicker" -> {
                        val imm = getSystemService(Context.INPUT_METHOD_SERVICE) as InputMethodManager
                        imm.showInputMethodPicker()
                        result.success(null)
                    }
                    "getSettings" -> {
                        result.success(ShaffirPrefs.getAll(this))
                    }
                    "saveSettings" -> {
                        ShaffirPrefs.saveAll(
                            context = this,
                            theme = call.argument<String>(ShaffirPrefs.KEY_THEME),
                            height = call.argument<String>(ShaffirPrefs.KEY_HEIGHT),
                            haptic = call.argument<Boolean>(ShaffirPrefs.KEY_HAPTIC),
                            sound = call.argument<Boolean>(ShaffirPrefs.KEY_SOUND),
                            showHints = call.argument<Boolean>(ShaffirPrefs.KEY_SHOW_HINTS),
                        )
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun isShaffirEnabled(): Boolean {
        val imm = getSystemService(Context.INPUT_METHOD_SERVICE) as InputMethodManager
        return imm.enabledInputMethodList.any { it.packageName == packageName }
    }

    private fun isShaffirSelected(): Boolean {
        val current = Settings.Secure.getString(
            contentResolver,
            Settings.Secure.DEFAULT_INPUT_METHOD
        ) ?: return false
        return current.startsWith("$packageName/")
    }
}
