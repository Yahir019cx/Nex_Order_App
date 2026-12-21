import 'package:flutter/material.dart';
import 'package:nex_order_app/core/theme/app_text_styles.dart';
import '../login_visuals.dart';

class LoginBrandPanel extends StatelessWidget {
  const LoginBrandPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final v = LoginVisuals.of(context);
    Widget artwork(Widget child) => v.artworkFilter == null
        ? child
        : ColorFiltered(colorFilter: v.artworkFilter!, child: child);
    return ExcludeSemantics(
      child: Stack(
        children: [
          Positioned(
            left: 35,
            top: 353,
            width: 879,
            height: 452,
            child: artwork(
              ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (rect) => const LinearGradient(
                  colors: [
                    Colors.transparent,
                    Colors.white,
                    Colors.white,
                    Colors.transparent,
                  ],
                  stops: [0, .06, .94, 1],
                ).createShader(rect),
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (rect) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.white,
                      Colors.white,
                      Colors.transparent,
                    ],
                    stops: [0, .05, .90, 1],
                  ).createShader(rect),
                  child: Image.asset(
                    LoginVisuals.scene,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),
            ),
          ),
          // El recorte operativo termina sobre el borde superior del servicio.
          // Se completa con su recurso transparente, sin alterar el resto de la escena.
          Positioned(
            left: 612,
            top: 333,
            width: 129,
            height: 108,
            child: artwork(
              Image.asset(
                LoginVisuals.service,
                fit: BoxFit.fill,
                filterQuality: FilterQuality.high,
              ),
            ),
          ),
          Positioned(
            left: 123,
            top: 143,
            width: 174,
            height: 107,
            child: Image.asset(LoginVisuals.isotype, fit: BoxFit.contain),
          ),
          Positioned(
            left: 333,
            top: 147,
            width: 1.5,
            height: 102,
            child: ColoredBox(color: v.muted.withValues(alpha: .8)),
          ),
          Positioned(
            left: 370,
            top: 143,
            width: 515,
            height: 107,
            child: v.dark
                ? Image.asset(LoginVisuals.wordmark, fit: BoxFit.contain)
                : ColorFiltered(
                    colorFilter: ColorFilter.mode(
                      v.foreground,
                      BlendMode.srcIn,
                    ),
                    child: Image.asset(
                      LoginVisuals.wordmark,
                      fit: BoxFit.contain,
                    ),
                  ),
          ),
          Positioned(
            left: 123,
            top: 280,
            child: Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: 'Tu operación. '),
                  TextSpan(
                    text: 'Bajo control.',
                    style: TextStyle(
                      color: v.gold,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              style: AppTextStyles.manropeBody(
                size: 34,
                color: v.foreground,
                weight: FontWeight.w500,
              ),
            ),
          ),
          Positioned(
            left: 123,
            top: 351,
            width: 91,
            height: 5,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: v.gold,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
