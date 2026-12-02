# Actividad de sensores y multimedia

Aplicación Flutter que combina un catálogo de productos con una demostración
de sensores y audio. También incluye un flujo genérico de registro de
actividades, persistencia local y reportes.

> **Estado del proyecto:** esta base funcional todavía no implementa de extremo
> a extremo la práctica "EcoTrack & RutaSegura Mobile". La rúbrica oficial y el
> contrato de API no están disponibles; por ello, el esquema de actividades y
> los reportes son genéricos y no hay inicio de sesión ni sincronización remota.

## Funcionalidades actuales

- Catálogo responsive y acceso al monitor de sensores.
- Lectura del acelerómetro y detección de sacudidas; las nuevas detecciones se
  guardan localmente como actividades pendientes.
- Reproducción de audio para la demostración del sensor.
- Persistencia SQLite mediante DAO y repositorio local.
- Reportes de actividad: totales, estado de sincronización, distribución local
  por tipo e historial.
- Cliente HTTP reutilizable con decodificación JSON y autorización Bearer; aún
  no está conectado a endpoints de negocio.
- Recordatorios locales para actividades pendientes y comprobaciones en segundo
  plano sujetas a las restricciones del sistema operativo.

## Arquitectura

- `lib/domain`: entidades y contratos de repositorio.
- `lib/data`: persistencia SQLite, DAO, repositorios y utilidades de API y
  tareas en segundo plano.
- `lib/presentation`: vistas del catálogo, sensores y reportes.

La integración de plugins de sensores y audio aún se realiza desde
presentación. Consulta [`ARCHITECTURE_AUDIT.md`](ARCHITECTURE_AUDIT.md) para el
estado detallado, riesgos y requisitos pendientes.

## Ejecutar y validar

Requisitos: Flutter SDK instalado y dependencias disponibles para las
plataformas objetivo.

```powershell
flutter pub get
flutter run
flutter analyze
flutter test
```

## Android Release

Sin configuración local de firma, Gradle compila un artefacto **sin firmar**,
que no debe distribuirse. Para configurar una clave privada local y generar un
APK/AAB firmado, sigue [`RELEASE.md`](RELEASE.md). No guardes el keystore ni sus
contraseñas en el repositorio.

## Pendiente para la práctica final

- Incorporar la rúbrica oficial y mapear sus criterios.
- Conectar autenticación, endpoints y sincronización cuando se disponga del
  contrato oficial de la API.
- Validar notificaciones, sensores y persistencia en dispositivos objetivo.
- Configurar y verificar firma privada si se requiere distribuir una versión
  Release.

Los resultados y límites de las verificaciones actuales están en
[`QA.md`](QA.md).
