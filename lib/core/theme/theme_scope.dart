import 'package:flutter/material.dart';

/// Preferencia visual compartida por login, shell y overlays; ajena a la sesión.
class ThemeScope extends InheritedWidget {
  const ThemeScope({
    super.key,
    required this.mode,
    required this.onToggle,
    required super.child,
  });
  final ThemeMode mode;
  final VoidCallback onToggle;
  static ThemeScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ThemeScope>();
  @override
  bool updateShouldNotify(ThemeScope oldWidget) => oldWidget.mode != mode;
}
