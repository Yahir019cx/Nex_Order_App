import 'package:flutter/material.dart';
import 'package:nex_order_app/core/theme/app_text_styles.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../login_visuals.dart';

class LoginInputField extends StatefulWidget {
  final String hint;
  final bool isPassword;
  final TextEditingController? controller;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;

  const LoginInputField({
    super.key,
    required this.hint,
    this.isPassword = false,
    this.controller,
    this.onSubmitted,
    this.enabled = true,
  });

  @override
  State<LoginInputField> createState() => _LoginInputFieldState();
}

class _LoginInputFieldState extends State<LoginInputField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final v = LoginVisuals.of(context);
    OutlineInputBorder border(Color color, [double width = 1.3]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: width),
        );
    return SizedBox(
      height: 68,
      child: TextField(
        controller: widget.controller,
        enabled: widget.enabled,
        onSubmitted: widget.onSubmitted,
        autocorrect: false,
        enableSuggestions: false,
        textInputAction: widget.isPassword
            ? TextInputAction.done
            : TextInputAction.next,
        obscureText: widget.isPassword && _obscure,
        style: AppTextStyles.manropeBody(size: 20, color: v.foreground),
        cursorColor: v.gold,
        textAlignVertical: TextAlignVertical.center,
        decoration: InputDecoration(
          prefixIcon: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Icon(
              widget.isPassword
                  ? LucideIcons.lockKeyhole
                  : LucideIcons.userRound,
              color: v.foreground,
              size: 30,
            ),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 88),
          hintText: widget.hint,
          hintStyle: AppTextStyles.manropeHint(size: 20, color: v.hint),
          filled: true,
          fillColor: v.field,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: border(v.border),
          enabledBorder: border(v.border),
          disabledBorder: border(v.border.withValues(alpha: .5)),
          focusedBorder: border(v.gold, 1.8),
          suffixIcon: widget.isPassword
              ? IconButton(
                  tooltip: _obscure
                      ? 'Mostrar contraseña'
                      : 'Ocultar contraseña',
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  icon: Icon(
                    _obscure ? LucideIcons.eye : LucideIcons.eyeOff,
                    color: v.foreground,
                    size: 28,
                  ),
                  onPressed: widget.enabled
                      ? () => setState(() => _obscure = !_obscure)
                      : null,
                )
              : null,
        ),
      ),
    );
  }
}
