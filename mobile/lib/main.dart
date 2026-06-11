import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/screens/camera_screen.dart';

Future<void> main() async {
  await dotenv.load(fileName: '.env');
  runApp(const MyApp());
}

class AppThemeOption {
  final String id;
  final String name;
  final String tagline;
  final Color seedColor;
  final List<Color> backgroundGradient;

  const AppThemeOption({
    required this.id,
    required this.name,
    required this.tagline,
    required this.seedColor,
    required this.backgroundGradient,
  });
}

class AppState {
  final AppThemeOption theme;
  final bool devMode;

  const AppState({required this.theme, required this.devMode});

  AppState copyWith({AppThemeOption? theme, bool? devMode}) {
    return AppState(theme: theme ?? this.theme, devMode: devMode ?? this.devMode);
  }
}

class AppThemeController extends InheritedNotifier<ValueNotifier<AppState>> {
  const AppThemeController({
    super.key,
    required ValueNotifier<AppState> notifier,
    required super.child,
  }) : super(notifier: notifier);

  static ValueNotifier<AppState> of(BuildContext context) {
    final controller = context.dependOnInheritedWidgetOfExactType<AppThemeController>();
    assert(controller != null, 'AppThemeController not found in context');
    return controller!.notifier!;
  }
}

const appThemeOptions = [
  AppThemeOption(
    id: 'cloud_slate',
    name: '云灰蓝 Cloud Slate',
    tagline: '冷静、克制、最稳妥的高级感',
    seedColor: Color(0xFF6E879E),
    backgroundGradient: [Color(0xFFF4F7FA), Color(0xFFE7EDF3), Color(0xFFFAFCFE)],
  ),
  AppThemeOption(
    id: 'oat_beige',
    name: '燕麦米 Oat Beige',
    tagline: '温和耐看，家居与生活方式感强',
    seedColor: Color(0xFFB59D84),
    backgroundGradient: [Color(0xFFFBF7F1), Color(0xFFF2ECE3), Color(0xFFFFFCF8)],
  ),
  AppThemeOption(
    id: 'sage_stone',
    name: '岩绿 Sage Stone',
    tagline: '自然松弛，平易近人的品质感',
    seedColor: Color(0xFF7F9B8A),
    backgroundGradient: [Color(0xFFF2F7F3), Color(0xFFE6EEE8), Color(0xFFFBFDFC)],
  ),
  AppThemeOption(
    id: 'mauve_taupe',
    name: '灰豆沙 Mauve Taupe',
    tagline: '柔和偏时尚，适合精致电商感',
    seedColor: Color(0xFFA1848D),
    backgroundGradient: [Color(0xFFF8F2F4), Color(0xFFF0E7EA), Color(0xFFFEFBFC)],
  ),
  AppThemeOption(
    id: 'pearl_lilac',
    name: '珍珠紫 Pearl Lilac',
    tagline: '轻奢感更强，适合玻璃拟态',
    seedColor: Color(0xFF978CB1),
    backgroundGradient: [Color(0xFFF6F3FA), Color(0xFFECE8F5), Color(0xFFFDFCFF)],
  ),
  AppThemeOption(
    id: 'smoke_teal',
    name: '烟青 Smoke Teal',
    tagline: '克制现代，科技感和高级感兼顾',
    seedColor: Color(0xFF5F8E92),
    backgroundGradient: [Color(0xFFF1F7F7), Color(0xFFE4EFEF), Color(0xFFFBFEFE)],
  ),
  AppThemeOption(
    id: 'sand_gold',
    name: '沙金 Sand Gold',
    tagline: '暖调高级，显得更有品质和温度',
    seedColor: Color(0xFFB89C6A),
    backgroundGradient: [Color(0xFFFCF8F0), Color(0xFFF3ECDF), Color(0xFFFFFDF9)],
  ),
  AppThemeOption(
    id: 'mist_rose',
    name: '雾粉 Mist Rose',
    tagline: '轻柔亲和，偏女性化但不过甜',
    seedColor: Color(0xFFB38995),
    backgroundGradient: [Color(0xFFFCF4F6), Color(0xFFF5E9EC), Color(0xFFFFFCFD)],
  ),
  AppThemeOption(
    id: 'ink_blue',
    name: '墨蓝 Ink Blue',
    tagline: '更成熟、更专业，适合工具产品气质',
    seedColor: Color(0xFF5B728E),
    backgroundGradient: [Color(0xFFF2F5F9), Color(0xFFE5EBF2), Color(0xFFFAFCFE)],
  ),
  AppThemeOption(
    id: 'soft_cocoa',
    name: '可可灰 Soft Cocoa',
    tagline: '低饱和暖灰，沉稳而不冷淡',
    seedColor: Color(0xFFA08978),
    backgroundGradient: [Color(0xFFF8F5F2), Color(0xFFEEE8E2), Color(0xFFFCFAF8)],
  ),
];

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final ValueNotifier<AppState> _appStateNotifier;

  @override
  void initState() {
    super.initState();
    _appStateNotifier = ValueNotifier(AppState(
      theme: appThemeOptions.first,
      devMode: false,
    ));
  }

  @override
  void dispose() {
    _appStateNotifier.dispose();
    super.dispose();
  }

  /// Builds a [TextTheme] using Inter for Latin/numeric text.
  /// Three-tier weight system:
  ///   w700 — headlines, prices, primary emphasis
  ///   w500 — card titles, labels, body emphasis
  ///   w400 — secondary/helper text (rendered at reduced opacity)
  TextTheme _buildTextTheme(ColorScheme scheme) {
    final secondary = scheme.onSurface.withValues(alpha: 0.55);

    // Inter for numbers/Latin; system Chinese font falls back automatically.
    final inter = GoogleFonts.inter;

    return TextTheme(
      // ── Display / Hero ──────────────────────────────────────────────
      displayLarge:  inter(fontSize: 57, fontWeight: FontWeight.w700, letterSpacing: -1.5, color: scheme.onSurface),
      displayMedium: inter(fontSize: 45, fontWeight: FontWeight.w700, letterSpacing: -1.0, color: scheme.onSurface),
      displaySmall:  inter(fontSize: 36, fontWeight: FontWeight.w700, letterSpacing: -0.5, color: scheme.onSurface),

      // ── Headlines (page titles, section headers) ─────────────────────
      headlineLarge:  inter(fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -0.5, color: scheme.onSurface),
      headlineMedium: inter(fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -0.3, color: scheme.onSurface),
      headlineSmall:  inter(fontSize: 24, fontWeight: FontWeight.w600, letterSpacing: -0.2, color: scheme.onSurface),

      // ── Titles (card titles, list item titles) ───────────────────────
      titleLarge:  inter(fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: -0.1, color: scheme.onSurface),
      titleMedium: inter(fontSize: 16, fontWeight: FontWeight.w500, letterSpacing:  0.1, color: scheme.onSurface),
      titleSmall:  inter(fontSize: 14, fontWeight: FontWeight.w500, letterSpacing:  0.1, color: scheme.onSurface),

      // ── Body (main reading text) ─────────────────────────────────────
      bodyLarge:  inter(fontSize: 16, fontWeight: FontWeight.w400, letterSpacing: 0.15, color: scheme.onSurface),
      bodyMedium: inter(fontSize: 14, fontWeight: FontWeight.w400, letterSpacing: 0.25, color: scheme.onSurface),
      bodySmall:  inter(fontSize: 12, fontWeight: FontWeight.w400, letterSpacing: 0.40, color: secondary),

      // ── Labels (chips, buttons, captions) ───────────────────────────
      labelLarge:  inter(fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.1,  color: scheme.onSurface),
      labelMedium: inter(fontSize: 12, fontWeight: FontWeight.w500, letterSpacing: 0.5,  color: scheme.onSurface),
      labelSmall:  inter(fontSize: 11, fontWeight: FontWeight.w400, letterSpacing: 0.5,  color: secondary),
    );
  }

  ThemeData _buildTheme(AppThemeOption option) {
    final scheme = ColorScheme.fromSeed(seedColor: option.seedColor, brightness: Brightness.light);
    final textTheme = _buildTextTheme(scheme);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: textTheme,
      // Apply Inter globally so all default Text widgets inherit it.
      fontFamily: GoogleFonts.inter().fontFamily,
      scaffoldBackgroundColor: option.backgroundGradient.last,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: textTheme.titleLarge,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size(200, 50),
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.primary.withValues(alpha: 0.35)),
          minimumSize: const Size(200, 50),
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white.withValues(alpha: 0.7),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      chipTheme: ChipThemeData(
        labelStyle: textTheme.labelMedium,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      listTileTheme: ListTileThemeData(
        titleTextStyle: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
        subtitleTextStyle: textTheme.bodySmall,
      ),
      inputDecorationTheme: InputDecorationTheme(
        hintStyle: textTheme.bodyMedium?.copyWith(color: scheme.onSurface.withValues(alpha: 0.40)),
        labelStyle: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
      ),
      snackBarTheme: SnackBarThemeData(
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppThemeController(
      notifier: _appStateNotifier,
      child: ValueListenableBuilder<AppState>(
        valueListenable: _appStateNotifier,
        builder: (context, appState, _) {
          return MaterialApp(
            title: 'Snap Price Shopping Assistant',
            theme: _buildTheme(appState.theme),
            home: const CameraScreen(),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
