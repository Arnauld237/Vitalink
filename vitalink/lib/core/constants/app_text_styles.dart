import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Typographie Nunito pour VitaLink
/// Taille minimale absolue : 12sp (accessibilité zones rurales)
class AppTextStyles {
  AppTextStyles._();

  static TextStyle _nunito({
    required double fontSize,
    required FontWeight fontWeight,
    Color? color,
    double? height,
  }) {
    return GoogleFonts.nunito(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? AppColors.textePrimaire,
      height: height,
    );
  }

  // H1 - 28sp, weight 700
  static TextStyle h1({Color? color}) => _nunito(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: color,
        height: 1.2,
      );

  // H2 - 22sp, weight 600
  static TextStyle h2({Color? color}) => _nunito(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: color,
        height: 1.3,
      );

  // H3 - 18sp, weight 600
  static TextStyle h3({Color? color}) => _nunito(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: color,
        height: 1.3,
      );

  // Corps - 15sp, weight 400
  static TextStyle corps({Color? color}) => _nunito(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: color,
        height: 1.5,
      );

  // Corps gras - 15sp, weight 600
  static TextStyle corpsGras({Color? color}) => _nunito(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: color,
        height: 1.5,
      );

  // Légende - 12sp, weight 400
  static TextStyle legende({Color? color}) => _nunito(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: color ?? AppColors.texteSecondaire,
        height: 1.4,
      );

  // Bouton - 16sp, weight 600
  static TextStyle bouton({Color? color}) => _nunito(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.fondBlanc,
        height: 1.0,
      );

  // Label - 14sp, weight 500
  static TextStyle label({Color? color}) => _nunito(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: color ?? AppColors.texteSecondaire,
        height: 1.4,
      );

  // Titre card - 16sp, weight 600
  static TextStyle titreCard({Color? color}) => _nunito(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: color,
        height: 1.3,
      );

  // SOS Urgent - 24sp, weight 700
  static TextStyle sosUrgent({Color? color}) => _nunito(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: color ?? AppColors.rouge,
        height: 1.2,
      );

  // QR Code Label - 14sp, weight 700
  static TextStyle qrCodeLabel({Color? color}) => _nunito(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: color ?? AppColors.textePrimaire,
        height: 1.2,
      );
}
