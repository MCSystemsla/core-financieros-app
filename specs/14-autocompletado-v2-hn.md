# SPEC 14 — Autocompletado V2 HN: endpoint y datos generales

> **Status:** Implemented
> **Depends on:** —
> **Date:** 2026-12-21
> **Objective:** Cambiar el autocompletado por cédula de las solicitudes HN nueva menor y asalariado al endpoint general V2, y usar el objeto `ahorro` para prellenar los datos generales (form1) y el domicilio (form2).

## Por qué existe esta spec

Hoy HN tiene un autocompletado por tipo de solicitud:

- `/cartera/solicitud-nueva-menor/obtener-auto-completado` (`ObtenerAutoCompletadoNuevaMenorEndpoint`)
- `/cartera/solicitud-asalariado/obtener-auto-completado` (`ObtenerAutoCompletadoAsalariadoEndpoint`)
- `/cartera/solicitud-represtamo/obtener-auto-completado` (`ObtenerAutoCompletadoReprestamoEndpoint`)

Backend publicó un endpoint general V2:

```
GET /cartera/solicitudes/general/obtener-auto-completado/V2
Authorization: Bearer <jwt>
?cedula=0801199012345
&tipoDocumentoCodigo=CEDULAIDENTIDAD
&TipoSolicitud=NUEVAMENOR
&database=MC_SUCURSAL
```

Busca en este orden: Ahorros, cliente en la sucursal (StbCliente), Personas.

- Si la cédula está en ahorros, trae los mismos campos del V1, llenados desde ahorros, más el objeto `ahorro` con todos los datos del cliente (`ahorro.cliente` y `ahorro.personaNatural`).
- Si sale de StbCliente o Personas, trae los mismos campos del V1, sin `ahorro`.
- Los catálogos y la ubicación vienen como código. Las fechas vienen en ISO.

Respuesta de ejemplo (recortada; la completa está en la conversación que originó esta spec y se copia en el test del paso 1):

```json
{
  "data": {
    "Cedula": "0801199012345",
    "PrimerNombre": "JUAN",
    "SegundoNombre": "CARLOS",
    "PrimerApellido": "PEREZ",
    "SegundoApellido": "LOPEZ",
    "FechaNacimiento": "1990-05-10T00:00:00.000Z",
    "Sexo": "M",
    "Pais": "HN",
    "Departamento": "08",
    "Municipio": "0801",
    "Aldea": "080101",
    "Direccion": "COL. KENNEDY, BLOQUE 5, CASA 12",
    "FechaEmision": "2020-01-15T00:00:00.000Z",
    "FechaExpira": "2030-01-15T00:00:00.000Z",
    "TipoDocumento": "CEDULAIDENTIDAD",
    "ahorro": {
      "cliente": {
        "id": 1234,
        "Codigo": "TG-0001234",
        "PaisEmisorDocumento": "HN",
        "RTN": null,
        "CorreoElectronico": "juan.perez@example.com"
      },
      "personaNatural": {
        "Telefono": [{ "Numero": "22334455", "ID": 10 }],
        "Celular": [{ "Numero": "99998888", "ID": 11 }],
        "PaisNacimiento": "HN",
        "Nacionalidad1": "HN",
        "Nacionalidad2": null,
        "Nacionalidad3": null,
        "Profesion": "COMERCIANTE",
        "Ocupacion": "COMERCIANTE",
        "EstadoCivil": "CAS",
        "Escolaridad": "SECUNDARIA",
        "CantidadDependientes": 2,
        "CantidadHijos": 2,
        "TieneTrabajo": false,
        "TieneNegocio": true,
        "conyugue": { "...": "..." },
        "direccionCasa": {
          "TipoPropiedad": "PROPIA",
          "TipoLocalidad": "URBANA",
          "Pais": "HN",
          "Departamento": "08",
          "Municipio": "0801",
          "Aldea": "080101",
          "Barrio": "KENNEDY",
          "Caserio": null,
          "DireccionCasa": "COL. KENNEDY, BLOQUE 5, CASA 12",
          "AnosResidirCasa": 5
        },
        "personaNaturalTrabajo": {},
        "personaNaturalNegocio": { "...": "..." },
        "personaNaturalReferenciaPersonal": [{ "...": "..." }]
      }
    }
  }
}
```

Hoy el autocompletado solo llega a form1 y form2 de cada flujo. Además, `nueva_menor_hn_form.dart` y `asalariado_hn_form.dart` no pasan `pais`, `departamento` ni `municipio` al `UserDocumentDataHN` que reciben esas páginas, así que el domicilio nunca se prellena, y aldea tampoco. Esta spec arregla eso.

## Scope

**In:**

- Endpoint `ObtenerAutoCompletadoV2HnEndpoint` (`GET /cartera/solicitudes/general/obtener-auto-completado/V2`) con `cedula`, `tipoDocumentoCodigo`, `TipoSolicitud` y `database`. Sin `nombre`.
- `getUserByDocument` (nueva menor, `TipoSolicitud=NUEVAMENOR`) y `getUserByDocumentAsalariado` (`TipoSolicitud=ASALARIADO`) de `SolicitudesCreditoHnRepositoryImpl` pasan a llamar el V2.
- Borrar `ObtenerAutoCompletadoNuevaMenorEndpoint` y `ObtenerAutoCompletadoAsalariadoEndpoint`.
- Ampliar `UserDocumentDataHN` con `aldea` y `ahorro`, y crear los modelos de `ahorro` completos (cliente, personaNatural, cónyuge, direcciones, negocio, trabajo, referencias, teléfonos), aunque esta spec solo use una parte.
- Guardar `aldea` y `ahorro` en `UserByDocumentState` y `UserByDocumentAsalariadoState`.
- Arreglar el bug: `nueva_menor_hn_form.dart` y `asalariado_hn_form.dart` pasan `pais`, `departamento`, `municipio` y `aldea` a form1 y form2.
- Helper que busca el nombre de un código en un catálogo local, para que los dropdowns prellenados muestren el nombre y no el código.
- Prellenar desde `ahorro` en **nueva menor**:
  - form1: Correo, Celular, Teléfono, RTN, País emisor, Escolaridad, Número de hijos, País de nacimiento, Nacionalidad 1/2/3.
  - form2: País, Departamento, Municipio, Aldea, Dirección, Barrio, Condición vivienda, Años de residir, Personas a cargo.
- Prellenar desde `ahorro` en **asalariado**:
  - form1: Correo, Celular, Teléfono, RTN, País emisor, Escolaridad, Número de hijos, País de nacimiento, Nacionalidad.
  - form2: País, Departamento, Municipio, Aldea, Caserío, Dirección, Barrio, Condición vivienda, Años de residir.
- Tests unitarios del parser y del helper de catálogo.
- Actualizar `CLAUDE.md`.

**Out of scope (para futuras specs):**

- SPEC 15: prellenar desde `ahorro` negocio (nueva menor form3), trabajo (asalariado form3), profesión, ocupación, estado civil y cónyuge (nueva menor form4, asalariado form3/form4), personas a cargo de asalariado (form4) y familiar cercano (asalariado form6).
- Represtamo. Sigue en `ObtenerAutoCompletadoReprestamoEndpoint` (V1), porque su respuesta tiene otra forma y no se confirmó la del V2.
- Autocompletado de fiadores (`AnalisisObtenerAutoCompletadoEndpointHN`).
- Ubicación (URB/RUR). No se prellena.
- Avisar al asesor que los datos vienen de ahorros.
- Fallback a V1 si el V2 falla.
- Formularios offline y de actualizar solicitud.
- Nicaragua y Costa Rica.

## Data model

No hay entidades nuevas de Isar u ObjectBox.

```dart
// lib/src/datasource/solicitudes/hn/user_by_document/user_by_document.dart
class UserDocumentDataHN {
  // ... campos actuales ...
  final String? aldea;                 // Aldea (nuevo)
  final AhorroClienteHn? ahorro;       // ahorro (nuevo), null si no vino de ahorros
}
```

```dart
// lib/src/datasource/solicitudes/hn/user_by_document/ahorro_cliente_hn.dart
class AhorroClienteHn {
  final AhorroClienteDatosHn? cliente;          // ahorro.cliente
  final AhorroPersonaNaturalHn? personaNatural; // ahorro.personaNatural
  factory AhorroClienteHn.fromJson(Map<String, dynamic> json);
}

class AhorroClienteDatosHn {
  final int? id;
  final String? codigo;
  final String? sucursal;
  final String? estatus;
  final String? tipoPersona;
  final String? tipoDocumento;
  final String? documento;
  final DateTime? fechaEmisionDocumento;
  final DateTime? fechaVenceDocumento;
  final String? paisEmisorDocumento;
  final String? rtn;
  final String? tipoCliente;
  final String? tipoPersonaCnbs;
  final String? nivelAproximadoIngresos;
  final String? correoElectronico;
  final bool? cargoPublicoUltimos4Anos;
  final bool? esApnfd;
  final bool? ejerceApnfd;
  final bool? vinculoUsa;
  final String? cedulaUsa;
  final bool? esEmpleado;
}

class AhorroTelefonoHn {
  final int? id;        // ID
  final String? numero; // Numero
}

class AhorroPersonaNaturalHn {
  final List<AhorroTelefonoHn> telefono;   // Telefono
  final List<AhorroTelefonoHn> celular;    // Celular
  final int? id;
  final String? nombre1, nombre2, apellido1, apellido2;
  final String? sexo;
  final DateTime? fechaNacimiento;
  final String? lugarNacimiento;
  final String? paisNacimiento;
  final String? departamentoNacimientoCodigo;
  final String? municipioNacimientoCodigo;
  final String? nacionalidad1, nacionalidad2, nacionalidad3;
  final String? profesion;
  final String? ocupacion;
  final String? estadoCivil;
  final String? escolaridad;
  final int? cantidadDependientes;
  final int? cantidadHijos;
  final bool? sabeLeerEscribir;
  final bool? tieneTrabajo;
  final bool? tieneNegocio;
  final bool? tieneFamiliarPeps;
  final AhorroConyugeHn? conyugue;                          // conyugue
  final AhorroDireccionHn? direccionCasa;                   // direccionCasa
  final AhorroTrabajoHn? personaNaturalTrabajo;             // null si llega {}
  final AhorroNegocioHn? personaNaturalNegocio;             // null si llega {}
  final List<AhorroReferenciaPersonalHn> referenciasPersonales; // personaNaturalReferenciaPersonal

  String? get primerCelular;   // celular.first.numero o null
  String? get primerTelefono;  // telefono.first.numero o null
}

class AhorroConyugeHn {
  final List<AhorroTelefonoHn> telConyugue; // TelConyugue
  final int? id;
  final String? nombre1, nombre2, apellido1, apellido2; // minúsculas en el JSON
  final String? tipoDocumento;
  final String? documento;
  final String? nacionalidadCodigo;   // nacionalidadConyugueCodigo
  final String? lugarTrabajo;         // lugarTrabajoConyugue
  final String? actividadDescripcion;
}

class AhorroDireccionHn {
  // mismo formato para direccionCasa, direccionNegocio y direccionTrabajo
  final String? tipoDireccion;
  final String? tipoPropiedad;   // TipoPropiedad (código de TIPOVIVIENDA)
  final String? tipoLocalidad;
  final String? pais, departamento, municipio, aldea; // códigos
  final String? barrio;
  final String? caserio;
  final String? direccion;       // DireccionCasa
  final int? anosResidir;        // AnosResidirCasa
  final double? latitud;
  final double? longitud;
}

class AhorroNegocioHn {
  final String? nombreNegocio;
  final String? puesto;
  final double? ingresoNeto;
  final int? aniosEstarNegocio;
  final int? aniosExperiencia;
  final String? actividadEconomica1, actividadEconomica2, actividadEconomica3;
  final String? actividadEconomicaDescripcion1, actividadEconomicaDescripcion2, actividadEconomicaDescripcion3;
  final AhorroDireccionHn? direccionNegocio;
  final List<AhorroTelefonoHn> telefonoNegocio; // TelefonoNegocio
}

class AhorroTrabajoHn {
  final String? empresa;
  final String? puesto;
  final double? ingresoNeto;
  final int? aniosEstarTrabajo;
  final String? actividadEconomica1, actividadEconomica2, actividadEconomica3;
  final String? actividadEconomicaDescripcion1, actividadEconomicaDescripcion2, actividadEconomicaDescripcion3;
  final AhorroDireccionHn? direccionTrabajo;
  final List<AhorroTelefonoHn> celular; // Celular
}

class AhorroReferenciaPersonalHn {
  final String? nombre;
  final String? parentesco;
  final String? celular;
  final String? direccion;
}
```

```dart
// lib/src/domain/repository/solicitudes_credito/hn/endpoint/solicitudes_credito_hn_endpoint.dart
class ObtenerAutoCompletadoV2HnEndpoint extends Endpoint {
  final String cedula;
  final String tipoDocumentoCodigo;
  final String tipoSolicitud; // 'NUEVAMENOR' o 'ASALARIADO'
  // method  => Method.get
  // path    => '/cartera/solicitudes/general/obtener-auto-completado/V2'
  // headers => Authorization: Bearer LocalStorage().jwt
  // query   => cedula, tipoDocumentoCodigo, TipoSolicitud, database = LocalStorage().database
}
```

```dart
// lib/src/config/helpers/catalogo/nombre_catalogo.dart
// Devuelve el nombre del código en la lista, o null si el código es null/vacío o no está.
String? nombreDeCodigo(List<Item> items, String? codigo);
String? nombreDeCodigoNacionalidad(List<ItemNacionalidad> items, String? codigo);
```

Conventions:

- Los repositorios mantienen su firma `(UserByDocumentHn?, bool)`: `data: null` sigue siendo cliente nuevo. El parámetro `nombre` deja de mandarse al backend.
- El parser es tolerante: cualquier campo ausente o `null` queda `null`; una lista ausente queda `[]`; un objeto `{}` (por ejemplo `personaNaturalTrabajo` sin trabajo) queda `null`; números aceptan `int`, `double` o `String`. Sin `ahorro`, `UserDocumentDataHN.ahorro` es `null`.
- Fechas con `parseDate`, como hoy.
- Teléfonos, celulares y referencias: se usa el primero de cada lista.
- Un código de catálogo solo se prellena si existe en el catálogo local (`itemsDeCatalogo` para `ESCOLARIDAD` y `TIPOVIVIENDA`, `getNacionalidadPaises` para `PAIS`/`DEP`/`MUN`/`ALD`). Si no está, el campo queda vacío y el asesor lo elige. El dropdown recibe `Item(name: nombre, value: codigo)` con el nombre del catálogo.
- Prioridad: lo que trae el backend gana; lo tecleado en la pantalla de cédula solo llena lo que venga `null`, como hoy.
- Nacionalidad, país de nacimiento y país emisor siguen con el default `'HN'` cuando `ahorro` no trae valor.
- `EsRecurrente` sigue saliendo de `data.EsRecurrente`; si no viene, queda `null`.
- Dirección, país, departamento, municipio y aldea salen de los campos de primer nivel (`Direccion`, `Pais`, `Departamento`, `Municipio`, `Aldea`), así funcionan también sin `ahorro`. Barrio, caserío, condición vivienda y años de residir salen de `ahorro.personaNatural.direccionCasa`.
- Correo, RTN y país emisor salen de `ahorro.cliente`. El resto sale de `ahorro.personaNatural`.
- Los valores prellenados se escriben en el cubit de la solicitud (`SolicitudNuevaMenorHnCubit` / `SolicitudAslariadoHnCubit`) en el `initState` de form1 y form2, como ya se hace con los nombres, y se pasan como `initialValue` / `selectedItem` a los campos.

## Implementation plan

1. **Modelos.** Crear `ahorro_cliente_hn.dart` con los modelos de `ahorro` y agregar `aldea` y `ahorro` a `UserDocumentDataHN`. Tests en `test/datasource/solicitudes/hn/user_by_document/`: la respuesta de ejemplo completa parsea todos los campos usados en esta spec; `personaNaturalTrabajo: {}` queda `null`; una respuesta sin `ahorro` deja `ahorro == null` y los campos V1 llenos; listas ausentes quedan `[]`. Verificar con `flutter test`.
2. **Helper de catálogo.** Crear `nombre_catalogo.dart` con `nombreDeCodigo` y `nombreDeCodigoNacionalidad`. Tests en `test/config/helpers/catalogo/`: código existente, código inexistente, `null` y vacío.
3. **Endpoint y repositorio.** Agregar `ObtenerAutoCompletadoV2HnEndpoint`. Cambiar `getUserByDocument` y `getUserByDocumentAsalariado` para usarlo con `NUEVAMENOR` y `ASALARIADO`. Borrar los dos endpoints V1. Verificar con `flutter analyze` y en QA HN que la pantalla de cédula sigue funcionando.
4. **Estados de búsqueda.** Agregar `aldea` y `ahorro` a `UserByDocumentState` y `UserByDocumentAsalariadoState`, y llenarlos en sus cubits.
5. **Arreglo del domicilio.** En `nueva_menor_hn_form.dart` y `asalariado_hn_form.dart`, pasar `pais`, `departamento`, `municipio`, `aldea` y `ahorro` al `UserDocumentDataHN` de form1 y form2. En form2 de ambos flujos, preseleccionar País, Departamento, Municipio y Aldea con nombre del catálogo, y fijar el `where` de Municipio y Aldea. Verificar en QA HN que una cédula de V1 ya llena el domicilio.
6. **form1 nueva menor.** Prellenar Correo, Celular, Teléfono, RTN, País emisor, Escolaridad, Número de hijos, País de nacimiento y Nacionalidad 1/2/3 desde `ahorro`, en el cubit y en los campos.
7. **form2 nueva menor.** Prellenar Barrio, Condición vivienda, Años de residir y Personas a cargo desde `direccionCasa` y `CantidadDependientes`.
8. **form1 asalariado.** Prellenar Correo, Celular, Teléfono, RTN, País emisor, Escolaridad, Número de hijos, País de nacimiento y Nacionalidad.
9. **form2 asalariado.** Prellenar Caserío, Barrio, Condición vivienda y Años de residir.
10. **Docs.** Agregar a `CLAUDE.md` un apartado "HN: autocompletado V2" con el endpoint, el orden de búsqueda, qué se prellena, la regla de catálogo y que represtamo y fiadores siguen en V1.

## Acceptance criteria

- [X] `flutter analyze` no reporta issues nuevos en los archivos creados o modificados.
- [X] `flutter test` pasa, incluidos los tests del parser de `ahorro` y del helper de catálogo.
- [X] En nueva menor, `BitacoraService` registra `GET /cartera/solicitudes/general/obtener-auto-completado/V2` con `TipoSolicitud=NUEVAMENOR`, `cedula`, `tipoDocumentoCodigo` y `database`, y sin `nombre`.
- [X] En asalariado, el mismo pedido lleva `TipoSolicitud=ASALARIADO`.
- [X] Represtamo sigue llamando `/cartera/solicitud-represtamo/obtener-auto-completado`.
- [X] `ObtenerAutoCompletadoNuevaMenorEndpoint` y `ObtenerAutoCompletadoAsalariadoEndpoint` ya no existen.
- [X] Una cédula sin datos (`data: null`) sigue entrando como cliente nuevo, con los nombres tecleados.
- [X] Con una cédula de ahorros, form1 de nueva menor muestra correo, celular, teléfono, escolaridad (con nombre), número de hijos, país de nacimiento y nacionalidades de la respuesta.
- [X] Con una cédula de ahorros, form2 de nueva menor muestra país, departamento, municipio y aldea con su nombre, dirección, barrio, condición vivienda, años de residir y personas a cargo.
- [X] Con una cédula de ahorros, form1 y form2 de asalariado muestran los campos listados en Scope.
- [X] Con una cédula que no está en ahorros pero sí en StbCliente o Personas, form2 de ambos flujos muestra país, departamento, municipio, aldea y dirección.
- [X] Un código que no está en el catálogo local (por ejemplo una escolaridad desconocida) deja el campo vacío y el form no deja avanzar si es obligatorio.
- [X] Al enviar la solicitud, el body lleva los códigos prellenados (escolaridad, condición vivienda, país, departamento, municipio, aldea), no los nombres.
- [X] Todo campo prellenado se puede editar.
- [X] Ubicación, negocio, trabajo, profesión, ocupación, estado civil y cónyuge no cambian respecto a hoy.
- [X] Ninguna pantalla de Nicaragua o Costa Rica cambia.
- [X] Verificación manual en QA HN: una cédula de ahorros, una de StbCliente y una nueva, en nueva menor y en asalariado.

## Decisions

- **Sí:** V2 para nueva menor y asalariado. Lo eligió el usuario. Las dos usan `UserByDocumentHn`.
- **No:** represtamo en V2. Su V1 tiene otra forma (`ID`, `NombreCompleto`) y no se confirmó la del V2.
- **No:** solo nueva menor como piloto. Lo descartó el usuario.
- **Sí:** reemplazar V1 y borrar sus endpoints. Lo eligió el usuario. Un solo camino.
- **No:** fallback a V1 ni dejar las clases sin uso. Los descartó el usuario.
- **Sí:** query params exactos del curl, sin `nombre`. Lo eligió el usuario.
- **Sí:** sin `ahorro`, la respuesta tiene la forma del V1. Lo confirmó el usuario.
- **Sí:** parsear `ahorro` completo aunque solo se use una parte. Lo eligió el usuario ("prellenar todo lo que mapee"); SPEC 15 usa el resto.
- **Sí:** partir en dos specs: esta (endpoint + form1/form2) y SPEC 15 (negocio, trabajo, cónyuge, profesión, ocupación, estado civil, familiar cercano). Lo eligió el usuario. Prellenar todo toca unas 12 páginas.
- **Sí:** código desconocido en el catálogo local deja el campo vacío. Lo eligió el usuario. Nunca se manda un código inválido.
- **No:** prellenar el código igual. Lo descartó el usuario.
- **Sí:** primer elemento de cada lista. Lo eligió el usuario.
- **No:** el último por `ID`. Lo descartó el usuario.
- **Sí:** lo que trae el backend gana sobre lo tecleado. Lo eligió el usuario. Es el comportamiento actual.
- **Sí:** `EsRecurrente` `null` si no viene. Lo eligió el usuario.
- **No:** marcar como recurrente a todo cliente de ahorros. Sería una regla de negocio nueva.
- **No:** aviso de "datos de ahorros". Lo eligió el usuario.
- **No:** prellenar Ubicación (URB/RUR) desde `TipoLocalidad`. Lo eligió el usuario.
- **Sí:** Personas a cargo en nueva menor ahora (form2). Lo eligió el usuario. En asalariado está en form4 y va en SPEC 15.
- **Sí:** `Profesion` y `Ocupacion` se tratan como códigos de catálogo. Lo eligió el usuario. Se usan en SPEC 15.
- **Sí:** arreglar en esta spec el bug de `pais`/`departamento`/`municipio` no pasados a form1/form2. Sin eso, el domicilio del V2 tampoco se vería.
- **Sí:** mostrar el nombre del catálogo en los dropdowns prellenados. Hoy dep/mun muestran el código porque los widgets muestran lo que reciben.

## Risks

| Riesgo | Mitigación |
| --- | --- |
| Los códigos de ahorros (`SECUNDARIA`, `PROPIA`, `CAS`) no coinciden con los catálogos de solicitudes. | El campo queda vacío y el asesor lo elige. El test del helper cubre el caso. |
| El catálogo local no está sincronizado. | Mismo comportamiento: campos vacíos. Los nombres y la dirección de texto se prellenan igual. |
| Backend devuelve otra forma para `ahorro` (campos en otra capitalización, listas como objeto). | Parser tolerante: todo nullable, listas vacías por defecto. El test usa la respuesta de ejemplo del backend. |
| Los widgets de dropdown solo leen `selectedItem` en `initState`. | Los valores se calculan antes del primer build de form1/form2, que es cuando se crean. |
| Aldea necesita el `where` del municipio. | Se fija el `where` de Aldea con el municipio prellenado en el `initState` de form2. |
| El celular de ahorros trae otro formato que `CountryInput`. | Se prellena el número tal cual; el asesor lo corrige si la validación lo marca. |
| El V2 falla para todos (endpoint caído). | No hay fallback por decisión. El error se ve en el diálogo actual y, sin conexión, el flujo offline sigue igual. |

## What is **not** in this spec

- Negocio, trabajo, profesión, ocupación, estado civil, cónyuge, personas a cargo de asalariado y familiar cercano (SPEC 15).
- Represtamo y fiadores.
- Ubicación URB/RUR.
- Aviso de datos de ahorros.
- Fallback a V1.
- Formularios offline y de actualizar solicitud.
- Nicaragua y Costa Rica.

Cada uno, si llega, va en su propia spec.
