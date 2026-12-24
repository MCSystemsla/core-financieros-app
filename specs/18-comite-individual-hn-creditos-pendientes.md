# SPEC 18 — Comité individual HN: créditos pendientes a cancelar

> **Status:** Implemented
> **Depends on:** SPEC 16
> **Date:** 2026-12-21
> **Objective:** Agregar al comité individual de Honduras un paso donde el aprobador elige los créditos vigentes del cliente que se cancelan con el nuevo crédito (retanqueo), los registra en el backend y resta su total del monto aprobado.

## Por qué existe esta spec

En el sistema de escritorio, la aprobación en comité tiene la pestaña "Otros" con "Créditos pendientes": el aprobador ve los créditos vigentes del cliente en todas las sucursales, marca los que se cancelan con el nuevo crédito y el total se descuenta del monto aprobado. La app no tiene ese paso, así que un retanqueo no se puede aprobar desde el móvil.

El flujo actual del comité individual HN es:

1. `ComiteScreenHn` lista las actas (`ComiteOnSolicitudData`, que ya trae `cedula`).
2. `ComiteFormScreen` → `ComiteGeneralForm` (general, parámetros, datos del crédito). "Agregar Servicios" valida y abre `ComiteServiciosActaWidget` con `pushTransparentRoute`.
3. `ComiteServiciosActaWidget` pide y crea los servicios con `montoCredito`, y abre `ComiteResumeReceiptAprobacionWidget`.
4. El resumen abre `ComiteSendingAprobacionWidget`, que manda `PATCH /cartera/comite/aprobar/v2`.

Esta spec mete un paso nuevo entre 2 y 3.

## Scope

**In:**

- Endpoint `GET /credito/obtener-pendientes?cedula=...` y su modelo de respuesta.
- Endpoint `POST /credito/upsert-credito-cancelar` y su modelo de request/respuesta.
- Pantalla nueva `ComiteCreditosPendientesScreen`, con el estilo actual del comité individual (AppBar, `CustomElevatedButton`, `OnErrorWidget`), no el rediseño v2.
- "Agregar Servicios" abre primero la pantalla de créditos pendientes. Si el cliente no tiene créditos, la pantalla se reemplaza sola por la de servicios.
- Lista con checkbox por crédito: sucursal, número de crédito, capital, intereses, mora, seguro y total a cancelar. Selección inicial = `SeleccionadoParaCancelar`. Total de los seleccionados al pie.
- "Guardar y continuar" manda al upsert solo los créditos cuya selección cambió: marcados con `Activo: true`, desmarcados con `Activo: false`. Sin cambios, no llama al upsert.
- El total de los créditos seleccionados se guarda en `ComiteAprobacionState`. Los servicios se siguen pidiendo y creando con el monto del acta, sin restar.
- "Guardar y continuar" queda deshabilitado, con aviso, si el total seleccionado es mayor o igual que el monto del acta.
- Body de aprobación: `Monto` = monto − pendientes (+ servicios si `ComisionFinanciada`), `MontoSinComision` = monto − pendientes.
- Resumen: línea "Créditos a cancelar (N)" con el total, mostrado como resta.
- Errores del GET y del upsert: mensaje del backend y "Reintentar", sin avanzar a servicios.
- Tests unitarios de parseo, `toJson`, cálculo de cambios y total.

**Out of scope (para futuras specs):**

- Switch "Financiar créditos pendientes" del escritorio. Seleccionar ya implica descontar.
- Comité grupal HN (`V2ComiteGrupalScreenHn`) y comité NI/CR.
- Rediseño v2 del comité individual.
- Cambiar `isMenorMil`: sigue usando el monto original del acta.
- Revertir en el backend los créditos registrados si el aprobador cancela o rechaza el acta después.
- Usuario y máquina reales en los campos de auditoría del upsert.

## Data model

```dart
// lib/src/datasource/comite/comite_creditos_pendientes_response.dart
class CreditoPendienteHn {
  final String sucursal;          // Sucursal
  final String sucursalSiglas;    // SucursalSiglas
  final String nombreBaseDatos;   // NombreBaseDatos
  final String numeroCredito;     // NumeroCredito
  final double totalCapital;      // TotalCapital (string en el JSON)
  final double totalIntereses;    // TotalIntereses
  final double totalMora;         // TotalMora
  final double totalSeguro;       // TotalSeguro
  final double totalCancelar;     // TotalCancelar
  final bool seleccionadoParaCancelar; // SeleccionadoParaCancelar
}

class ComiteCreditosPendientesResponse {
  final List<CreditoPendienteHn> data; // data null o ausente = []
}
```

Los montos llegan como string (`"15230.50"`). Se parsean con `double.tryParse(...) ?? 0`. También se acepta un número.

```dart
// lib/src/datasource/comite/comite_credito_cancelar_request.dart
class CreditoCancelarRequest {
  final int numeroSolicitud;     // NumeroSolicitud
  final String numeroCredito;    // NumeroCredito
  final String sucursalSiglas;   // SucursalSiglas
  final String nombreBaseDatos;  // NombreBaseDatos
  final bool activo;             // Activo
  // UsuarioCreacion, MaquinaCreacion, UsuarioModificacion,
  // MaquinaModificacion: siempre '' en toJson.
  // database: LocalStorage().database en toJson.
}
```

El body del upsert es `List<CreditoCancelarRequest>.map(toJson)`, con al menos un elemento. La respuesta es exitosa con status 200 o 201 (el backend responde 201) y `ok: true`. Cualquier otro caso es error con el `message` del backend.

```dart
// lib/src/presentation/bloc/comite/comite_creditos_pendientes/
class ComiteCreditosPendientesState {
  final Status status;          // carga del GET
  final Status statusGuardar;   // upsert
  final String errorMsg;
  final List<CreditoPendienteHn> creditos;
  final Set<String> seleccionados; // numeroCredito
  double get totalSeleccionado;    // suma de totalCancelar de seleccionados
  int get cantidadSeleccionados;
  /// totalSeleccionado >= montoActa: bloquea "Guardar y continuar".
  bool superaMonto(double montoActa);
  /// Créditos cuya selección difiere de seleccionadoParaCancelar.
  List<CreditoPendienteHn> get cambios;
}

class ComiteCreditosPendientesCubit {
  Future<void> cargar({required String cedula});
  void alternar(String numeroCredito);
  /// Sin cambios: done sin llamar al backend.
  Future<void> guardar({required int numeroSolicitud});
}
```

```dart
// ComiteAprobacionState (campos nuevos)
final double totalCreditosPendientes;     // default 0
final int cantidadCreditosPendientes;     // default 0
```

`ComiteFormScreen` y `ComiteGeneralForm` reciben `cedula` (`ComiteOnSolicitudData.cedula`).

Endpoints nuevos en `comite_endpoint_hn.dart`: `ObtenerCreditosPendientesHnEndpoint` (`GET /credito/obtener-pendientes`, query `cedula`) y `UpsertCreditoCancelarHnEndpoint` (`POST /credito/upsert-credito-cancelar`). Métodos nuevos en `ComiteRepositoryHn`: `obtenerCreditosPendientes({required String cedula})` y `upsertCreditosCancelar({required List<CreditoCancelarRequest> data})`.

## Implementation plan

1. **Modelos.** Crear `comite_creditos_pendientes_response.dart` y `comite_credito_cancelar_request.dart`. Tests en `test/datasource/comite/`: montos string y numéricos, `data` null, `toJson` con `Activo`, auditoría vacía y `database`.
2. **Endpoints y repositorio.** Agregar los dos endpoints a `comite_endpoint_hn.dart` y los dos métodos a `ComiteRepositoryHn` (interfaz e `Impl`). El upsert lanza `AppException` si el status no es 200 ni 201 o `ok` no es `true`.
3. **Cubit.** Crear `ComiteCreditosPendientesCubit` y su state. Tests en `test/presentation/bloc/comite/comite_creditos_pendientes/`: selección inicial desde `SeleccionadoParaCancelar`, `alternar`, `totalSeleccionado`, `cambios` (marcar, desmarcar uno ya registrado, sin cambios) y `superaMonto` (menor, igual y mayor).
4. **Estado de aprobación.** Agregar `totalCreditosPendientes` y `cantidadCreditosPendientes` a `ComiteAprobacionState` (`copyWith` incluido). Sin cambio de comportamiento todavía.
5. **Pasar la cédula.** `ComiteScreenHn` pasa `data[index].cedula` a `ComiteFormScreen`, que la pasa a `ComiteGeneralForm`.
6. **Pantalla.** Crear `screens/cartera/comite/hn/form/comite_creditos_pendientes_screen.dart`, que provee su `ComiteCreditosPendientesCubit` y llama a `cargar`. Recibe el monto del acta (`ComiteAprobacionState.monto`). Estados: cargando (`SkeletonCard`), error (`OnErrorWidget` + "Reintentar"), lista con checkbox y total al pie, botón "Guardar y continuar" ("Guardando..." deshabilitado durante el upsert). Con `superaMonto`, el botón queda deshabilitado y se muestra "El total a cancelar no puede ser mayor o igual que el monto aprobado." Error del upsert: diálogo con el mensaje, la selección se conserva y el botón vuelve a habilitarse.
7. **Abrir servicios desde un solo lugar.** Extraer de `_onAgregarServiciosPressed` la apertura de `ComiteServiciosActaWidget` a una función reutilizable, sin cambiar sus valores: `montoCredito` y `montoSinComision` siguen siendo `state.monto`.
8. **Conectar el paso.** "Agregar Servicios" valida y abre `ComiteCreditosPendientesScreen`. Con `creditos` vacío, la pantalla guarda 0 en `ComiteAprobacionState` y se reemplaza por servicios. Tras guardar, guarda total y cantidad en `ComiteAprobacionState` y se reemplaza por servicios, así el back desde servicios vuelve al formulario general.
9. **Resumen y envío.** En `ComiteResumeReceiptAprobacionWidget`, `_montoFinal` = monto − pendientes (+ servicios si `comisionFinanciada`), y `montoSinComision` = monto − pendientes en `ComiteSendingAprobacionWidget`. La tarjeta muestra el monto del acta como "Monto solicitado" (ver Decisions). `TransactionReviewCard` recibe `totalCreditosPendientes` y `cantidadCreditosPendientes` opcionales (default 0) y muestra "Créditos a cancelar (N)" con el total en negativo solo si es mayor que 0.
10. **Docs.** Agregar a `CLAUDE.md` un apartado "HN: comité individual, créditos pendientes" con el paso nuevo, la resta en el body de aprobación, los servicios sobre el monto del acta, el tope, la regla del upsert por cambios y que `isMenorMil` no cambia.

## Acceptance criteria

- [X] `flutter analyze` no reporta issues nuevos en los archivos creados o modificados.
- [X] `flutter test` pasa, incluidos los tests nuevos de modelos y del cubit.
- [X] "Agregar Servicios" llama a `GET /credito/obtener-pendientes` con la cédula del acta (visible en `BitacoraService`).
- [X] Con `data: []`, se abre directo la pantalla de servicios, sin mostrar la de créditos pendientes, y el monto de servicios es el del acta.
- [X] Con créditos, la lista muestra sucursal, número, capital, intereses, mora, seguro y total a cancelar, y los que vienen con `SeleccionadoParaCancelar: true` aparecen marcados.
- [X] El total al pie es la suma de `TotalCancelar` de los marcados y cambia al marcar o desmarcar.
- [X] Marcar un crédito no registrado y guardar manda un elemento con `Activo: true`, `database` = `LocalStorage().database` y auditoría vacía.
- [X] Desmarcar un crédito que venía registrado y guardar manda ese crédito con `Activo: false`.
- [X] Guardar sin cambios no llama al upsert y avanza a servicios.
- [X] Un error del GET muestra el mensaje y "Reintentar"; no se puede avanzar a servicios.
- [X] Un error del upsert (status distinto de 200 y 201, u `ok` distinto de `true`) muestra el mensaje, conserva la selección y no avanza.
- [X] Con 15727.80 seleccionados y monto 20000, servicios se piden y se crean con `montoCredito` 20000.
- [X] Con esos valores, `PATCH /cartera/comite/aprobar/v2` lleva `MontoSinComision` 4272.20, y `Monto` 4272.20 + servicios si `ComisionFinanciada` es `true`, o 4272.20 si no.
- [X] Con un total seleccionado mayor o igual que el monto del acta, "Guardar y continuar" está deshabilitado y se muestra el aviso.
- [X] El resumen muestra "Créditos a cancelar (N)" con el total en negativo solo cuando hay créditos seleccionados.
- [X] Back desde servicios vuelve al formulario general del comité, no a la pantalla de créditos pendientes.
- [X] `isMenorMil` se calcula con el monto original del acta.
- [X] El comité grupal HN y las pantallas de NI y CR no cambian.
- [X] Verificación manual en QA HN: un acta de cliente con créditos vigentes, marcar uno, aprobar y ver el crédito registrado en el sistema de escritorio.

## Decisions

- **Sí:** paso nuevo antes de servicios. Lo eligió el usuario. Así el aprobador decide el retanqueo antes de crear servicios y ver el resumen.
- **No:** sección dentro de servicios ni en el resumen. Descartadas por el usuario.
- **Sí:** el upsert se llama al guardar la selección, antes de servicios, como el botón guardar del modal del escritorio. Lo eligió el usuario.
- **Sí:** desmarcar un crédito registrado lo manda con `Activo: false`. Lo eligió el usuario.
- **Sí:** solo se mandan los créditos que cambiaron. El body exige al menos un elemento, y mandar sin cambios no aporta.
- **Sí:** el total se resta del monto aprobado: `Monto` y `MontoSinComision` van con monto − pendientes. Lo eligió el usuario. El crédito nuevo paga los vigentes y el cliente recibe la diferencia.
- **No:** sumar los pendientes al monto. Fue la primera versión de esta spec; el usuario la corrigió.
- **No:** restar solo en pantalla y dejar el body igual. Descartado por el usuario.
- **Sí:** servicios sobre el monto del acta, sin restar. Lo eligió el usuario. Comisión y seguros se cobran sobre el monto aprobado completo.
- **Sí:** bloquear si los pendientes son mayores o iguales que el monto del acta. Lo eligió el usuario. Evita un monto en 0 o negativo.
- **Sí:** sin switch "Financiar créditos pendientes". Lo eligió el usuario. Ninguno marcado = no se resta nada.
- **Sí:** sin créditos, la pantalla se salta. Lo eligió el usuario.
- **Sí:** errores del GET y del upsert bloquean el avance. Lo eligió el usuario. Aprobar sin saber qué créditos se cancelan puede dejar un retanqueo fuera.
- **Sí:** paths `/credito/...` tal cual, sin `/cartera`. Lo eligió el usuario.
- **Sí:** `UsuarioCreacion`, `MaquinaCreacion`, `UsuarioModificacion` y `MaquinaModificacion` vacíos. Lo eligió el usuario. El backend los completa.
- **Sí:** `database` = `LocalStorage().database`, no `NombreBaseDatos` del crédito. Lo eligió el usuario.
- **Sí:** estilo actual del comité individual, no rediseño v2. Lo eligió el usuario para no mezclar estilos dentro del mismo flujo.
- **Sí:** el resumen muestra una línea con el total y la cantidad, no la lista. Lo eligió el usuario.
- **Sí:** `isMenorMil` con el monto original. Lo eligió el usuario. El tipo de solicitud se definió en análisis.
- **Sí:** la cédula sale de `ComiteOnSolicitudData.cedula`. `ComiteSolicitudData` no la trae.
- **Sí:** `Endpoint.bodyList` (`List<dynamic>?`) para mandar el arreglo JSON del upsert. Lo eligió el usuario durante la implementación. `Endpoint.body` solo acepta `Map`; con `bodyList` en null nada cambia para los demás endpoints.
- **No:** envolver la lista en un objeto como `upsert-servicios` (`{ Servicios: [...] }`). El contrato del backend es un arreglo en la raíz.
- **Sí:** en la tarjeta del resumen, "Monto solicitado" muestra el monto del acta y debajo "Créditos a cancelar (N)" en negativo. Lo eligió el usuario durante la implementación, para que el desglose se lea de arriba abajo. El body sí manda `MontoSinComision` = monto − pendientes.
- **Sí:** el neto (monto − pendientes) se redondea a centavos. En `double`, 20000 − 15727.80 da 4272.200000000001.
- **Sí:** `superaMonto` es `false` sin créditos marcados. Un acta con monto 0 no bloquea cuando no se resta nada.

## Risks

| Riesgo | Mitigación |
| --- | --- |
| El aprobador registra créditos para cancelar y después rechaza o abandona el acta; quedan registrados en el backend. | Queda fuera de esta spec. Al volver a abrir el acta, el GET los trae marcados y se pueden desmarcar. Confirmar con backend si el rechazo los limpia. |
| Los servicios se calculan sobre el monto del acta y `Monto` va con la resta; con `ComisionFinanciada`, el monto final mezcla ambas bases. | Es la regla elegida. Se compara con el escritorio en QA HN antes de cerrar la spec. |
| El backend espera otro valor en `Monto` o `MontoSinComision` para un retanqueo. | Se verifica en QA HN contra el escritorio antes de cerrar la spec. |
| `isMenorMil` usa el monto del acta, pero se aprueba un `Monto` menor. | Decisión del usuario: el tipo de solicitud viene de análisis. Si backend lo rechaza, se reabre. |
| Montos como string con formato inesperado (comas). | `double.tryParse ?? 0` y test con los formatos del ejemplo. Si aparece otro formato en QA, se ajusta el parser. |

## What is **not** in this spec

- Switch "Financiar créditos pendientes".
- Comité grupal HN, comité NI y CR.
- Rediseño v2 del comité individual.
- Limpiar créditos registrados al rechazar o abandonar el acta.
- Auditoría con usuario y máquina reales.
