# Defensa oral — EcoTrack & RutaSegura Mobile

> **Estado actual:** la pantalla inicial presenta las funciones del acelerómetro y permite abrir el monitor en tiempo real o los reportes. La entidad genérica se persiste en SQLite y puede sincronizarse manualmente con una API local Node.js/Express/SQLite; el backend ofrece CRUD y estadísticas, pero no autenticación ni despliegue en la nube. Workmanager solo revisa actividades pendientes para notificaciones; no hace sincronización remota. Contrastar la guía con la rúbrica oficial cuando esté disponible.

## Clean Architecture

**¿Qué es?** Una forma de organizar el código para que las reglas del negocio no dependan de Flutter, SQLite, HTTP ni de widgets. El dominio define entidades, casos de uso y contratos; data implementa esos contratos con fuentes locales/remotas; presentation muestra el estado y recibe acciones del usuario.

**¿Cómo se usa aquí?** La entidad y el contrato `ActivityRecordRepository` están en domain; `AppDatabase`, `ActivityRecordDao` y `ActivityRecordRepositoryImpl` están en data. El repositorio se inyecta en reportes y monitor para guardar acciones localmente. La pantalla de sensores todavía usa directamente `sensors_plus` y `audioplayers`, por lo que la separación no cubre todos los detalles de infraestructura.

## DAO

**¿Qué es?** Data Access Object: concentra las operaciones de lectura/escritura de una entidad y oculta los detalles de SQL al resto de la aplicación.

**¿Por qué usarlo?** Permite probar las reglas de persistencia, reducir SQL duplicado y mantener consultas parametrizadas. Un DAO no debe concatenar valores de usuario dentro de SQL; debe usar parámetros como `whereArgs`.

**Estado actual:** `ActivityRecordDao` encapsula inserción, consulta por ID, historial ordenado, conteos, marcado de sincronización y borrado. Los filtros por ID usan `whereArgs`; los valores de inserción se envían mediante el binding de `sqflite`. La pantalla de reportes depende del contrato del repositorio, no del DAO.

## Sqflite

**¿Qué es?** Una integración Flutter/Dart para usar SQLite como almacenamiento relacional local.

**¿Cómo apoya persistencia?** Los datos guardados en la base sobreviven al cierre y reinicio del proceso. La aplicación debe definir esquema, versión, migraciones y conversión entre filas y modelos (`toMap`/`fromMap`).

**¿Cómo se comprobaría?** Insertar un registro, cerrar/reiniciar la app, volver a consultar y verificar que el registro permanece. Un hot restart no debe borrar el archivo de base de datos.

**Estado actual:** `sqflite` está declarado; `AppDatabase` crea un archivo local con esquema v1 y tabla de actividades. La prueba cierra y vuelve a abrir el archivo y confirma que los registros permanecen. No se ha probado aún un hot restart en un dispositivo.

## JWT y Bearer

**¿Qué es JWT?** Un formato de token firmado que puede representar claims y vigencia. No debe tratarse como cifrado: su contenido puede ser legible; la firma permite verificar integridad/validez.

**¿Qué hace Bearer?** El cliente envía el token en el encabezado `Authorization: Bearer <token>` al recurso protegido.

**Buenas prácticas:** no hardcodear tokens, guardarlos con almacenamiento seguro apropiado, respetar expiración/renovación y evitar registrarlos en logs.

**Estado actual:** `ApiClient` decodifica JSON y convierte fallos HTTP/red/timeout/JSON en `ApiException`. Acepta HTTPS en todos los modos y HTTP solo para direcciones IPv4 privadas explícitamente habilitadas en Debug. El backend local actual no exige Bearer ni emite tokens; login, expiración y refresh quedan pendientes de la rúbrica oficial.

## ChangeNotifier

**¿Qué es?** Una clase Flutter que notifica a sus listeners cuando cambia su estado mediante `notifyListeners()`.

**¿Cuándo conviene?** Para compartir estado de presentación sencillo entre widgets. No reemplaza entidades/casos de uso ni debe convertirse en la capa de datos.

**Estado actual:** no se encontró `ChangeNotifier`; el estado del monitor está dentro de un `StatefulWidget`.

## ListenableBuilder

**¿Qué es?** Un widget que reconstruye una parte de la interfaz cuando cambia un `Listenable`, como un `ChangeNotifier`.

**Beneficio:** limita reconstrucciones a la sección que depende del estado y mantiene explícita la relación entre estado y UI.

**Estado actual:** no se encontró `ListenableBuilder`.

## Workmanager

**¿Qué es?** Una integración para programar trabajo diferido en segundo plano, sujeto a las políticas del sistema operativo y a restricciones de batería/red.

**Uso adecuado:** sincronización o trabajo que debe poder reintentarse fuera de una sesión interactiva, según lo que requiera la rúbrica. No se debe prometer ejecución exacta a una hora concreta.

**Estado actual:** Android registra una tarea periódica de 12 horas; iOS registra un `BGAppRefreshTask` con cadencia decidida por el sistema. La tarea consulta SQLite y solo notifica cuando el conteo pendiente es mayor que cero; no sincroniza con la API. La sincronización remota es manual desde reportes. La entrega de notificaciones aún requiere pruebas en dispositivo.

## Accelerometer

**¿Qué es?** Un sensor que mide aceleración en los ejes X/Y/Z, normalmente incluyendo el efecto de la gravedad según el tipo de stream usado.

**Implementación actual:** el monitor usa `accelerometerEventStream()`, actualiza las coordenadas y compara cada eje con un umbral de sacudida. Una nueva activación queda registrada como actividad `Sensor` pendiente y aparece en los reportes.

**Consideraciones:** el hardware puede no estar disponible; los eventos son asíncronos; el umbral debe probarse en dispositivos reales; y la suscripción debe cancelarse al salir de la pantalla.

## `dispose()`

**¿Qué hace?** Libera recursos que pertenecen al `State` cuando el widget deja de existir; después de llamar a `super.dispose()`, ese estado ya no debe actualizar la UI.

**Implementación actual:** se cancela el timer, se solicita cancelar la suscripción del acelerómetro y se dispone el `AudioPlayer`. Los callbacks asíncronos comprueban `mounted` antes de llamar `setState`. Los errores de reproducción y persistencia se muestran en pantalla.

## Offline First

**¿Qué significa?** La app lee y escribe primero en una fuente local fiable; la interfaz puede funcionar sin red y los cambios pendientes se sincronizan cuando hay conectividad. Debe definirse cómo se resuelven errores, reintentos y conflictos.

**Estado actual:** `ActivityRecordRepositoryImpl` guarda localmente y fuerza los registros nuevos a estado pendiente. Desde reportes se pueden enviar al endpoint idempotente de sincronización; si el servidor responde correctamente, se marcan localmente como sincronizados. Los totales y conteos por tipo del servidor se muestran aparte. No hay sincronización automática ni resolución de conflictos de edición/borrado.

## Preguntas probables del profesor

### ¿Por qué separar domain de data?

Para que las reglas de negocio dependan de contratos estables y no del motor SQLite o de la API. Así se pueden cambiar adaptadores y probar casos de uso sin iniciar la UI ni la red.

### ¿Cómo evitarían SQL Injection?

Con consultas parametrizadas y `whereArgs`, validación de entradas y evitando concatenar datos externos dentro de sentencias SQL. Los nombres de tabla/columna dinámicos requieren listas permitidas, porque esos identificadores no suelen ser valores parametrizables.

### ¿Cómo demuestran persistencia tras hot restart?

La prueba actual inserta mediante el DAO, cierra `AppDatabase`, abre otra instancia sobre el mismo archivo y consulta el registro. Eso valida persistencia del archivo; falta una prueba de integración en dispositivo que haga hot restart del proceso Flutter.

### ¿Cómo evitan SQL Injection en esta capa?

Las operaciones por ID usan `whereArgs`; `insert` pasa un mapa de valores a `sqflite`. La prueba guarda texto que parece una sentencia destructiva y confirma que se almacena como dato y que la tabla sigue disponible.

### ¿Cómo manejan un fallo de API?

La fuente remota traduce fallos de transporte/HTTP/decodificación a errores explícitos; el repositorio conserva los cambios locales si corresponde, y el estado de presentación ofrece reintento sin ocultar el error. La política exacta depende de la API y la rúbrica.

### ¿Qué información muestran los reportes actuales?

El reporte consulta el repositorio local para mostrar total, sincronizados, pendientes, porcentaje de sincronización e historial reciente. Los registros nuevos nacen pendientes; el contador sincronizado solo cambiará cuando una sincronización real marque registros como sincronizados.

### ¿Qué diferencia hay entre el sensor y una tarea Workmanager?

El accelerometer stream entrega eventos mientras la app está activa y la suscripción viva. Workmanager agenda trabajo diferido del sistema; no sustituye un stream de sensor en tiempo real.

### ¿Qué limitación tiene el release generado?

El APK se pudo compilar, pero Gradle tiene release signing configurado con `signingConfigs.debug`. Eso sirve para pruebas, no como firma de distribución de producción.
