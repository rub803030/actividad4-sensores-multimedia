# Actividad de sensores y multimedia

Aplicación Flutter centrada en el acelerómetro del dispositivo, la detección de
sacudidas y las alertas de audio. También incluye registro local de actividades
y reportes.

> **Estado del proyecto:** esta base funcional todavía no implementa de extremo
> a extremo la práctica "EcoTrack & RutaSegura Mobile". La rúbrica oficial no
> está disponible; el esquema de actividades es genérico y la API local no
> incluye autenticación ni despliegue en la nube.

## Funcionalidades actuales

- Pantalla inicial enfocada en sensores con acceso al monitor y a los reportes.
- Lectura del acelerómetro y detección de sacudidas; las nuevas detecciones se
  guardan localmente como actividades pendientes.
- Reproducción de audio para la demostración del sensor.
- Persistencia SQLite mediante DAO y repositorio local.
- Reportes de actividad: totales, estado de sincronización, distribución local
  por tipo e historial; también muestra estadísticas del servidor cuando está
  conectado.
- API local con Express y SQLite para CRUD, sincronización idempotente y conteos
  de actividades. La sincronización se inicia manualmente desde reportes.
- Cliente HTTP con validación de origen; HTTP privado solo se permite en Debug.
- Recordatorios locales para actividades pendientes y comprobaciones en segundo
  plano sujetas a las restricciones del sistema operativo.

## Arquitectura

- `lib/domain`: entidades y contratos de repositorio.
- `lib/data`: persistencia SQLite, DAO, repositorios y utilidades de API y
  tareas en segundo plano.
- `lib/presentation`: inicio de sensores, monitor y reportes.
- `backend`: API de desarrollo Node.js/Express y pruebas con SQLite.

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

## API local

Consulta [`backend/README.md`](backend/README.md) para iniciar el servidor y
conectar un Android por la misma Wi-Fi. La API no tiene autenticación: úsala
solo en una red privada de confianza, nunca expuesta a Internet. Para probar
la conexión con el teléfono, configura `API_HOST=0.0.0.0` en el servidor y
ejecuta Flutter con `--dart-define=API_BASE_URL=http://<IP-PRIVADA-PC>:3000/api/v1`.

## Android Release

Sin configuración local de firma, Gradle compila un artefacto **sin firmar**,
que no debe distribuirse. Para configurar una clave privada local y generar un
APK/AAB firmado, sigue [`RELEASE.md`](RELEASE.md). No guardes el keystore ni sus
contraseñas en el repositorio.

## Pendiente para la práctica final

- Incorporar la rúbrica oficial y añadir autenticación o despliegue seguro si
  la práctica los requiere.
- Validar notificaciones, sensores y persistencia en dispositivos objetivo.
- Configurar y verificar firma privada si se requiere distribuir una versión
  Release.

Los resultados y límites de las verificaciones actuales están en
[`QA.md`](QA.md).
