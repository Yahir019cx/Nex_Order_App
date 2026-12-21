import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nex_order_app/core/auth/auth_api.dart';
import 'package:nex_order_app/core/auth/auth_controller.dart';
import 'package:nex_order_app/core/auth/auth_scope.dart';
import 'package:nex_order_app/features/Auth/login_screen.dart';
import 'auth_controller_test.dart' show MemoryVault;

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('Login $brightness: escritorio, inputs y validación', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      var requests = 0;
      final auth = AuthController(
        api: AuthApi(
          client: MockClient((request) async {
            requests++;
            return http.Response('', 401);
          }),
        ),
        vault: MemoryVault(),
      );
      addTearDown(auth.dispose);
      final boundary = GlobalKey();
      await tester.runAsync(() async {
        for (final family in ['Manrope', 'Outfit']) {
          await (FontLoader(family)
                ..addFont(rootBundle.load('assets/fonts/$family-Variable.ttf')))
              .load();
        }
        await (FontLoader('packages/lucide_icons_flutter/Lucide')..addFont(
              rootBundle.load(
                'packages/lucide_icons_flutter/assets/lucide.ttf',
              ),
            ))
            .load();
      });
      Future<void> render(Size size) async {
        tester.view.physicalSize = size;
        await tester.pumpWidget(
          AuthScope(
            controller: auth,
            child: MaterialApp(
              theme: ThemeData(brightness: brightness),
              home: RepaintBoundary(key: boundary, child: const LoginScreen()),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          for (final image in tester.widgetList<Image>(find.byType(Image))) {
            await precacheImage(
              image.image,
              tester.element(find.byType(LoginScreen)),
            );
          }
        });
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      for (final size in [
        const Size(1724, 912),
        const Size(1280, 720),
        const Size(1920, 1080),
        const Size(2560, 1080),
        const Size(1024, 768),
        const Size(800, 600),
      ]) {
        await render(size);
        expect(find.byType(TextField), findsNWidgets(2));
        final button = tester.getRect(find.byType(ElevatedButton));
        expect(button.left, greaterThanOrEqualTo(0));
        expect(button.bottom, lessThanOrEqualTo(size.height));
      }
      await render(const Size(1724, 912));
      final toggle = brightness == Brightness.dark
          ? 'Cambiar a modo claro'
          : 'Cambiar a modo oscuro';
      await tester.enterText(find.byType(TextField).first, 'operador.visual');
      await tester.tap(find.byTooltip(toggle));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField).first).controller!.text,
        'operador.visual',
      );
      expect(
        Theme.of(tester.element(find.byType(TextField).first)).brightness,
        brightness == Brightness.dark ? Brightness.light : Brightness.dark,
      );
      await tester.tap(
        find.byTooltip(
          brightness == Brightness.dark
              ? 'Cambiar a modo oscuro'
              : 'Cambiar a modo claro',
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '');
      await tester.pumpAndSettle();
      // Capturas reproducibles opcionales; no forman parte del bundle.
      if (Platform.environment['NEXORDER_VISUAL_CAPTURE'] == '1') {
        await tester.runAsync(() async {
          final image =
              await (boundary.currentContext!.findRenderObject()
                      as RenderRepaintBoundary)
                  .toImage();
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          await Directory('build/login-review').create(recursive: true);
          await File(
            'build/login-review/${brightness.name}.png',
          ).writeAsBytes(data!.buffer.asUint8List());
          image.dispose();
        });
      }
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();
      expect(find.text('Ingresa tu usuario y contraseña.'), findsOneWidget);
      expect(requests, 0);
      await tester.enterText(
        find.byType(TextField).at(1),
        'solo-prueba-visual',
      );
      expect(
        tester.widget<TextField>(find.byType(TextField).at(1)).obscureText,
        isTrue,
      );
      await tester.tap(find.byTooltip('Mostrar contraseña'));
      await tester.pump();
      expect(
        tester.widget<TextField>(find.byType(TextField).at(1)).obscureText,
        isFalse,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
