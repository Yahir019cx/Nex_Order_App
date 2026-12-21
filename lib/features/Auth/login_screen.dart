import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'login_visuals.dart';
import 'package:nex_order_app/core/theme/theme_scope.dart';
import 'widgets/login_backdrop.dart';
import 'widgets/login_brand_panel.dart';
import 'widgets/login_form_panel.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  Brightness? _brightness;

  @override
  Widget build(BuildContext context) {
    final brightness = _brightness ?? Theme.of(context).brightness;
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: brightness == Brightness.dark
            ? const ColorScheme.dark()
            : const ColorScheme.light(),
      ),
      child: Builder(builder: _buildContent),
    );
  }

  Widget _buildContent(BuildContext context) {
    final visuals = LoginVisuals.of(context);
    return Scaffold(
      backgroundColor: visuals.background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Un único plano conserva proporciones, incluso en monitores ultrawide.
          // En ventanas muy pequeñas se permite desplazamiento, sin aplastar inputs.
          final width = math.max(960.0, constraints.maxWidth);
          final height = math.max(580.0, constraints.maxHeight);
          return SingleChildScrollView(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: width,
                height: height,
                child: Stack(
                  children: [
                    Positioned.fill(child: LoginBackdrop(visuals: visuals)),
                    const Positioned.fill(
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: SizedBox(
                          width: 1724,
                          height: 912,
                          child: Stack(
                            children: [
                              Positioned.fill(child: LoginBrandPanel()),
                              Positioned(
                                left: 1029,
                                top: 199,
                                width: 573,
                                height: 617,
                                child: LoginFormPanel(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 20,
                      right: 24,
                      child: IconButton.filledTonal(
                        tooltip: visuals.dark
                            ? 'Cambiar a modo claro'
                            : 'Cambiar a modo oscuro',
                        onPressed:
                            ThemeScope.maybeOf(context)?.onToggle ??
                            () => setState(
                              () => _brightness = visuals.dark
                                  ? Brightness.light
                                  : Brightness.dark,
                            ),
                        style: IconButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          foregroundColor: visuals.gold,
                          backgroundColor: visuals.field,
                          side: BorderSide(color: visuals.border),
                        ),
                        icon: Icon(
                          visuals.dark ? LucideIcons.sun : LucideIcons.moon,
                          size: 23,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
