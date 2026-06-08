import 'package:flutter/material.dart';

/// Palette de couleurs SantéCam / VitaLink
/// Ces couleurs sont utilisées dans toute l'application
class AppColors {
  AppColors._();

  // Couleurs principales
  static const Color rouge = Color(0xFFA32D2D);
  static const Color bleu = Color(0xFF185FA5);
  static const Color vert = Color(0xFF0F6E56);
  static const Color violet = Color(0xFF534AB7);
  static const Color ambre = Color(0xFFBA7517);
  static const Color grisFonce = Color(0xFF5F5E5A);

  // Fonds de page
  static const Color fondPage = Color(0xFFF5F5F0);
  static const Color fondBlanc = Color(0xFFFFFFFF);

  // Variantes claires (fonds de cards)
  static const Color rougeClair = Color(0xFFFCEBEB);
  static const Color bleuClair = Color(0xFFE6F1FB);
  static const Color vertClair = Color(0xFFE1F5EE);
  static const Color violetClair = Color(0xFFEEEDFE);
  static const Color ambreClair = Color(0xFFFEF3E6);

  // Niveaux de triage
  static const Color triageBenin = Color(0xFF0F6E56); // Vert
  static const Color triageModere = Color(0xFFBA7517); // Ambre
  static const Color triageUrgent = Color(0xFFA32D2D); // Rouge

  // Types de structures sanitaires
  static const Color hopital = Color(0xFFA32D2D); // Rouge - H
  static const Color dispensaire = Color(0xFF185FA5); // Bleu - D
  static const Color pharmacie = Color(0xFF0F6E56); // Vert - Rx

  // États
  static const Color succes = Color(0xFF0F6E56);
  static const Color erreur = Color(0xFFA32D2D);
  static const Color avertissement = Color(0xFFBA7517);
  static const Color information = Color(0xFF185FA5);

  // Gris
  static const Color grisMoyen = Color(0xFF9E9E9E);
  static const Color grisClair = Color(0xFFE0E0E0);
  static const Color grisTresClair = Color(0xFFF5F5F5);

  // Texte
  static const Color textePrimaire = Color(0xFF212121);
  static const Color texteSecondaire = Color(0xFF5F5E5A);
  static const Color texteDesactive = Color(0xFF9E9E9E);
  static const Color texteSurFondFonce = Color(0xFFFFFFFF);
}
