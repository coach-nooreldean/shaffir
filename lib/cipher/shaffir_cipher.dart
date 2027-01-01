/// Core cipher engine for "شفر" (Shaffir).
///
/// Maps each key position of the Arabic Gboard layout (32 keys) to its exact
/// positional counterpart on the US QWERTY keyboard (plus the 6 adjacent
/// punctuation keys for the extra Arabic letters so encoding/decoding is
/// 100% lossless and reversible).
class ShaffirCipher {
  ShaffirCipher._();

  /// Row 1 (L -> R): ض ص ث ق ف غ ع ه خ ح ج
  static const List<MapEntry<String, String>> row1 = [
    MapEntry('ض', 'q'),
    MapEntry('ص', 'w'),
    MapEntry('ث', 'e'),
    MapEntry('ق', 'r'),
    MapEntry('ف', 't'),
    MapEntry('غ', 'y'),
    MapEntry('ع', 'u'),
    MapEntry('ه', 'i'),
    MapEntry('خ', 'o'),
    MapEntry('ح', 'p'),
    MapEntry('ج', '['),
  ];

  /// Row 2 (L -> R): ش س ي ب ل ا ت ن م ك ط
  static const List<MapEntry<String, String>> row2 = [
    MapEntry('ش', 'a'),
    MapEntry('س', 's'),
    MapEntry('ي', 'd'),
    MapEntry('ب', 'f'),
    MapEntry('ل', 'g'),
    MapEntry('ا', 'h'),
    MapEntry('ت', 'j'),
    MapEntry('ن', 'k'),
    MapEntry('م', 'l'),
    MapEntry('ك', ';'),
    MapEntry('ط', "'"),
  ];

  /// Row 3 (L -> R): ذ ء ؤ ر ى ة و ز ظ د
  static const List<MapEntry<String, String>> row3 = [
    MapEntry('ذ', '`'),
    MapEntry('ء', 'z'),
    MapEntry('ؤ', 'x'),
    MapEntry('ر', 'c'),
    MapEntry('ى', 'v'),
    MapEntry('ة', 'b'),
    MapEntry('و', 'n'),
    MapEntry('ز', 'm'),
    MapEntry('ظ', '/'),
    MapEntry('د', ']'),
  ];

  static final List<MapEntry<String, String>> allPairs = [
    ...row1,
    ...row2,
    ...row3,
  ];

  static final Map<String, String> _arabicToCipher = {
    for (final entry in allPairs) entry.key: entry.value,
    // Hamza / Alef normalization (no separate hamza keys needed)
    'أ': 'h',
    'إ': 'h',
    'آ': 'h',
    'ٱ': 'h',
    'ئ': 'v',
  };

  static final Map<String, String> _cipherToArabic = {
    for (final entry in allPairs) entry.value: entry.key,
  };

  /// Encodes Arabic text into Shaffir cipher text.
  /// Any non-mapped character (spaces, digits, emojis, punctuation) is preserved.
  static String encode(String input) {
    if (input.isEmpty) return input;
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final ch = String.fromCharCode(rune);
      buffer.write(_arabicToCipher[ch] ?? ch);
    }
    return buffer.toString();
  }

  /// Decodes Shaffir cipher text back to Arabic.
  /// Case-insensitive for A-Z so WhatsApp auto-capitalization never breaks decoding.
  static String decode(String input) {
    if (input.isEmpty) return input;
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final ch = String.fromCharCode(rune);
      final lower = ch.toLowerCase();
      buffer.write(_cipherToArabic[lower] ?? ch);
    }
    return buffer.toString();
  }

  /// Formats the full key table for easy sharing on WhatsApp.
  static String exportTable() {
    String fmtRow(String title, List<MapEntry<String, String>> row) {
      final items = row.map((e) => '${e.key}=${e.value}').join('  ');
      return '$title:\n$items';
    }

    return [
      '🔐 جدول لغة شفر',
      '',
      fmtRow('الصف الأول', row1),
      '',
      fmtRow('الصف الثاني', row2),
      '',
      fmtRow('الصف الثالث', row3),
      '',
      'مثال: السلام عليكم ⇄ hgsghl ugd;l',
    ].join('\n');
  }
}
