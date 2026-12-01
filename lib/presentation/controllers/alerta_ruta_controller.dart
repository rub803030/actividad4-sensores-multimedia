import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../data/services/notificaciones_service.dart';
import '../../data/services/reproductor_alerta.dart';

/// Controla el modo "Alerta de Impacto o Emergencia en Ruta".
///
 /// Escucha el stream del acelerómetro, aplica el umbral de 15.0 m/s² y
 /// dispara sonido local + notificación con un periodo de enfriamiento.
/// El widget únicamente observa este ChangeNotifier con ListenableBuilder.
class AlertaRutaController extends ChangeNotifier {
  AlertaRutaController({
    Stream<AccelerometerEvent>? eventos,
    ReproductorAlerta? reproductor,
    Future<void> Function()? alNotificar,
    DateTime Function()? reloj,
  })  : _eventos = eventos ?? accelerometerEventStream(),
        _reproductor = reproductor ?? ReproductorAudioAssets(),
        _alNotificar = alNotificar ??
            NotificacionesService.mostrarNotificacionEmergencia,
        _reloj = reloj ?? DateTime.now;

  static const double umbral = 15.0;
  static const Duration cooldown = Duration(milliseconds: 1500);
  static const Duration duracionAlerta = Duration(milliseconds: 1200);

  final Stream<AccelerometerEvent> _eventos;
  final ReproductorAlerta _reproductor;
  final Future<void> Function() _alNotificar;
  final DateTime Function() _reloj;

  StreamSubscription<AccelerometerEvent>? _suscripcion;
  Timer? _indicador;
  DateTime _ultimaAlerta = DateTime.fromMillisecondsSinceEpoch(0);

  double x = 0;
  double y = 0;
  double z = 0;
  bool alertaActiva = false;
  bool sensorDisponible = true;
  String? errorSensor;

  /// Se llama desde `initState` del view, nunca desde `build`.
  void iniciar() {
    if (_suscripcion != null) return;
    _suscripcion = _eventos.listen(
      (AccelerometerEvent evento) => _procesar(evento.x, evento.y, evento.z),
      onError: (Object error, StackTrace stack) {
        sensorDisponible = false;
        errorSensor = 'Acelerómetro no disponible: $error';
        notifyListeners();
      },
      cancelOnError: false,
    );
  }

  /// Regla pura de negocio, fácil de probar por separado.
  static bool superaUmbral(double x, double y, double z) =>
      x.abs() > umbral || y.abs() > umbral || z.abs() > umbral;

  void _procesar(double nuevoX, double nuevoY, double nuevoZ) {
    x = nuevoX;
    y = nuevoY;
    z = nuevoZ;
    sensorDisponible = true;
    errorSensor = null;
    notifyListeners();

    if (superaUmbral(nuevoX, nuevoY, nuevoZ)) {
      activarAlerta();
    }
  }

  /// Dispara la alerta. El cooldown evita reproducir el audio en bucle.
  Future<void> activarAlerta({bool forzar = false}) async {
    final DateTime ahora = _reloj();
    if (!forzar && ahora.difference(_ultimaAlerta) < cooldown) return;
    _ultimaAlerta = ahora;

    alertaActiva = true;
    notifyListeners();

    _indicador?.cancel();
    _indicador = Timer(duracionAlerta, () {
      alertaActiva = false;
      notifyListeners();
    });

    await _reproductor.detener();
    await _reproductor.reproducir();
    await _alNotificar();
  }

  /// Botón de simulación manual: ignora el cooldown a propósito.
  Future<void> simularAlerta() => activarAlerta(forzar: true);

  @override
  void dispose() {
    _indicador?.cancel();
    _suscripcion?.cancel();
    _reproductor.dispose();
    super.dispose();
  }
}
