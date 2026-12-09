import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  static const Color background = Color(0xFFE6E1D1);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSoft = Color(0xFFFAF4E3);
  static const Color border = Color(0xFFE1DBCA);
  static const Color divider = Color(0xFFEEEEEB);

  static const Color primary = Color(0xFF2A2A1F);
  static const Color primaryDark = Color(0xFF332C1E);
  static const Color primaryLight = Color(0xFF545740);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryMuted = Color(0xB3FFFFFF);

  static const Color accent = Color(0xFFF0B100);

  static const Color textPrimary = Color(0xFF2A2A1F);
  static const Color textSecondary = Color(0xFF8A8474);

  static const Color success = Color(0xFF407A4C);
  static const Color successSoft = Color(0xFFE8F5E8);
  static const Color info = Color(0xFF436BB2);
  static const Color infoSoft = Color(0xFFE8F0FC);
  static const Color danger = Color(0xFFB42318);
  static const Color dangerSoft = Color(0xFFFBEAE8);
  static const Color onDanger = Color(0xFFFFFFFF);

  static const Color shadow = Color(0x1F2A2A1F);
  static const Color scrim = Color(0x662A2A1F);
  static const Color transparent = Color(0x00000000);
}

class AppTheme {
  AppTheme._();

  static const ColorScheme _colorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.primary,
    onPrimary: AppColors.onPrimary,
    primaryContainer: AppColors.surfaceSoft,
    onPrimaryContainer: AppColors.primary,
    primaryFixed: AppColors.surfaceSoft,
    primaryFixedDim: AppColors.primaryLight,
    onPrimaryFixed: AppColors.primary,
    onPrimaryFixedVariant: AppColors.primaryLight,
    secondary: AppColors.primaryLight,
    onSecondary: AppColors.onPrimary,
    secondaryContainer: AppColors.surfaceSoft,
    onSecondaryContainer: AppColors.primary,
    secondaryFixed: AppColors.surfaceSoft,
    secondaryFixedDim: AppColors.border,
    onSecondaryFixed: AppColors.textPrimary,
    onSecondaryFixedVariant: AppColors.textSecondary,
    tertiary: AppColors.accent,
    onTertiary: AppColors.primary,
    tertiaryContainer: AppColors.surfaceSoft,
    onTertiaryContainer: AppColors.primaryDark,
    tertiaryFixed: AppColors.surfaceSoft,
    tertiaryFixedDim: AppColors.accent,
    onTertiaryFixed: AppColors.primary,
    onTertiaryFixedVariant: AppColors.primaryDark,
    error: AppColors.danger,
    onError: AppColors.onDanger,
    errorContainer: AppColors.dangerSoft,
    onErrorContainer: AppColors.danger,
    surface: AppColors.surface,
    onSurface: AppColors.textPrimary,
    onSurfaceVariant: AppColors.textSecondary,
    surfaceDim: AppColors.background,
    surfaceBright: AppColors.surface,
    surfaceContainerLowest: AppColors.surface,
    surfaceContainerLow: AppColors.surface,
    surfaceContainer: AppColors.surface,
    surfaceContainerHigh: AppColors.surfaceSoft,
    surfaceContainerHighest: AppColors.surfaceSoft,
    outline: AppColors.border,
    outlineVariant: AppColors.divider,
    shadow: AppColors.shadow,
    scrim: AppColors.scrim,
    inverseSurface: AppColors.primary,
    onInverseSurface: AppColors.onPrimary,
    inversePrimary: AppColors.surfaceSoft,
    surfaceTint: AppColors.transparent,
  );

  static ThemeData get lightTheme {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.border),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: _colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      canvasColor: AppColors.background,
      cardColor: AppColors.surface,
      dividerColor: AppColors.divider,
      shadowColor: AppColors.shadow,
      splashColor: AppColors.surfaceSoft,
      highlightColor: AppColors.surfaceSoft,
      hoverColor: AppColors.surfaceSoft,
      focusColor: AppColors.surfaceSoft,
      disabledColor: AppColors.textSecondary,
      hintColor: AppColors.textSecondary,
      iconTheme: const IconThemeData(color: AppColors.textPrimary),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.primary,
        selectionColor: AppColors.surfaceSoft,
        selectionHandleColor: AppColors.primary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        surfaceTintColor: AppColors.transparent,
        shadowColor: AppColors.shadow,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: const CardThemeData(
        color: AppColors.surface,
        surfaceTintColor: AppColors.transparent,
        shadowColor: AppColors.shadow,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.divider),
      drawerTheme: const DrawerThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: AppColors.transparent,
        scrimColor: AppColors.scrim,
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: AppColors.textSecondary,
        textColor: AppColors.textPrimary,
        selectedColor: AppColors.primary,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.surfaceSoft,
        surfaceTintColor: AppColors.transparent,
        shadowColor: AppColors.shadow,
      ),
      chipTheme: const ChipThemeData(
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.primary,
        disabledColor: AppColors.surfaceSoft,
        checkmarkColor: AppColors.onPrimary,
        surfaceTintColor: AppColors.transparent,
        side: BorderSide(color: AppColors.border),
        labelStyle: TextStyle(color: AppColors.textSecondary),
        secondaryLabelStyle: TextStyle(color: AppColors.onPrimary),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.primary,
        contentTextStyle: TextStyle(color: AppColors.onPrimary),
        actionTextColor: AppColors.accent,
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: AppColors.transparent,
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        contentTextStyle: TextStyle(
          color: AppColors.textSecondary,
          fontSize: 14,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: AppColors.transparent,
        modalBackgroundColor: AppColors.surface,
        dragHandleColor: AppColors.border,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.onPrimary
              : AppColors.textSecondary,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.primary
              : AppColors.surfaceSoft,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.primary
              : AppColors.border,
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
        linearTrackColor: AppColors.surfaceSoft,
        circularTrackColor: AppColors.surfaceSoft,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        hintStyle: const TextStyle(color: AppColors.textSecondary),
        labelStyle: const TextStyle(color: AppColors.textSecondary),
        floatingLabelStyle: const TextStyle(color: AppColors.primary),
        prefixIconColor: AppColors.textSecondary,
        suffixIconColor: AppColors.textSecondary,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: border.copyWith(
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: border.copyWith(
          borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
        ),
        errorStyle: const TextStyle(color: AppColors.danger),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          disabledBackgroundColor: AppColors.surfaceSoft,
          disabledForegroundColor: AppColors.textSecondary,
          shadowColor: AppColors.shadow,
          surfaceTintColor: AppColors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: AppColors.border),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.primary),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: AppColors.textPrimary),
      ),
    );
  }
}
