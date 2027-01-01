package com.nooreldean.shaffir

import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.content.res.ColorStateList
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.graphics.drawable.StateListDrawable
import android.inputmethodservice.InputMethodService
import android.media.AudioManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.text.TextUtils
import android.util.TypedValue
import android.view.Gravity
import android.view.HapticFeedbackConstants
import android.view.KeyEvent
import android.view.MotionEvent
import android.view.View
import android.view.ViewGroup
import android.view.WindowInsets
import android.view.inputmethod.EditorInfo
import android.view.inputmethod.InputMethodManager
import android.widget.FrameLayout
import android.widget.GridLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import android.widget.Toast
import androidx.core.content.ContextCompat

/**
 * Native Gboard-style InputMethodService for "شفر" (Shaffir).
 *
 * Features:
 * - Authentic Vector icons (backspace, enter, send, search, done, next, globe, settings, emoji, shift).
 * - 4 themes: Gboard Dark, AMOLED Pure Black, Gboard Light, Black & Gold.
 * - Configurable height (small / medium / large), haptic feedback, sound effects, and cipher key hints.
 * - Auto-Detect quick transform button (encode Arabic OR decode Shaffir automatically).
 * - Built-in quick Emoji picker panel.
 */
class ShaffirImeService : InputMethodService() {

    private enum class KeyboardMode { CIPHER, ARABIC, ENGLISH }

    private data class KbTheme(
        val bg: Int,
        val key: Int,
        val keyPressed: Int,
        val keyStroke: Int,
        val keyFunc: Int,
        val keyFuncPressed: Int,
        val enter: Int,
        val enterPressed: Int,
        val enterIcon: Int,
        val accent: Int,
        val accentBg: Int,
        val text: Int,
        val textMuted: Int,
        val previewBg: Int,
    )

    private var mode: KeyboardMode = KeyboardMode.CIPHER
    private var previousLetterMode: KeyboardMode = KeyboardMode.CIPHER
    private var isSymbols: Boolean = false
    private var isEmoji: Boolean = false
    private var isShifted: Boolean = false
    private var isCapsLock: Boolean = false
    private var lastShiftTapMs: Long = 0L

    // Loaded from ShaffirPrefs
    private var themeKey: String = "gboard_dark"
    private var heightKey: String = "medium"
    private var hapticEnabled: Boolean = true
    private var soundEnabled: Boolean = false
    private var showCipherHints: Boolean = true

    private lateinit var theme: KbTheme
    private lateinit var audioManager: AudioManager

    private lateinit var rootContainer: LinearLayout
    private lateinit var toolbarContainer: LinearLayout
    private lateinit var previewContainer: LinearLayout
    private lateinit var previewBadgeView: TextView
    private lateinit var previewTextView: TextView
    private lateinit var previewInsertBtn: TextView
    private lateinit var keysContainer: LinearLayout

    private var previewValue: String = ""
    private var imeAction: Int = EditorInfo.IME_ACTION_NONE

    private val handler = Handler(Looper.getMainLooper())
    private var repeatDeleteRunnable: Runnable? = null

    // Exact Arabic Gboard rows (L -> R visual order)
    private val arRow1 = listOf("ض", "ص", "ث", "ق", "ف", "غ", "ع", "ه", "خ", "ح", "ج")
    private val arRow2 = listOf("ش", "س", "ي", "ب", "ل", "ا", "ت", "ن", "م", "ك", "ط")
    private val arRow3 = listOf("ذ", "ء", "ؤ", "ر", "ى", "ة", "و", "ز", "ظ", "د")
    private val arHints = listOf("١", "٢", "٣", "٤", "٥", "٦", "٧", "٨", "٩", "٠", "")

    private val enRow1 = listOf("q", "w", "e", "r", "t", "y", "u", "i", "o", "p")
    private val enRow2 = listOf("a", "s", "d", "f", "g", "h", "j", "k", "l")
    private val enRow3 = listOf("z", "x", "c", "v", "b", "n", "m")
    private val enHints = listOf("1", "2", "3", "4", "5", "6", "7", "8", "9", "0")

    private val symRow1 = listOf("1", "2", "3", "4", "5", "6", "7", "8", "9", "0")
    private val symRow2 = listOf("@", "#", "£", "_", "&", "-", "+", "(", ")", "/")
    private val symRow3 = listOf("*", "\"", "'", ":", ";", "!", "?", "[", "]")

    private val quickEmojis = listOf(
        "😀", "😂", "🤣", "😊", "😍", "😘", "😎", "🤩",
        "😅", "😢", "😭", "😤", "😡", "🤔", "🤫", "🙄",
        "👍", "👎", "👌", "✌️", "🙏", "👏", "🤝", "💪",
        "❤️", "🤍", "💙", "🔥", "✨", "⭐", "💯", "🎉",
        "🌙", "☕", "🌹", "🔒", "🔑", "👀", "⚡", "🚀",
        "😇", "🤗", "😴", "🥳", "🤯", "🫡", "🫶", "💔",
    )

    override fun onCreate() {
        super.onCreate()
        audioManager = getSystemService(Context.AUDIO_SERVICE) as AudioManager
        loadSettings()
    }

    private fun loadSettings() {
        themeKey = ShaffirPrefs.getTheme(this)
        heightKey = ShaffirPrefs.getHeight(this)
        hapticEnabled = ShaffirPrefs.isHapticEnabled(this)
        soundEnabled = ShaffirPrefs.isSoundEnabled(this)
        showCipherHints = ShaffirPrefs.isShowHintsEnabled(this)
        theme = resolveTheme(themeKey)
    }

    private fun resolveTheme(key: String): KbTheme = when (key) {
        "amoled" -> KbTheme(
            bg = Color.parseColor("#000000"),
            key = Color.parseColor("#181A1F"),
            keyPressed = Color.parseColor("#2B3038"),
            keyStroke = Color.parseColor("#242830"),
            keyFunc = Color.parseColor("#111317"),
            keyFuncPressed = Color.parseColor("#242830"),
            enter = Color.parseColor("#254266"),
            enterPressed = Color.parseColor("#355B8A"),
            enterIcon = Color.parseColor("#E8EAED"),
            accent = Color.parseColor("#8AB4F8"),
            accentBg = Color.parseColor("#1B2C42"),
            text = Color.parseColor("#F1F3F4"),
            textMuted = Color.parseColor("#80868B"),
            previewBg = Color.parseColor("#15181E"),
        )
        "gboard_light" -> KbTheme(
            bg = Color.parseColor("#ECEFF1"),
            key = Color.parseColor("#FFFFFF"),
            keyPressed = Color.parseColor("#DDE3EA"),
            keyStroke = Color.parseColor("#D5DCE4"),
            keyFunc = Color.parseColor("#CFD8E3"),
            keyFuncPressed = Color.parseColor("#BBC7D6"),
            enter = Color.parseColor("#1A73E8"),
            enterPressed = Color.parseColor("#1557B0"),
            enterIcon = Color.parseColor("#FFFFFF"),
            accent = Color.parseColor("#1A73E8"),
            accentBg = Color.parseColor("#D2E3FC"),
            text = Color.parseColor("#202124"),
            textMuted = Color.parseColor("#5F6368"),
            previewBg = Color.parseColor("#FFFFFF"),
        )
        "black_gold" -> KbTheme(
            bg = Color.parseColor("#0B0B0D"),
            key = Color.parseColor("#16161A"),
            keyPressed = Color.parseColor("#2A2618"),
            keyStroke = Color.parseColor("#C9A227"),
            keyFunc = Color.parseColor("#121216"),
            keyFuncPressed = Color.parseColor("#2A2618"),
            enter = Color.parseColor("#D4AF37"),
            enterPressed = Color.parseColor("#F0C84A"),
            enterIcon = Color.parseColor("#0B0B0D"),
            accent = Color.parseColor("#F4D03F"),
            accentBg = Color.parseColor("#2D250E"),
            text = Color.parseColor("#F8F9FA"),
            textMuted = Color.parseColor("#C9B06B"),
            previewBg = Color.parseColor("#1A1710"),
        )
        else -> KbTheme( // gboard_dark (default)
            bg = Color.parseColor("#1F2227"),
            key = Color.parseColor("#383D44"),
            keyPressed = Color.parseColor("#4F5660"),
            keyStroke = Color.TRANSPARENT,
            keyFunc = Color.parseColor("#2B2F36"),
            keyFuncPressed = Color.parseColor("#3F454F"),
            enter = Color.parseColor("#324861"),
            enterPressed = Color.parseColor("#446385"),
            enterIcon = Color.parseColor("#E8EAED"),
            accent = Color.parseColor("#8AB4F8"),
            accentBg = Color.parseColor("#283A52"),
            text = Color.parseColor("#E8EAED"),
            textMuted = Color.parseColor("#9AA0A6"),
            previewBg = Color.parseColor("#262B33"),
        )
    }

    private fun rowHeightDp(): Int = when (heightKey) {
        "small" -> 44
        "large" -> 58
        else -> 51
    }

    private fun bottomRowHeightDp(): Int = when (heightKey) {
        "small" -> 44
        "large" -> 54
        else -> 49
    }

    override fun onCreateInputView(): View {
        loadSettings()
        rootContainer = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setBackgroundColor(theme.bg)
            layoutDirection = View.LAYOUT_DIRECTION_LTR
            layoutParams = ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
            setPadding(dp(3), dp(5), dp(3), dp(14) + getFallbackNavBarHeight())
        }

        // Handle edge-to-edge navigation bar inset on modern Android versions
        rootContainer.setOnApplyWindowInsetsListener { v, insets ->
            val bottomInset = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                insets.getInsets(
                    WindowInsets.Type.navigationBars() or WindowInsets.Type.tappableElement()
                ).bottom
            } else {
                @Suppress("DEPRECATION")
                insets.systemWindowInsetBottom
            }
            val effectiveBottom = if (bottomInset > 0) bottomInset else getFallbackNavBarHeight()
            v.setPadding(dp(3), dp(5), dp(3), dp(14) + effectiveBottom)
            insets
        }
        rootContainer.post { rootContainer.requestApplyInsets() }

        // Gboard-style top toolbar
        toolbarContainer = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                dp(42)
            ).apply {
                bottomMargin = dp(4)
            }
            setPadding(dp(4), 0, dp(4), 0)
        }
        rootContainer.addView(toolbarContainer)

        // Inline decode/encode preview banner
        previewContainer = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            visibility = View.GONE
            background = roundedDrawable(theme.previewBg, 10f, theme.keyStroke)
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                leftMargin = dp(4)
                rightMargin = dp(4)
                bottomMargin = dp(6)
            }
            setPadding(dp(10), dp(7), dp(6), dp(7))
        }
        previewBadgeView = TextView(this).apply {
            setTextColor(theme.accent)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 11f)
            typeface = Typeface.DEFAULT_BOLD
            background = roundedDrawable(theme.accentBg, 6f)
            setPadding(dp(6), dp(2), dp(6), dp(2))
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply { rightMargin = dp(8) }
        }
        previewTextView = TextView(this).apply {
            setTextColor(theme.text)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 15f)
            maxLines = 2
            ellipsize = TextUtils.TruncateAt.END
            textDirection = View.TEXT_DIRECTION_ANY_RTL
            layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
        }
        previewInsertBtn = TextView(this).apply {
            text = "إدراج"
            setTextColor(theme.accent)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 13f)
            typeface = Typeface.DEFAULT_BOLD
            background = keyStateDrawable(theme.accentBg, theme.enterPressed, 8f)
            setPadding(dp(10), dp(5), dp(10), dp(5))
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply { leftMargin = dp(6) }
            setOnClickListener {
                feedback(it)
                if (previewValue.isNotEmpty()) {
                    currentInputConnection?.commitText(previewValue, 1)
                }
                hidePreview()
            }
        }
        val previewCloseBtn = ImageView(this).apply {
            setImageDrawable(ContextCompat.getDrawable(this@ShaffirImeService, R.drawable.ic_kb_close))
            imageTintList = ColorStateList.valueOf(theme.textMuted)
            scaleType = ImageView.ScaleType.CENTER_INSIDE
            setPadding(dp(6), dp(6), dp(6), dp(6))
            layoutParams = LinearLayout.LayoutParams(dp(30), dp(30))
            setOnClickListener {
                feedback(it)
                hidePreview()
            }
        }
        previewContainer.addView(previewBadgeView)
        previewContainer.addView(previewTextView)
        previewContainer.addView(previewInsertBtn)
        previewContainer.addView(previewCloseBtn)
        rootContainer.addView(previewContainer)

        // Keyboard rows container
        keysContainer = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            )
        }
        rootContainer.addView(keysContainer)

        renderToolbar()
        renderKeys()
        return rootContainer
    }

    override fun onStartInputView(info: EditorInfo?, restarting: Boolean) {
        super.onStartInputView(info, restarting)
        imeAction = (info?.imeOptions ?: 0) and EditorInfo.IME_MASK_ACTION
        refreshFromPrefs()
    }

    override fun onWindowShown() {
        super.onWindowShown()
        refreshFromPrefs()
    }

    private fun refreshFromPrefs() {
        if (!::rootContainer.isInitialized) return
        loadSettings()
        rootContainer.setBackgroundColor(theme.bg)
        rootContainer.requestApplyInsets()
        previewContainer.background = roundedDrawable(theme.previewBg, 10f, theme.keyStroke)
        previewBadgeView.setTextColor(theme.accent)
        previewBadgeView.background = roundedDrawable(theme.accentBg, 6f)
        previewTextView.setTextColor(theme.text)
        previewInsertBtn.setTextColor(theme.accent)
        previewInsertBtn.background = keyStateDrawable(theme.accentBg, theme.enterPressed, 8f)
        renderToolbar()
        renderKeys()
    }

    private fun renderToolbar() {
        toolbarContainer.removeAllViews()

        // Mode switcher pills
        toolbarContainer.addView(makeModePill("شفرة", mode == KeyboardMode.CIPHER && !isEmoji) {
            mode = KeyboardMode.CIPHER
            isSymbols = false
            isEmoji = false
            renderToolbar()
            renderKeys()
        })
        toolbarContainer.addView(makeModePill("عربي", mode == KeyboardMode.ARABIC && !isEmoji) {
            mode = KeyboardMode.ARABIC
            isSymbols = false
            isEmoji = false
            renderToolbar()
            renderKeys()
        })
        toolbarContainer.addView(makeModePill("EN", mode == KeyboardMode.ENGLISH && !isEmoji) {
            mode = KeyboardMode.ENGLISH
            isSymbols = false
            isEmoji = false
            renderToolbar()
            renderKeys()
        })

        // Flexible spacer
        toolbarContainer.addView(View(this).apply {
            layoutParams = LinearLayout.LayoutParams(0, 1, 1f)
        })

        // Single smart Auto-Detect button (شفر ⇄ فك)
        val autoBtn = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            background = keyStateDrawable(theme.accentBg, theme.enterPressed, 16f, theme.keyStroke)
            setPadding(dp(10), dp(4), dp(10), dp(4))
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT,
                dp(31)
            ).apply { rightMargin = dp(4) }
            setOnClickListener {
                feedback(it)
                handleAutoTransform()
            }
        }
        autoBtn.addView(ImageView(this).apply {
            setImageDrawable(ContextCompat.getDrawable(this@ShaffirImeService, R.drawable.ic_kb_swap))
            imageTintList = ColorStateList.valueOf(theme.accent)
            layoutParams = LinearLayout.LayoutParams(dp(16), dp(16)).apply { rightMargin = dp(4) }
        })
        autoBtn.addView(TextView(this).apply {
            text = "تحويل تلقائي"
            setTextColor(theme.accent)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 11.5f)
            typeface = Typeface.DEFAULT_BOLD
        })
        toolbarContainer.addView(autoBtn)

        // Settings vector icon (opens Shaffir app)
        toolbarContainer.addView(makeToolbarVectorIcon(R.drawable.ic_kb_settings, theme.textMuted) {
            val intent = Intent(this, MainActivity::class.java).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(intent)
        })
    }

    private fun makeModePill(label: String, active: Boolean, onClick: () -> Unit): View {
        return TextView(this).apply {
            text = label
            gravity = Gravity.CENTER
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 12.5f)
            typeface = if (active) Typeface.DEFAULT_BOLD else Typeface.DEFAULT
            setTextColor(if (active) theme.accent else theme.textMuted)
            background = if (active) {
                keyStateDrawable(theme.accentBg, theme.enterPressed, 15f, theme.keyStroke)
            } else {
                keyStateDrawable(Color.TRANSPARENT, theme.keyFunc, 15f)
            }
            setPadding(dp(11), dp(4), dp(11), dp(4))
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT,
                dp(31)
            ).apply { rightMargin = dp(4) }
            setOnClickListener {
                feedback(it)
                onClick()
            }
        }
    }

    private fun makeToolbarVectorIcon(iconRes: Int, tintColor: Int, onClick: () -> Unit): View {
        return ImageView(this).apply {
            setImageDrawable(ContextCompat.getDrawable(this@ShaffirImeService, iconRes))
            imageTintList = ColorStateList.valueOf(tintColor)
            scaleType = ImageView.ScaleType.CENTER_INSIDE
            setPadding(dp(7), dp(7), dp(7), dp(7))
            background = keyStateDrawable(Color.TRANSPARENT, theme.keyFunc, 16f)
            layoutParams = LinearLayout.LayoutParams(dp(34), dp(34))
            setOnClickListener {
                feedback(it)
                onClick()
            }
        }
    }

    private fun handleAutoTransform() {
        val ic = currentInputConnection
        val selected = ic?.getSelectedText(0)?.toString().orEmpty()
        if (selected.isNotEmpty()) {
            val (result, wasEncoded) = ShaffirCipher.autoTransform(selected)
            ic?.commitText(result, 1)
            showPreview(result, badge = if (wasEncoded) "شُفّرت" else "اتّفكت", showInsert = false)
            return
        }

        val clipboard = getSystemService(Context.CLIPBOARD_SERVICE) as? ClipboardManager
        val clipText = clipboard?.primaryClip?.getItemAt(0)?.coerceToText(this)?.toString().orEmpty()
        if (clipText.isEmpty()) {
            Toast.makeText(this, "انسخ رسالة أو حدد نص الأول", Toast.LENGTH_SHORT).show()
            return
        }
        val (result, wasEncoded) = ShaffirCipher.autoTransform(clipText)
        showPreview(result, badge = if (wasEncoded) "تشفير" else "فك", showInsert = true)
    }

    private fun showPreview(text: String, badge: String, showInsert: Boolean) {
        previewValue = text
        previewBadgeView.text = badge
        previewTextView.text = text
        previewInsertBtn.visibility = if (showInsert) View.VISIBLE else View.GONE
        previewContainer.visibility = View.VISIBLE
    }

    private fun hidePreview() {
        previewValue = ""
        previewContainer.visibility = View.GONE
    }

    private fun renderKeys() {
        keysContainer.removeAllViews()

        when {
            isEmoji -> renderEmojiPanel()
            isSymbols -> {
                renderSymbolsRows()
                keysContainer.addView(buildBottomRow())
            }
            mode == KeyboardMode.ENGLISH -> {
                renderEnglishRows()
                keysContainer.addView(buildBottomRow())
            }
            else -> {
                renderArabicOrCipherRows(isCipher = mode == KeyboardMode.CIPHER)
                keysContainer.addView(buildBottomRow())
            }
        }
    }

    private fun renderEmojiPanel() {
        val panelHeight = dp(rowHeightDp() * 3 + 18)
        val scroll = ScrollView(this).apply {
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                panelHeight
            ).apply { bottomMargin = dp(6) }
            isVerticalScrollBarEnabled = false
        }
        val grid = GridLayout(this).apply {
            columnCount = 8
            layoutParams = ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
            setPadding(dp(2), dp(2), dp(2), dp(2))
        }
        val cellHeight = dp(44)
        quickEmojis.forEach { emoji ->
            val tv = TextView(this).apply {
                text = emoji
                gravity = Gravity.CENTER
                setTextSize(TypedValue.COMPLEX_UNIT_SP, 23f)
                background = keyStateDrawable(Color.TRANSPARENT, theme.key, 8f)
                setOnClickListener {
                    feedback(it)
                    currentInputConnection?.commitText(emoji, 1)
                }
            }
            val lp = GridLayout.LayoutParams().apply {
                width = 0
                height = cellHeight
                columnSpec = GridLayout.spec(GridLayout.UNDEFINED, 1f)
            }
            grid.addView(tv, lp)
        }
        scroll.addView(grid)
        keysContainer.addView(scroll)

        // Compact emoji bottom bar: ABC/ابج + Backspace
        keysContainer.addView(buildRow(heightDp = bottomRowHeightDp()).apply {
            val backLabel = if (mode == KeyboardMode.ENGLISH) "ABC" else "ابج"
            addView(makeFuncKey(backLabel, weight = 1.6f, textSp = 14f) {
                isEmoji = false
                renderToolbar()
                renderKeys()
            })
            addView(View(this@ShaffirImeService).apply {
                layoutParams = LinearLayout.LayoutParams(0, 1, 5.2f)
            })
            addView(makeBackspaceKey(weight = 1.6f))
        })
    }

    private fun renderArabicOrCipherRows(isCipher: Boolean) {
        // Row 1 (11 keys)
        keysContainer.addView(buildRow().apply {
            arRow1.forEachIndexed { idx, ch ->
                val out = if (isCipher) (ShaffirCipher.arabicToCipher[ch] ?: ch) else ch
                val topRight = if (idx < arHints.size) arHints[idx] else ""
                val topLeft = if (isCipher && showCipherHints) out.uppercase() else ""
                addView(
                    makeCharKey(
                        label = ch,
                        output = out,
                        hintRight = topRight,
                        hintLeft = topLeft,
                        weight = 1f,
                        textSp = 20.5f
                    )
                )
            }
        })

        // Row 2 (11 keys)
        keysContainer.addView(buildRow().apply {
            arRow2.forEach { ch ->
                val out = if (isCipher) (ShaffirCipher.arabicToCipher[ch] ?: ch) else ch
                val topLeft = if (isCipher && showCipherHints) out.uppercase() else ""
                addView(
                    makeCharKey(
                        label = ch,
                        output = out,
                        hintLeft = topLeft,
                        weight = 1f,
                        textSp = 20.5f
                    )
                )
            }
        })

        // Row 3 (10 keys + vector backspace)
        keysContainer.addView(buildRow().apply {
            arRow3.forEach { ch ->
                val out = if (isCipher) (ShaffirCipher.arabicToCipher[ch] ?: ch) else ch
                val topLeft = if (isCipher && showCipherHints) out.uppercase() else ""
                addView(
                    makeCharKey(
                        label = ch,
                        output = out,
                        hintLeft = topLeft,
                        weight = 1f,
                        textSp = 20.5f
                    )
                )
            }
            addView(makeBackspaceKey(weight = 1.55f))
        })
    }

    private fun renderEnglishRows() {
        keysContainer.addView(buildRow().apply {
            enRow1.forEachIndexed { idx, ch ->
                val display = if (isShifted || isCapsLock) ch.uppercase() else ch
                addView(makeCharKey(label = display, output = display, hintRight = enHints[idx], weight = 1f, textSp = 21f))
            }
        })

        keysContainer.addView(buildRow(horizontalPaddingDp = 16).apply {
            enRow2.forEach { ch ->
                val display = if (isShifted || isCapsLock) ch.uppercase() else ch
                addView(makeCharKey(label = display, output = display, weight = 1f, textSp = 21f))
            }
        })

        keysContainer.addView(buildRow().apply {
            addView(makeShiftKey(weight = 1.48f))
            enRow3.forEach { ch ->
                val display = if (isShifted || isCapsLock) ch.uppercase() else ch
                addView(makeCharKey(label = display, output = display, weight = 1f, textSp = 21f))
            }
            addView(makeBackspaceKey(weight = 1.48f))
        })
    }

    private fun renderSymbolsRows() {
        keysContainer.addView(buildRow().apply {
            symRow1.forEach { ch ->
                addView(makeCharKey(label = ch, output = ch, weight = 1f, textSp = 20f))
            }
        })
        keysContainer.addView(buildRow().apply {
            symRow2.forEach { ch ->
                addView(makeCharKey(label = ch, output = ch, weight = 1f, textSp = 20f))
            }
        })
        keysContainer.addView(buildRow().apply {
            symRow3.forEach { ch ->
                addView(makeCharKey(label = ch, output = ch, weight = 1f, textSp = 20f))
            }
            addView(makeBackspaceKey(weight = 1.5f))
        })
    }

    private fun buildBottomRow(): LinearLayout {
        return buildRow(heightDp = bottomRowHeightDp(), bottomMarginDp = 2).apply {
            val isArLike = !isSymbols && mode != KeyboardMode.ENGLISH
            val symLabel = when {
                isSymbols -> if (previousLetterMode == KeyboardMode.ENGLISH) "ABC" else "ابج"
                isArLike -> "؟٣٢١"
                else -> "?123"
            }
            addView(makeFuncKey(symLabel, weight = 1.38f, textSp = 13.5f) {
                if (isSymbols) {
                    isSymbols = false
                    mode = previousLetterMode
                } else {
                    previousLetterMode = mode
                    isSymbols = true
                }
                renderKeys()
            })

            // Emoji quick button (Vector Icon)
            addView(makeFuncVectorKey(R.drawable.ic_kb_emoji, theme.text, weight = 0.96f, iconSizeDp = 21) {
                isEmoji = true
                renderToolbar()
                renderKeys()
            })

            // Globe (Vector Icon): cycle CIPHER -> ARABIC -> ENGLISH
            addView(
                makeFuncVectorKey(
                    iconRes = R.drawable.ic_kb_globe,
                    tintColor = theme.text,
                    weight = 0.96f,
                    iconSizeDp = 21,
                    onLongClick = {
                        val imm = getSystemService(Context.INPUT_METHOD_SERVICE) as? InputMethodManager
                        imm?.showInputMethodPicker()
                    }
                ) {
                    isSymbols = false
                    isEmoji = false
                    mode = when (mode) {
                        KeyboardMode.CIPHER -> KeyboardMode.ARABIC
                        KeyboardMode.ARABIC -> KeyboardMode.ENGLISH
                        KeyboardMode.ENGLISH -> KeyboardMode.CIPHER
                    }
                    renderToolbar()
                    renderKeys()
                }
            )

            // Spacebar showing active mode
            val spaceLabel = when {
                isSymbols -> "مسافة"
                mode == KeyboardMode.CIPHER -> "شفرة"
                mode == KeyboardMode.ARABIC -> "العربية"
                else -> "English"
            }
            val spaceTextColor = if (!isSymbols && mode == KeyboardMode.CIPHER) theme.accent else theme.text
            addView(makeSpaceKey(spaceLabel, spaceTextColor, weight = 4.0f))

            val punct = if (isArLike) "،" else "."
            addView(makeFuncKey(punct, weight = 0.88f, textSp = 21f) {
                currentInputConnection?.commitText(punct, 1)
            })

            addView(makeEnterKey(weight = 1.52f))
        }
    }

    private fun buildRow(
        heightDp: Int = rowHeightDp(),
        horizontalPaddingDp: Int = 0,
        bottomMarginDp: Int = 6
    ): LinearLayout {
        return LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                dp(heightDp)
            ).apply {
                bottomMargin = dp(bottomMarginDp)
            }
            if (horizontalPaddingDp > 0) {
                setPadding(dp(horizontalPaddingDp), 0, dp(horizontalPaddingDp), 0)
            }
        }
    }

    private fun makeCharKey(
        label: String,
        output: String,
        hintRight: String = "",
        hintLeft: String = "",
        weight: Float = 1f,
        textSp: Float = 21f
    ): View {
        val frame = FrameLayout(this).apply {
            background = keyStateDrawable(theme.key, theme.keyPressed, 7f, theme.keyStroke)
            layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.MATCH_PARENT, weight).apply {
                leftMargin = dp(2)
                rightMargin = dp(2)
            }
            isClickable = true
            isFocusable = false
            setOnClickListener {
                feedback(it)
                currentInputConnection?.commitText(output, 1)
                if (mode == KeyboardMode.ENGLISH && isShifted && !isCapsLock) {
                    isShifted = false
                    renderKeys()
                }
            }
        }

        frame.addView(TextView(this).apply {
            text = label
            gravity = Gravity.CENTER
            setTextColor(theme.text)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, textSp)
            layoutParams = FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.MATCH_PARENT
            ).apply {
                if (hintLeft.isNotEmpty()) topMargin = dp(5)
            }
        })

        if (hintLeft.isNotEmpty()) {
            frame.addView(TextView(this).apply {
                text = hintLeft
                setTextColor(theme.accent)
                setTextSize(TypedValue.COMPLEX_UNIT_SP, 8.5f)
                typeface = Typeface.DEFAULT_BOLD
                setPadding(dp(4), dp(2), 0, 0)
                layoutParams = FrameLayout.LayoutParams(
                    FrameLayout.LayoutParams.WRAP_CONTENT,
                    FrameLayout.LayoutParams.WRAP_CONTENT,
                    Gravity.TOP or Gravity.START
                )
            })
        }

        if (hintRight.isNotEmpty()) {
            frame.addView(TextView(this).apply {
                text = hintRight
                setTextColor(theme.textMuted)
                setTextSize(TypedValue.COMPLEX_UNIT_SP, 8.5f)
                setPadding(0, dp(2), dp(4), 0)
                layoutParams = FrameLayout.LayoutParams(
                    FrameLayout.LayoutParams.WRAP_CONTENT,
                    FrameLayout.LayoutParams.WRAP_CONTENT,
                    Gravity.TOP or Gravity.END
                )
            })
        }

        return frame
    }

    private fun makeFuncKey(
        label: String,
        weight: Float,
        textSp: Float,
        onClick: () -> Unit
    ): View {
        return TextView(this).apply {
            text = label
            gravity = Gravity.CENTER
            setTextColor(theme.text)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, textSp)
            typeface = Typeface.DEFAULT_BOLD
            background = keyStateDrawable(theme.keyFunc, theme.keyFuncPressed, 7f, theme.keyStroke)
            layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.MATCH_PARENT, weight).apply {
                leftMargin = dp(2)
                rightMargin = dp(2)
            }
            setOnClickListener {
                feedback(it)
                onClick()
            }
        }
    }

    private fun makeFuncVectorKey(
        iconRes: Int,
        tintColor: Int,
        weight: Float,
        iconSizeDp: Int = 22,
        onLongClick: (() -> Unit)? = null,
        onClick: () -> Unit
    ): View {
        val frame = FrameLayout(this).apply {
            background = keyStateDrawable(theme.keyFunc, theme.keyFuncPressed, 7f, theme.keyStroke)
            layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.MATCH_PARENT, weight).apply {
                leftMargin = dp(2)
                rightMargin = dp(2)
            }
            isClickable = true
            isFocusable = false
            setOnClickListener {
                feedback(it)
                onClick()
            }
            if (onLongClick != null) {
                setOnLongClickListener {
                    feedback(it)
                    onLongClick()
                    true
                }
            }
        }
        frame.addView(ImageView(this).apply {
            setImageDrawable(ContextCompat.getDrawable(this@ShaffirImeService, iconRes))
            imageTintList = ColorStateList.valueOf(tintColor)
            scaleType = ImageView.ScaleType.FIT_CENTER
            layoutParams = FrameLayout.LayoutParams(dp(iconSizeDp), dp(iconSizeDp), Gravity.CENTER)
        })
        return frame
    }

    private fun makeShiftKey(weight: Float): View {
        val active = isShifted || isCapsLock
        val iconRes = if (isCapsLock) R.drawable.ic_kb_shift_filled else R.drawable.ic_kb_shift
        val frame = FrameLayout(this).apply {
            background = keyStateDrawable(
                if (active) theme.accentBg else theme.keyFunc,
                theme.keyFuncPressed,
                7f,
                theme.keyStroke
            )
            layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.MATCH_PARENT, weight).apply {
                leftMargin = dp(2)
                rightMargin = dp(2)
            }
            isClickable = true
            setOnClickListener {
                feedback(it)
                val now = System.currentTimeMillis()
                if (isCapsLock) {
                    isCapsLock = false
                    isShifted = false
                } else if (isShifted && now - lastShiftTapMs < 350L) {
                    isCapsLock = true
                } else {
                    isShifted = !isShifted
                }
                lastShiftTapMs = now
                renderKeys()
            }
        }
        frame.addView(ImageView(this).apply {
            setImageDrawable(ContextCompat.getDrawable(this@ShaffirImeService, iconRes))
            imageTintList = ColorStateList.valueOf(if (active) theme.accent else theme.text)
            scaleType = ImageView.ScaleType.FIT_CENTER
            layoutParams = FrameLayout.LayoutParams(dp(22), dp(22), Gravity.CENTER)
        })
        return frame
    }

    private fun makeBackspaceKey(weight: Float): View {
        val frame = FrameLayout(this).apply {
            background = keyStateDrawable(theme.keyFunc, theme.keyFuncPressed, 7f, theme.keyStroke)
            layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.MATCH_PARENT, weight).apply {
                leftMargin = dp(2)
                rightMargin = dp(2)
            }
            isClickable = true
            setOnTouchListener { v, event ->
                when (event.action) {
                    MotionEvent.ACTION_DOWN -> {
                        v.isPressed = true
                        feedback(v)
                        deleteOneChar()
                        val runnable = object : Runnable {
                            override fun run() {
                                deleteOneChar()
                                handler.postDelayed(this, 60L)
                            }
                        }
                        repeatDeleteRunnable = runnable
                        handler.postDelayed(runnable, 420L)
                        true
                    }
                    MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL -> {
                        v.isPressed = false
                        repeatDeleteRunnable?.let { handler.removeCallbacks(it) }
                        repeatDeleteRunnable = null
                        true
                    }
                    else -> false
                }
            }
        }
        frame.addView(ImageView(this).apply {
            setImageDrawable(ContextCompat.getDrawable(this@ShaffirImeService, R.drawable.ic_kb_backspace))
            imageTintList = ColorStateList.valueOf(theme.text)
            scaleType = ImageView.ScaleType.FIT_CENTER
            layoutParams = FrameLayout.LayoutParams(dp(22), dp(22), Gravity.CENTER)
        })
        return frame
    }

    private fun deleteOneChar() {
        val ic = currentInputConnection ?: return
        val selected = ic.getSelectedText(0)
        if (!selected.isNullOrEmpty()) {
            ic.commitText("", 1)
        } else {
            ic.deleteSurroundingText(1, 0)
        }
    }

    private fun makeSpaceKey(label: String, textColor: Int, weight: Float): View {
        return TextView(this).apply {
            text = label
            gravity = Gravity.CENTER
            setTextColor(textColor)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 13.5f)
            typeface = if (mode == KeyboardMode.CIPHER && !isSymbols) Typeface.DEFAULT_BOLD else Typeface.DEFAULT
            background = keyStateDrawable(theme.key, theme.keyPressed, 7f, theme.keyStroke)
            layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.MATCH_PARENT, weight).apply {
                leftMargin = dp(2)
                rightMargin = dp(2)
            }
            setOnClickListener {
                feedback(it)
                currentInputConnection?.commitText(" ", 1)
            }
        }
    }

    private fun makeEnterKey(weight: Float): View {
        val iconRes = when (imeAction) {
            EditorInfo.IME_ACTION_SEARCH -> R.drawable.ic_kb_search
            EditorInfo.IME_ACTION_SEND -> R.drawable.ic_kb_send
            EditorInfo.IME_ACTION_GO, EditorInfo.IME_ACTION_NEXT -> R.drawable.ic_kb_next
            EditorInfo.IME_ACTION_DONE -> R.drawable.ic_kb_done
            else -> R.drawable.ic_kb_enter
        }
        val frame = FrameLayout(this).apply {
            background = keyStateDrawable(theme.enter, theme.enterPressed, 24f)
            layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.MATCH_PARENT, weight).apply {
                leftMargin = dp(3)
                rightMargin = dp(2)
            }
            isClickable = true
            setOnClickListener {
                feedback(it)
                val ic = currentInputConnection ?: return@setOnClickListener
                if (imeAction != EditorInfo.IME_ACTION_NONE &&
                    imeAction != EditorInfo.IME_ACTION_UNSPECIFIED
                ) {
                    ic.performEditorAction(imeAction)
                } else {
                    ic.sendKeyEvent(KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_ENTER))
                    ic.sendKeyEvent(KeyEvent(KeyEvent.ACTION_UP, KeyEvent.KEYCODE_ENTER))
                }
            }
        }
        frame.addView(ImageView(this).apply {
            setImageDrawable(ContextCompat.getDrawable(this@ShaffirImeService, iconRes))
            imageTintList = ColorStateList.valueOf(theme.enterIcon)
            scaleType = ImageView.ScaleType.FIT_CENTER
            layoutParams = FrameLayout.LayoutParams(dp(22), dp(22), Gravity.CENTER)
        })
        return frame
    }

    private fun feedback(view: View) {
        if (hapticEnabled) {
            view.performHapticFeedback(HapticFeedbackConstants.KEYBOARD_TAP)
        }
        if (soundEnabled) {
            audioManager.playSoundEffect(AudioManager.FX_KEY_CLICK, 0.5f)
        }
    }

    private fun roundedDrawable(color: Int, radiusDp: Float, strokeColor: Int = Color.TRANSPARENT): GradientDrawable {
        return GradientDrawable().apply {
            shape = GradientDrawable.RECTANGLE
            setColor(color)
            cornerRadius = dp(radiusDp.toInt()).toFloat()
            if (strokeColor != Color.TRANSPARENT) {
                setStroke(maxOf(1, dp(1) / 2), strokeColor)
            }
        }
    }

    private fun keyStateDrawable(
        normalColor: Int,
        pressedColor: Int,
        radiusDp: Float,
        strokeColor: Int = Color.TRANSPARENT
    ): StateListDrawable {
        return StateListDrawable().apply {
            addState(intArrayOf(android.R.attr.state_pressed), roundedDrawable(pressedColor, radiusDp, strokeColor))
            addState(intArrayOf(), roundedDrawable(normalColor, radiusDp, strokeColor))
        }
    }

    private fun dp(value: Int): Int {
        return TypedValue.applyDimension(
            TypedValue.COMPLEX_UNIT_DIP,
            value.toFloat(),
            resources.displayMetrics
        ).toInt()
    }

    private fun getFallbackNavBarHeight(): Int {
        val resId = resources.getIdentifier("navigation_bar_height", "dimen", "android")
        val sysHeight = if (resId > 0) resources.getDimensionPixelSize(resId) else 0
        return maxOf(sysHeight, dp(32))
    }
}
