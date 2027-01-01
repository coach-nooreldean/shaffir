import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'cipher/shaffir_cipher.dart';
import 'services/keyboard_bridge.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF1F2227),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const ShaffirApp());
}

/// Gboard Dark-inspired palette for the Flutter companion app.
class AppColors {
  AppColors._();
  static const Color bg = Color(0xFF111418);
  static const Color surface = Color(0xFF1B1F26);
  static const Color surfaceElevated = Color(0xFF232832);
  static const Color key = Color(0xFF383D44);
  static const Color accent = Color(0xFF8AB4F8);
  static const Color accentBg = Color(0xFF243A57);
  static const Color textPrimary = Color(0xFFECEFF4);
  static const Color textSecondary = Color(0xFF9AA3AE);
  static const Color success = Color(0xFF81C995);
  static const Color warning = Color(0xFFFDD663);
  static const Color border = Color(0xFF2E3440);
}

class KbThemePalette {
  const KbThemePalette({
    required this.key,
    required this.label,
    required this.bg,
    required this.keyBg,
    required this.keyStroke,
    required this.keyFunc,
    required this.enter,
    required this.enterIcon,
    required this.accent,
    required this.accentBg,
    required this.text,
    required this.textMuted,
  });

  final String key;
  final String label;
  final Color bg;
  final Color keyBg;
  final Color keyStroke;
  final Color keyFunc;
  final Color enter;
  final Color enterIcon;
  final Color accent;
  final Color accentBg;
  final Color text;
  final Color textMuted;

  static const List<KbThemePalette> all = [
    KbThemePalette(
      key: 'gboard_dark',
      label: 'Gboard داكن',
      bg: Color(0xFF1F2227),
      keyBg: Color(0xFF383D44),
      keyStroke: Colors.transparent,
      keyFunc: Color(0xFF2B2F36),
      enter: Color(0xFF324861),
      enterIcon: Color(0xFFE8EAED),
      accent: Color(0xFF8AB4F8),
      accentBg: Color(0xFF283A52),
      text: Color(0xFFE8EAED),
      textMuted: Color(0xFF9AA0A6),
    ),
    KbThemePalette(
      key: 'amoled',
      label: 'AMOLED أسود',
      bg: Color(0xFF000000),
      keyBg: Color(0xFF181A1F),
      keyStroke: Color(0xFF2A2F38),
      keyFunc: Color(0xFF111317),
      enter: Color(0xFF254266),
      enterIcon: Color(0xFFE8EAED),
      accent: Color(0xFF8AB4F8),
      accentBg: Color(0xFF1B2C42),
      text: Color(0xFFF1F3F4),
      textMuted: Color(0xFF80868B),
    ),
    KbThemePalette(
      key: 'gboard_light',
      label: 'Gboard فاتح',
      bg: Color(0xFFECEFF1),
      keyBg: Color(0xFFFFFFFF),
      keyStroke: Color(0xFFD5DCE4),
      keyFunc: Color(0xFFCFD8E3),
      enter: Color(0xFF1A73E8),
      enterIcon: Color(0xFFFFFFFF),
      accent: Color(0xFF1A73E8),
      accentBg: Color(0xFFD2E3FC),
      text: Color(0xFF202124),
      textMuted: Color(0xFF5F6368),
    ),
    KbThemePalette(
      key: 'black_gold',
      label: 'أسود × ذهبي',
      bg: Color(0xFF0B0B0D),
      keyBg: Color(0xFF16161A),
      keyStroke: Color(0xFFC9A227),
      keyFunc: Color(0xFF121216),
      enter: Color(0xFFD4AF37),
      enterIcon: Color(0xFF0B0B0D),
      accent: Color(0xFFF4D03F),
      accentBg: Color(0xFF2D250E),
      text: Color(0xFFF8F9FA),
      textMuted: Color(0xFFC9B06B),
    ),
  ];

  static KbThemePalette byKey(String key) =>
      all.firstWhere((t) => t.key == key, orElse: () => all.first);
}

class ShaffirApp extends StatelessWidget {
  const ShaffirApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseTheme = ThemeData.dark(useMaterial3: true);
    return MaterialApp(
      title: 'شفر',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: baseTheme.copyWith(
        scaffoldBackgroundColor: AppColors.bg,
        textTheme: baseTheme.textTheme.apply(
          fontFamily: 'Tajawal',
          bodyColor: AppColors.textPrimary,
          displayColor: AppColors.textPrimary,
        ),
        colorScheme: const ColorScheme.dark(
          primary: AppColors.accent,
          onPrimary: Color(0xFF0E1D33),
          secondary: AppColors.accentBg,
          surface: AppColors.surface,
          onSurface: AppColors.textPrimary,
        ),
        cardTheme: CardThemeData(
          color: AppColors.surface,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppColors.border, width: 0.9),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.bg,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          centerTitle: true,
        ),
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.selected)
                  ? AppColors.accent
                  : AppColors.textSecondary),
          trackColor: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.selected)
                  ? AppColors.accentBg
                  : AppColors.surfaceElevated),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: AppColors.surface,
          indicatorColor: AppColors.accentBg,
          height: 68,
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              color: selected ? AppColors.accent : AppColors.textSecondary,
            );
          }),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return IconThemeData(
              color: selected ? AppColors.accent : AppColors.textSecondary,
            );
          }),
        ),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: HomeShell(),
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      TranslatorPage(
        onOpenKeyboardTab: () => setState(() => _tabIndex = 1),
      ),
      const KeyboardSetupPage(),
      const CipherMapPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: AppColors.accentBg,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(
                  color: AppColors.accent.withValues(alpha: 0.35),
                ),
              ),
              child: const Icon(
                Icons.lock_rounded,
                color: AppColors.accent,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'شفر',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 23,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
      ),
      body: IndexedStack(index: _tabIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.swap_horiz_rounded),
            label: 'المحول',
          ),
          NavigationDestination(
            icon: Icon(Icons.keyboard_rounded),
            label: 'الكيبورد',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_rounded),
            label: 'الجدول',
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Tab 1: Live Two-Way Translator (عربي ⇄ شفرة)
// -----------------------------------------------------------------------------

class TranslatorPage extends StatefulWidget {
  const TranslatorPage({super.key, required this.onOpenKeyboardTab});

  final VoidCallback onOpenKeyboardTab;

  @override
  State<TranslatorPage> createState() => _TranslatorPageState();
}

class _TranslatorPageState extends State<TranslatorPage>
    with WidgetsBindingObserver {
  final TextEditingController _inputController = TextEditingController();
  bool _encodeMode = true;
  bool _kbReady = true;
  String _output = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _inputController.addListener(_convert);
    _checkKbStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _inputController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkKbStatus();
  }

  Future<void> _checkKbStatus() async {
    final enabled = await KeyboardBridge.isKeyboardEnabled();
    final selected = await KeyboardBridge.isKeyboardSelected();
    if (!mounted) return;
    setState(() => _kbReady = enabled && selected);
  }

  void _convert() {
    final text = _inputController.text;
    setState(() {
      _output = _encodeMode
          ? ShaffirCipher.encode(text)
          : ShaffirCipher.decode(text);
    });
  }

  void _swapDirection() {
    final previousOutput = _output;
    setState(() {
      _encodeMode = !_encodeMode;
      _inputController.text = previousOutput;
      _inputController.selection = TextSelection.collapsed(
        offset: _inputController.text.length,
      );
    });
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text ?? '';
    if (text.isEmpty) {
      _showToast('الحافظة فاضية');
      return;
    }
    _inputController.text = text;
    _inputController.selection = TextSelection.collapsed(offset: text.length);
  }

  Future<void> _copyOutput() async {
    if (_output.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: _output));
    _showToast('تم النسخ بنجاح');
  }

  void _showToast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            msg,
            textDirection: TextDirection.rtl,
            style: const TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.w700),
          ),
          backgroundColor: AppColors.surfaceElevated,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(milliseconds: 1400),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        if (!_kbReady) ...[
          InkWell(
            onTap: widget.onOpenKeyboardTab,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.accentBg.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.accent.withValues(alpha: 0.4),
                ),
              ),
              child: const Row(
                children: [
                  Icon(Icons.keyboard_alt_rounded, color: AppColors.accent, size: 22),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'فعّل كيبورد شفر عشان تكتب وتفك الشفرة جوه واتساب مباشرة',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_left_rounded, color: AppColors.accent),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Direction switcher
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border, width: 0.9),
          ),
          child: Row(
            children: [
              Expanded(
                child: _ModeSegment(
                  label: 'عربي ← شفرة',
                  selected: _encodeMode,
                  onTap: () {
                    if (!_encodeMode) {
                      setState(() => _encodeMode = true);
                      _convert();
                    }
                  },
                ),
              ),
              IconButton(
                onPressed: _swapDirection,
                tooltip: 'تبديل',
                icon: const Icon(Icons.swap_horiz_rounded, color: AppColors.accent),
              ),
              Expanded(
                child: _ModeSegment(
                  label: 'شفرة ← عربي',
                  selected: !_encodeMode,
                  onTap: () {
                    if (_encodeMode) {
                      setState(() => _encodeMode = false);
                      _convert();
                    }
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Input card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(
                      _encodeMode ? 'النص العربي' : 'النص المشفّر',
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        color: AppColors.textSecondary,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: _pasteFromClipboard,
                      icon: const Icon(Icons.paste_rounded, size: 17),
                      label: const Text(
                        'لصق',
                        style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.accent,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                    ),
                    if (_inputController.text.isNotEmpty)
                      IconButton(
                        onPressed: _inputController.clear,
                        tooltip: 'مسح',
                        icon: const Icon(Icons.close_rounded,
                            size: 19, color: AppColors.textSecondary),
                      ),
                  ],
                ),
                TextField(
                  controller: _inputController,
                  minLines: 4,
                  maxLines: 7,
                  textDirection:
                      _encodeMode ? TextDirection.rtl : TextDirection.ltr,
                  style: const TextStyle(
                    fontSize: 19,
                    height: 1.5,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: _encodeMode
                        ? 'اكتب هنا زي: السلام عليكم'
                        : 'اكتب أو الصق الشفرة زي: hgsghl ugd;l',
                    hintStyle: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Output card
        Card(
          color: const Color(0xFF171E28),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: AppColors.accent.withValues(alpha: 0.25),
              width: 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(
                      _encodeMode ? 'الشفرة الناتجة' : 'النص بعد فك الشفرة',
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        color: AppColors.accent,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: _output.isEmpty ? null : _copyOutput,
                      icon: const Icon(Icons.copy_rounded, size: 16),
                      label: const Text(
                        'نسخ',
                        style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.accentBg,
                        foregroundColor: AppColors.accent,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SelectableText(
                  _output.isEmpty
                      ? (_encodeMode ? 'hgsghl ugd;l' : 'السلام عليكم')
                      : _output,
                  textDirection:
                      _encodeMode ? TextDirection.ltr : TextDirection.rtl,
                  style: TextStyle(
                    fontSize: 21,
                    height: 1.5,
                    fontWeight: FontWeight.w700,
                    color: _output.isEmpty
                        ? AppColors.textSecondary.withValues(alpha: 0.38)
                        : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Quick tip + author credit
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border, width: 0.8),
          ),
          child: const Row(
            children: [
              Icon(Icons.auto_awesome_rounded,
                  color: AppColors.warning, size: 20),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'زرار "تحويل تلقائي" فوق الكيبورد بيفهم لوحده النص عربي فيشفّره ولا شفرة فيفكّه — من غير ما تخرج من واتساب.',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Center(
          child: Text(
            'شفر v1.0 · تطوير: Nooreldean',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _ModeSegment extends StatelessWidget {
  const _ModeSegment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.accentBg : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: selected ? AppColors.accent : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Tab 2: Android Keyboard Setup, Live Preview & Customization
// -----------------------------------------------------------------------------

class KeyboardSetupPage extends StatefulWidget {
  const KeyboardSetupPage({super.key});

  @override
  State<KeyboardSetupPage> createState() => _KeyboardSetupPageState();
}

class _KeyboardSetupPageState extends State<KeyboardSetupPage>
    with WidgetsBindingObserver {
  bool _enabled = false;
  bool _selected = false;
  KeyboardSettings _settings = const KeyboardSettings();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadAll();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshStatus();
  }

  Future<void> _loadAll() async {
    final settings = await KeyboardBridge.getSettings();
    final enabled = await KeyboardBridge.isKeyboardEnabled();
    final selected = await KeyboardBridge.isKeyboardSelected();
    if (!mounted) return;
    setState(() {
      _settings = settings;
      _enabled = enabled;
      _selected = selected;
    });
  }

  Future<void> _refreshStatus() async {
    final enabled = await KeyboardBridge.isKeyboardEnabled();
    final selected = await KeyboardBridge.isKeyboardSelected();
    if (!mounted) return;
    setState(() {
      _enabled = enabled;
      _selected = selected;
    });
  }

  Future<void> _updateSettings(KeyboardSettings next) async {
    setState(() => _settings = next);
    await KeyboardBridge.saveSettings(next);
  }

  @override
  Widget build(BuildContext context) {
    final palette = KbThemePalette.byKey(_settings.theme);

    return RefreshIndicator(
      onRefresh: _loadAll,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // Live Keyboard Preview
          _LiveKeyboardPreview(
            palette: palette,
            heightKey: _settings.height,
            showHints: _settings.showHints,
          ),
          const SizedBox(height: 14),

          // Theme Selector
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ثيم الكيبورد',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: KbThemePalette.all.map((t) {
                      final active = _settings.theme == t.key;
                      return InkWell(
                        onTap: () =>
                            _updateSettings(_settings.copyWith(theme: t.key)),
                        borderRadius: BorderRadius.circular(12),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.accentBg
                                : AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: active
                                  ? AppColors.accent
                                  : AppColors.border,
                              width: active ? 1.4 : 0.8,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 18,
                                height: 18,
                                decoration: BoxDecoration(
                                  color: t.bg,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: t.accent, width: 2),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                t.label,
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: active
                                      ? AppColors.accent
                                      : AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Height & toggles
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'إعدادات الكيبورد',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'ارتفاع الكيبورد',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.bg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        _HeightChip(
                          label: 'صغير',
                          selected: _settings.height == 'small',
                          onTap: () => _updateSettings(
                              _settings.copyWith(height: 'small')),
                        ),
                        _HeightChip(
                          label: 'متوسط',
                          selected: _settings.height == 'medium',
                          onTap: () => _updateSettings(
                              _settings.copyWith(height: 'medium')),
                        ),
                        _HeightChip(
                          label: 'كبير',
                          selected: _settings.height == 'large',
                          onTap: () => _updateSettings(
                              _settings.copyWith(height: 'large')),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'إظهار تلميح الحرف المشفّر',
                      style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                    ),
                    subtitle: const Text(
                      'يعرض الحرف الإنجليزي الصغير فوق كل مفتاح في وضع شفرة',
                      style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                    ),
                    value: _settings.showHints,
                    onChanged: (v) =>
                        _updateSettings(_settings.copyWith(showHints: v)),
                  ),
                  const Divider(color: AppColors.border, height: 1),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'اهتزاز عند الضغط',
                      style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                    ),
                    value: _settings.haptic,
                    onChanged: (v) =>
                        _updateSettings(_settings.copyWith(haptic: v)),
                  ),
                  const Divider(color: AppColors.border, height: 1),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'صوت عند الضغط',
                      style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                    ),
                    value: _settings.sound,
                    onChanged: (v) =>
                        _updateSettings(_settings.copyWith(sound: v)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Setup Steps
          _StatusStepCard(
            stepNumber: '1',
            title: 'تفعيل كيبورد شفر',
            subtitle: _enabled
                ? 'تم التفعيل بنجاح ✅'
                : 'افتح إعدادات لوحة المفاتيح وفعّل "كيبورد شفر".',
            done: _enabled,
            buttonLabel: _enabled ? 'فتح الإعدادات' : 'تفعيل الآن',
            onTap: KeyboardBridge.openInputMethodSettings,
          ),
          const SizedBox(height: 10),
          _StatusStepCard(
            stepNumber: '2',
            title: 'اختيار كيبورد شفر',
            subtitle: _selected
                ? 'الكيبورد شغالة الآن كافتراضية ✅'
                : 'اختار "كيبورد شفر" عشان تشتغل جوه واتساب.',
            done: _selected,
            buttonLabel: _selected ? 'تبديل الكيبورد' : 'اختيار الكيبورد',
            onTap: () async {
              await KeyboardBridge.showInputMethodPicker();
              await Future<void>.delayed(const Duration(milliseconds: 700));
              await _refreshStatus();
            },
          ),
          const SizedBox(height: 12),

          // Sandbox testing field
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.science_outlined,
                          size: 18, color: AppColors.accent),
                      SizedBox(width: 8),
                      Text(
                        'جرّب الكيبورد هنا',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    minLines: 2,
                    maxLines: 3,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.bg,
                      hintText: 'اضغط هنا عشان تجرب الثيم والارتفاع الجديد...',
                      hintStyle:
                          const TextStyle(color: AppColors.textSecondary, fontSize: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveKeyboardPreview extends StatelessWidget {
  const _LiveKeyboardPreview({
    required this.palette,
    required this.heightKey,
    required this.showHints,
  });

  final KbThemePalette palette;
  final String heightKey;
  final bool showHints;

  @override
  Widget build(BuildContext context) {
    final double keyH = switch (heightKey) {
      'small' => 28,
      'large' => 38,
      _ => 33,
    };
    const r1 = [
      ('ض', 'Q'), ('ص', 'W'), ('ث', 'E'), ('ق', 'R'), ('ف', 'T'),
      ('غ', 'Y'), ('ع', 'U'), ('ه', 'I'), ('خ', 'O'), ('ح', 'P'), ('ج', '[')
    ];
    const r2 = [
      ('ش', 'A'), ('س', 'S'), ('ي', 'D'), ('ب', 'F'), ('ل', 'G'),
      ('ا', 'H'), ('ت', 'J'), ('ن', 'K'), ('م', 'L'), ('ك', ';'), ('ط', "'")
    ];
    const r3 = [
      ('ذ', '`'), ('ء', 'Z'), ('ؤ', 'X'), ('ر', 'C'), ('ى', 'V'),
      ('ة', 'B'), ('و', 'N'), ('ز', 'M'), ('ظ', '/'), ('د', ']')
    ];

    Widget buildKey(String ar, String en) {
      return Expanded(
        child: Container(
          height: keyH,
          margin: const EdgeInsets.symmetric(horizontal: 1.5),
          decoration: BoxDecoration(
            color: palette.keyBg,
            borderRadius: BorderRadius.circular(5),
            border: palette.keyStroke == Colors.transparent
                ? null
                : Border.all(color: palette.keyStroke, width: 0.7),
          ),
          child: Stack(
            children: [
              if (showHints)
                Positioned(
                  left: 2.5,
                  top: 1,
                  child: Text(
                    en,
                    style: TextStyle(
                      fontSize: 6.5,
                      fontWeight: FontWeight.w800,
                      color: palette.accent,
                    ),
                  ),
                ),
              Center(
                child: Padding(
                  padding: EdgeInsets.only(top: showHints ? 4 : 0),
                  child: Text(
                    ar,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: palette.text,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Directionality(
      textDirection: TextDirection.ltr,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.fromLTRB(5, 8, 5, 8),
        decoration: BoxDecoration(
          color: palette.bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: Column(
          children: [
            // Toolbar preview
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: palette.accentBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'شفرة',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: palette.accent,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text('عربي', style: TextStyle(fontSize: 9.5, color: palette.textMuted)),
                  const SizedBox(width: 8),
                  Text('EN', style: TextStyle(fontSize: 9.5, color: palette.textMuted)),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: palette.accentBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.swap_horiz_rounded, size: 11, color: palette.accent),
                        const SizedBox(width: 3),
                        Text(
                          'تحويل تلقائي',
                          style: TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w700,
                            color: palette.accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 5),
                  Icon(Icons.settings_rounded, size: 14, color: palette.textMuted),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Row(children: r1.map((e) => buildKey(e.$1, e.$2)).toList()),
            const SizedBox(height: 4),
            Row(children: r2.map((e) => buildKey(e.$1, e.$2)).toList()),
            const SizedBox(height: 4),
            Row(
              children: [
                ...r3.map((e) => buildKey(e.$1, e.$2)),
                Expanded(
                  flex: 2,
                  child: Container(
                    height: keyH,
                    margin: const EdgeInsets.symmetric(horizontal: 1.5),
                    decoration: BoxDecoration(
                      color: palette.keyFunc,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Icon(Icons.backspace_outlined, size: 14, color: palette.text),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                _previewFunc(palette, '؟٣٢١', keyH - 2, flex: 14),
                _previewIconFunc(palette, Icons.sentiment_satisfied_alt_rounded, keyH - 2),
                _previewIconFunc(palette, Icons.language_rounded, keyH - 2),
                Expanded(
                  flex: 40,
                  child: Container(
                    height: keyH - 2,
                    margin: const EdgeInsets.symmetric(horizontal: 1.5),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: palette.keyBg,
                      borderRadius: BorderRadius.circular(5),
                      border: palette.keyStroke == Colors.transparent
                          ? null
                          : Border.all(color: palette.keyStroke, width: 0.7),
                    ),
                    child: Text(
                      'شفرة',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: palette.accent,
                      ),
                    ),
                  ),
                ),
                _previewFunc(palette, '،', keyH - 2, flex: 9),
                Expanded(
                  flex: 15,
                  child: Container(
                    height: keyH - 2,
                    margin: const EdgeInsets.symmetric(horizontal: 1.5),
                    decoration: BoxDecoration(
                      color: palette.enter,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(Icons.keyboard_return_rounded,
                        size: 14, color: palette.enterIcon),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _previewFunc(KbThemePalette palette, String label, double h, {int flex = 10}) {
    return Expanded(
      flex: flex,
      child: Container(
        height: h,
        margin: const EdgeInsets.symmetric(horizontal: 1.5),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: palette.keyFunc,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: palette.text,
          ),
        ),
      ),
    );
  }

  Widget _previewIconFunc(KbThemePalette palette, IconData icon, double h) {
    return Expanded(
      flex: 10,
      child: Container(
        height: h,
        margin: const EdgeInsets.symmetric(horizontal: 1.5),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: palette.keyFunc,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Icon(icon, size: 13, color: palette.text),
      ),
    );
  }
}

class _HeightChip extends StatelessWidget {
  const _HeightChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.accentBg : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: selected ? AppColors.accent : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusStepCard extends StatelessWidget {
  const _StatusStepCard({
    required this.stepNumber,
    required this.title,
    required this.subtitle,
    required this.done,
    required this.buttonLabel,
    required this.onTap,
  });

  final String stepNumber;
  final String title;
  final String subtitle;
  final bool done;
  final String buttonLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          children: [
            CircleAvatar(
              radius: 17,
              backgroundColor: done
                  ? AppColors.success.withValues(alpha: 0.2)
                  : AppColors.accentBg,
              child: done
                  ? const Icon(Icons.check_rounded,
                      size: 18, color: AppColors.success)
                  : Text(
                      stepNumber,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        color: AppColors.accent,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: done ? AppColors.success : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: onTap,
              style: FilledButton.styleFrom(
                backgroundColor: done ? AppColors.key : AppColors.accent,
                foregroundColor:
                    done ? AppColors.textPrimary : const Color(0xFF0E1D33),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              child: Text(
                buttonLabel,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Tab 3: Visual Cipher Key Map (الجدول)
// -----------------------------------------------------------------------------

class CipherMapPage extends StatelessWidget {
  const CipherMapPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'مفتاح لغة شفر (32 حرف)',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'كل حرف عربي بياخد نفس مكانه على كيبورد الإنجليزي. الهمزات (أ/إ/آ) بتتحول لـ ا، و(ئ) لـ ى.',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(text: ShaffirCipher.exportTable()),
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تم نسخ جدول الشفرة'),
                        backgroundColor: AppColors.surfaceElevated,
                      ),
                    );
                  },
                  icon: const Icon(Icons.share_rounded, size: 17),
                  label: const Text(
                    'نسخ',
                    style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accentBg,
                    foregroundColor: AppColors.accent,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _KeyRowSection(title: 'الصف الأول (شمال ← يمين)', pairs: ShaffirCipher.row1),
        const SizedBox(height: 10),
        _KeyRowSection(title: 'الصف الثاني (شمال ← يمين)', pairs: ShaffirCipher.row2),
        const SizedBox(height: 10),
        _KeyRowSection(title: 'الصف الثالث (شمال ← يمين)', pairs: ShaffirCipher.row3),
      ],
    );
  }
}

class _KeyRowSection extends StatelessWidget {
  const _KeyRowSection({required this.title, required this.pairs});

  final String title;
  final List<MapEntry<String, String>> pairs;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: pairs.map((e) {
                  return Container(
                    width: 48,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: AppColors.border, width: 0.7),
                    ),
                    child: Column(
                      children: [
                        Text(
                          e.key,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          e.value.toUpperCase(),
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: AppColors.accent,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
