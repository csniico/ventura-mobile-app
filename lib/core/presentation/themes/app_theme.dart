import 'package:flutter/material.dart';
import 'package:ventura/core/presentation/themes/app_theme_tokens.dart';

const _primary = Color(0xFF16A34A);
const _onPrimary = Color(0xFFFFFFFF);
const _secondary = Color(0xFF7C3AED);
const _tertiary = Color(0xFF4F46E5);

class AppTheme {
  // ── Light ──────────────────────────────────────────────────────────────────
  static final ThemeData light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: const Color(0xFFF2F2F7),

    colorScheme: const ColorScheme.light(
      primary: _primary,
      onPrimary: _onPrimary,
      secondary: _secondary,
      onSecondary: Color(0xFFFFFFFF),
      tertiary: _tertiary,
      onTertiary: Color(0xFFFFFFFF),
      surface: Color(0xFFF2F2F7),
      onSurface: Color(0xFF111827),
      onSurfaceVariant: Color(0xFF525252),
      surfaceContainerLowest: Color(0xFFFFFFFF),
      surfaceContainerLow: Color(0xFFFFFFFF),
      surfaceContainer: Color(0xFFF2F2F7),
      surfaceContainerHigh: Color(0xFFE5E5EA),
      surfaceContainerHighest: Color(0xFFD1D1D6),
      outline: Color(0xFFE5E5EA),
      outlineVariant: Color(0xFFD1D1D6),
      error: Color.fromARGB(255, 239, 68, 68),
      onError: Color(0xFFFFFFFF),
    ),

    dividerColor: const Color(0xFFE5E5EA),

    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFFFFFFF),
      foregroundColor: Color(0xFF111827),
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontFamily: 'Inter',
        fontSize: 18,
        fontWeight: FontWeight.w500,
        color: Color(0xFF111827),
      ),
      iconTheme: IconThemeData(size: 28, color: Color(0xFF111827)),
    ),

    cardTheme: const CardThemeData(
      color: Color(0xFFFFFFFF),
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        side: BorderSide(color: Color(0xFFE5E5EA)),
      ),
    ),

    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Color(0xFFFFFFFF),
      indicatorColor: Colors.transparent,
    ),

    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Color(0xFFFFFFFF),
      selectedItemColor: _primary,
      unselectedItemColor: Color(0xFF6B7280),
      selectedIconTheme: IconThemeData(size: 24, color: _primary),
      unselectedIconTheme: IconThemeData(size: 22, color: Color(0xFF6B7280)),
      showUnselectedLabels: true,
      elevation: 0,
    ),

    iconTheme: const IconThemeData(color: Color(0xFF111827), size: 22),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFF1F8F1),
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFD4D4D4)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFD4D4D4)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEF4444)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 2),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE5E5EA)),
      ),
      labelStyle: const TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w500,
        fontSize: 14,
        color: Color(0xFF525252),
      ),
      hintStyle: const TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
        fontSize: 14,
        color: Color(0xFF838383),
      ),
      errorStyle: const TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
        fontSize: 12,
        color: Color(0xFFEF4444),
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: const Color(0xFFA3A3A3),
        disabledForegroundColor: const Color(0xFF363535),
        elevation: 0,
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
        side: const BorderSide(color: Color(0xFFD4D4D4)),
        foregroundColor: Color(0xFF111827),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        foregroundColor: _primary,
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),

    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
      ),
    ),

    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      shape: CircleBorder(),
      backgroundColor: _primary,
      foregroundColor: Colors.white,
    ),

    dialogTheme: const DialogThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      elevation: 0,
    ),

    bottomSheetTheme: const BottomSheetThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      elevation: 0,
    ),

    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      side: const BorderSide(color: Color(0xFFE5E5EA)),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      labelStyle: const TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w500,
        fontSize: 13,
      ),
    ),

    textTheme: const TextTheme(
      displayLarge: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w600,
        fontSize: 32,
        height: 1.2,
      ),
      displayMedium: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w600,
        fontSize: 28,
        height: 1.2,
      ),
      displaySmall: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w600,
        fontSize: 24,
        height: 1.2,
      ),
      headlineLarge: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w600,
        fontSize: 24,
        height: 1.2,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w600,
        fontSize: 20,
        height: 1.2,
      ),
      headlineSmall: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w600,
        fontSize: 18,
        height: 1.2,
      ),
      titleLarge: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w500,
        fontSize: 18,
        height: 1.3,
      ),
      titleMedium: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w500,
        fontSize: 16,
        height: 1.3,
      ),
      titleSmall: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w500,
        fontSize: 14,
        height: 1.3,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
        fontSize: 16,
        height: 1.5,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
        fontSize: 14,
        height: 1.5,
      ),
      bodySmall: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
        fontSize: 12,
        height: 1.4,
      ),
      labelLarge: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w600,
        fontSize: 16,
        height: 1.2,
      ),
      labelMedium: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w500,
        fontSize: 14,
        height: 1.2,
      ),
      labelSmall: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
        fontSize: 12,
        height: 1.2,
      ),
    ),

    extensions: const <ThemeExtension<dynamic>>[
      AppColorTokens(
        scaffoldBase: Color(0xFFF2F2F7),
        surfaceBase: Color(0xFFFFFFFF),
        subtleBorder: Color(0xFFE5E5EA),
        iconMuted: Color(0xFF6B7280),
        tabActive: Color(0xFF16A34A),
        tabInactive: Color(0xFF6B7280),
        avatarAccent: Color(0xFF7C3AED),
        playerAccent: Color(0xFF4F46E5),
        success: Color(0xFF4CAF50),
        warning: Color(0xFFFF9800),
        info: Color(0xFF2196F3),
      ),
      AppShapeTokens(xs: 8, sm: 10, md: 12, lg: 16, xl: 20, pill: 999),
      AppSpacingTokens(
        s4: 4,
        s8: 8,
        s12: 12,
        s16: 16,
        s20: 20,
        s24: 24,
        s32: 32,
        s40: 40,
        s48: 48,
      ),
      AppIconSizeTokens(
        xs: 16,
        sm: 18,
        md: 20,
        def: 22,
        lg: 24,
        xl: 28,
        hero: 32,
      ),
      AppComponentTokens(
        buttonHeight: 52,
        inputHeight: 52,
        appBarIconSize: 28,
        navIconSelected: 24,
        navIconUnselected: 22,
        chipHeight: 32,
        listItemMinHeight: 56,
      ),
    ],
  );

  // ── Dark ───────────────────────────────────────────────────────────────────
  static final ThemeData dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: const Color(0xFF0B0B0C),

    colorScheme: const ColorScheme.dark(
      primary: _primary,
      onPrimary: _onPrimary,
      secondary: _secondary,
      onSecondary: Color(0xFFFFFFFF),
      tertiary: _tertiary,
      onTertiary: Color(0xFFFFFFFF),
      surface: Color.fromARGB(255, 9, 9, 10),
      onSurface: Color(0xFFFFFFFF),
      onSurfaceVariant: Color(0xFFA3A3A3),
      surfaceContainerLowest: Color.fromARGB(255, 23, 23, 24),
      surfaceContainerLow: Color.fromARGB(255, 23, 23, 24),
      surfaceContainer: Color(0xFF2C2C2E),
      surfaceContainerHigh: Color(0xFF3A3A3C),
      surfaceContainerHighest: Color(0xFF48484A),
      outline: Color.fromARGB(255, 23, 23, 24),
      outlineVariant: Color(0xFF3A3A3C),
      error: Color(0xFFDC2626),
      onError: Color(0xFFFFFFFF),
    ),

    dividerColor: const Color.fromARGB(255, 23, 23, 24),

    appBarTheme: const AppBarTheme(
      backgroundColor: Color.fromARGB(255, 23, 23, 24),
      foregroundColor: Color(0xFFFFFFFF),
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontFamily: 'Inter',
        fontSize: 18,
        fontWeight: FontWeight.w500,
        color: Color(0xFFFFFFFF),
      ),
      iconTheme: IconThemeData(size: 28, color: Color(0xFFFFFFFF)),
    ),

    cardTheme: const CardThemeData(
      color: Color.fromARGB(255, 23, 23, 24),
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        side: BorderSide(color: Color.fromARGB(255, 23, 23, 24)),
      ),
    ),

    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Color.fromARGB(255, 23, 23, 24),
      indicatorColor: Colors.transparent,
    ),

    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Color.fromARGB(255, 23, 23, 24),
      selectedItemColor: _primary,
      unselectedItemColor: Color(0xFF9CA3AF),
      selectedIconTheme: IconThemeData(size: 24, color: _primary),
      unselectedIconTheme: IconThemeData(size: 22, color: Color(0xFF9CA3AF)),
      showUnselectedLabels: true,
      elevation: 0,
    ),

    iconTheme: const IconThemeData(color: Color(0xFFFFFFFF), size: 22),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color.fromARGB(255, 23, 23, 24),
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color.fromARGB(255, 23, 23, 24)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color.fromARGB(255, 23, 23, 24)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDC2626)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDC2626), width: 2),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF3A3A3C)),
      ),
      labelStyle: const TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w500,
        fontSize: 14,
        color: Color(0xFF707070),
      ),
      hintStyle: const TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
        fontSize: 14,
        color: Color(0xFFA3A3A3),
      ),
      errorStyle: const TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
        fontSize: 12,
        color: Color(0xFFDC2626),
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: const Color(0xFF737373),
        disabledForegroundColor: const Color.fromARGB(255, 23, 23, 24),
        elevation: 0,
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
        side: const BorderSide(color: Color.fromARGB(255, 23, 23, 24)),
        foregroundColor: Color(0xFFFFFFFF),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        foregroundColor: _primary,
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),

    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
      ),
    ),

    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      shape: CircleBorder(),
      backgroundColor: _primary,
      foregroundColor: Colors.white,
    ),

    dialogTheme: const DialogThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      elevation: 0,
    ),

    bottomSheetTheme: const BottomSheetThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      elevation: 0,
    ),

    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      side: const BorderSide(color: Color.fromARGB(255, 23, 23, 24)),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      labelStyle: const TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w500,
        fontSize: 13,
      ),
    ),

    textTheme: const TextTheme(
      displayLarge: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w600,
        fontSize: 32,
        height: 1.2,
      ),
      displayMedium: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w600,
        fontSize: 28,
        height: 1.2,
      ),
      displaySmall: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w600,
        fontSize: 24,
        height: 1.2,
      ),
      headlineLarge: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w600,
        fontSize: 24,
        height: 1.2,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w600,
        fontSize: 20,
        height: 1.2,
      ),
      headlineSmall: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w600,
        fontSize: 18,
        height: 1.2,
      ),
      titleLarge: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w500,
        fontSize: 18,
        height: 1.3,
      ),
      titleMedium: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w500,
        fontSize: 16,
        height: 1.3,
      ),
      titleSmall: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w500,
        fontSize: 14,
        height: 1.3,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
        fontSize: 16,
        height: 1.5,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
        fontSize: 14,
        height: 1.5,
      ),
      bodySmall: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
        fontSize: 12,
        height: 1.4,
      ),
      labelLarge: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w600,
        fontSize: 16,
        height: 1.2,
      ),
      labelMedium: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w500,
        fontSize: 14,
        height: 1.2,
      ),
      labelSmall: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
        fontSize: 12,
        height: 1.2,
      ),
    ),

    extensions: const <ThemeExtension<dynamic>>[
      AppColorTokens(
        scaffoldBase: Color(0xFF0B0B0C),
        surfaceBase: Color.fromARGB(255, 23, 23, 24),
        subtleBorder: Color.fromARGB(255, 23, 23, 24),
        iconMuted: Color(0xFF9CA3AF),
        tabActive: Color(0xFF16A34A),
        tabInactive: Color(0xFF9CA3AF),
        avatarAccent: Color(0xFF7C3AED),
        playerAccent: Color(0xFF4F46E5),
        success: Color(0xFF4CAF50),
        warning: Color(0xFFFF9800),
        info: Color(0xFF2196F3),
      ),
      AppShapeTokens(xs: 8, sm: 10, md: 12, lg: 16, xl: 20, pill: 999),
      AppSpacingTokens(
        s4: 4,
        s8: 8,
        s12: 12,
        s16: 16,
        s20: 20,
        s24: 24,
        s32: 32,
        s40: 40,
        s48: 48,
      ),
      AppIconSizeTokens(
        xs: 16,
        sm: 18,
        md: 20,
        def: 22,
        lg: 24,
        xl: 28,
        hero: 32,
      ),
      AppComponentTokens(
        buttonHeight: 52,
        inputHeight: 52,
        appBarIconSize: 28,
        navIconSelected: 24,
        navIconUnselected: 22,
        chipHeight: 32,
        listItemMinHeight: 56,
      ),
    ],
  );
}
