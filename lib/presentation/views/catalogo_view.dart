import 'package:flutter/material.dart';

import '../../domain/repositories/activity_record_repository.dart';
import 'activity_reports_view.dart';
import 'monitor_sensores_view.dart';

class CatalogoView extends StatelessWidget {
  const CatalogoView({
    super.key,
    required this.activityRecordRepository,
    this.requestNotificationPermission,
  });

  final ActivityRecordRepository activityRecordRepository;
  final Future<bool> Function()? requestNotificationPermission;

  @override
  Widget build(BuildContext context) {
    final productos = const [
      _Producto(
        nombre: 'Auriculares Bluetooth',
        categoria: 'Audio',
        precio: 799,
        descripcion: 'Sonido envolvente, cancelación de ruido y batería de larga duración.',
        imagen: 'assets/images/prod_audio.jpg',
      ),
      _Producto(
        nombre: 'Smartwatch Deportivo',
        categoria: 'Wearables',
        precio: 1499,
        descripcion:
            'Monitoreo de actividad, salud y notificaciones inteligentes.',
        imagen: 'assets/images/prod_watch.jpg',
      ),
      _Producto(
        nombre: 'Bocina Portátil',
        categoria: 'Audio',
        precio: 999,
        descripcion:
            'Potencia portátil con conexión inalámbrica y diseño resistente.',
        imagen: 'assets/images/prod_speaker.jpg',
      ),
      _Producto(
        nombre: 'Power Bank 10000mAh',
        categoria: 'Accesorios',
        precio: 549,
        descripcion: 'Carga rápida y compacta para tus dispositivos móviles.',
        imagen: 'assets/images/prod_power.jpg',
      ),
      _Producto(
        nombre: 'Teclado Mecánico',
        categoria: 'Periféricos',
        precio: 1299,
        descripcion: 'Precisión, iluminación y comodidad para trabajo o juego.',
        imagen: 'assets/images/prod_keyboard.jpg',
      ),
    ];

    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo de Productos'),
        actions: [
          IconButton(
            tooltip: 'Monitor de sensores',
            icon: const Icon(Icons.sensors),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      MonitorSensoresView(repository: activityRecordRepository),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Reportes',
            icon: const Icon(Icons.assessment_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ActivityReportsView(
                    repository: activityRecordRepository,
                    requestNotificationPermission:
                        requestNotificationPermission,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  children: [
                    Image.asset(
                      'assets/images/banner_catalogo.jpg',
                      height: 170,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withValues(alpha: 0.10),
                              Colors.black.withValues(alpha: 0.35),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                    ),
                    const Positioned(
                      left: 16,
                      bottom: 16,
                      right: 16,
                      child: Text(
                        'Explora productos y accede al monitor de sensores desde el ícono superior.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Icon(Icons.shopping_bag_outlined, color: scheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Productos destacados',
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...productos.map(
                (producto) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _ProductCard(producto: producto),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Producto {
  final String nombre;
  final String categoria;
  final double precio;
  final String descripcion;
  final String imagen;

  const _Producto({
    required this.nombre,
    required this.categoria,
    required this.precio,
    required this.descripcion,
    required this.imagen,
  });
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.producto});

  final _Producto producto;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final imageSize = constraints.maxWidth < 360 ? 72.0 : 92.0;
        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              showDialog<void>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: Text(producto.nombre),
                  content: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.asset(
                            producto.imagen,
                            width: 180,
                            height: 160,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(producto.descripcion),
                        const SizedBox(height: 12),
                        Text('Categoría: ${producto.categoria}'),
                        Text(
                          'Precio: \$${producto.precio.toStringAsFixed(2)}',
                        ),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: const Text('Cerrar'),
                    ),
                  ],
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset(
                      producto.imagen,
                      width: imageSize,
                      height: imageSize,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          producto.nombre,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          producto.descripcion,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.primaryContainer,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                producto.categoria,
                                style: TextStyle(
                                  color: scheme.onPrimaryContainer,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              '\$${producto.precio.toStringAsFixed(2)}',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: scheme.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
