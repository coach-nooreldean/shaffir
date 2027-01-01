package com.nooreldean.shaffir

/**
 * Kotlin mirror of lib/cipher/shaffir_cipher.dart.
 * Maps all 32 Arabic Gboard positions to their US QWERTY counterparts.
 */
object ShaffirCipher {
    val arabicToCipher: Map<String, String> = mapOf(
        // Row 1 (L -> R)
        "ض" to "q",
        "ص" to "w",
        "ث" to "e",
        "ق" to "r",
        "ف" to "t",
        "غ" to "y",
        "ع" to "u",
        "ه" to "i",
        "خ" to "o",
        "ح" to "p",
        "ج" to "[",
        // Row 2 (L -> R)
        "ش" to "a",
        "س" to "s",
        "ي" to "d",
        "ب" to "f",
        "ل" to "g",
        "ا" to "h",
        "ت" to "j",
        "ن" to "k",
        "م" to "l",
        "ك" to ";",
        "ط" to "'",
        // Row 3 (L -> R)
        "ذ" to "`",
        "ء" to "z",
        "ؤ" to "x",
        "ر" to "c",
        "ى" to "v",
        "ة" to "b",
        "و" to "n",
        "ز" to "m",
        "ظ" to "/",
        "د" to "]",
        // Hamza / Alef normalization
        "أ" to "h",
        "إ" to "h",
        "آ" to "h",
        "ٱ" to "h",
        "ئ" to "v",
    )

    val cipherToArabic: Map<String, String> = arabicToCipher
        .filterKeys { it !in setOf("أ", "إ", "آ", "ٱ", "ئ") }
        .entries
        .associate { (k, v) -> v to k }

    fun encode(input: String): String {
        if (input.isEmpty()) return input
        val sb = StringBuilder(input.length)
        var i = 0
        while (i < input.length) {
            val cp = input.codePointAt(i)
            val ch = String(Character.toChars(cp))
            sb.append(arabicToCipher[ch] ?: ch)
            i += Character.charCount(cp)
        }
        return sb.toString()
    }

    fun decode(input: String): String {
        if (input.isEmpty()) return input
        val sb = StringBuilder(input.length)
        var i = 0
        while (i < input.length) {
            val cp = input.codePointAt(i)
            val ch = String(Character.toChars(cp))
            val lower = ch.lowercase()
            sb.append(cipherToArabic[lower] ?: ch)
            i += Character.charCount(cp)
        }
        return sb.toString()
    }

    /**
     * Automatically detects whether [input] is Arabic (encodes it) or Shaffir cipher (decodes it).
     * Returns Pair(transformedText, wasEncoded).
     */
    fun autoTransform(input: String): Pair<String, Boolean> {
        var hasArabic = false
        for (ch in input) {
            val s = ch.toString()
            if (arabicToCipher.containsKey(s)) {
                hasArabic = true
                break
            }
        }
        return if (hasArabic) {
            encode(input) to true
        } else {
            decode(input) to false
        }
    }
}
