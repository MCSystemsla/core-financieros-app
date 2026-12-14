# SPEC 12 — Prospecciones NI: listado

> **Status:** Implemented
> **Depends on:** —
> **Date:** 2026-12-12
> **Objective:** Agregar en el Home de Nicaragua el módulo "Prospecciones", que lista en línea y paginados los prospectos de `GET /prospecciones` y muestra el detalle de cada uno en un bottom sheet de solo lectura.

## Por qué existe esta spec

Prospecciones es un módulo nuevo, solo para MiCrédito Nicaragua. Se construye en partes: esta spec cubre solo el listado (el GET). Crear y editar un prospecto van en specs siguientes y se apoyan en las piezas que deja esta.

El backend expone:

```
GET /prospecciones?page=1&pageSize=25&direccion=primera
Authorization: Bearer <jwt>
```

Respuesta:

```json
{
  "data": [
    {
      "ID": "409248",
      "Fecha": "2026-11-24T00:00:00.000Z",
      "Nombre": "DALILA OPORTA ",
      "Cedula": "",
      "Telefono": "86943610",
      "Celular": "86943610",
      "Direccion": "TEUSTEPE ",
      "Barrio": "N",
      "Municipio": "TEUSTEPE",
      "Sucursal": "TE",
      "SucursalNombre": "TEUSTEPE",
      "EstadoCodigo": "REG",
      "Estado": "REGISTRADO",
      "Origen": "PROSPECCION",
      "Observacion": "",
      "DireccionCorreo": null,
      "UsuarioCreacion": "DMEMBRENO",
      "FechaCreacion": "2026-11-24T20:10:46.863Z"
    }
  ],
  "metaData": {
    "PaginaActual": 1,
    "PaginasTotales": 42012,
    "RegistrosTotales": 210058
  }
}
```

No se sabe qué controla `direccion`. Se manda fijo `primera`, como en el curl.

## Scope

**In:**

- Endpoint `GetProspeccionesNiEndpoint` (`GET /prospecciones`) con `page`, `pageSize` (fijo `25`) y `direccion` (fijo `primera`).
- Modelos `Prospecto` y `ProspeccionesResponse`.
- Repositorio `ProspeccionesRepositoryNi` / `ProspeccionesRepositoryNiImpl` con `getProspecciones({required int page})`.
- Cubit `ProspeccionesNiCubit` con carga inicial, scroll infinito y recarga.
- Tarjeta nueva en `HomeItemsWidget`: "Prospecciones", visible solo con `Flavor.nicaragua` y con conexión. Sin permiso `TypeAction`.
- Pantalla `ProspeccionesNiScreen` (rediseño v2):
  - `ScreenHeaderWidget` con título "Prospecciones" y como subtítulo el total de `RegistrosTotales`.
  - Lista con scroll infinito (carga la página siguiente al acercarse al final) y pull-to-refresh.
  - Estados: `ModernLoadingWidget` ("Cargando prospectos...") en la primera carga y `LoadingWidget` al pie al cargar más; mensaje de error y "Reintentar" si falla la primera carga; "No hay prospectos registrados" si viene vacía; loader al pie mientras carga más.
  - Si falla una página siguiente, la lista ya cargada se queda y aparece "Reintentar" al pie.
- Tarjeta de prospecto `ProspectoCard`:
  - `Nombre` (sin espacios al inicio y al final).
  - `Celular`; si viene vacío, `Telefono`; si ambos vienen vacíos, no se muestra la línea.
  - `Municipio · SucursalNombre`.
  - `Fecha` como `dd/MM/yyyy`.
  - `Cedula` solo si no viene vacía.
  - `CardTagWidget` con `Estado`.
- Al tocar una tarjeta se abre `ProspectoDetalleSheet`, un bottom sheet de solo lectura con todos los campos de la fila (`InfoRowWidget`). No hace llamadas HTTP.
- Actualizar `CLAUDE.md` y `references/app-modules-reference.md`.

**Out of scope (para futuras specs):**

- Crear un prospecto.
- Editar un prospecto.
- Búsqueda, filtros por estado u orden.
- Saber qué hace `direccion` o cambiar su valor.
- Llamar, escribir por WhatsApp o enviar correo desde el detalle.
- Permiso `TypeAction` para el módulo.
- Ver la lista sin conexión o guardarla en local.
- Honduras y Costa Rica.
- Landscape (la pantalla se abre en portrait).

## Data model

No hay entidades nuevas de Isar u ObjectBox.

```dart
// lib/src/datasource/prospecciones/ni/prospecto.dart
class Prospecto {
  final String id;               // ID
  final DateTime? fecha;         // Fecha
  final String nombre;           // Nombre, con trim
  final String cedula;
  final String telefono;
  final String celular;
  final String direccion;        // Direccion, con trim
  final String barrio;
  final String municipio;
  final String sucursal;         // código, p. ej. 'TE'
  final String sucursalNombre;
  final String estadoCodigo;     // p. ej. 'REG'
  final String estado;           // p. ej. 'REGISTRADO'
  final String origen;
  final String observacion;
  final String direccionCorreo;  // null → ''
  final String usuarioCreacion;
  final DateTime? fechaCreacion;

  factory Prospecto.fromJson(Map<String, dynamic> json);
}
```

```dart
// lib/src/datasource/prospecciones/ni/prospecciones_response.dart
class ProspeccionesResponse {
  final List<Prospecto> data;
  final int paginaActual;        // metaData.PaginaActual
  final int paginasTotales;      // metaData.PaginasTotales
  final int registrosTotales;    // metaData.RegistrosTotales

  bool get hasMore => paginaActual < paginasTotales;

  factory ProspeccionesResponse.fromJson(Map<String, dynamic> json);
}
```

```dart
// lib/src/domain/repository/prospecciones/ni/endpoint/prospecciones_endpoint_ni.dart
class GetProspeccionesNiEndpoint extends Endpoint {
  final int page;
  // method          => Method.get
  // path            => '/prospecciones'
  // headers         => Authorization: Bearer LocalStorage().jwt
  // queryParameters => {'page': page, 'pageSize': 25, 'direccion': 'primera'}
}
```

```dart
// lib/src/domain/repository/prospecciones/ni/prospecciones_repository_ni.dart
abstract class ProspeccionesRepositoryNi {
  Future<ProspeccionesResponse> getProspecciones({required int page});
}
```

```dart
// lib/src/presentation/bloc/prospecciones/ni/prospecciones_ni_state.dart
class ProspeccionesNiState {
  final List<Prospecto> prospectos;
  final Status status;           // primera carga: notStarted, inProgress, done, error
  final String errorMsg;         // error de la primera carga
  final int pagina;              // última página cargada
  final int registrosTotales;
  final bool hasMore;
  final bool isLoadingMore;
  final bool loadMoreError;      // muestra "Reintentar" al pie
}

// prospecciones_ni_cubit.dart
Future<void> cargar();           // página 1, reemplaza la lista (también pull-to-refresh)
Future<void> cargarMas();        // página siguiente; no hace nada si !hasMore o isLoadingMore
```

Conventions:

- Todos los textos del JSON se leen con `?.toString() ?? ''`. `ID` puede llegar como texto o número.
- `Fecha` y `FechaCreacion` se leen con `DateTime.tryParse`. Una fecha inválida queda `null` y se muestra `—`.
- `Fecha` se muestra con su parte de fecha UTC (año, mes y día del string), sin convertir a hora local. Si se convirtiera, `2026-11-24T00:00:00.000Z` se vería como 23/11/2026 en Nicaragua (UTC−6).
- Las fechas se formatean con `DateExtension` (`utils/extensions/date/`): `Fecha` con `selectorFormat()` sin `toLocal()`, y `FechaCreacion` con `toLocal().formatDate()` (`dd/MM/yyyy HH:mm`).
- Éxito es `statusCode == 200`. Cualquier otro caso lanza `AppException` con `getErrorMessage`, como los demás repositorios NI.
- No se manda `database`: el curl no lo lleva y la base viaja en el JWT.
- Si falla `cargarMas`, `pagina` no avanza y `loadMoreError` queda en `true` hasta el siguiente intento.
- El cubit lo provee `ProspeccionesNiScreen` con `BlocProvider(create: ...)`, no `app.dart`.

## Implementation plan

1. **Modelos.** Crear `Prospecto` y `ProspeccionesResponse` en `datasource/prospecciones/ni/`. Agregar un test unitario en `test/datasource/prospecciones/ni/` que parsea la respuesta de ejemplo (nombre con trim, `DireccionCorreo: null` → `''`, `hasMore`, `Fecha` del día 24). Verificar con `flutter test`.
2. **Endpoint y repositorio.** Crear `GetProspeccionesNiEndpoint` y `ProspeccionesRepositoryNi` / `ProspeccionesRepositoryNiImpl` en `domain/repository/prospecciones/ni/`. Verificar con `flutter analyze`.
3. **Cubit.** Crear `ProspeccionesNiCubit` + state en `presentation/bloc/prospecciones/ni/`, con `cargar()` y `cargarMas()` según las convenciones.
4. **Pantalla y lista.** Crear `ProspeccionesNiScreen` en `screens/prospecciones/ni/` con `ScreenHeaderWidget`, los estados de carga, error y vacío, scroll infinito y pull-to-refresh. Crear `ProspectoCard` en `widgets/prospecciones/ni/` con `RedesignColors` y `CardTagWidget`. Tocar una tarjeta todavía no hace nada.
5. **Detalle.** Crear `ProspectoDetalleSheet` en `widgets/prospecciones/ni/` (bottom sheet con `InfoRowWidget`: ID, fecha, nombre, cédula, teléfono, celular, correo, dirección, barrio, municipio, sucursal, estado, origen, observación, usuario y fecha de creación; un campo vacío se muestra como `—`). Abrirlo al tocar una tarjeta.
6. **Entrada en el Home.** Agregar en `HomeItemsWidget` una `HomeItemCard` "Prospecciones" (subtítulo "Clientes potenciales"), visible con `flavor == Flavor.nicaragua` y conexión, que abre `ProspeccionesNiScreen` con `OrientacionPantalla.abrirEnPortrait`.
7. **Docs.** Agregar en `CLAUDE.md` un apartado corto "NI: prospecciones" (endpoint, pantalla, entrada en el Home, solo Nicaragua). Agregar la fila de Prospecciones a la tabla Home de `references/app-modules-reference.md`.

## Acceptance criteria

- [X] `flutter analyze` no reporta issues nuevos en los archivos creados o modificados.
- [X] `flutter test` pasa, incluido el test de parseo de `ProspeccionesResponse`.
- [X] En Nicaragua con conexión, el Home muestra la tarjeta "Prospecciones".
- [X] En Nicaragua sin conexión, el Home no muestra la tarjeta.
- [X] En Honduras y Costa Rica, el Home no muestra la tarjeta, con o sin conexión.
- [X] Un usuario NI sin permisos especiales ve la tarjeta (no depende de `TypeAction`).
- [ ] Al abrir el módulo, `BitacoraService` registra `GET /prospecciones` con `page=1`, `pageSize=25` y `direccion=primera`, sin `database`.
- [X] El subtítulo del encabezado muestra el `RegistrosTotales` de la respuesta.
- [X] Cada tarjeta muestra nombre sin espacios sobrantes, celular (o teléfono si el celular viene vacío), municipio · sucursal, fecha `dd/MM/yyyy` y el tag con `Estado`.
- [X] La cédula aparece en la tarjeta solo si no viene vacía.
- [X] Un prospecto con `Fecha` `2026-11-24T00:00:00.000Z` muestra `24/11/2026`.
- [X] Al llegar al final de la lista se pide `page=2`, los nuevos prospectos se agregan debajo y se ve un loader al pie mientras carga.
- [X] Con `PaginaActual == PaginasTotales` no se pide otra página.
- [X] Si falla la carga de una página siguiente, la lista se queda y "Reintentar" al pie vuelve a pedir la misma página.
- [X] Pull-to-refresh vuelve a pedir `page=1` y reemplaza la lista.
- [X] Si falla la primera carga, se ve el mensaje del error y "Reintentar" vuelve a llamar el endpoint.
- [X] Si la respuesta trae `data` vacío, se ve "No hay prospectos registrados".
- [X] Tocar una tarjeta abre el bottom sheet con todos los campos del prospecto, sin llamadas HTTP.
- [X] En el detalle, `DireccionCorreo: null` y los textos vacíos se ven como `—`.
- [X] Ninguna pantalla existente de Nicaragua, Honduras o Costa Rica cambia.
- [X] Verificación manual en QA NI recorriendo al menos 3 páginas.

## Decisions

- **Sí:** esta spec cubre solo el GET. Lo eligió el usuario. Crear y editar van en specs siguientes.
- **Sí:** solo Nicaragua, con guarda `Flavor.nicaragua`. Lo eligió el usuario. Sin la guarda, el código `ni` también llegaría a Costa Rica.
- **Sí:** tarjeta propia en el Home. Lo eligió el usuario.
- **No:** entrada dentro de Cartera. Lo descartó el usuario.
- **Sí:** mandar `direccion=primera` fijo. Lo eligió el usuario. No se sabe qué controla; se confirma con backend antes de cambiarlo.
- **Sí:** sin búsqueda ni filtros. Lo eligió el usuario. No se conocen los params del backend.
- **Sí:** bottom sheet de detalle con los datos de la fila. Lo eligió el usuario. La fila ya trae todo y no hace falta otra llamada.
- **No:** pantalla de detalle. Se evalúa cuando llegue la edición.
- **Sí:** sin permiso `TypeAction`. Lo eligió el usuario. Se agrega cuando backend dé el código.
- **Sí:** solo en línea, tarjeta oculta sin conexión. Lo eligió el usuario. Mismo patrón que OTP y Tutoriales.
- **No:** caché local de la lista. Lo descartó el usuario.
- **Sí:** tarjeta con nombre, contacto, municipio · sucursal, fecha, cédula opcional y tag de estado. Lo eligió el usuario.
- **No:** botón Llamar en el detalle. Lo descartó el usuario. El detalle es solo lectura.
- **No:** getter `telefonoContacto` en `Prospecto`. Lo descartó el usuario durante la implementación. `ProspectoCard` elige entre celular y teléfono.
- **Sí:** formatear fechas con `DateExtension`, no con helpers propios. Lo pidió el usuario durante la implementación. `FechaCreacion` queda en formato 24 h (`formatDate()`), no `hh:mm a`.
- **Sí:** `pageSize` fijo en `25`. Es el valor del curl.
- **Sí:** modelo de respuesta propio que calcula `hasMore` con `PaginaActual < PaginasTotales`. `MetaDataPagination` (solicitudes por estado) lee `hasMore` del JSON, y este endpoint no lo manda.
- **No:** reusar o cambiar `MetaDataPagination`. Cambiarlo toca las listas por estado y comité.
- **Sí:** un cubit propio provisto por la pantalla. `SolicitudesByEstadoNiCubit` está atado a `EstadoCredito` y a solicitudes.
- **No:** mandar `database`. El curl no lo lleva.
- **Sí (temporal):** `GetProspeccionesNiEndpoint` apunta a `ni-core-financiero.mcsystem.net` con `setApiUrl` (`prospeccionesApiUrl`), no al `apiUrl` de los api-key. Lo pidió el usuario durante la implementación. Solo afecta a prospecciones; se quita cuando el endpoint esté en el server normal.
- **Sí:** carpetas `prospecciones/ni/` en datasource, domain, bloc, screens y widgets. Sigue el split `hn`/`ni` del proyecto y deja lugar a crear y editar.

## Risks

| Riesgo | Mitigación |
| --- | --- |
| El backend necesita `database` y responde error sin él. | El error se ve en pantalla con "Reintentar". Se agrega `database` al endpoint en una línea. |
| `direccion=primera` cambia el orden o filtra algo inesperado. | Se confirma con backend. El valor vive en una sola constante del endpoint. |
| `Fecha` se muestra un día antes por la zona horaria. | Se formatea la parte de fecha UTC, sin `toLocal()`. Un test lo cubre. |
| Más de 200 mil registros: el asesor no encuentra un prospecto. | Se acepta en esta spec. La búsqueda va en otra cuando backend confirme los params. |
| Un campo llega con tipo distinto (número como texto, `null`). | Todos los campos se leen con `toString()` y valores por defecto. No crashea. |
| La conexión cae con la pantalla abierta. | La siguiente página falla, la lista se queda y "Reintentar" aparece al pie. |

## What is **not** in this spec

- Crear o editar un prospecto.
- Búsqueda, filtros u orden.
- Acciones de contacto (llamar, WhatsApp, correo).
- Permiso `TypeAction`.
- Lista sin conexión o en caché.
- Honduras y Costa Rica.
- Landscape.

Cada uno, si llega, va en su propia spec.
