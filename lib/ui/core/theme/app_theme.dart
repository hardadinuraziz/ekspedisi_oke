import 'package:material_ui/material_ui.dart';

/// Design system color tokens derived from the Sarana Hijau UI/UX Blueprint.
class AppColors {
  const AppColors._();

  static const Color forestSlate = Color(0xFF1B2A22);
  static const Color primaryLeafGreen = Color(0xFF1E6B45);
  static const Color sageGreen = Color(0xFF4B8B64);
  static const Color mintCanvas = Color(0xFFF4F8F5);
  static const Color harvestGold = Color(0xFFD29C4A);
  static const Color harvestGoldDark = Color(0xFFB47D2A);
  static const Color harvestGoldText = Color(0xFF9A681E);
  static const Color controlSlateBlue = Color(0xFF3D7098);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color cardBorder = Color(0xFFE2EAE5);
  static const Color inputBorder = Color(0xFFD4E0D8);
  static const Color mutedText = Color(0xFF5C7065);
  static const Color subtleText = Color(0xFF6B7E73);
  static const Color softGreen = Color(0xFFE3F2E9);
  static const Color softGold = Color(0xFFFBF2E2);
  static const Color softBlue = Color(0xFFE7F1F8);
  static const Color accentMintText = Color(0xFFA7E0BD);
  static const Color dividerLight = Color(0xFFEDF2EE);
}

class AppTheme {
  const AppTheme._();

  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primaryLeafGreen,
      primary: AppColors.primaryLeafGreen,
      secondary: AppColors.harvestGold,
      tertiary: AppColors.controlSlateBlue,
      surface: AppColors.surfaceWhite,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.mintCanvas,
      cardTheme: CardThemeData(
        color: AppColors.surfaceWhite,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.cardBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF9FBF9),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.primaryLeafGreen,
            width: 1.5,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryLeafGreen,
          foregroundColor: Colors.white,
          minimumSize: const Size(44, 44),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.forestSlate,
          minimumSize: const Size(44, 44),
          side: const BorderSide(color: Color(0xFFC6D8CD)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
