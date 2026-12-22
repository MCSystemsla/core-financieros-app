# SPEC 15 — Autocompletado V2 HN: negocio, trabajo, ocupación, cónyuge y actividad económica

> **Status:** Approved
> **Depends on:** SPEC 14
> **Date:** 2026-12-22
> **Objective:** Usar el objeto `ahorro` del autocompletado V2 para prellenar el negocio, el trabajo, la profesión, la ocupación, el estado civil, el cónyuge, las personas a cargo y la actividad económica de las solicitudes HN nueva menor y asalariado.

## Por qué existe esta spec

SPEC 14 cambió el autocompletado de nueva menor y asalariado al endpoint V2 (`GET /cartera/solicitudes/general/obtener-auto-completado/V2`), parseó el objeto `ahorro` completo (`AhorroClienteHn`) y lo usó solo en form1 (datos generales) y form2 (domicilio). Dejó para esta spec el resto de lo que el JSON trae.

Cuando la cédula está en ahorros, `ahorro.personaNatural` trae, además de lo que ya usa SPEC 14:

- `Profesion`, `Ocupacion`, `EstadoCivil`, `CantidadDependientes`.
- `conyugue` (nombres, apellidos, documento, nacionalidad, teléfono, descripción de actividad).
- `personaNaturalNegocio` cuando el cliente tiene negocio (nombre, puesto, ingreso, años, actividades económicas, `direccionNegocio`, `TelefonoNegocio`).
- `personaNaturalTrabajo` cuando el cliente tiene trabajo (empresa, puesto, ingreso, años, actividades económicas, `direccionTrabajo`, `Celular`). Sin trabajo llega `{}`, que el parser ya deja en `null`.

`direccionNegocio` y `direccionTrabajo` tienen el mismo formato que `direccionCasa`. Los modelos (`AhorroNegocioHn`, `AhorroTrabajoHn`, `AhorroConyugeHn`, `AhorroDireccionHn`) ya existen desde SPEC 14 en `lib/src/datasource/solicitudes/hn/user_by_document/ahorro_cliente_hn.dart`.

Hoy form3, form4 y form8 de los dos flujos no reciben `ahorro`: `nueva_menor_hn_form.dart` y `asalariado_hn_form.dart` solo se lo pasan a form1 y form2.

## Scope

**In:**

- Pasar `ahorro` (`AhorroClienteHn?`) desde `nueva_menor_hn_form.dart` y `asalariado_hn_form.dart` a las páginas que se prellenan en esta spec.
- Resolvers puros en `lib/src/config/helpers/catalogo/`, como los de SPEC 14, con sus tests.
- Prellenar en **nueva menor**:
  - form3 (Negocio), desde `personaNaturalNegocio`: Nombre del negocio, Departamento, Municipio, Aldea, Caserío, Dirección comercial, Barrio, Años de operación, Condición del negocio, Teléfono del negocio y Puesto.
  - form4 (Ocupación y familia): Profesión, Ocupación y Estado civil desde `personaNatural`. Ingresos netos mensuales y Años de experiencia laboral desde `personaNaturalNegocio`. Cónyuge desde `conyugue`: Nombres, Apellidos, Nacionalidad, Tipo de documento, Número de documento y Descripción de actividad.
  - form8 (Actividad económica): Actividad económica CNBS 1/2/3 y su descripción, desde `personaNaturalNegocio`.
- Prellenar en **asalariado**:
  - form3: Profesión y Ocupación desde `personaNatural`. Desde `personaNaturalTrabajo`: Cargo, Nombre del trabajo, País, Departamento, Municipio, Aldea, Caserío, Dirección, Barrio, Teléfono del trabajo, Tiempo de laborar y Salario neto.
  - form4: Estado civil y Personas a cargo desde `personaNatural`. Cónyuge desde `conyugue`: Nombre, Tipo de documento, Documento, Nacionalidad y Número de teléfono.
  - form8: Actividad económica CIIU 1/2/3 y su descripción, desde `personaNaturalTrabajo`.
- Actualizar `CLAUDE.md` (apartado "HN: autocompletado V2").

**Out of scope (para futuras specs):**

- Familiar cercano (asalariado form6). Una referencia personal (`personaNaturalReferenciaPersonal`) no es un familiar cercano.
- "¿El cónyuge trabaja?" y todos los campos del trabajo del cónyuge (centro de trabajo, dirección, teléfono, años, ingresos, sueldo, otros ingresos). El JSON no dice si trabaja.
- Profesión del cónyuge (asalariado form4). El JSON no la trae.
- Sector económico, celular y horarios del negocio. El JSON no los trae.
- Lugar del trabajo anterior, otros ingresos y fuente de otros ingresos del asalariado. El JSON no los trae.
- "¿Ejerce APNFD?" (asalariado form8) desde `cliente.EjerceAPNFD`, y PEPS (form5 de ambos flujos) desde `TieneFamiliarPeps`.
- Represtamo, fiadores, formularios offline y de actualizar solicitud.
- Nicaragua y Costa Rica.

## Data model

No hay entidades nuevas de Isar u ObjectBox, ni cambios en los modelos de `ahorro`.

Resolvers nuevos (mismo estilo que `datos_generales_prellenados.dart`: un campo `null` no se prellena):

```dart
// lib/src/config/helpers/catalogo/negocio_prellenado.dart
class NegocioPrellenado {
  final String? nombre;              // NombreNegocio
  final String? puesto;              // Puesto
  final int? aniosOperacion;         // AniosEstarNegocio, null si > 99
  final String? telefono;            // TelefonoNegocio.first.Numero
  final Item? condicion;             // direccionNegocio.TipoPropiedad en TIPOVIVIENDA
  final UbicacionPrellenada? ubicacion; // direccionNegocio: Pais/Departamento/Municipio/Aldea
  final String? caserio;             // direccionNegocio.Caserio
  final String? direccion;           // direccionNegocio.DireccionCasa
  final String? barrio;              // direccionNegocio.Barrio
  final int? ingresosNetos;          // IngresoNeto redondeado
  final int? aniosExperiencia;       // AniosExperiencia
}

NegocioPrellenado resolverNegocioPrellenado({
  required AhorroNegocioHn? negocio,
  required List<Item> tiposVivienda,   // TIPOVIVIENDA
  required CatalogoUbicacion catalogo, // getNacionalidadPaises
});
```

```dart
// lib/src/config/helpers/catalogo/trabajo_prellenado.dart
class TrabajoPrellenado {
  final String? empresa;             // Empresa  -> Nombre del trabajo
  final String? puesto;              // Puesto   -> Cargo
  final int? salarioNeto;            // IngresoNeto redondeado
  final int? tiempoLaborar;          // AniosEstarTrabajo, null si > 99
  final String? telefono;            // Celular.first.Numero
  final UbicacionPrellenada? ubicacion; // direccionTrabajo: Pais/Departamento/Municipio/Aldea
  final String? caserio;
  final String? direccion;
  final String? barrio;
}

TrabajoPrellenado resolverTrabajoPrellenado({
  required AhorroTrabajoHn? trabajo,
  required CatalogoUbicacion catalogo,
});
```

```dart
// lib/src/config/helpers/catalogo/ocupacion_familia_prellenada.dart
class OcupacionFamiliaPrellenada {
  final Item? profesion;             // Profesion en PROFESION
  final Item? ocupacion;             // Ocupacion en OCUPACION
  final Item? estadoCivil;           // EstadoCivil en ESTADOCIVIL
  final int? personasACargo;         // CantidadDependientes, null si > 99
  final ConyugePrellenado? conyuge;  // null si estadoCivil no es UNI ni CAS
}

class ConyugePrellenado {
  final String? nombres;             // nombre1 + nombre2
  final String? apellidos;           // apellido1 + apellido2
  final String? nombreCompleto;      // nombres + apellidos (asalariado)
  final Item? tipoDocumento;         // TipoDocumento en TIPODOCUMENTOPERSONA
  final String? documento;           // documento
  final ItemNacionalidad? nacionalidad; // nacionalidadConyugueCodigo en PAIS
  final String? telefono;            // TelConyugue.first.Numero
  final String? actividadDescripcion; // ActividadDescripcion
}

OcupacionFamiliaPrellenada resolverOcupacionFamiliaPrellenada({
  required AhorroPersonaNaturalHn? persona,
  required List<Item> profesiones,
  required List<Item> ocupaciones,
  required List<Item> estadosCiviles,
  required List<Item> tiposDocumento,
  required List<ItemNacionalidad> paises,
});
```

```dart
// lib/src/config/helpers/catalogo/actividad_economica_prellenada.dart
class ActividadEconomicaPrellenada {
  final ActiivdadCNBS? actividad;    // código en el catálogo CNBS local; trae esAPNFD
  final String? descripcion;         // ActividadEconomicaDescripcionN, solo si actividad != null
}

/// Siempre devuelve 3 elementos (actividad 1, 2 y 3).
List<ActividadEconomicaPrellenada> resolverActividadesEconomicasPrellenadas({
  required List<String?> codigos,       // ActividadEconomica1..3
  required List<String?> descripciones, // ActividadEconomicaDescripcion1..3
  required List<ActiivdadCNBS> catalogo, // SolicitudesHnBoxService.catalogoActividadCnbsBox
});
```

Conventions:

- Las reglas de SPEC 14 siguen igual: un código solo se prellena si existe en su catálogo local; si no, el campo queda vacío y el asesor lo elige. El dropdown recibe el nombre del catálogo y el body lleva el código.
- Catálogos: `itemsDeCatalogo` para `PROFESION`, `OCUPACION`, `ESTADOCIVIL`, `TIPOVIVIENDA` y `TIPODOCUMENTOPERSONA`; `getNacionalidadPaises` (vía `CatalogoUbicacion`) para `PAIS`, `DEP`, `MUN` y `ALD`; `SolicitudesHnBoxService.catalogoActividadCnbsBox` para la actividad económica (CNBS en nueva menor, CIIU en asalariado: es el mismo dropdown `CatalogoActividadesCNBSDropdown`).
- Ubicación del negocio y del trabajo: `resolverUbicacionPrellenada` de SPEC 14 con los códigos de `direccionNegocio` / `direccionTrabajo`. Si no hay dirección, `ubicacion` es `null` y los cuatro dropdowns quedan como hoy. El negocio no tiene campo País: solo se usa para la cascada.
- Teléfonos: el primero de cada lista (`TelefonoNegocio`, `Celular` del trabajo, `TelConyugue`).
- Montos: `IngresoNeto` se redondea a entero (`round()`), porque los campos usan `CurrencyInputFormatter(mantissaLength: 0)` y el cubit guarda `int`.
- Años y personas a cargo: los campos aceptan 2 dígitos. Un valor `> 99` o negativo no se prellena.
- Nueva menor solo lee `personaNaturalNegocio`; asalariado solo lee `personaNaturalTrabajo`. Si ese objeto es `null`, su página y form8 quedan como hoy.
- Cónyuge: solo se prellena si el estado civil prellenado es `UNI` o `CAS` (los valores que hoy muestran la sección). Si el estado civil no se prellena, o es otro, `conyuge` es `null` aunque `conyugue` venga.
- Nombres del cónyuge: se unen las partes no vacías con un espacio. Nueva menor usa `nombres` y `apellidos` en sus dos campos; asalariado usa `nombreCompleto` en "Nombre del Cónyuge".
- Teléfono del cónyuge solo en asalariado ("Numero de telefono del Cónyuge"). Nueva menor no tiene ese campo fuera de la sección de trabajo, que no se prellena.
- Actividad económica: la descripción solo se prellena si su código se prellenó, porque el campo aparece cuando hay código. `isApnfd` sale del item del catálogo, como cuando el asesor elige.
- Salario neto en asalariado: además de `salarioNetoCordoba`, se escriben `salarioNetoMensual` y `totalIngresoMes`, igual que el `onChange` del campo.
- Lo que trae el backend gana, como en SPEC 14. Los valores se escriben en el cubit de la solicitud (`SolicitudNuevaMenorHnCubit` / `SolicitudAslariadoHnCubit`) en el `initState` de cada página y se pasan como `initialValue` / `selectedItem` a los campos.
- Todo campo prellenado se puede editar.

## Implementation plan

1. **Resolver de negocio.** Crear `negocio_prellenado.dart`. Tests en `test/config/helpers/catalogo/negocio_prellenado_test.dart`: el negocio del JSON de ejemplo completo; `negocio == null`; `TipoPropiedad` fuera de `TIPOVIVIENDA`; `AniosEstarNegocio` de 120; `IngresoNeto` de `15000.6` da `15001`; sin `direccionNegocio`.
2. **Resolver de trabajo.** Crear `trabajo_prellenado.dart`. Tests: el `personaNaturalTrabajo` de ejemplo; `trabajo == null`; `Celular` vacío; municipio fuera del catálogo deja municipio y aldea en `null`.
3. **Resolver de ocupación y familia.** Crear `ocupacion_familia_prellenada.dart`. Tests: `CAS` con cónyuge da `conyuge` lleno; `SOL` da `conyuge == null`; `CAS` fuera del catálogo da `estadoCivil` y `conyuge` en `null`; `nombre2` `null` no deja espacio sobrante; profesión desconocida queda `null`; `CantidadDependientes` de 150 queda `null`.
4. **Resolver de actividad económica.** Crear `actividad_economica_prellenada.dart`. Tests: código existente con descripción; código inexistente deja actividad y descripción en `null`; códigos `null`; siempre 3 elementos.
5. **Pasar `ahorro`.** Agregar el parámetro opcional `ahorro` a `NuevaMenorForm3`, `NuevaMenorForm4`, `NuevaMenorForm8`, `AsalariadoHnForm3`, `AsalariadoHnForm4` y `AsalariadoHnForm8`, y pasarlo desde `nueva_menor_hn_form.dart` y `asalariado_hn_form.dart` con `userByDocumentProvider.ahorro`. Sin uso todavía. Verificar con `flutter analyze`.
6. **Nueva menor form3.** Prellenar el negocio con `resolverNegocioPrellenado`: cubit en `initState`, `initialValue`/`selectedItem` en los campos y `where` de Municipio y Aldea fijado con la ubicación prellenada.
7. **Nueva menor form4.** Prellenar profesión, ocupación, estado civil, ingresos netos, años de experiencia y cónyuge.
8. **Nueva menor form8.** Prellenar CNBS 1/2/3 y sus descripciones desde `personaNaturalNegocio`, con `actividadEconomicaN`/`isApnfdN` del `setState` y el cubit.
9. **Asalariado form3.** Prellenar profesión, ocupación y trabajo con `resolverTrabajoPrellenado`, incluido el `where` de Departamento, Municipio y Aldea, y el total de ingresos del salario.
10. **Asalariado form4.** Prellenar estado civil, personas a cargo y cónyuge.
11. **Asalariado form8.** Prellenar CIIU 1/2/3 y sus descripciones desde `personaNaturalTrabajo`.
12. **Docs.** En `CLAUDE.md`, apartado "HN: autocompletado V2": cambiar la línea "Not prefilled yet (SPEC 15)" por lo que prellena esta spec y dejar como no prellenado familiar cercano, trabajo y profesión del cónyuge, PEPS/APNFD y Ubicación. Agregar `specs/15-autocompletado-v2-hn-negocio-trabajo-conyuge.md` a la línea de specs.

## Acceptance criteria

- [ ] `flutter analyze` no reporta issues nuevos en los archivos creados o modificados.
- [ ] `flutter test` pasa, incluidos los tests de los 4 resolvers nuevos.
- [ ] Con una cédula de ahorros con negocio, form3 de nueva menor muestra nombre, departamento, municipio y aldea (con su nombre), caserío, dirección, barrio, años de operación, condición del negocio (con su nombre), teléfono y puesto de la respuesta.
- [ ] Con esa cédula, form4 de nueva menor muestra profesión, ocupación y estado civil con su nombre, ingresos netos y años de experiencia.
- [ ] Con estado civil `CAS` o `UNI`, form4 de nueva menor muestra nombres, apellidos, nacionalidad, tipo y número de documento y descripción de actividad del cónyuge; "¿El cónyuge trabaja?" queda vacío.
- [ ] Con estado civil distinto de `UNI`/`CAS`, ningún dato del cónyuge se prellena.
- [ ] Con esa cédula, form8 de nueva menor muestra las actividades CNBS que existen en el catálogo local con su descripción, y la pregunta APNFD aparece si el item del catálogo es APNFD.
- [ ] Con una cédula de ahorros con trabajo, form3 de asalariado muestra profesión, ocupación, cargo, nombre del trabajo, país, departamento, municipio, aldea, caserío, dirección, barrio, teléfono, tiempo de laborar y salario neto.
- [ ] Con esa cédula, el total de ingresos del asalariado incluye el salario prellenado sin que el asesor toque el campo.
- [ ] Con esa cédula, form4 de asalariado muestra estado civil, personas a cargo y, con `UNI`/`CAS`, nombre completo, tipo y número de documento, nacionalidad y teléfono del cónyuge.
- [ ] Con esa cédula, form8 de asalariado muestra las actividades CIIU que existen en el catálogo local con su descripción.
- [ ] Con `personaNaturalTrabajo: {}`, form3 y form8 de asalariado solo prellenan profesión y ocupación.
- [ ] Sin `personaNaturalNegocio`, form3 y form8 de nueva menor quedan como hoy.
- [ ] Una cédula sin `ahorro` (StbCliente, Personas o nueva) deja form3, form4 y form8 de ambos flujos como hoy.
- [ ] Un código que no está en su catálogo local deja el campo vacío y el form no deja avanzar si es obligatorio.
- [ ] Al enviar la solicitud, el body lleva los códigos prellenados (profesión, ocupación, estado civil, condición del negocio, tipo de documento, nacionalidad, ubicaciones, actividades económicas), no los nombres.
- [ ] Todo campo prellenado se puede editar.
- [ ] Familiar cercano (asalariado form6), PEPS (form5) y el trabajo del cónyuge no cambian respecto a hoy.
- [ ] Ninguna pantalla de Nicaragua o Costa Rica cambia.
- [ ] Verificación manual en QA HN: una cédula de ahorros con negocio en nueva menor, una con trabajo en asalariado y una sin `ahorro` en cada flujo.

## Decisions

- **Sí:** número 15, el que SPEC 14 reservó. Lo eligió el usuario. Coincide con las referencias de SPEC 14 y `CLAUDE.md`.
- **No:** número 19. Lo descartó el usuario.
- **Sí:** incluir actividad económica (form8) desde `ActividadEconomica1-3` del negocio/trabajo. Lo eligió el usuario, aunque SPEC 14 no la listaba.
- **No:** prellenar familiar cercano desde la referencia personal. Lo eligió el usuario: una referencia (ej. `AMIGO`) no es un familiar cercano.
- **No:** prellenar "¿El cónyuge trabaja?" ni los datos de su trabajo. Lo eligió el usuario: `lugarTrabajoConyugue` (ej. `AMA DE CASA`) no dice si trabaja.
- **No:** inferir "Sí" cuando `lugarTrabajoConyugue` no está vacío. Lo descartó el usuario.
- **Sí:** ingresos netos y años de experiencia de nueva menor form4 desde el negocio. Lo eligió el usuario.
- **Sí:** mapeo completo del negocio, incluida la condición del negocio desde `direccionNegocio.TipoPropiedad` (`TIPOVIVIENDA`). Lo eligió el usuario.
- **Sí:** mapeo completo del trabajo, incluido el salario y la dirección. Lo eligió el usuario.
- **Sí:** el cónyuge solo se prellena si el estado civil prellenado es `UNI` o `CAS`. Lo eligió el usuario. Evita guardar en el cubit datos de una sección oculta.
- **No:** prellenar el cónyuge siempre que venga `conyugue`. Lo descartó el usuario.
- **Sí:** nueva menor solo lee el negocio y asalariado solo el trabajo. Cada flujo pide uno de los dos; mezclarlos llenaría campos con datos de otra fuente de ingreso.
- **Sí:** `IngresoNeto` redondeado a entero. Los campos no aceptan decimales.
- **Sí:** años y personas a cargo `> 99` no se prellenan. Los campos limitan a 2 dígitos y cortar el número daría un dato falso.
- **Sí:** resolvers puros con tests, como en SPEC 14. Las páginas solo escriben en el cubit lo que el resolver devuelve.
- **No:** prellenar APNFD ni PEPS desde `cliente`/`personaNatural`. No se pidió y son declaraciones del cliente que el asesor debe preguntar.

## Risks

| Riesgo | Mitigación |
| --- | --- |
| Los códigos de ahorros (`COMERCIANTE`, `CAS`, `PROPIA`, `47110`) no coinciden con los catálogos de solicitudes. | El campo queda vacío y el asesor lo elige. Los tests cubren el código desconocido. |
| `direccionNegocio` / `direccionTrabajo` llegan vacías o con otra forma (el ejemplo del backend solo dice "mismo formato que direccionCasa"). | Parser tolerante de SPEC 14: un objeto vacío queda `null` y la ubicación no se prellena. |
| Prellenar el estado civil muestra la sección del cónyuge con campos obligatorios vacíos (ej. trabaja). | Es el comportamiento de hoy al elegir `CAS`; el asesor los completa. |
| El total de ingresos del asalariado no suma el salario prellenado. | El paso 9 escribe `salarioNetoMensual` y `totalIngresoMes` igual que el `onChange`; hay un criterio de aceptación. |
| Form8 calcula APNFD con `setState` local; un prellenado solo en el cubit no mostraría la pregunta. | El paso 8 y el 11 fijan también `actividadEconomicaN` e `isApnfdN` en el `initState`. |
| El catálogo CNBS local no está sincronizado. | Las actividades quedan vacías; el resto del prellenado sigue. |
| Los dropdowns solo leen `selectedItem` en `initState`. | Los valores se calculan en el `initState` de cada página, antes del primer build. |

## What is **not** in this spec

- Familiar cercano.
- "¿El cónyuge trabaja?", trabajo y profesión del cónyuge.
- Sector económico, celular y horarios del negocio; trabajo anterior y otros ingresos del asalariado.
- APNFD y PEPS.
- Represtamo, fiadores, formularios offline y de actualizar solicitud.
- Nicaragua y Costa Rica.

Cada uno, si llega, va en su propia spec.
