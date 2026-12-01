import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'package:actividad_sensores_multimedia/data/services/reproductor_alerta.dart';
import 'package:actividad_sensores_multimedia/presentation/controllers/alerta_ruta_controller.dart';

void main() {
  test('superaUmbral() detecta cualquiera de los tres ejes', () {
    // Arrange / Act / Assert
    expect(AlertaRutaController.superaUmbral(15.1, 0, 0), isTrue);
    expect(AlertaRutaController.superaUmbral(0, -16, 0), isTrue);
    expect(AlertaRutaController.superaUmbral(0, 0, 20), isTrue);
    expect(AlertaRutaController.superaUmbral(2, 3, 4), isFalse);
  });

  test('el stream dispara audio y notificación al superar 15 m/s²', () async {
    // Arrange
    final StreamController<AccelerometerEvent> eventos =
        StreamController<AccelerometerEvent>.broadcast();
    final _ReproductorFalso reproductor = _ReproductorFalso();
    int notificaciones = 0;
    DateTime ahora = DateTime.utc(2026, 12, 1, 12);
    final AlertaRutaController controlador = AlertaRutaController(
      eventos: eventos.stream,
      reproductor: reproductor,
      reloj: () => ahora,
      alNotificar: () async => notificaciones++,
    );
    controlador.iniciar();

    // Act
    eventos.add(AccelerometerEvent(20.5, 1.0, 2.0, DateTime.now()));
    await pumpEventQueue();

    // Assert
    expect(controlador.x, 20.5);
    expect(controlador.alertaActiva, isTrue);
    expect(reproductor.reproducciones, 1);
    expect(notificaciones, 1);

    controlador.dispose();
    await eventos.close();
  });

  test('el cooldown evita repetir alertas en menos de 1.5 s', () async {
    // Arrange
    final StreamController<AccelerometerEvent> eventos =
        StreamController<AccelerometerEvent>.broadcast();
    final _ReproductorFalso reproductor = _ReproductorFalso();
    DateTime ahora = DateTime.utc(2026, 12, 1, 12);
    final AlertaRutaController controlador = AlertaRutaController(
      eventos: eventos.stream,
      reproductor: reproductor,
      reloj: () => ahora,
      alNotificar: () async {},
    );
    controlador.iniciar();

    // Act
    eventos.add(AccelerometerEvent(0, 18, 0, DateTime.now()));
    await pumpEventQueue();
    ahora = ahora.add(const Duration(milliseconds: 200));
    eventos.add(AccelerometerEvent(0, 19, 0, DateTime.now()));
    await pumpEventQueue();

    // Assert
    expect(reproductor.reproducciones, 1);

    // La simulación manual ignora el enfriamiento a propósito.
    await controlador.simularAlerta();
    expect(reproductor.reproducciones, 2);

    controlador.dispose();
    await eventos.close();
  });
}

class _ReproductorFalso implements ReproductorAlerta {
  int reproducciones = 0;
  int detenciones = 0;
  bool liberado = false;

  @override
  Future<void> reproducir() async => reproducciones++;

  @override
  Future<void> detener() async => detenciones++;

  @override
  void dispose() => liberado = true;
}
