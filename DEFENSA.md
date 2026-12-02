# Defensa oral — EcoTrack & RutaSegura Mobile

> **Estado del proyecto al auditarlo:** el repositorio todavía contiene un catálogo de productos y una demostración de acelerómetro/audio. No se encontró una implementación de EcoTrack/RutaSegura, SQLite, API/JWT, reportes ni tareas en segundo plano. Las explicaciones de los conceptos ausentes describen cómo se deberían aplicar; no afirman que ya estén implementados. Contrastar esta guía con la rúbrica oficial cuando esté disponible.

## Clean Architecture

**¿Qué es?** Una forma de organizar el código para que las reglas del negocio no dependan de Flutter, SQLite, HTTP ni de widgets. El dominio define entidades, casos de uso y contratos; data implementa esos contratos con fuentes locales/remotas; presentation muestra el estado y recibe acciones del usuario.

**¿Cómo se usa aquí?** Actualmente solo se observa presentation. El monitor importa directamente `sensors_plus` y `audioplayers`, por lo que todavía no existe separación Clean Architecture. Para cerrar la práctica, la capa de dominio debe expresar los casos de uso de la rúbrica y la capa de datos debe encapsular DAO y API sin filtrar sus detalles al UI.

## DAO

**¿Qué es?** Data Access Object: concentra las operaciones de lectura/escritura de una entidad y oculta los detalles de SQL al resto de la aplicación.

**¿Por qué usarlo?** Permite probar las reglas de persistencia, reducir SQL duplicado y mantener consultas parametrizadas. Un DAO no debe concatenar valores de usuario dentro de SQL; debe usar parámetros como `whereArgs`.

**Estado actual:** no hay DAO implementado.

## Sqflite

**¿Qué es?** Una integración Flutter/Dart para usar SQLite como almacenamiento relacional local.

**¿Cómo apoya persistencia?** Los datos guardados en la base sobreviven al cierre y reinicio del proceso. La aplicación debe definir esquema, versión, migraciones y conversión entre filas y modelos (`toMap`/`fromMap`).

**¿Cómo se comprobaría?** Insertar un registro, cerrar/reiniciar la app, volver a consultar y verificar que el registro permanece. Un hot restart no debe borrar el archivo de base de datos.

**Estado actual:** `sqflite` y SQLite no están declarados ni implementados.

## JWT y Bearer

**¿Qué es JWT?** Un formato de token firmado que puede representar claims y vigencia. No debe tratarse como cifrado: su contenido puede ser legible; la firma permite verificar integridad/validez.

**¿Qué hace Bearer?** El cliente envía el token en el encabezado `Authorization: Bearer <token>` al recurso protegido.

**Buenas prácticas:** no hardcodear tokens, guardarlos con almacenamiento seguro apropiado, respetar expiración/renovación y evitar registrarlos en logs.

**Estado actual:** no hay autenticación, JWT ni cliente REST en el código inspeccionado.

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

**Estado actual:** no está declarado ni implementado.

## Accelerometer

**¿Qué es?** Un sensor que mide aceleración en los ejes X/Y/Z, normalmente incluyendo el efecto de la gravedad según el tipo de stream usado.

**Implementación actual:** el monitor usa `accelerometerEventStream()`, actualiza las coordenadas y compara cada eje con un umbral de sacudida.

**Consideraciones:** el hardware puede no estar disponible; los eventos son asíncronos; el umbral debe probarse en dispositivos reales; y la suscripción debe cancelarse al salir de la pantalla.

## `dispose()`

**¿Qué hace?** Libera recursos que pertenecen al `State` cuando el widget deja de existir; después de llamar a `super.dispose()`, ese estado ya no debe actualizar la UI.

**Implementación actual:** se cancela el timer, se solicita cancelar la suscripción del acelerómetro y se dispone el `AudioPlayer`. Los callbacks asíncronos comprueban `mounted` antes de llamar `setState`.

## Offline First

**¿Qué significa?** La app lee y escribe primero en una fuente local fiable; la interfaz puede funcionar sin red y los cambios pendientes se sincronizan cuando hay conectividad. Debe definirse cómo se resuelven errores, reintentos y conflictos.

**Estado actual:** no hay base local ni sincronización. Los elementos del catálogo son constantes de código, no registros persistidos.

## Preguntas probables del profesor

### ¿Por qué separar domain de data?

Para que las reglas de negocio dependan de contratos estables y no del motor SQLite o de la API. Así se pueden cambiar adaptadores y probar casos de uso sin iniciar la UI ni la red.

### ¿Cómo evitarían SQL Injection?

Con consultas parametrizadas y `whereArgs`, validación de entradas y evitando concatenar datos externos dentro de sentencias SQL. Los nombres de tabla/columna dinámicos requieren listas permitidas, porque esos identificadores no suelen ser valores parametrizables.

### ¿Cómo demuestran persistencia tras hot restart?

Con una prueba de integración que inserta mediante el DAO, reinicia el proceso de la app y consulta el mismo registro desde SQLite. El restart no debe recrear la base con borrado ni reemplazarla por datos en memoria.

### ¿Cómo manejan un fallo de API?

La fuente remota traduce fallos de transporte/HTTP/decodificación a errores explícitos; el repositorio conserva los cambios locales si corresponde, y el estado de presentación ofrece reintento sin ocultar el error. La política exacta depende de la API y la rúbrica.

### ¿Qué diferencia hay entre el sensor y una tarea Workmanager?

El accelerometer stream entrega eventos mientras la app está activa y la suscripción viva. Workmanager agenda trabajo diferido del sistema; no sustituye un stream de sensor en tiempo real.

### ¿Qué limitación tiene el release generado?

El APK se pudo compilar, pero Gradle tiene release signing configurado con `signingConfigs.debug`. Eso sirve para pruebas, no como firma de distribución de producción.
