import 'package:flutter_test/flutter_test.dart';

import 'package:actividad_sensores_multimedia/data/controllers/catalogo_controller.dart';
import 'package:actividad_sensores_multimedia/data/models/producto.dart';

/// Datos de prueba creados únicamente en memoria (sin red ni base de datos).
Producto _productoDePrueba({
  required String nombre,
  required double precio,
}) {
  return Producto(
    nombre: nombre,
    categoria: 'Pruebas',
    precio: precio,
    descripcion: 'Producto usado en la suite automatizada',
    imagen: 'assets/images/prod_audio.jpg',
  );
}

void main() {
  group('Suite de Calidad - Lógica de Negocio', () {
    test('El carrito inicia vacío con total de artículos y monto en cero', () {
      // 1. ARRANGE: instanciar el controlador sin datos previos.
      final controlador = CatalogoController();

      // 2. ACT: consultar el estado inicial.
      final totalArticulos = controlador.totalArticulos;
      final montoTotal = controlador.montoTotal;
      final estaVacio = controlador.estaVacio;

      // 3. ASSERT: validar el estado esperado con expect().
      expect(totalArticulos, 0);
      expect(montoTotal, 0.0);
      expect(estaVacio, isTrue);
    });

    test('Agregar dos productos calcula artículos y suma monetaria exacta', () {
      // 1. ARRANGE: controlador y dos productos de prueba.
      final controlador = CatalogoController();
      final auriculares = _productoDePrueba(
        nombre: 'Auriculares Bluetooth',
        precio: 799.50,
      );
      const smartwatch = Producto(
        nombre: 'Smartwatch Deportivo',
        categoria: 'Wearables',
        precio: 250.25,
        descripcion: 'Producto usado en la suite automatizada',
        imagen: 'assets/images/prod_watch.jpg',
      );

      // 2. ACT: agregar ambos productos al carrito.
      controlador.agregarProductos([auriculares, smartwatch]);

      // 3. ASSERT: comprobar conteo y total monetario.
      expect(controlador.totalArticulos, 2);
      expect(controlador.montoTotal, 1049.75);
      expect(controlador.productos, hasLength(2));
    });

    test('Rechaza un precio negativo y no permite vaciar un carrito vacío', () {
      // 1. ARRANGE: controlador, producto inválido y operaciones a ejecutar.
      final controlador = CatalogoController();
      final productoInvalido = _productoDePrueba(
        nombre: 'Producto con precio inválido',
        precio: -10.0,
      );
      void actuarAgregar() => controlador.agregarProducto(productoInvalido);
      void actuarVaciar() => controlador.vaciarCarrito();

      // 2. ACT: las operaciones se invocan dentro de expect() para capturar
      //    las excepciones lanzadas por las reglas de negocio.

      // 3. ASSERT: la aduana de reglas debe rechazar ambas operaciones.
      expect(actuarAgregar, throwsArgumentError);
      expect(actuarVaciar, throwsA(isA<StateError>()));
      expect(controlador.totalArticulos, 0);
      expect(controlador.montoTotal, 0.0);
    });
  });
}
