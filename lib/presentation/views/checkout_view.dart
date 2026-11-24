import 'package:flutter/material.dart';

import '../../data/models/producto.dart';
import '../../data/services/notificaciones_service.dart';

/// Vista del carrito donde se confirma la compra y se dispara la notificación.
class CheckoutView extends StatelessWidget {
  final List<Producto> carrito;

  const CheckoutView({super.key, required this.carrito});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final total = carrito.fold<double>(0.0, (suma, p) => suma + p.precio);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Carrito de compras'),
      ),
      body: carrito.isEmpty
          ? const Center(
              child: Text('Agrega productos al carrito para continuar.'),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: carrito.length,
                    itemBuilder: (context, index) {
                      final producto = carrito[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(
                              producto.imagen,
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                            ),
                          ),
                          title: Text(producto.nombre),
                          subtitle: Text(producto.categoria),
                          trailing: Text(
                            '\$${producto.precio.toStringAsFixed(2)}',
                            style: TextStyle(
                              color: scheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 12,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total a pagar',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '\$${total.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: scheme.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () async {
                          await NotificacionesService.mostrarNotificacionCompra(
                            total,
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Pedido confirmado. Revisa la notificación.',
                                ),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.payment),
                        label: const Text('Confirmar pago'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(double.infinity, 52),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
