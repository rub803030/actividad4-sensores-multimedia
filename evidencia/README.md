# Evidencia Actividad 6 — Suite de pruebas `flutter_test`

**Rama:** `feature/pruebas-automatizadas` (creada desde `develop`).

## Comandos ejecutados

```bash
git checkout develop
git checkout -b feature/pruebas-automatizadas
flutter pub get
flutter analyze      # No issues found!
flutter test         # 00:02 +5: All tests passed!
git add .
git commit -m "test: implementar suite de pruebas unitarias y de widgets con patron AAA"
```

## Resultado de la suite

```text
00:00 +0: loading test/unit/catalogo_controller_test.dart
00:00 +1: El carrito inicia vacío con total de artículos y monto en cero
00:00 +2: Agregar dos productos calcula artículos y suma monetaria exacta
00:00 +3: Rechaza un precio negativo y no permite vaciar un carrito vacío
00:01 +4: Renderizado inicial muestra título e insignia del carrito en 0
00:02 +5: Al tocar agregar producto el contador del carrito pasa a 1
00:02 +5: All tests passed!
```

## Archivos

- `test/unit/catalogo_controller_test.dart` — 3 pruebas unitarias con AAA.
- `test/widget/catalogo_widget_test.dart` — 2 pruebas de widget con AAA.
- `lib/data/controllers/catalogo_controller.dart` — lógica aislada del carrito.
- `lib/presentation/views/catalogo_view.dart` — usa el controlador y muestra un `Badge` reactivo.
- `assets/images/` — imágenes locales de la tarjeta/banner (sin dependencias de red).
- `flutter_test_vscode.png` — captura real de la terminal integrada de VS Code.
- `flutter_test_resultado.png` — salida limpia de la consola con el mensaje final en verde.

> Nota: la terminal integrada de este entorno no emitió códigos ANSI de color,
> por eso se incluye además una vista limpia de la misma salida real con el
> mensaje `All tests passed!` en verde, como pide la rúbrica.
