import 'package:camera_param_carrier/presentation/pages/lut/lut_library_page.dart';
import 'package:camera_param_carrier/presentation/pages/lut/lut_preview_page.dart';
import 'package:camera_param_carrier/presentation/pages/lut/zip_import_preview_page.dart';
import 'package:camera_param_carrier/presentation/pages/settings/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

// ── Xiaomi SU7 Design DNA ──
// Ultra-minimalist premium automotive aesthetic
// Deep blacks, warm whites, gunmetal silver, singular orange accent
// Edge-to-edge, no borders, depth through elevation only

class AppColors {
  // Core
  static const black = Color(0xFF0D0D0D);
  static const surface = Color(0xFF1A1A1A);
  static const surfaceHigh = Color(0xFF242424);
  static const surfaceHighest = Color(0xFF2C2C2C);

  // Text
  static const warmWhite = Color(0xFFFAFAF5);
  static const silver = Color(0xFFAEAEB2);
  static const gunmetal = Color(0xFF8E8E93);

  // Accent
  static const accent = Color(0xFFFF6B00);

  // Structure
  static const dividerDark = Color(0xFF38383A);

  // Light mode
  static const lightBg = Color(0xFFFAFAF5);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceHigh = Color(0xFFF5F5F0);
  static const lightOnSurface = Color(0xFF1A1A1A);
  static const lightMuted = Color(0xFF6E6E73);
  static const lightDivider = Color(0xFFE5E5EA);
}

final _router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const LutLibraryPage(),
    ),
    GoRoute(
      path: '/lut/:uuid',
      builder: (context, state) {
        final uuid = state.pathParameters['uuid']!;
        return LutPreviewPage(uuid: uuid);
      },
    ),
    GoRoute(
      path: '/zip-preview',
      builder: (context, state) {
        final zipPath = state.extra as String;
        return ZipImportPreviewPage(zipPath: zipPath);
      },
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsPage(),
    ),
  ],
);

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'LUT Library',
      debugShowCheckedModeBanner: false,
      theme: _buildDarkTheme(),
      routerConfig: _router,
    );
  }

  ThemeData _buildDarkTheme() {
    final base = GoogleFonts.dmSans(
      color: AppColors.warmWhite,
    );

    return ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.black,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accent,
        onPrimary: AppColors.warmWhite,
        secondary: AppColors.silver,
        onSecondary: AppColors.black,
        surface: AppColors.surface,
        onSurface: AppColors.warmWhite,
        surfaceContainerHighest: AppColors.surfaceHighest,
        onSurfaceVariant: AppColors.gunmetal,
        outline: AppColors.dividerDark,
        error: Color(0xFFFF453A),
        onError: AppColors.warmWhite,
      ),
      textTheme: GoogleFonts.dmSansTextTheme().copyWith(
        headlineLarge: GoogleFonts.dmSans(
          fontSize: 32,
          fontWeight: FontWeight.w300,
          letterSpacing: -0.5,
          color: AppColors.warmWhite,
        ),
        headlineMedium: GoogleFonts.dmSans(
          fontSize: 24,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.3,
          color: AppColors.warmWhite,
        ),
        headlineSmall: GoogleFonts.dmSans(
          fontSize: 20,
          fontWeight: FontWeight.w500,
          letterSpacing: -0.2,
          color: AppColors.warmWhite,
        ),
        titleLarge: GoogleFonts.dmSans(
          fontSize: 18,
          fontWeight: FontWeight.w500,
          color: AppColors.warmWhite,
        ),
        titleMedium: GoogleFonts.dmSans(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: AppColors.warmWhite,
        ),
        titleSmall: GoogleFonts.dmSans(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
          color: AppColors.silver,
        ),
        bodyLarge: GoogleFonts.dmSans(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: AppColors.warmWhite,
        ),
        bodyMedium: GoogleFonts.dmSans(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.silver,
        ),
        bodySmall: GoogleFonts.dmSans(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: AppColors.gunmetal,
        ),
        labelLarge: GoogleFonts.dmSans(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
          color: AppColors.warmWhite,
        ),
        labelMedium: GoogleFonts.dmSans(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.3,
          color: AppColors.gunmetal,
        ),
        labelSmall: GoogleFonts.dmSans(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
          color: AppColors.gunmetal,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.black,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.dmSans(
          fontSize: 20,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.2,
          color: AppColors.warmWhite,
        ),
        iconTheme: const IconThemeData(
          color: AppColors.silver,
          size: 22,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.dividerDark,
        thickness: 0.5,
        space: 0.5,
      ),
      iconTheme: const IconThemeData(
        color: AppColors.silver,
        size: 22,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceHigh,
        selectedColor: AppColors.accent.withValues(alpha: 0.15),
        labelStyle: GoogleFonts.dmSans(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: AppColors.silver,
        ),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.warmWhite,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        titleTextStyle: GoogleFonts.dmSans(
          fontSize: 18,
          fontWeight: FontWeight.w500,
          color: AppColors.warmWhite,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surfaceHighest,
        contentTextStyle: GoogleFonts.dmSans(
          fontSize: 14,
          color: AppColors.warmWhite,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.surfaceHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: GoogleFonts.dmSans(
          fontSize: 14,
          color: AppColors.warmWhite,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceHigh,
        hintStyle: GoogleFonts.dmSans(
          fontSize: 14,
          color: AppColors.gunmetal,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.accent;
          return AppColors.surfaceHighest;
        }),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }
}
