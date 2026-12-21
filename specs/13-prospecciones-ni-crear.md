# SPEC 13 — Prospecciones NI: crear prospecto

> **Status:** Implemented
> **Depends on:** SPEC 12
> **Date:** 2026-12-14
> **Objective:** Permitir que el asesor de Nicaragua cree un prospecto en línea desde el listado de Prospecciones, con un formulario de una pantalla que envía `POST /prospecciones` y muestra el resultado en una pantalla de envío.

## Por qué existe esta spec

SPEC 12 dejó el listado (GET). Esta spec agrega crear. Editar va en otra spec.

El backend expone:

```
POST /prospecciones
Authorization: Bearer <jwt>
Content-Type: application/json
```

Body de ejemplo:

```json
{
  "Nombre": "Juan Pérez López",
  "Cedula": "001-010190-0001A",
  "Telefono": "22223333",
  "Celular": "88887777",
  "Direccion": "De la iglesia 2c al sur",
  "Barrio": "Centro",
  "MunicipioCodigo": "361",
  "Sucursal": "MC_ES",
  "EstadoCodigo": "REG",
  "Origen": "PROSPECCION",
  "Observacion": "Interesado en crédito para negocio"
}
```

Respuesta de éxito:

```json
{ "data": { "id": "409249" } }
```

Catálogo de orígenes:

```
GET /prospecciones/catalogos
```

```json
{
  "data": {
    "origenes": [
      { "valor": "AGRICOLA", "nombre": "AGRICOLA" },
      { "valor": "PROSPECCION", "nombre": "PROSPECCION" },
      { "valor": "WHATSAPP", "nombre": "WHATSAPP" }
    ]
  }
}
```

(La respuesta real trae 15 orígenes.)

Los estados salen del catálogo general por código `ESTADOPROSPECCION`, con el `getCatalogoByCodigo` que ya usa NI (`CatalogoSolicitudEndpoint`).

> **Cambio temporal (2026-12-15):** `ESTADOPROSPECCION` todavía no está migrado en el `apiUrl` normal. Mientras tanto se pide con `GetEstadosProspeccionNiEndpoint` (`ProspeccionesRepositoryNi.getEstadosProspeccion`): mismo `/catalogo/obtener-catalogo-activos` y mismos query params, pero en el server temporal (`prospeccionesApiUrl`). Cuando backend lo migre, volver a `getCatalogoByCodigo` y borrar ese endpoint.

## Scope

**In:**

- Endpoint `CreateProspectoNiEndpoint` (`POST /prospecciones`).
- Endpoint `GetProspeccionesCatalogosNiEndpoint` (`GET /prospecciones/catalogos`).
- Modelos `CrearProspectoRequest` y `ProspeccionesCatalogos`.
- Métodos nuevos en `ProspeccionesRepositoryNi`: `crearProspecto` y `getCatalogos`.
- Cubit `CrearProspectoNiCubit` con la carga de catálogos, los campos del form y el envío.
- FAB "Nuevo prospecto" en `ProspeccionesNiScreen`.
- Pantalla `CrearProspectoNiScreen` (rediseño v2), una sola pantalla con secciones:
  - **Datos personales:** Nombre, Cédula.
  - **Contacto:** Celular, Teléfono.
  - **Ubicación:** Departamento → Municipio (cascada con país fijo Nicaragua), Dirección, Barrio.
  - **Prospección:** Origen, Estado, Observación.
  - Botón "Guardar" al pie.
- Obligatorios: Nombre, Cédula, Celular, Municipio, Origen y Estado.
- Al abrir, el form pide en paralelo `GET /prospecciones/catalogos` y `ESTADOPROSPECCION`. Mientras cargan se ve un loader. Si alguno falla, se ve el error y "Reintentar".
- Origen y Estado no vienen preseleccionados.
- Si el asesor sale del form con algún campo lleno (back del header o del sistema), se pide confirmación. Si está vacío, sale directo.
- Pantalla de envío `CrearProspectoNiEnvioScreen`:
  - `SendingProgressView` mientras envía.
  - Éxito: `SendingStatusView` con el `id` devuelto como folio y el botón "Volver al listado", que vuelve a `ProspeccionesNiScreen` y recarga la página 1.
  - Error: `SendingStatusView` con el mensaje del backend, "Reintentar" (reenvía el mismo body) y "Volver al formulario" (los datos se conservan).
- Actualizar `CLAUDE.md` y `references/app-modules-reference.md`.

**Out of scope (para futuras specs):**

- Editar un prospecto.
- Crear sin conexión o guardar un borrador local.
- Validar en el backend si la cédula ya existe antes de enviar.
- Elegir la sucursal en el form.
- Permiso `TypeAction` para crear.
- Honduras y Costa Rica.
- Landscape.

## Data model

No hay entidades nuevas de Isar u ObjectBox.

```dart
// lib/src/datasource/prospecciones/ni/crear_prospecto_request.dart
class CrearProspectoRequest {
  final String nombre;           // Nombre, con trim
  final String cedula;           // Cedula, 14 caracteres sin guiones, en mayúsculas
  final String celular;          // Celular
  final String telefono;         // Telefono, opcional
  final String direccion;        // Direccion, opcional
  final String barrio;           // Barrio, opcional
  final String municipioCodigo;  // MunicipioCodigo (valor del catálogo MUN)
  final String sucursal;         // Sucursal = LocalStorage().database
  final String estadoCodigo;     // EstadoCodigo (valor de ESTADOPROSPECCION)
  final String origen;           // Origen (valor de origenes)
  final String observacion;      // Observacion, opcional

  Map<String, dynamic> toJson();
}
```

```dart
// lib/src/datasource/prospecciones/ni/prospecciones_catalogos.dart
class OpcionCatalogoProspeccion {
  final String valor;
  final String nombre;
}

class ProspeccionesCatalogos {
  final List<OpcionCatalogoProspeccion> origenes; // data.origenes

  factory ProspeccionesCatalogos.fromJson(Map<String, dynamic> json);
}
```

```dart
// lib/src/domain/repository/prospecciones/ni/endpoint/prospecciones_endpoint_ni.dart
class CreateProspectoNiEndpoint extends Endpoint {
  final CrearProspectoRequest request;
  // method  => Method.post
  // path    => '/prospecciones'
  // headers => Authorization: Bearer LocalStorage().jwt
  // body    => request.toJson()
  // setApiUrl = GetProspeccionesNiEndpoint.prospeccionesApiUrl
}

class GetProspeccionesCatalogosNiEndpoint extends Endpoint {
  // method  => Method.get
  // path    => '/prospecciones/catalogos'
  // headers => Authorization: Bearer LocalStorage().jwt
  // setApiUrl = GetProspeccionesNiEndpoint.prospeccionesApiUrl
}
```

```dart
// lib/src/domain/repository/prospecciones/ni/prospecciones_repository_ni.dart
abstract class ProspeccionesRepositoryNi {
  Future<ProspeccionesResponse> getProspecciones({required int page}); // SPEC 12
  Future<ProspeccionesCatalogos> getCatalogos();
  Future<String> crearProspecto(CrearProspectoRequest request);        // devuelve data.id
}
```

```dart
// lib/src/presentation/bloc/prospecciones/ni/crear/crear_prospecto_ni_state.dart
class CrearProspectoNiState {
  // Catálogos
  final Status catalogosStatus;  // notStarted, inProgress, done, error
  final String catalogosError;
  final List<OpcionCatalogoProspeccion> origenes;
  final List<Item> estados;      // ESTADOPROSPECCION, del CatalogoValor existente

  // Campos
  final String nombre;
  final String cedula;
  final String celular;
  final String telefono;
  final String departamentoCodigo;
  final String municipioCodigo;
  final String direccion;
  final String barrio;
  final String origen;
  final String estadoCodigo;
  final String observacion;

  // Envío
  final Status envioStatus;      // notStarted, inProgress, done, error
  final String envioError;
  final String idCreado;         // data.id

  bool get tieneDatos;           // algún campo con texto o selección
}

// crear_prospecto_ni_cubit.dart
Future<void> cargarCatalogos();  // los dos catálogos en paralelo (Future.wait)
void onFieldChanged(CrearProspectoNiState Function() cb);
Future<void> enviar();           // arma CrearProspectoRequest y llama crearProspecto
```

Conventions:

- `toJson()` siempre manda `Nombre`, `Cedula`, `Celular`, `MunicipioCodigo`, `Sucursal`, `EstadoCodigo` y `Origen`.
- `Telefono`, `Direccion`, `Barrio` y `Observacion` se omiten del body si quedan vacíos después de `trim()`.
- Todos los textos se mandan con `trim()`.
- `Cedula` se valida con `ClassValidator.validateCedulaByFlavor(value, Flavor.nicaragua)`: 14 caracteres terminados en letra. Se manda sin guiones y en mayúsculas.
- `Sucursal` es `LocalStorage().database`, como en el curl. No hay campo en el form.
- La cascada de municipio usa `CatalogoValorNacionalidad`, como el fiador NI: `DEP` con `where` = código de Nicaragua en `PAIS`, y `MUN` con `where` = departamento elegido. Cambiar el departamento limpia el municipio. El código de Nicaragua se confirma leyendo el catálogo `PAIS` local en el paso 4.
- `departamentoCodigo` solo vive en el form. No va en el body.
- Éxito del POST es `statusCode` 200 o 201. El repositorio devuelve `data.id` como `String` (`?.toString() ?? ''`). Cualquier otro caso lanza `AppException` con `getErrorMessage`, como los demás repositorios NI.
- Éxito de `/prospecciones/catalogos` es `statusCode == 200`. Un `valor` o `nombre` `null` queda `''`.
- `ESTADOPROSPECCION` se pide con `SolicitudesCreditoRepositoryImpl().getCatalogoByCodigo(codigo: 'ESTADOPROSPECCION')` (`apiUrl` normal). Si viene vacío, se trata como error de carga.
- No se manda `database` en ningún endpoint nuevo. La base viaja en el JWT.
- `CrearProspectoNiScreen` provee su propio `CrearProspectoNiCubit` con `BlocProvider(create: ...)` y se lo pasa a `CrearProspectoNiEnvioScreen` con `BlocProvider.value`.
- `CrearProspectoNiScreen` hace `pop(true)` cuando el asesor toca "Volver al listado". `ProspeccionesNiScreen` llama `cargar()` cuando recibe `true`.

## Implementation plan

1. **Modelos.** Crear `CrearProspectoRequest` y `ProspeccionesCatalogos` en `datasource/prospecciones/ni/`. Agregar tests unitarios en `test/datasource/prospecciones/ni/`: `toJson()` omite los opcionales vacíos, hace `trim()` y manda la cédula en mayúsculas; `ProspeccionesCatalogos.fromJson` parsea la respuesta de ejemplo. Verificar con `flutter test`.
2. **Endpoints y repositorio.** Agregar `CreateProspectoNiEndpoint` y `GetProspeccionesCatalogosNiEndpoint` a `prospecciones_endpoint_ni.dart`, con `setApiUrl` al server temporal. Agregar `getCatalogos` y `crearProspecto` a `ProspeccionesRepositoryNi` / `ProspeccionesRepositoryNiImpl`. Verificar con `flutter analyze`.
3. **Cubit.** Crear `CrearProspectoNiCubit` + state en `presentation/bloc/prospecciones/ni/crear/`, con `cargarCatalogos`, `onFieldChanged` y `enviar` según las convenciones.
4. **Formulario.** Crear `CrearProspectoNiScreen` en `screens/prospecciones/ni/` con `ScreenHeaderWidget` ("Nuevo prospecto"), loader y error con "Reintentar" para los catálogos, y las cuatro secciones con `SectionBlockWidget`. Origen y Estado con `SearchDropdownV2` (o `mostrarSearchDropdownSheet` para los orígenes, que no son un catálogo local). Departamento → Municipio con `CatalogoValorNacionalidad`. "Guardar" valida el form y todavía no envía.
5. **Salida con confirmación.** Agregar el `PopScope` del form: si `tieneDatos`, el back del header y el del sistema abren un diálogo "¿Descartar el prospecto?" con "Descartar" y "Seguir editando".
6. **Pantalla de envío.** Crear `CrearProspectoNiEnvioScreen` en `screens/prospecciones/ni/`: llama `enviar()` al abrir y muestra `SendingProgressView`, éxito o error según `envioStatus`. "Guardar" del form hace push a esta pantalla. "Volver al formulario" hace pop. "Volver al listado" hace pop hasta el form y el form hace `pop(true)`.
7. **Entrada en el listado.** Agregar en `ProspeccionesNiScreen` un FAB "Nuevo prospecto" (colores de `RedesignColors`) que abre `CrearProspectoNiScreen` y llama `cargar()` si vuelve `true`.
8. **Docs.** Ampliar el apartado "NI: prospecciones" de `CLAUDE.md` con crear (endpoints, catálogos, obligatorios, `Sucursal` = database, pantalla de envío). Actualizar la fila de Prospecciones en `references/app-modules-reference.md`.

## Acceptance criteria

- [ ] `flutter analyze` no reporta issues nuevos en los archivos creados o modificados.
- [ ] `flutter test` pasa, incluidos los tests de `CrearProspectoRequest.toJson()` y `ProspeccionesCatalogos.fromJson`.
- [ ] `ProspeccionesNiScreen` muestra el FAB "Nuevo prospecto" y al tocarlo abre el formulario.
- [ ] Al abrir el formulario, `BitacoraService` registra `GET /prospecciones/catalogos` y el pedido del catálogo `ESTADOPROSPECCION`.
- [ ] Si falla alguno de los dos catálogos, el formulario muestra el error y "Reintentar" vuelve a pedir los dos.
- [ ] El selector de Origen muestra los 15 orígenes de la respuesta y ninguno viene preseleccionado.
- [ ] El selector de Estado muestra las opciones de `ESTADOPROSPECCION` y ninguna viene preseleccionada.
- [ ] Departamento lista solo departamentos de Nicaragua; Municipio aparece después de elegir departamento y lista solo los de ese departamento.
- [ ] Cambiar el departamento deja Municipio sin selección.
- [ ] "Guardar" con Nombre, Cédula, Celular, Municipio, Origen o Estado vacío marca el campo y no envía.
- [ ] Una cédula de 13 caracteres o que no termina en letra se marca como inválida.
- [ ] El body enviado tiene `Sucursal` igual a `LocalStorage().database` y no lleva `database`.
- [ ] El body enviado no lleva `Telefono`, `Direccion`, `Barrio` ni `Observacion` cuando quedan vacíos.
- [ ] El body enviado lleva `MunicipioCodigo` y no lleva el código del departamento.
- [ ] Mientras se envía se ve `SendingProgressView`.
- [ ] Con éxito se ve `SendingStatusView` con el `id` devuelto como folio.
- [ ] "Volver al listado" regresa a `ProspeccionesNiScreen`, que pide `page=1` y muestra el prospecto nuevo si el backend lo devuelve en esa página.
- [ ] Con error se ve el mensaje del backend; "Reintentar" reenvía el mismo body y "Volver al formulario" muestra el form con los datos intactos.
- [ ] Back del header o del sistema con algún campo lleno abre "¿Descartar el prospecto?"; con el form vacío sale sin preguntar.
- [ ] Ninguna pantalla existente de Nicaragua, Honduras o Costa Rica cambia, salvo `ProspeccionesNiScreen` por el FAB.
- [ ] Verificación manual en QA NI: crear un prospecto con solo los obligatorios y otro con todos los campos.

## Decisions

- **Sí:** FAB en el listado. Lo eligió el usuario.
- **No:** botón en el header o tarjeta aparte en el Home. Los descartó el usuario.
- **Sí:** `Sucursal` = `LocalStorage().database`, sin campo en el form. Lo eligió el usuario. Es lo que manda el curl.
- **No:** usar el código de sucursal del asesor (tipo `TE`) ni un selector. Los descartó el usuario.
- **Sí:** municipio en cascada Departamento → Municipio con país fijo Nicaragua. Lo eligió el usuario. Reusa el catálogo local del fiador NI.
- **No:** elegir el país, o un selector de municipios sin filtro. Los descartó el usuario.
- **Sí:** Estado desde el catálogo general `ESTADOPROSPECCION`. Lo indicó el usuario.
- **No:** Estado fijo `REG`. Lo descartó el usuario.
- **Sí:** catálogos en línea al abrir el form. Lo eligió el usuario. El módulo ya es solo en línea.
- **No:** agregar `ESTADOPROSPECCION` a la sync de catálogos. Lo descartó el usuario.
- **Sí:** obligatorios Nombre, Cédula, Celular, Municipio, Origen y Estado. Nombre, Cédula, Celular y Municipio los eligió el usuario; Origen y Estado los hizo obligatorios para no mandarlos vacíos.
- **Sí:** nada preseleccionado en Origen ni Estado. Lo eligió el usuario.
- **Sí:** cédula sin guiones, validada con `validateCedulaByFlavor`. Lo eligió el usuario, aunque el curl la manda con guiones.
- **No:** cédula con guiones o texto libre. Los descartó el usuario.
- **Sí:** omitir del body los opcionales vacíos. Lo eligió el usuario.
- **No:** mandarlos como `""`. Lo descartó el usuario.
- **Sí:** una pantalla con secciones. Lo eligió el usuario.
- **No:** formulario multi-paso o bottom sheet. Los descartó el usuario.
- **Sí:** pantalla de envío aparte con `SendingProgressView` / `SendingStatusView`. Lo eligió el usuario.
- **No:** snackbar y volver directo al listado. Lo descartó el usuario.
- **Sí:** éxito con 200 o 201. El usuario dio el body de la respuesta pero no el status; aceptar los dos evita un falso error.
- **Sí:** mostrar `data.id` como folio. Es lo que devuelve el backend.
- **Sí:** confirmar la salida si hay datos. Lo eligió el usuario.
- **Sí:** POST y `/prospecciones/catalogos` al server temporal (`prospeccionesApiUrl`); `ESTADOPROSPECCION` al `apiUrl` normal. Lo eligió el usuario.
- **Sí:** sin guarda de flavor nueva. El FAB vive en `ProspeccionesNiScreen`, que solo se abre en Nicaragua.

## Risks

| Riesgo | Mitigación |
| --- | --- |
| El backend rechaza la cédula sin guiones. | El error del backend se ve en la pantalla de envío. El formato vive en `CrearProspectoRequest.toJson()` y se cambia en una línea. |
| `ESTADOPROSPECCION` no existe en el `apiUrl` normal y sí en el temporal. | Falla la carga con "Reintentar" visible. Se apunta el pedido al temporal. |
| El backend responde 201 o 200 con otro formato de `data`. | `id` se lee con `?.toString() ?? ''`. Sin `id`, el éxito se muestra sin folio. |
| El código de Nicaragua en `PAIS` no es el esperado o el catálogo local no está sincronizado. | Se confirma en el paso 4. Sin catálogo local, Departamento queda vacío y el asesor debe sincronizar. |
| Doble toque en "Guardar" crea dos prospectos. | `enviar()` no hace nada si `envioStatus` es `inProgress`. El push a la pantalla de envío ocurre una sola vez. |
| `Sucursal` = database no es lo que espera backend a largo plazo. | Se acepta porque es lo que da el curl. El valor sale de un solo lugar del request. |

## What is **not** in this spec

- Editar un prospecto.
- Crear sin conexión o borradores locales.
- Validar cédula duplicada antes de enviar.
- Selector de sucursal.
- Permiso `TypeAction`.
- Honduras y Costa Rica.
- Landscape.

Cada uno, si llega, va en su propia spec.
