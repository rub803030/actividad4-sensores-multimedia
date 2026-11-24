import '../models/producto.dart';

/// Controlador del carrito de EcoMarket.
///
/// Toda su lógica es puramente local (en memoria): no consulta internet,
/// bases de datos ni plugins, por lo que puede probarse de forma aislada.
class CatalogoController {
  final List<Producto> _carrito = <Producto>[];

  /// Copia de solo lectura del carrito (evita mutaciones desde el exterior).
  List<Producto> get productos => List<Producto>.unmodifiable(_carrito);

  /// Cantidad de artículos que hay actualmente en el carrito.
  int get totalArticulos => _carrito.length;

  /// Suma de los precios de todos los artículos del carrito.
  double get montoTotal =>
      _carrito.fold<double>(0.0, (suma, producto) => suma + producto.precio);

  /// Verdadero cuando no hay artículos en el carrito.
  bool get estaVacio => _carrito.isEmpty;

  /// Agrega un producto validando las reglas de negocio de la tienda.
  ///
  /// Lanza [ArgumentError] si el nombre está vacío o si el precio no es
  /// estrictamente positivo.
  void agregarProducto(Producto producto) {
    if (producto.nombre.trim().isEmpty) {
      throw ArgumentError.value(
        producto.nombre,
        'nombre',
        'El nombre del producto no puede estar vacío',
      );
    }
    if (producto.precio <= 0) {
      throw ArgumentError.value(
        producto.precio,
        'precio',
        'El precio debe ser mayor que cero',
      );
    }
    _carrito.add(producto);
  }

  /// Agrega varios productos respetando las mismas validaciones.
  void agregarProductos(List<Producto> productos) {
    for (final producto in productos) {
      agregarProducto(producto);
    }
  }

  /// Vacía el carrito. No permite vaciar un carrito ya vacío.
  void vaciarCarrito() {
    if (_carrito.isEmpty) {
      throw StateError('No hay productos en el carrito para vaciar');
    }
    _carrito.clear();
  }
}
