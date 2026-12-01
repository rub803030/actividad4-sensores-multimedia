# EcoTrack & RutaSegura Mobile

Práctica de laboratorio final — **Sistema Integral de UTM: Gestión y Monitoreo en Campo**.
Aplicación Flutter multiplataforma construida con **Clean Architecture**, persistencia
**Offline-First**, sensores, multimedia, notificaciones, pruebas automáticas y compilación
Release.

## 1. Propósito

Registrar reportes de campo (rutas, inventario, emergencias y mantenimiento) incluso sin
cobertura, guardarlos en SQLite y sincronizarlos con una API REST cuando Workmanager
detecte conexión. Además, vigilar el acelerómetro para disparar una alerta de impacto
mayor a `15.0 m/s²` con sonido local y notificación de alta prioridad.

## 2. Estructura (Clean Architecture)

```text
lib/
├── main.dart                         # Arranque, telemetría y Workmanager
├── domain/
│   ├── entities/
│   │   ├── reporte_campo.dart        # Entidad inmutable + asserts + getters
│   │   ├── tipo_reporte.dart
│   │   └── estado_reporte.dart
│   └── repositories/
│       └── reporte_repository.dart   # Contrato de persistencia
├── data/
│   ├── database/database_helper.dart # ecotrack.db (columnas explícitas)
│   ├── dao/reporte_dao.dart          # DAO: SQL con whereArgs
│   └── services/
│       ├── api_service.dart          # http + cabecera Bearer JWT
│       ├── sincronizacion_service.dart
│       ├── notificaciones_service.dart
│       └── reproductor_alerta.dart
└── presentation/
    ├── controllers/
    │   ├── reportes_controller.dart       # ChangeNotifier
    │   └── alerta_ruta_controller.dart    # ChangeNotifier + stream
    └── views/
        ├── dashboard_view.dart        # CustomScrollView + Slivers + Wrap + GridView
        ├── nuevo_reporte_view.dart    # Form + GlobalKey + RegExp
        └── alerta_ruta_view.dart      # ListenableBuilder + sensor
```

> **Regla de oro:** ningún `build()` ejecuta SQL, HTTP ni lógica de negocio. Todo pasa
> por los controladores y se repinta con `ListenableBuilder`.

## 3. Diagrama UML (clases principales)

```mermaid
classDiagram
    class ReporteCampo {
        -String _id
        -String _codigo
        -TipoReporte _tipo
        -EstadoReporte _estado
        -bool _sincronizado
        +String codigo
        +bool esCritico
        +String coordenadas
        +Map toMap()
        +ReporteCampo fromMap()
        +ReporteCampo copyWith()
    }
    class ReporteRepository {
        <<interface>>
        +obtenerTodos()
        +obtenerPendientes()
        +guardar(reporte)
        +marcarSincronizado(id)
    }
    class ReporteDao {
        +obtenerTodos()
        +obtenerPendientes()
        +buscarPorCodigo(codigo)
        +sembrarSiEsNecesario()
    }
    class ApiService {
        +obtenerRutas(token)
        +enviarReporte(reporte, token)
    }
    class SincronizacionService {
        +sincronizarPendientes() int
        +verificarConexionRemota() int
    }
    class ReportesController {
        +cargar()
        +agregarReporte(reporte)
        +aplicarFiltro(tipo)
        +sincronizar()
    }
    class AlertaRutaController {
        +umbral = 15.0
        +iniciar()
        +superaUmbral(x,y,z)
        +simularAlerta()
    }
    ReporteRepository <|.. ReporteDao
    ReporteDao ..> ReporteCampo
    SincronizacionService --> ReporteRepository
    SincronizacionService --> ApiService
    ReportesController --> ReporteRepository
    ReportesController --> SincronizacionService
    AlertaRutaController --> ReproductorAlerta
```

## 4. Cobertura de los 5 módulos

| Módulo del PDF | Implementación |
| --- | --- |
| 1. Arquitectura y GitFlow | `lib/domain`, `lib/data`, `lib/presentation/controllers|views`, `.gitignore` con `/build/`, `.dart_tool/`, `.gradle/`, `*.jks`, `key.properties` |
| 2. UI responsiva y estado | `SliverAppBar` colapsable, `Wrap` de filtros, `SliverGrid` con `childAspectRatio` + `SliverGridDelegateWithMaxCrossAxisExtent`, `Form`/`GlobalKey` con RegExp, botón deshabilitado sin términos, `ChangeNotifier` + `notifyListeners()` + `ListenableBuilder` |
| 3. Persistencia e API | `ecotrack.db` con DAO, columnas explícitas y `whereArgs`; `http` con `Authorization: Bearer <token>`, `jsonDecode` y `rethrow` |
| 4. Sensores y multimedia | `sensors_plus` en `initState`, umbral `15.0 m/s²`, `audioplayers` desde `assets/audio/`, cooldown de 1.5 s, botón manual, `flutter_local_notifications` (`Importance.max`) y `workmanager` con `NetworkType.connected`. Permisos en `AndroidManifest.xml` |
| 5. Calidad y Release | 19 pruebas (`flutter_test`, Arrange-Act-Assert), `FlutterError.onError` + `PlatformDispatcher.instance.onError`, `flutter build apk --release` |

## 5. Ejecutar el proyecto

### Android Studio
1. `File > Open...` y seleccionar esta carpeta.
2. Esperar a que Flutter descargue los paquetes (`Pub get`).
3. Seleccionar un dispositivo/emulador y pulsar **Run** (o `Shift+F10`).

### Visual Studio Code
1. Abrir la carpeta y confiar en el workspace.
2. Instalar las extensiones recomendadas (Dart y Flutter).
3. `Ctrl+Shift+P → Flutter: Select Device` y pulsar `F5` (configuración `EcoTrack (debug)`).

### Comandos
```powershell
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

El binario queda en:
`build/app/outputs/flutter-apk/app-release.apk`

## 6. Prueba rápida en el teléfono
1. Abrir la app: el tablero siembra 3 reportes de ejemplo en SQLite.
2. Pulsar **Nuevo reporte**, escribir un código `ET-2026`, completar los campos,
   aceptar los términos y guardar (se crea la notificación de confirmación).
3. Pulsar **Sincronizar** (los pendientes se envían a la API de demostración).
4. Pulsar **Alerta en ruta** y luego **Simular impacto manualmente**: suena el aviso,
   aparece el banner rojo y se emite una notificación de alta prioridad.
5. Para probar el sensor real, sacudir el dispositivo con fuerza (> 15 m/s²).
6. Cerrar la app por completo y volver a abrirla: los reportes siguen en SQLite.

## 7. Evidencias
- `evidencia/flutter_test_resultado.txt` — salida de `flutter test` (19/19 en verde).
- `evidencia/flutter_test_resultado_final.png` — captura del resultado final en verde.
- `evidencia/flutter_test_vscode.png`, `flutter_test_resultado.png` — capturas previas.
- `build/app/outputs/flutter-apk/app-release.apk` — binario firmado en modo Release.

## 8. GitFlow y enlaces

- Repositorio: <https://github.com/rub803030/actividad4-sensores-multimedia>
- PR #1 (`feature/ecotrack-integracion` → `develop`): <https://github.com/rub803030/actividad4-sensores-multimedia/pull/1>
- PR #2 (`develop` → `main`, Release 1.0): <https://github.com/rub803030/actividad4-sensores-multimedia/pull/2>

Ramas: `main`, `develop` y `feature/*`. El trabajo se integra en `develop` mediante
Pull Requests y posteriormente se promociona a `main`.

```powershell
git log --oneline --graph --all
```

> Nota: el token JWT y la API usados son de demostración. En producción deben
> almacenarse de forma segura (por ejemplo, en `flutter_secure_storage`) y no en el código.
