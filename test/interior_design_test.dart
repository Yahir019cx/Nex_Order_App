import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nex_order_app/core/auth/auth_api.dart';
import 'package:nex_order_app/core/auth/auth_controller.dart';
import 'package:nex_order_app/core/auth/auth_scope.dart';
import 'package:nex_order_app/core/theme/design_system.dart';
import 'package:nex_order_app/core/theme/theme_scope.dart';
import 'package:nex_order_app/features/dashboard/app_shell.dart';
import 'package:nex_order_app/features/dashboard/admin/widgets/tables/table_card.dart';
import 'package:nex_order_app/features/dashboard/admin/widgets/inventory/inventory_card.dart';
import 'auth_controller_test.dart' show MemoryVault;

Future<void> loadReviewFonts(WidgetTester tester) async {
  await tester.runAsync(() async {
    for (final family in ['Manrope', 'Outfit']) {
      await (FontLoader(
        family,
      )..addFont(rootBundle.load('assets/fonts/$family-Variable.ttf'))).load();
    }
    await (FontLoader('packages/lucide_icons_flutter/Lucide')..addFont(
          rootBundle.load('packages/lucide_icons_flutter/assets/lucide.ttf'),
        ))
        .load();
  });
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets(
      'Interior $brightness: módulos, tamaños, filtros y formularios',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(1280, 800);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        await loadReviewFonts(tester);
        final auth = AuthController(api: AuthApi(), vault: MemoryVault());
        addTearDown(auth.dispose);
        final boundary = GlobalKey();
        var mode = brightness;
        await tester.pumpWidget(
          StatefulBuilder(
            builder: (context, setState) => ThemeScope(
              mode: mode == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
              onToggle: () => setState(
                () => mode = mode == Brightness.dark
                    ? Brightness.light
                    : Brightness.dark,
              ),
              child: AuthScope(
                controller: auth,
                child: RepaintBoundary(
                  key: boundary,
                  child: MaterialApp(
                    theme: AppTheme.build(mode),
                    home: const AppShell(),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          for (final image in tester.widgetList<Image>(find.byType(Image))) {
            await precacheImage(
              image.image,
              tester.element(find.byType(AppShell)),
            );
          }
        });
        Future<void> capture(String name) async {
          if (Platform.environment['NEXORDER_VISUAL_CAPTURE'] != '1') return;
          await tester.runAsync(() async {
            final img =
                await (boundary.currentContext!.findRenderObject()
                        as RenderRepaintBoundary)
                    .toImage();
            final data = await img.toByteData(format: ui.ImageByteFormat.png);
            await Directory('build/interior-review').create(recursive: true);
            await File(
              'build/interior-review/${brightness.name}-$name.png',
            ).writeAsBytes(data!.buffer.asUint8List());
            img.dispose();
          });
        }

        Future<void> nav(String id) async {
          await tester.tap(find.byKey(ValueKey('nav-$id')));
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: '$id / ${tester.view.physicalSize}',
          );
          final entry = find.byKey(ValueKey('nav-$id'));
          final center = tester.getRect(entry).center.dy;
          final icon = find.descendant(of: entry, matching: find.byType(Icon));
          expect(
            tester.getRect(icon).center.dy,
            closeTo(center, .5),
            reason: 'Icono centrado en la opción $id',
          );
          final label = find.descendant(of: entry, matching: find.byType(Text));
          if (label.evaluate().isNotEmpty) {
            expect(
              tester.getRect(label).center.dy,
              closeTo(center, .5),
              reason: 'Texto centrado en la opción $id',
            );
          }
        }

        for (final size in [
          const Size(1280, 800),
          const Size(1024, 768),
          const Size(1920, 1080),
          const Size(800, 600),
        ]) {
          tester.view.physicalSize = size;
          await tester.pumpAndSettle();
          for (final id in [
            'home',
            'tables',
            'products',
            'inventory',
            'users',
            'cashier',
            'cut',
            'settings',
          ]) {
            await nav(id);
            if (size == const Size(1280, 800)) await capture(id);
          }
        }
        tester.view.physicalSize = const Size(1280, 800);
        await tester.pumpAndSettle();
        await nav('tables');
        expect(find.byType(TableCard), findsWidgets);
        await tester.tap(find.text('Disponibles (2)'));
        await tester.pumpAndSettle();
        expect(find.byType(TableCard), findsNWidgets(2));
        await tester.tap(find.text('Todas (6)'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mesa 1'));
        await tester.pumpAndSettle();
        expect(find.text('Agregar productos'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await capture('cuenta');
        await tester.tap(find.text('Agregar productos'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await capture('selector');
        await nav('products');
        await tester.enterText(find.byType(TextField).first, 'zz-inexistente');
        await tester.pumpAndSettle();
        expect(find.text('Sin productos en esta sección'), findsOneWidget);
        await tester.enterText(find.byType(TextField).first, '');
        await tester.pumpAndSettle();
        await tester.tap(find.text('Agregar producto'));
        await tester.pumpAndSettle();
        expect(find.text('Nuevo producto'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await capture('producto-form');
        await tester.tap(find.text('Cancelar'));
        await tester.pumpAndSettle();
        await nav('inventory');
        final quantity = tester
            .widgetList<InventoryCard>(find.byType(InventoryCard))
            .first
            .item
            .quantity;
        await tester.tap(find.byTooltip('Aumentar cantidad').first);
        await tester.pumpAndSettle();
        expect(
          tester
              .widgetList<InventoryCard>(find.byType(InventoryCard))
              .first
              .item
              .quantity,
          quantity + 1,
        );
        await tester.tap(find.byTooltip('Disminuir cantidad').first);
        await tester.pumpAndSettle();
        expect(
          tester
              .widgetList<InventoryCard>(find.byType(InventoryCard))
              .first
              .item
              .quantity,
          quantity,
        );
        await tester.tap(find.text('Agregar artículo'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await capture('inventario-form');
        await tester.tap(find.text('Cancelar'));
        await tester.pumpAndSettle();
        await nav('users');
        await tester.tap(find.text('Agregar usuario'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await capture('usuario-form');
        await tester.tap(find.text('Cancelar'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Contraer menú'));
        await tester.pumpAndSettle();
        expect(find.byTooltip('Expandir menú'), findsOneWidget);
        await tester.tap(find.byTooltip('Expandir menú'));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byTooltip(
            brightness == Brightness.dark
                ? 'Cambiar a modo claro'
                : 'Cambiar a modo oscuro',
          ),
        );
        await tester.pumpAndSettle();
        expect(
          Theme.of(tester.element(find.byType(AppShell))).brightness,
          brightness == Brightness.dark ? Brightness.light : Brightness.dark,
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
