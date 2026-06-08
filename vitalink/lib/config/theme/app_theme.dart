import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

/// ThemeData complet pour VitaLink
/// 
/// Configure :
/// - Couleurs principales et secondaires
/// - Typographie (Nunito)
/// - Composants (boutons, cards, inputs, etc.)
/// - Thème clair uniquement (pas de dark mode pour l'instant)
class AppTheme {
  AppTheme._();

  /// ThemeData principal de l'application
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      
      // Couleurs
      colorScheme: const ColorScheme.light(
        primary: AppColors.bleu,
        onPrimary: AppColors.fondBlanc,
        secondary: AppColors.vert,
        onSecondary: AppColors.fondBlanc,
        error: AppColors.rouge,
        onError: AppColors.fondBlanc,
        surface: AppColors.fondBlanc,
        onSurface: AppColors.textePrimaire,
        tertiary: AppColors.violet,
        onTertiary: AppColors.fondBlanc,
      ),
      
      // Scaffold
      scaffoldBackgroundColor: AppColors.fondPage,
      
      // AppBar
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.fondBlanc,
        foregroundColor: AppColors.textePrimaire,
        titleTextStyle: AppTextStyles.h2(),
        iconTheme: const IconThemeData(color: AppColors.bleu),
      ),
      
      // Bottom Navigation Bar
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.fondBlanc,
        selectedItemColor: AppColors.bleu,
        unselectedItemColor: AppColors.grisMoyen,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        showSelectedLabels: true,
        showUnselectedLabels: true,
      ),
      
      // Cards
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        color: AppColors.fondBlanc,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      
      // Boutons élevés (ElevatedButton)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 2,
          backgroundColor: AppColors.bleu,
          foregroundColor: AppColors.fondBlanc,
          textStyle: AppTextStyles.bouton(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          minimumSize: const Size(double.infinity, 50),
        ),
      ),
      
      // Boutons texte (TextButton)
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.bleu,
          textStyle: AppTextStyles.corpsGras(color: AppColors.bleu),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
      ),
      
      // Boutons outline (OutlinedButton)
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.bleu,
          side: const BorderSide(color: AppColors.bleu, width: 1.5),
          textStyle: AppTextStyles.bouton(color: AppColors.bleu),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          minimumSize: const Size(double.infinity, 50),
        ),
      ),
      
      // Champs de texte (TextField)
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.grisTresClair,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.bleu, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.rouge, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.rouge, width: 2),
        ),
        labelStyle: AppTextStyles.label(),
        hintStyle: AppTextStyles.corps(color: AppColors.texteDesactive),
        errorStyle: AppTextStyles.legende(color: AppColors.rouge),
        prefixIconColor: AppColors.grisMoyen,
        suffixIconColor: AppColors.grisMoyen,
      ),
      
      // Floating Action Button
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.rouge,
        foregroundColor: AppColors.fondBlanc,
        elevation: 4,
        shape: CircleBorder(),
      ),
      
      // Chips
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.grisTresClair,
        selectedColor: AppColors.bleuClair,
        labelStyle: AppTextStyles.corps(),
        secondaryLabelStyle: AppTextStyles.corpsGras(color: AppColors.bleu),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      
      // List Tiles
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        tileColor: AppColors.fondBlanc,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        titleTextStyle: AppTextStyles.corpsGras(),
        subtitleTextStyle: AppTextStyles.legende(),
        iconColor: AppColors.grisMoyen,
      ),
      
      // Dividers
      dividerTheme: const DividerThemeData(
        color: AppColors.grisClair,
        thickness: 1,
        space: 1,
      ),
      
      // Badges
      badgeTheme: const BadgeThemeData(
        backgroundColor: AppColors.rouge,
        textColor: AppColors.fondBlanc,
      ),
      
      // SnackBars
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.grisFonce,
        contentTextStyle: AppTextStyles.corps(color: AppColors.fondBlanc),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      
      // Dialogs
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.fondBlanc,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        titleTextStyle: AppTextStyles.h2(),
        contentTextStyle: AppTextStyles.corps(),
      ),
      
      // Bottom Sheets
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.fondBlanc,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      
      // Progress Indicators
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.bleu,
        linearTrackColor: AppColors.grisClair,
        circularTrackColor: AppColors.grisClair,
      ),
      
      // Switches
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.bleu;
          }
          return AppColors.grisMoyen;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.bleuClair;
          }
          return AppColors.grisClair;
        }),
      ),
      
      // Checkboxes
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.bleu;
          }
          return AppColors.grisMoyen;
        }),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      
      // Radio Buttons
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.bleu;
          }
          return AppColors.grisMoyen;
        }),
      ),
    );
  }
}
