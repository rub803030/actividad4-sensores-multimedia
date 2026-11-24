/// Producto disponible en el catálogo de la tienda.
class Producto {
  final String nombre;
  final String categoria;
  final double precio;
  final String descripcion;
  final String imagen;

  const Producto({
    required this.nombre,
    required this.categoria,
    required this.precio,
    required this.descripcion,
    required this.imagen,
  });
}
