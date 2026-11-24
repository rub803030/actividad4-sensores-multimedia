import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:actividad_sensores_multimedia/presentation/views/catalogo_view.dart';

/// Monta la pantalla real dentro de un MaterialApp, sin emulador ni red.
Widget _crearCatalogoDePrueba() {
  return const MaterialApp(home: CatalogoView());
}

void main() {
  group('Suite de Calidad - Interfaz Gráfica', () {
    testWidgets('Renderizado inicial muestra título e insignia del carrito en 0',
        (WidgetTester tester) async {
      // 1. ARRANGE: preparar la pantalla en memoria virtual.
      final catalogo = _crearCatalogoDePrueba();
      final insignia = find.byKey(const Key('carrito-badge'));

      // 2. ACT: dibujar el widget y refrescar un fotograma.
      await tester.pumpWidget(catalogo);
      await tester.pump();

      // 3. ASSERT: verificar textos e insignia dibujados.
      expect(find.text('Catálogo de Productos'), findsOneWidget);
      expect(insignia, findsOneWidget);
      expect(
        find.descendant(of: insignia, matching: find.text('0')),
        findsOneWidget,
      );
      expect(find.text('0'), findsOneWidget);
    });

    testWidgets('Al tocar agregar producto el contador del carrito pasa a 1',
        (WidgetTester tester) async {
      // 1. ARRANGE: montar la pantalla y localizar el botón de agregar.
      await tester.pumpWidget(_crearCatalogoDePrueba());
      final botonAgregar = find.byTooltip('Agregar al carrito').first;
      final insignia = find.byKey(const Key('carrito-badge'));

      // 2. ACT: simular el toque y refrescar el fotograma visual.
      await tester.tap(botonAgregar);
      await tester.pump();

      // 3. ASSERT: la insignia debe actualizarse reactivamente a 1.
      expect(
        find.descendant(of: insignia, matching: find.text('1')),
        findsOneWidget,
      );
      expect(find.text('1'), findsOneWidget);
      expect(find.text('0'), findsNothing);
    });
  });
}
