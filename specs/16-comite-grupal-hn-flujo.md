# SPEC 16 — Comité grupal HN: flujo de verificación y aprobación

> **Status:** Implemented
> **Depends on:** —
> **Date:** 2026-12-21
> **Objective:** Corregir los bugs del comité grupal de Honduras y endurecer su flujo para que un grupo solo se apruebe con todos sus integrantes verificados con los datos correctos, sin cambiar endpoints.

## Por qué existe esta spec

El comité grupal HN (`V2ComiteGrupalScreenHn`, abierto desde las opciones del grupo en `crear_grupo_credito_grupal_screen.dart` con el permiso `aprobarComiteGrupal`) funciona así hoy:

1. Carga las actas del grupo (`GET /cartera/comite/actas-comite-grupal`) y la configuración compartida (`GET /cartera/comite/acta-grupal/configuracion`).
2. El asesor abre cada integrante (`V2ComiteGrupalIntegranteData` + `IntegranteDataForm`), toca "Verificar integrante", que calcula los datos (`V2ComiteCalculoDatosGrupalCubit`) y abre los servicios (`V2ServiciosComiteGrupalScreen`, que los crea en el backend).
3. El integrante queda en `V2ComiteSolicitudesGrupalesCubit.state.groupMembers`, que vive solo en memoria.
4. "Aprobar Actas de grupo" manda todos los `groupMembers` a `PATCH /cartera/comite/aprobar/v2`.

Una revisión de QA (agente jarvis, 2026-12-21) encontró dinero en juego:

- Las tasas corriente y moratoria y el seguro memorial se truncan a entero (`.toInt()` en `comite_grupal_integrante_data_form.dart:696-700`, campos `int` en `comite__approved_grupal_schema.dart`). Una tasa de 28.5 % se aprueba como 28 %. El flujo individual ya manda `double`.
- Re-verificar un integrante crea los servicios otra vez en el backend y después `addMemberToGroup` lo rechaza por "ya está en la lista": el acta queda con los datos viejos y los servicios con los nuevos.
- El grupo se puede aprobar con un solo integrante verificado.
- Después de aprobar, el "OK" del recibo hace `context.push('/')` y deja el comité debajo con el botón activo: se puede aprobar dos veces.
- Los servicios se cargan con el plazo compartido (`state.plazo`) y se crean con `data.plazoSolicitud`.
- La configuración compartida editada se usa sin guardar, y los verificados antes de un cambio conservan los datos viejos.
- `calcularDatos` usa siempre la configuración compartida, aunque el integrante tenga configuración individual.
- Mientras corre un cálculo (tiene 2 s de demora) se puede cambiar de integrante en el carrusel, y el resultado de A cae en el formulario de B.
- Un error al cargar el integrante muestra solo `Text('Error')`.
- Salir de la pantalla pierde todas las verificaciones sin avisar.

El backend acepta decimales en las tasas de `/cartera/comite/aprobar/v2` (confirmado por el usuario). El rediseño visual va en SPEC 17, sobre este flujo ya corregido.

## Scope

**In:**

- Tasas corriente y moratoria y seguro memorial mensual como decimales en el body de aprobación.
- Re-verificar un integrante reemplaza su entrada en `groupMembers`. El chequeo de "ya existe" se quita y el cubit deja de mostrar diálogos.
- "Aprobar Actas de grupo" solo habilitado con todos los integrantes verificados, con el texto "X de N verificados".
- Tras aprobar con éxito, "OK" cierra el recibo y la pantalla del comité, y vuelve a las opciones del grupo. `groupMembers` se limpia.
- Un solo plazo para cargar y crear servicios: el compartido si el integrante usa la configuración compartida, el individual si no.
- `calcularDatos` usa producto, plazo, moneda, forma de pago y fecha de primer pago individuales cuando `usaConfiguracionCompartida` es `false`.
- Configuración compartida con cambios sin guardar: "Verificar integrante" bloqueado con aviso. Al guardarla con éxito, se quitan los verificados que usan la configuración compartida y se avisa cuántos.
- Carrusel de integrantes deshabilitado mientras el cálculo está en curso. Las respuestas de carga y de cálculo de un integrante que ya no es el actual se descartan.
- Error al cargar un integrante: `OnErrorWidget` con el mensaje del backend y "Reintentar".
- Confirmación al salir del comité si hay verificados sin aprobar.
- Tests unitarios de la lógica de verificados y del `toJson` de las tasas.

**Out of scope (para futuras specs):**

- Rediseño visual de la pantalla del grupo, del integrante y del recibo (SPEC 17).
- Guardar los verificados en ObjectBox o en el backend. Se eligió confirmar al salir.
- `isClosed` después de cada `await` en los cubits de comité.
- Verificar un integrante cuyo producto no tiene servicios (hoy el botón queda deshabilitado), y el `Expanded` dentro de `SizedBox` de `v2_servicios_comite_grupal_screen.dart`.
- `Text('Error')` de la pantalla de servicios.
- `int.parse(item.numero)` repetido y `Numero` como int en el JSON.
- Comité individual HN y comité NI/CR.

## Data model

No hay entidades ni endpoints nuevos. Cambian tres modelos existentes.

```dart
// lib/src/datasource/comite/comite__approved_grupal_schema.dart
class GrupalModificaActa {
  // antes: int
  final num tasaInteresCorriente;
  final num tasaInteresMoratorio;
  final num seguroMemorialMensual;
  // resto igual
}
```

```dart
// v2_comite_solicitudes_grupales_cubit.dart
// Reemplaza addMemberToGroup(BuildContext, ...). Sin diálogos ni BuildContext.
/// Agrega o reemplaza por numeroSolicitud. Devuelve true si reemplazó.
bool upsertMember(ComiteGroupMember member);

/// Quita los que usan la configuración compartida. Devuelve cuántos quitó.
int quitarVerificadosCompartidos();

void limpiarVerificados();

// V2ComiteSolicitudesGrupalesState
bool estaVerificado(int numeroSolicitud);
int get totalVerificados; // groupMembers.length
bool todosVerificados(int totalIntegrantes); // totalIntegrantes > 0 && cada uno verificado
```

```dart
// V2ComiteConfigurationGrupalState
final bool hayCambiosSinGuardar; // default false
// onFieldChanged lo pone en true; getConfigurationGrupal y
// crearConfigurationGrupal (done) lo ponen en false.
```

```dart
// V2ComiteCalculoDatosGrupalState
final int numeroSolicitud; // del cálculo en curso; el listener del form
// ignora un done/error cuyo numeroSolicitud no es el del form.
```

```dart
// ComiteSolicitudCubit (lo comparte el comité individual)
// Guarda el último numeroSolicitud pedido y descarta la respuesta
// de un pedido anterior. Sin cambio de comportamiento con un solo pedido.
```

`ComiteApprovedSuccessTransactionCard` recibe un `VoidCallback? onOk` opcional. Sin él hace `context.push('/')` como hoy (comité individual). El comité grupal lo pasa.

## Implementation plan

1. **Tasas decimales.** Pasar los tres campos de `GrupalModificaActa` a `num` y quitar los `.toInt()` de `_handleSubmission`. Test en `test/datasource/comite/comite_approved_grupal_schema_test.dart`: `toJson` conserva `28.5`, `36.75` y `45.75`. Verificar con `flutter test`.
2. **Lógica de verificados.** En `V2ComiteSolicitudesGrupalesCubit`, reemplazar `addMemberToGroup` por `upsertMember`, y agregar `quitarVerificadosCompartidos` y `limpiarVerificados`. Agregar `estaVerificado`, `totalVerificados` y `todosVerificados` al state. Tests en `test/presentation/bloc/comite/v2_comite_solicitudes_grupales/`: agregar, reemplazar sin duplicar, quitar compartidos (y conservar individuales), `todosVerificados` con 0, parcial y completo.
3. **Re-verificar.** En `_handleSubmission`, llamar a `upsertMember` después de que los servicios vuelvan `true`. El snackbar dice "Acta verificada" o "Acta actualizada" según el retorno. Verificar en QA HN: verificar, cambiar el monto y verificar de nuevo deja una sola entrada con el monto nuevo.
4. **Plazo y configuración individual.** Calcular un plazo efectivo (compartido o `plazoMeses`) y usarlo en `getComiteServicios` y en `plazoCredito` de `V2ServiciosComiteGrupalScreen`. En "Verificar integrante", pasar a `calcularDatos` los valores individuales cuando `usaConfiguracionCompartida` es `false`.
5. **Configuración sin guardar.** Agregar `hayCambiosSinGuardar` al state de configuración. "Verificar integrante" muestra el snackbar de advertencia "Guarda la configuración compartida antes de verificar" y no sigue si es `true`. Tras guardar con éxito, la pantalla del grupo llama a `quitarVerificadosCompartidos` y, si quitó alguno, muestra "Se quitaron N verificaciones. Vuelve a verificar esos integrantes."
6. **Carrera en el carrusel.** Deshabilitar las tarjetas del carrusel mientras `V2ComiteCalculoDatosGrupalCubit` está en `inProgress`. Agregar `numeroSolicitud` al state del cálculo y filtrarlo en el listener del form. Hacer que `ComiteSolicitudCubit` descarte respuestas de pedidos anteriores.
7. **Error del integrante.** Reemplazar `Text('Error')` en `v2_comite_grupal_integrante_data.dart` por `OnErrorWidget` con `state.errorMsg` y "Reintentar" que vuelve a pedir el integrante actual.
8. **Aprobar solo con todos.** El botón de aprobar se muestra siempre que haya actas. Está deshabilitado hasta `todosVerificados(actas.length)` y su texto es "Aprobar actas (X de N verificados)" o "Aprobar actas de grupo" cuando están todos.
9. **Después de aprobar.** Agregar `onOk` a `ComiteApprovedSuccessTransactionCard`. El comité grupal pasa uno que limpia `groupMembers`, cierra el recibo y cierra la pantalla del comité. Verificar en QA HN que el comité individual sigue yendo a Home.
10. **Confirmar al salir.** Abrir `V2ComiteGrupalScreenHn` con `Navigator.push(MaterialPageRoute)` en lugar de `pushTransparentRoute`, para que el gesto de descartar no salte la confirmación. Envolver la pantalla en `PopScope` (`canPop: totalVerificados == 0`). Al intentar salir con verificados, mostrar "¿Salir del comité? Perderás N verificaciones sin aprobar." con "Salir" y "Quedarme".
11. **Docs.** Agregar a `CLAUDE.md` un apartado "HN: comité grupal" con el flujo, la regla de todos verificados, el reemplazo al re-verificar, la regla de configuración sin guardar y la confirmación al salir.

## Acceptance criteria

- [X] `flutter analyze` no reporta issues nuevos en los archivos creados o modificados.
- [X] `flutter test` pasa, incluidos los tests nuevos de verificados y de `toJson`.
- [X] Con una tasa corriente de 28.5, `BitacoraService` registra `TasaInteresCorriente: 28.5` en `PATCH /cartera/comite/aprobar/v2`. Lo mismo para la moratoria y el seguro memorial.
- [X] Verificar dos veces el mismo integrante deja una sola entrada en `groupMembers`, con los datos de la segunda verificación, y no muestra "ya está en la lista".
- [X] Con 3 integrantes y 2 verificados, el botón dice "Aprobar actas (2 de 3 verificados)" y está deshabilitado.
- [X] Con los 3 verificados, el botón se habilita y el body lleva los 3 integrantes.
- [X] Tras aprobar con éxito, "OK" vuelve a las opciones del grupo, no a Home, y el comité no queda en la pila.
- [X] En el comité individual HN, el "OK" del recibo sigue yendo a Home.
- [X] El pedido de servicios y la creación de servicios de un integrante usan el mismo plazo.
- [X] Un integrante con `usaConfiguracionCompartida = false` calcula datos con su producto, plazo, moneda, forma de pago y fecha de primer pago.
- [X] Editar la configuración compartida sin guardar bloquea "Verificar integrante" con el aviso.
- [X] Guardar la configuración compartida quita los verificados con configuración compartida, conserva los individuales y avisa cuántos quitó.
- [X] Durante "Verificando..." las tarjetas del carrusel no responden.
- [X] Cambiar rápido entre dos integrantes muestra los datos del último seleccionado.
- [X] Un error al cargar un integrante muestra el mensaje del backend y "Reintentar" funciona.
- [X] Con verificados sin aprobar, back del header y back del sistema piden confirmación. "Quedarme" conserva los verificados. Sin verificados, sale sin preguntar.
- [X] Ninguna pantalla de Nicaragua o Costa Rica cambia.
- [X] Verificación manual en QA HN: grupo de al menos 3 integrantes, uno con configuración individual, con re-verificación y aprobación completa.

## Decisions

- **Sí:** partir en dos specs: esta (bugs y flujo) y SPEC 17 (rediseño v2 y recibo nuevo). Lo eligió el usuario. Rediseño y bugs juntos tocaban más de tres áreas.
- **Sí:** numerar 16 y 17. Lo eligió el usuario. SPEC 15 está reservada para la segunda parte del autocompletado V2 HN (SPEC 14).
- **Sí:** solo app, mismos endpoints y bodies salvo el tipo de las tasas. Lo eligió el usuario.
- **Sí:** tasas y seguro memorial como decimales. El usuario confirmó que el backend los acepta.
- **Sí:** solo Honduras. El comité grupal solo existe en HN.
- **Sí:** aprobar solo con todos verificados. Lo eligió el usuario.
- **No:** aprobación parcial con confirmación, ni dejarlo como hoy. Los descartó el usuario.
- **Sí:** re-verificar reemplaza al integrante. Lo eligió el usuario. Los servicios se vuelven a crear con los datos nuevos.
- **No:** acción explícita "Quitar de verificados", ni bloquear la re-verificación.
- **Sí:** confirmar al salir. Lo eligió el usuario.
- **No:** borrador de verificados en ObjectBox. Lo descartó el usuario.
- **Sí:** bloquear verificar con la configuración sin guardar e invalidar los verificados compartidos al guardar. Lo eligió el usuario.
- **Sí:** plazo efectivo = compartido o individual según `usaConfiguracionCompartida`. Es el plazo con el que se aprueba el acta (`GrupalModificaActa.plazo`).
- **Sí:** tras aprobar, volver a las opciones del grupo. Lo eligió el usuario.
- **Sí:** `onOk` opcional en el recibo compartido. Corrige la doble aprobación sin tocar el comité individual. SPEC 17 reemplaza el recibo del grupal.
- **Sí:** abrir el comité con `MaterialPageRoute`. El gesto de `dismissible_page` cerraría la pantalla sin pasar por `PopScope`.
- **Sí:** el cubit de verificados deja de recibir `BuildContext` y de mostrar diálogos. Así se puede testear.
- **Sí:** de los hallazgos de jarvis entran la carrera del carrusel, la doble aprobación, el plazo y el cálculo con configuración individual. Lo eligió el usuario. Los demás quedan en Out of scope.

## Risks

| Riesgo | Mitigación |
| --- | --- |
| Re-verificar crea servicios otra vez en el backend; si la creación no reemplaza los anteriores, quedan duplicados. | Confirmar con backend antes del paso 3 que crear servicios de un acta reemplaza los existentes. Si no, se anota y se resuelve en el backend. |
| Invalidar verificados al guardar la configuración deja servicios ya creados con datos viejos. | Mismo caso que re-verificar: al volver a verificar se crean con los datos nuevos. |
| El descarte de respuestas viejas en `ComiteSolicitudCubit` afecta al comité individual. | Con un solo pedido no cambia nada. Se verifica el comité individual en QA HN. |
| Cambiar `pushTransparentRoute` por `MaterialPageRoute` cambia la transición de entrada. | Es solo la animación; el rediseño de SPEC 17 la asume. |
| Un grupo con un integrante que no se puede verificar (producto sin servicios) ya no se puede aprobar. | Hoy tampoco se verifica ese integrante. Queda en Out of scope; si aparece en QA, se prioriza. |

## What is **not** in this spec

- Rediseño visual y recibo nuevo (SPEC 17).
- Persistir verificados.
- Productos sin servicios, `isClosed` en cubits, error de la pantalla de servicios, `int.parse` de `Numero`.
- Comité individual, NI y CR.
