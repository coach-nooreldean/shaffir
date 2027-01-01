import 'package:flutter/services.dart';

class KeyboardSettings {
  const KeyboardSettings({
    this.theme = 'gboard_dark',
    this.height = 'medium',
    this.haptic = true,
    this.sound = false,
    this.showHints = true,
  });

  final String theme; // gboard_dark | amoled | gboard_light | black_gold
  final String height; // small | medium | large
  final bool haptic;
  final bool sound;
  final bool showHints;

  KeyboardSettings copyWith({
    String? theme,
    String? height,
    bool? haptic,
    bool? sound,
    bool? showHints,
  }) {
    return KeyboardSettings(
      theme: theme ?? this.theme,
      height: height ?? this.height,
      haptic: haptic ?? this.haptic,
      sound: sound ?? this.sound,
      showHints: showHints ?? this.showHints,
    );
  }

  Map<String, dynamic> toMap() => {
        'theme': theme,
        'height': height,
        'haptic': haptic,
        'sound': sound,
        'show_hints': showHints,
      };

  factory KeyboardSettings.fromMap(Map<dynamic, dynamic>? map) {
    if (map == null) return const KeyboardSettings();
    return KeyboardSettings(
      theme: (map['theme'] as String?) ?? 'gboard_dark',
      height: (map['height'] as String?) ?? 'medium',
      haptic: (map['haptic'] as bool?) ?? true,
      sound: (map['sound'] as bool?) ?? false,
      showHints: (map['show_hints'] as bool?) ?? true,
    );
  }
}

/// Bridges Flutter UI to Android InputMethodManager and ShaffirPrefs.
class KeyboardBridge {
  KeyboardBridge._();

  static const MethodChannel _channel =
      MethodChannel('com.nooreldean.shaffir/ime');

  static Future<bool> isKeyboardEnabled() async {
    try {
      final result = await _channel.invokeMethod<bool>('isKeyboardEnabled');
      return result ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  static Future<bool> isKeyboardSelected() async {
    try {
      final result = await _channel.invokeMethod<bool>('isKeyboardSelected');
      return result ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  static Future<void> openInputMethodSettings() async {
    try {
      await _channel.invokeMethod<void>('openInputMethodSettings');
    } on MissingPluginException {
      // No-op on non-Android hosts
    }
  }

  static Future<void> showInputMethodPicker() async {
    try {
      await _channel.invokeMethod<void>('showInputMethodPicker');
    } on MissingPluginException {
      // No-op on non-Android hosts
    }
  }

  static Future<KeyboardSettings> getSettings() async {
    try {
      final map = await _channel.invokeMethod<Map<dynamic, dynamic>>('getSettings');
      return KeyboardSettings.fromMap(map);
    } on MissingPluginException {
      return const KeyboardSettings();
    }
  }

  static Future<void> saveSettings(KeyboardSettings settings) async {
    try {
      await _channel.invokeMethod<void>('saveSettings', settings.toMap());
    } on MissingPluginException {
      // No-op on non-Android hosts
    }
  }
}
