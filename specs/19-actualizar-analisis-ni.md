# SPEC 19 — Actualizar análisis NI (online)

> **Status:** Implemented
> **Depends on:** SPEC 08
> **Date:** 2026-12-29
> **Objective:** Permitir que en Nicaragua el asesor modifique un análisis que ya envió al backend (nueva menor/mayor a mil, represtamo menor/mayor a mil, asalariado), usando los endpoints `PATCH` que ya existen en `ni-mobile-app`.

## Por qué existe esta spec

Hoy la app NI solo **crea** análisis (`POST`, ver `lib/src/domain/repository/analisis/ni/endpoint/analisis_forms_endpoint_ni.dart`). Si el asesor se equivoca, no puede corregir desde la app.

El backend NI (`ni-micredito_workspace/apps/ni-mobile-app`, rama `main`) ya expone los `PATCH` de actualización y un `GET` para leer el análisis guardado.

**El flujo es el mismo que en Honduras; lo que cambia son los endpoints.** NI tiene sus propios endpoints, repositorio, cubits y pantallas bajo `ni/`. Honduras no se toca.

## Flujo (igual que HN)

Referencia HN, solo de lectura: `select_type_analisis_modal_sheet_widget.dart:141-203`, `ActualizarAnalisisHnInterceptor` y `ActualizarAnalisisNuevaMenorMilScreen` (`screens/cartera/analisis_solicitudes/hn/actualizar_analisis/actualizar_analisis_hn_screen.dart`), `ActualizarAnalisisAsalariadoHnScreen`, `GetAnalisisMenorMilDataCubit`, `ActualizarAnalisisMenorMilCubit`, `ActualizarAnalisisAsalariadoHnCubit` y los forms de `widgets/analisis_solicitudes/hn/actualizar_analisis/`.

1. **Sheet** (`select_type_analisis_modal_sheet_ni_widget.dart`): "Registrar Análisis" sigue visible. Si `analisis/checks` dice que el análisis ya existe, al tocarlo muestra el diálogo "el análisis ya figura como registrado" y no abre nada. Debajo, solo cuando existe, aparece la tarjeta "Modificar Análisis" (icono `Icons.edit`).
2. **Interceptor** (`ActualizarAnalisisNiInterceptor`): un `switch` sobre `AnalisisSolicitudesInterceptorType` que abre la pantalla de actualizar de cada tipo. En HN, represtamo y mayor a mil son placeholders (`Text('... en proceso')`). En NI se implementan los 5 tipos: nueva menor a mil, nueva mayor a mil, represtamo menor a mil, represtamo mayor a mil y asalariado. NI no tiene grupal.
3. **Pantalla por tipo**: provee dos cubits con `MultiBlocProvider`:
   - uno de lectura (`GET data-by-number`) que arranca la carga al crearse;
   - uno de actualización (`PATCH`) que recibe los datos con `cargarDatosIniciales(state, numeroSolicitud: ...)` cuando el de lectura termina.

   Mientras carga muestra `LoadingWidget`. Si hay error, `OnErrorWidget` con reintentar. Cuando está lista, muestra la tarjeta de la solicitud deshabilitada (la de NI, `AnalisisCreditCard`) y un `PageView` con `NeverScrollableScrollPhysics` con los pasos del formulario.
4. **Último paso**: el botón "Actualizar Análisis" llama al `PATCH`. Muestra los mensajes de éxito y error con los diálogos de siempre. Al terminar con éxito vuelve a la lista y la refresca.

## Contrato del backend NI

Todas las rutas llevan el prefijo `cartera/` (decorador `CarteraController`), header `Authorization: Bearer <jwt>` y responden `genericResponseDTO`.

`UsuarioModificacion` y `MaquinaModificacion` los inyecta el backend (`AddUserDataInterceptor` + `AddUserIpInterceptor` a nivel de controller). **La app no los envía.**

### Leer el análisis guardado (prellenar el formulario)

| Método | Ruta | Query |
|---|---|---|
| `GET` | `/cartera/solicitudes/general/analisis/data-by-number` | `database`, `NumeroSolicitud`, `TipoSolicitud` (`NUEVAMENOR`, `REPRESTAMO`, `ASALARIADO`; el backend convierte `ASALARIADO` a `ASAL`) |

- Responde `{ data: ... }`. El backend decide solo si es menor o mayor a mil según el monto de la solicitud, así que la forma de `data` depende del tipo + monto.
- Es la misma ruta que ya usa HN en `GetAnalisisDataEndpoint` (`analisis_endpoint_hn.dart:606`), pero no se reusa ni se modifica esa clase: se crea un endpoint NI propio (`GetAnalisisDataNiEndpoint`) en `analisis_forms_endpoint_ni.dart`.
- `data` trae los `ID` de las filas hijas (inventario, ventas, compras, activos, etc.). **Hay que conservarlos**: los `PATCH` los exigen.

### Actualizar

| Tipo | Método | Ruta | DTO backend |
|---|---|---|---|
| Nueva menor, menor a mil | `PATCH` | `/cartera/analisis/nueva-menor/menor-mil` | `UpdateAnalisisSolicitudNuevaDTO` |
| Nueva menor, mayor a mil | `PATCH` | `/cartera/analisis/nueva-menor/mayor-mil` | `UpdateAnalisisNuevaMenorMayorMilDTO` |
| Represtamo, menor a mil | `PATCH` | `/cartera/analisis/represtamo/menor-mil` | `UpdateAnalisisRerpestamoDTO` |
| Represtamo, mayor a mil | `PATCH` | `/cartera/analisis/represtamo/mayor-mil` | `UpdateAnalisisReprestamoMayorMilDTO` |
| Asalariado | `PATCH` | `/cartera/analisis/asalariado` | `UpdateAnalysisSolicitudAsalariadoDTO` |

Rutas de apoyo que ya existen y no cambian:

- `GET /cartera/solicitudes/general/analisis/checks`: sirve para saber si la solicitud ya tiene análisis, y así decidir si se muestra "Modificar Análisis" y si "Registrar" queda bloqueado.

### Diferencias entre el body del POST y el del PATCH

Los schemas están en `ni-micredito_workspace/packages/NI-Queries/src/Services/AnalisisSolicitud/`. Leer el `update.schema.ts` de cada uno antes de armar el body.

- **Asalariado** (`Asalariado/ScrAnalisisAsalariado/Schema/update.schema.ts`): mismo body que el POST, sin `UsuarioCreacion`/`MaquinaCreacion`. Mantiene las validaciones de cálculo (`calcAsalariadoValidations`).
- **Nueva menor, menor a mil** (`NuevaMenor/ScrAnalisisSolicitudNueva/Schema/update.schema.ts`): schema propio, no derivado del POST. Requiere `database` y `NumeroSolicitud`. El inventario va en **`InventarioTB`** (no `Inventario`), y cada fila lleva `ID` (el schema acepta `ID >= 0`; confirmar con backend si `0` significa fila nueva).
- **Represtamo, menor a mil** (`Represtamo/ScrAnalisisSolicitudReprestamo/Schema/update.schema.ts`): POST sin `Inventario` + **`InventarioTB`** con `ID` por fila.
- **Nueva menor, mayor a mil** (`NuevaMenor/ScrAnalisisSolicitudNuevaMayorMil/Schemas/update.schema.ts`): schema propio con `database` y `NumeroSolicitud`. Los ciclos cambian de forma:
  - `CicloVentaMensual` = `{ TotalVentasDiaria, cicloVentas[12], IDs: { ventaID, valorizacionID } }`
  - `CicloVentaDiaria` = `{ TotalVentasDiaria, cicloVentas[7], IDs: { ventaID, valorizacionID } }`
  - `CicloDeComprasSemanales` = `{ TotalComprasMensualSemanal, cicloCompra[4], IDs: { compraID, valorizacionID } }`
  - Arrays opcionales con `ID` por fila: `NivelProduccion`, `ComprasProveedorArticulo`, `CostoDePersonal`, `IngresosFamilaresFueraNegocio`, `OtrosCreditos`, `Inventario`, `Pasivos`, `Activos`.
- **Represtamo, mayor a mil** (`Represtamo/ScrAnalisisReprestamoMayorMil/Schema/update.schema.ts`): POST + los mismos ciclos con `IDs` que mayor a mil, y arrays `NivelProduccion`, `CuentasPorCobrar`, `ComprasProveedorArticulo`, `Inventario`, `Activos` con `ID`.

Los campos de `_camposEliminadosNi` (`Salud`, `PermisoOperacion*`, `*Referencia3`, etc.) tampoco se aceptan en el PATCH. Hay que aplicarles `_sinCamposEliminados` igual que en los POST.

## Scope

**In:**

- Nuevos endpoints en `analisis_forms_endpoint_ni.dart`, uno por fila de la tabla "Actualizar", todos con `Method.patch`. Por ejemplo `ActualizarAnalisisNuevaMayorMilNiEndpoint`, `ActualizarAnalisisMenorMilNuevaNiEndpoint`, `ActualizarAnalisisMenorMilReprestamoNiEndpoint`, `ActualizarAnalisisReprestamoNiEndpoint`, y `ActualizarAnalisisAsalariadoNiEndpoint`.
- Los métodos correspondientes en el repositorio NI de análisis.
- Un `GET` para prellenar el formulario (`GetAnalisisDataNiEndpoint`, propio de NI) y modelos de respuesta NI que conserven los `ID`.
- Por tipo, un cubit de lectura y uno de actualización, con el mismo estado y los mismos métodos que sus pares HN (`Status.inProgress/done/error`, `cargarDatosIniciales`), en `bloc/analisis/ni/`.
- `ActualizarAnalisisNiInterceptor` y una pantalla de actualizar por tipo, en `screens/cartera/analisis_solicitudes/ni/actualizar_analisis/`. Los pasos del formulario van en `widgets/analisis_solicitudes/ni/actualizar_analisis/`. Se arman siguiendo el flujo HN descrito arriba, pero con los campos del análisis NI (los de los formularios de creación NI, sin `_camposEliminadosNi`).
- La tarjeta "Modificar Análisis" y el bloqueo de "Registrar Análisis" en `select_type_analisis_modal_sheet_ni_widget.dart`, como en el sheet HN.

**Out of scope:**

- Offline: actualizar requiere conexión. Con número provisional (`numeroSolicitud < 0`, SPEC 08) la opción no aparece.
- Plan de inversión: queda fuera por ahora. El backend ya tiene `PATCH /cartera/analisis-plan-inversion/actualizar` (`UpdateInvestmentPlanDTO`, una fila por request con `ID`, y `Total` debe ser igual a `Cantidad * PrecioUnitario`), pero HN no tiene un flujo que copiar. Va en otra spec.
- Fiadores: el backend NI no tiene endpoint para editar fiador (solo `PATCH /cartera/analisis-fiador/subir-firma`).
- Honduras: no se toca ningún archivo de HN (endpoints, repositorios, modelos, cubits ni pantallas, incluidos `hn/` y lo compartido que solo usa HN). El flujo HN sirve solo de referencia. Si algo de HN parece reutilizable, se copia a `ni/`.
- Costa Rica: comparte el código `ni/`, así que todo lo nuevo va detrás de `Flavor.nicaragua` (`global<FlavorCubit>()`).
- Solicitudes: el backend NI solo tiene update de solicitud para asalariado (`POST /cartera/solicitud-asalariado/update`). Va en otra spec.
- Análisis ya cerrado (`PATCH .../analisis/cerrar`): ver Decisions.

## Decisions

- **Sí:** el flujo es el de HN (sheet, interceptor, pantalla por tipo, cubit de lectura y de actualización). Los endpoints, el repositorio, los modelos, los cubits y las pantallas son propios de NI.
- **No:** actualizar el plan de inversión en esta spec. Queda para otra.
- **Sí:** cubits y páginas de actualizar copiados completos del flujo NI de creación, como hizo HN. No heredan de los cubits de creación ni los modifican. Se copia el cálculo de totales, sin el autoguardado local.
- **No:** referencia 3, permiso de operación ni salud. En NI no existen: el backend solo tiene las referencias 1 y 2, y los formularios NI no muestran esos campos.
- **Sí:** una fila nueva va con `ID: 0` (confirmado en el backend: el upsert inserta con `0` y actualiza en otro caso).
- **No:** eliminar filas que ya existen en el backend. El `PATCH` no borra las filas que no recibe, así que las filas guardadas solo se pueden editar. Las filas agregadas en la misma edición sí se pueden quitar antes de enviar.
- **No:** reusar `GetAnalisisDataEndpoint` de HN. Aunque la ruta y los query params coinciden, tocar HN queda fuera de alcance; NI tiene su propio endpoint.
- **Sí:** el tipo menor/mayor a mil lo decide el monto de la solicitud, igual que al crear (`getTipoSolicitud`, umbral 1000). Si el monto cambió y cruzó 1000 después de crear el análisis, el `GET` devolverá la otra forma. En ese caso, mostrar un error en vez de mezclar los formularios.
- **Sí:** no enviar `UsuarioModificacion`/`MaquinaModificacion`, porque los pone el backend.
- **Pendiente de confirmar con backend:** si se puede actualizar un análisis ya cerrado. Mientras tanto, ocultar "Modificar Análisis" cuando el análisis esté cerrado.

## Implementation plan

Cada paso deja la app compilando. HN no se toca en ningún paso.

1. **Modelos de lectura.** En `datasource/analisis/ni/actualizar/`, crear un modelo de respuesta por forma del `GET data-by-number`: menor a mil (nueva y represtamo), nueva mayor a mil, represtamo mayor a mil y asalariado. Tienen que conservar el `ID` de cada fila hija y los `IDs` de los ciclos (`ventaID`, `compraID`, `valorizacionID`), y tolerar `null`, listas vacías y números como string. Antes de escribirlos, confirmar la forma real de `data` con una llamada en QA NI por tipo. Tests en `test/datasource/analisis/ni/actualizar/`.
2. **Bodies del PATCH.** Un request por tipo, con la forma de cada `update.schema.ts` (ver "Diferencias entre el body del POST y el del PATCH"):
   - menor a mil: `InventarioTB` con `ID`;
   - mayor a mil: ciclos con `IDs` y arrays con `ID`;
   - asalariado: igual que el POST, sin auditoría.

   A todos se les aplica `_sinCamposEliminados`, y ninguno lleva `UsuarioModificacion`/`MaquinaModificacion`. Tests de `toJson` por tipo.
3. **Endpoints.** En `analisis_forms_endpoint_ni.dart`, agregar `GetAnalisisDataNiEndpoint` (`GET`) y los 5 `PATCH` de análisis. No reusar `UpdateAnalisisGetNuevaMenorByNumeroSolicitud` (`analisis_endpoint.dart`), que apunta a la ruta legacy `/analisis_solicitud/update-analisis-solicitud-menor-a-mil`.
4. **Repositorio.** En `AnalisisFormsRepositoryNi` (interfaz e `Impl`), agregar `getAnalisisData(numeroSolicitud, tipoSolicitud)` y un `actualizarAnalisis...` por tipo. Éxito: `200` (o lo que el backend devuelva realmente). Cualquier otra respuesta lanza `AppException` con el mensaje del backend.
5. **Cubits.** En `bloc/analisis/ni/`, crear por tipo un cubit de lectura (`GetAnalisis...NiCubit`) y uno de actualización (`ActualizarAnalisis...NiCubit`), con la misma forma que sus pares HN: `Status.inProgress/done/error`, `errorMsg`, `cargarDatosIniciales(state, numeroSolicitud: ...)`, `onFieldChanged` y `enviar`. Si el `GET` devuelve la forma del otro rango de monto (cruzó 1000), el cubit de lectura emite un error claro en vez de cargar (ver Decisions). Tests de `cargarDatosIniciales` (los `ID` se conservan) y del body que arma `enviar`.
6. **Pasos del formulario.** En `widgets/analisis_solicitudes/ni/actualizar_analisis/<tipo>/`, crear las páginas de actualizar con los mismos campos y el mismo orden que las de creación NI. Leen y escriben en el cubit de actualización:
   - menor a mil (nueva y represtamo): como `AnalisisMenorMilForm1Ni`…`Form5Ni`;
   - nueva mayor a mil: como las 9 páginas de `AnalisisSolicitudNuevaMayorAMilNi`;
   - represtamo mayor a mil: como las 7 de `AnalisisReprestamoNiForm`;
   - asalariado: como las 4 de `AnalisisAsalariadoNiForm`.

   En las listas (inventario, activos, etc.), una fila nueva va con `ID: 0` y una existente conserva su `ID`. Las filas que ya existen no muestran "Eliminar" (ver Decisions). El botón del último paso dice "Actualizar Análisis".
7. **Pantallas e interceptor.** En `screens/cartera/analisis_solicitudes/ni/actualizar_analisis/`, crear una pantalla por tipo (`MultiBlocProvider` con los dos cubits, `LoadingWidget`, `OnErrorWidget` con reintentar, tarjeta de la solicitud deshabilitada y `PageView` con `NeverScrollableScrollPhysics`) y `ActualizarAnalisisNiInterceptor`, con el mismo `switch` que `AnalisisSolicitudesInterceptor`: represtamo menor a mil usa la pantalla de menor a mil, y grupal no aplica.
8. **Sheet.** En `select_type_analisis_modal_sheet_ni_widget.dart`, agregar debajo de "Registrar Análisis" la tarjeta "Modificar Análisis" (`Icons.edit`). Se muestra solo si se cumple todo esto: `Flavor.nicaragua`, con conexión, `numeroSolicitud >= 0`, `state.tieneAnalisis` y el análisis no está cerrado. "Registrar Análisis" ya muestra el diálogo de ya registrado; verificar que no cambie.
9. **Envío.** Al tocar "Actualizar Análisis": loading y luego diálogo de éxito o error con los componentes actuales. Con éxito, volver a la lista de análisis y refrescarla. Con error, quedarse en el formulario sin perder los datos.
10. **Docs.** Agregar a `CLAUDE.md` un apartado "NI análisis: actualizar análisis", con el flujo, los endpoints propios, el guard de flavor, conexión y número provisional, y que HN no se tocó. Actualizar `references/app-modules-reference.md` si cambia la disponibilidad del módulo.

## Acceptance criteria

- [X] `flutter analyze` no reporta issues nuevos.
- [X] En NI, una solicitud con análisis enviado muestra "Modificar Análisis", y "Registrar Análisis" muestra el diálogo de ya registrado.
- [X] El formulario abre prellenado con los datos del `GET data-by-number`, en los 5 tipos.
- [X] Al enviar, se llama al `PATCH` correcto (verificar en `BitacoraService`) con los `ID` de las filas hijas, y el backend responde OK.
- [X] En mayor a mil, los ciclos van con `IDs` (`ventaID`, `compraID`, `valorizacionID`).
- [X] En menor a mil, el inventario va como `InventarioTB` con `ID` por fila.
- [X] Sin conexión o con número provisional no aparece "Modificar Análisis".
- [X] El diff no modifica ningún archivo de HN.
- [X] En Honduras y Costa Rica no cambia nada.
- [X] Verificación manual en QA NI con cada tipo.
