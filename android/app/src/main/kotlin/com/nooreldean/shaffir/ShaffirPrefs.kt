package com.nooreldean.shaffir

import android.content.Context
import android.content.SharedPreferences

/**
 * Shared settings store between Flutter UI and ShaffirImeService.
 */
object ShaffirPrefs {
    private const val PREFS_NAME = "shaffir_keyboard_prefs"

    const val KEY_THEME = "theme" // gboard_dark | amoled | gboard_light | black_gold
    const val KEY_HEIGHT = "height" // small | medium | large
    const val KEY_HAPTIC = "haptic"
    const val KEY_SOUND = "sound"
    const val KEY_SHOW_HINTS = "show_hints"

    private fun prefs(context: Context): SharedPreferences =
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    fun getTheme(context: Context): String =
        prefs(context).getString(KEY_THEME, "gboard_dark") ?: "gboard_dark"

    fun getHeight(context: Context): String =
        prefs(context).getString(KEY_HEIGHT, "medium") ?: "medium"

    fun isHapticEnabled(context: Context): Boolean =
        prefs(context).getBoolean(KEY_HAPTIC, true)

    fun isSoundEnabled(context: Context): Boolean =
        prefs(context).getBoolean(KEY_SOUND, false)

    fun isShowHintsEnabled(context: Context): Boolean =
        prefs(context).getBoolean(KEY_SHOW_HINTS, true)

    fun getAll(context: Context): Map<String, Any> = mapOf(
        KEY_THEME to getTheme(context),
        KEY_HEIGHT to getHeight(context),
        KEY_HAPTIC to isHapticEnabled(context),
        KEY_SOUND to isSoundEnabled(context),
        KEY_SHOW_HINTS to isShowHintsEnabled(context),
    )

    fun saveAll(
        context: Context,
        theme: String?,
        height: String?,
        haptic: Boolean?,
        sound: Boolean?,
        showHints: Boolean?,
    ) {
        val editor = prefs(context).edit()
        if (theme != null) editor.putString(KEY_THEME, theme)
        if (height != null) editor.putString(KEY_HEIGHT, height)
        if (haptic != null) editor.putBoolean(KEY_HAPTIC, haptic)
        if (sound != null) editor.putBoolean(KEY_SOUND, sound)
        if (showHints != null) editor.putBoolean(KEY_SHOW_HINTS, showHints)
        editor.apply()
    }
}
