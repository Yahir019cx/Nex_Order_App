import 'package:flutter/material.dart';

/// Outfit  → títulos y headings
/// Manrope → texto general, labels, botones
class AppTextStyles {
  AppTextStyles._();

  // ── Outfit (títulos) ─────────────────────────────────────────────────────

  static TextStyle outfitDisplay({
    double size = 40,
    FontWeight weight = FontWeight.bold,
    Color? color,
    double? letterSpacing,
  }) => TextStyle(
    fontFamily: 'Outfit',
    fontSize: size,
    fontWeight: weight,
    color: color,
    letterSpacing: letterSpacing,
  );

  static TextStyle outfitHeading({
    double size = 34,
    FontWeight weight = FontWeight.bold,
    Color? color,
    double? letterSpacing,
  }) => TextStyle(
    fontFamily: 'Outfit',
    fontSize: size,
    fontWeight: weight,
    color: color,
    letterSpacing: letterSpacing,
  );

  // ── Manrope (texto general) ───────────────────────────────────────────────

  static TextStyle manropeBody({
    double size = 14,
    FontWeight weight = FontWeight.normal,
    Color? color,
  }) => TextStyle(
    fontFamily: 'Manrope',
    fontSize: size,
    fontWeight: weight,
    color: color,
  );

  static TextStyle manropeLabel({
    double size = 14,
    FontWeight weight = FontWeight.w500,
    Color? color,
  }) => TextStyle(
    fontFamily: 'Manrope',
    fontSize: size,
    fontWeight: weight,
    color: color,
  );

  static TextStyle manropeButton({
    double size = 16,
    FontWeight weight = FontWeight.w600,
    Color? color,
  }) => TextStyle(
    fontFamily: 'Manrope',
    fontSize: size,
    fontWeight: weight,
    color: color,
    letterSpacing: 0.2,
  );

  static TextStyle manropeHint({double size = 14, Color? color}) =>
      TextStyle(fontFamily: 'Manrope', fontSize: size, color: color);

  static TextStyle manropeCaption({double size = 13, Color? color}) =>
      TextStyle(fontFamily: 'Manrope', fontSize: size, color: color);
}
