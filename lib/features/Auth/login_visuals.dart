import 'package:flutter/material.dart';

/// Paleta y recursos exclusivos del acceso. La geometría es común a ambos temas.
class LoginVisuals {
  const LoginVisuals(this.brightness);
  final Brightness brightness;
  bool get dark => brightness == Brightness.dark;
  static LoginVisuals of(BuildContext context) =>
      LoginVisuals(Theme.of(context).brightness);

  static const scene = 'assets/login/ilustracion_pos.webp';
  static const service = 'assets/login/ico_servicio.png';
  static const logo = 'assets/brand/logo_horizontal.png';
  static const isotype = 'assets/brand/isotipo.png';
  static const wordmark = 'assets/brand/wordmark.png';

  Color get background =>
      dark ? const Color(0xFF090909) : const Color(0xFFF8F5F0);
  Color get foreground =>
      dark ? const Color(0xFFF5F3EF) : const Color(0xFF28221D);
  Color get muted => dark ? const Color(0xFFACA9A6) : const Color(0xFF746C64);
  Color get hint => dark ? const Color(0xFF817C77) : const Color(0xFF8C8278);
  Color get gold => dark ? const Color(0xFFDEB68C) : const Color(0xFF956D46);
  Color get border => dark ? const Color(0xFF5B554E) : const Color(0xFFC8BAAA);
  Color get field => dark ? const Color(0x33151210) : const Color(0x80FFFFFF);
  Color get error => dark ? const Color(0xFFFCA5A5) : const Color(0xFFB3261E);
  List<Color> get button => dark
      ? const [Color(0xFFE5C09A), Color(0xFFCDA176)]
      : const [Color(0xFFE1BD94), Color(0xFFBD9165)];

  // Conserva el dibujo y la transparencia del recurso original en modo claro:
  // invierte luminosidad hacia marfil/bronce, sin cambiar su geometría.
  ColorFilter? get artworkFilter => dark
      ? null
      : const ColorFilter.matrix([
          -.12118,
          -.40766,
          -.04116,
          0,
          249,
          -.16158,
          -.54355,
          -.05487,
          0,
          246,
          -.19772,
          -.66514,
          -.06714,
          0,
          240,
          0,
          0,
          0,
          1,
          0,
        ]);
}
