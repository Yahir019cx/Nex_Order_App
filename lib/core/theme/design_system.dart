import 'package:flutter/material.dart';

/// Tokens operativos. El login mantiene su composición cinematográfica propia.
abstract final class AppMetrics {
  static const space = 8.0;
  static const page = 24.0;
  static const radius = 10.0;
  static const control = 44.0;
  static const compactControl = 36.0;
  static const motion = Duration(milliseconds: 180);
  static const cardRadius = BorderRadius.all(Radius.circular(radius));
  static const fieldPadding = EdgeInsets.symmetric(
    horizontal: 14,
    vertical: 13,
  );
}

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.sidebar,
    required this.surface,
    required this.border,
    required this.accent,
    required this.textPrimary,
    required this.textMuted,
    required this.textHint,
    required this.inputFill,
    required this.success,
    required this.danger,
    required this.warning,
    required this.info,
    required this.onAccent,
  });
  final Color background,
      sidebar,
      surface,
      border,
      accent,
      textPrimary,
      textMuted,
      textHint,
      inputFill,
      success,
      danger,
      warning,
      info,
      onAccent;
  Color get formPanel => surface;
  Color get textCaption => textMuted;
  Color get selected => accent.withValues(alpha: .10);
  Color get shadow => const Color(0x14000000);
  Color get scrim => const Color(0x80000000);
  Color get onDanger => const Color(0xFFFFFFFF);
  static const dark = AppPalette(
    background: Color(0xFF0E0E10),
    sidebar: Color(0xFF171719),
    surface: Color(0xFF1D1D20),
    border: Color(0xFF2C2C30),
    accent: Color(0xFFD6B689),
    textPrimary: Color(0xFFF7F3EA),
    textMuted: Color(0xFFA5A5AE),
    textHint: Color(0xFF85858F),
    inputFill: Color(0xFF171719),
    success: Color(0xFF79C5A0),
    danger: Color(0xFFED9999),
    warning: Color(0xFFE4BD78),
    info: Color(0xFF92B8DB),
    onAccent: Color(0xFF221B13),
  );
  static const light = AppPalette(
    background: Color(0xFFF5F5F6),
    sidebar: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    border: Color(0xFFE4E4E7),
    accent: Color(0xFF9A6D36),
    textPrimary: Color(0xFF202024),
    textMuted: Color(0xFF64646F),
    textHint: Color(0xFF73737D),
    inputFill: Color(0xFFFAFAFB),
    success: Color(0xFF247553),
    danger: Color(0xFFBA4242),
    warning: Color(0xFF8E651D),
    info: Color(0xFF356A99),
    onAccent: Color(0xFFFFFFFF),
  );
  @override
  AppPalette copyWith() => this;
  @override
  AppPalette lerp(covariant AppPalette? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      background: mix(background, other.background),
      sidebar: mix(sidebar, other.sidebar),
      surface: mix(surface, other.surface),
      border: mix(border, other.border),
      accent: mix(accent, other.accent),
      textPrimary: mix(textPrimary, other.textPrimary),
      textMuted: mix(textMuted, other.textMuted),
      textHint: mix(textHint, other.textHint),
      inputFill: mix(inputFill, other.inputFill),
      success: mix(success, other.success),
      danger: mix(danger, other.danger),
      warning: mix(warning, other.warning),
      info: mix(info, other.info),
      onAccent: mix(onAccent, other.onAccent),
    );
  }
}

extension DesignContext on BuildContext {
  AppPalette get colors =>
      Theme.of(this).extension<AppPalette>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? AppPalette.dark
          : AppPalette.light);
}

abstract final class AppTheme {
  static ThemeData build(Brightness brightness) {
    final c = brightness == Brightness.dark
        ? AppPalette.dark
        : AppPalette.light;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: c.accent,
          brightness: brightness,
        ).copyWith(
          primary: c.accent,
          onPrimary: c.onAccent,
          surface: c.surface,
          onSurface: c.textPrimary,
          onSurfaceVariant: c.textMuted,
          outline: c.border,
          error: c.danger,
        );
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: 'Manrope',
    );
    final shape = const RoundedRectangleBorder(borderRadius: AppMetrics.cardRadius);
    Color overlay(Set<WidgetState> states) => c.accent.withValues(
      alpha: states.contains(WidgetState.pressed)
          ? .16
          : states.contains(WidgetState.focused)
          ? .14
          : .07,
    );
    final button = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 18),
      ),
      shape: WidgetStatePropertyAll(shape),
      elevation: const WidgetStatePropertyAll(0),
      textStyle: const WidgetStatePropertyAll(
        TextStyle(
          fontFamily: 'Manrope',
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      overlayColor: WidgetStateProperty.resolveWith(overlay),
    );
    return base.copyWith(
      extensions: [c],
      scaffoldBackgroundColor: c.background,
      textTheme: base.textTheme.apply(
        bodyColor: c.textPrimary,
        displayColor: c.textPrimary,
      ),
      iconTheme: IconThemeData(color: c.textMuted, size: 20),
      dividerTheme: DividerThemeData(color: c.border, thickness: 1, space: 1),
      hoverColor: c.selected,
      focusColor: c.accent.withValues(alpha: .15),
      highlightColor: c.selected,
      splashFactory: InkRipple.splashFactory,
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: button.copyWith(
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled) ? c.inputFill : c.accent,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled) ? c.textHint : c.onAccent,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(style: button),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: button.copyWith(
          side: WidgetStatePropertyAll(BorderSide(color: c.border)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(style: button),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
          shape: WidgetStatePropertyAll(shape),
          overlayColor: WidgetStateProperty.resolveWith(overlay),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.inputFill,
        isDense: true,
        contentPadding: AppMetrics.fieldPadding,
        hintStyle: TextStyle(color: c.textHint, fontSize: 13),
        prefixIconColor: c.textMuted,
        suffixIconColor: c.textMuted,
        border: OutlineInputBorder(
          borderRadius: AppMetrics.cardRadius,
          borderSide: BorderSide(color: c.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppMetrics.cardRadius,
          borderSide: BorderSide(color: c.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppMetrics.cardRadius,
          borderSide: BorderSide(color: c.accent, width: 1.5),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 2,
        shape: shape.copyWith(side: BorderSide(color: c.border)),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        shape: shape.copyWith(side: BorderSide(color: c.border)),
        elevation: 3,
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(c.surface),
          shape: WidgetStatePropertyAll(
            shape.copyWith(side: BorderSide(color: c.border)),
          ),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: c.surface,
        selectedColor: c.selected,
        side: BorderSide(color: c.border),
        shape: shape,
        labelStyle: TextStyle(
          fontFamily: 'Manrope',
          color: c.textPrimary,
          fontSize: 12,
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: c.textPrimary,
          borderRadius: BorderRadius.circular(6),
        ),
        textStyle: TextStyle(color: c.surface, fontSize: 12),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.surface,
        contentTextStyle: TextStyle(color: c.textPrimary),
        behavior: SnackBarBehavior.floating,
        shape: shape.copyWith(side: BorderSide(color: c.border)),
      ),
      dataTableTheme: DataTableThemeData(
        headingRowColor: WidgetStatePropertyAll(c.inputFill),
        headingTextStyle: TextStyle(
          color: c.textMuted,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        dataTextStyle: TextStyle(color: c.textPrimary, fontSize: 13),
        dataRowMinHeight: 52,
        dataRowMaxHeight: 60,
        dividerThickness: 1,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.accent,
        selectionColor: c.accent.withValues(alpha: .25),
        selectionHandleColor: c.accent,
      ),
    );
  }
}
