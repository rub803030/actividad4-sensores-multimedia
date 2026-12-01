import 'package:audioplayers/audioplayers.dart';

/// Abstracción del efecto de sonido para poder sustituirlo en las pruebas.
abstract class ReproductorAlerta {
  Future<void> reproducir();

  Future<void> detener();

  void dispose();
}

/// Reproductor real: lee el efecto desde `assets/audio/`.
class ReproductorAudioAssets implements ReproductorAlerta {
  ReproductorAudioAssets({AudioPlayer? player})
      : _player = player ?? AudioPlayer();

  static const String archivo = 'audio/alerta_sacudida.mp3';

  final AudioPlayer _player;

  @override
  Future<void> reproducir() => _player.play(AssetSource(archivo));

  @override
  Future<void> detener() => _player.stop();

  @override
  void dispose() => _player.dispose();
}
