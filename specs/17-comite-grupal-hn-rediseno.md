# SPEC 17 — Comité grupal HN: rediseño v2 y pantalla de aprobación

> **Status:** Implemented
> **Depends on:** SPEC 16
> **Date:** 2026-12-21
> **Objective:** Migrar la pantalla del grupo y la del integrante del comité grupal HN al sistema visual v2, y reemplazar el recibo de aprobación por una pantalla de envío propia del grupal con progreso, éxito y error.

## Por qué existe esta spec

SPEC 16 corrige la lógica del comité grupal. Esta spec cambia solo cómo se ve, sobre ese flujo ya corregido. Hoy el comité grupal usa el sistema visual viejo: `SliverAppBar` con `ComiteGrupalHeaderBackground`, un `CustomExpandable` para la configuración compartida, `ComiteGrupalUserCardWidget`, un carrusel de `StatusItemCard` de 180 px de alto y un formulario largo con `_FormCard`. Al aprobar, muestra `context.showLoading`, luego `ComiteApprovedSuccessTransactionCard` (compartido con el comité individual) o un `CustomAlertDialog` de error.

## Scope

**In:**

- Pantalla del grupo (`V2ComiteGrupalScreenHn`): `ScreenHeaderWidget`, resumen del grupo, configuración compartida y lista de integrantes con `RedesignColors` y widgets de `v2_redesign/`, más una barra inferior fija con el progreso "X de N verificados" y el botón de aprobar.
- Pantalla del integrante (`V2ComiteGrupalIntegranteData` + `IntegranteDataForm`): `ScreenHeaderWidget`, fila compacta de chips de integrantes con su estado, formulario por secciones con `SectionBlockWidget` y botón fijo "Verificar integrante". Sin pasos.
- Pantalla nueva `ComiteGrupalAprobacionScreen`: `SendingProgressView` mientras aprueba, `SendingStatusView` de éxito (con confeti) o de error con "Reintentar" y "Volver".
- Quitar los widgets viejos del grupal que queden sin uso.

**Out of scope (para futuras specs):**

- `V2ServiciosComiteGrupalScreen` (pantalla de servicios). No la eligió el usuario.
- Cambiar `SearchDropdownWidget` por `SearchDropdownV2` en integrante y configuración compartida. Lo descartó el usuario.
- Formulario multipaso para el integrante.
- `ComiteApprovedSuccessTransactionCard` del comité individual: no cambia.
- Landscape.
- Cualquier cambio de lógica fuera de lo que define SPEC 16.

## Data model

Esta spec no introduce estructuras de datos ni endpoints. Reutiliza los cubits y el state de SPEC 16 (`totalVerificados`, `todosVerificados`, `estaVerificado`, `hayCambiosSinGuardar`).

Pantalla nueva:

```dart
// lib/src/presentation/screens/cartera/comite/hn/comite_grupal_aprobacion_screen.dart
class ComiteGrupalAprobacionScreen extends StatelessWidget {
  final int grupoID;
  final String nombreGrupo;
  // Recibe V2ComiteSolicitudesGrupalesCubit con BlocProvider.value.
  // En initState (o al crear) llama a aprobarActasGrupal(grupoID: grupoID).
  // Devuelve true con pop cuando el asesor toca "Listo" tras el éxito.
}
```

Mapeo de estados de `V2ComiteSolicitudesGrupalesCubit.state.status`:

| status | Vista |
| --- | --- |
| `inProgress` | `SendingProgressView`: "Aprobando actas del grupo", "Enviando N integrantes de <grupo>". Sin back. |
| `done` | `SendingStatusView` con `artTint: RedesignColors.greenTint` (confeti): título "Grupo aprobado", `label` "Monto total aprobado", `value` suma de `modificaActa.monto` con formato de moneda, `message` con `successMsg` y los nombres de los responsables. Acción "Listo". |
| `error` | `SendingStatusView` de error: `errorDetail` con `errorMsg`. Acciones "Reintentar" (vuelve a llamar a `aprobarActasGrupal`) y "Volver" (pop `false`). Los verificados se conservan. |

## Implementation plan

1. **Pantalla de aprobación.** Crear `ComiteGrupalAprobacionScreen` con el mapeo de arriba y los assets Lottie que ya usan las pantallas de envío migradas (`ImageAsset.nuevaMenorUploading` para el progreso). Bloquear back durante `inProgress`. En la pantalla del grupo, "Aprobar" hace push de esta pantalla. Si vuelve `true`, limpia `groupMembers` y cierra el comité hacia las opciones del grupo. Quitar el `showLoading`, el `pushTransparentRoute` del recibo y el `CustomAlertDialog` de `_ApprovedActasGrupal`. Quitar el `onOk` de `ComiteApprovedSuccessTransactionCard` que agregó SPEC 16, porque queda sin uso. Verificar en QA HN éxito, error (sin conexión a mitad) y reintento.
2. **Pantalla del grupo: estructura.** Reemplazar el `SliverAppBar` por `ScreenHeaderWidget` (título "Comité grupal", subtítulo con el nombre del grupo, `ConnectionPillWidget` por defecto) sobre fondo `RedesignColors.background`. Agregar un `SectionBlockWidget` "Grupo" con `InfoRowWidget` para los datos que hoy muestra `ComiteGrupalHeaderContent`, más integrantes y monto total.
3. **Pantalla del grupo: configuración compartida.** Mostrar un `SectionBlockWidget` "Configuración compartida" con el resumen en `InfoRowWidget` (producto, tipo de crédito, plazo, fecha de primer pago) y un botón "Editar" que despliega el formulario actual en el mismo bloque, restilizado con `RedesignColors`, con los mismos `SearchDropdownWidget`. Con `hayCambiosSinGuardar`, mostrar un `CardTagWidget` ámbar "Cambios sin guardar". Los estados de carga y error usan `ModernLoadingWidget` y `OnErrorWidget` como hoy.
4. **Pantalla del grupo: integrantes.** Reemplazar `ComiteGrupalUserCardWidget` por tarjetas con `RedesignColors.surface` y borde `RedesignColors.border`: nombre, número de solicitud, monto y `CardTagWidget` "Verificado" (verde) o "Pendiente" (ámbar). La lista va bajo un título "Integrantes (X de N verificados)".
5. **Pantalla del grupo: barra inferior.** Barra fija con "X de N verificados", una barra de progreso con `RedesignColors.green` y el botón "Aprobar actas de grupo", habilitado según la regla de SPEC 16. Se respeta el `padding.bottom` del sistema.
6. **Pantalla del integrante: cabecera y chips.** Reemplazar el `AppBar` y el carrusel de `StatusItemCard` por `ScreenHeaderWidget` (título con el nombre, subtítulo "Solicitud <número>") y una fila horizontal de chips compactos (nombre corto y punto verde o ámbar según `estaVerificado`), con el seleccionado resaltado. Los chips quedan deshabilitados durante el cálculo, como en SPEC 16.
7. **Pantalla del integrante: formulario.** Reemplazar `_FormCard` por `SectionBlockWidget` en este orden: "Configuración" (switch de configuración compartida), "Datos del crédito", "Parámetros de pago", "Monto y actividad" y "Opciones" (al vencimiento, cuota nivelada). Mismos campos, validaciones y orden de hoy. "Verificar integrante" pasa a un botón fijo abajo, con el estado "Verificando...".
8. **Limpieza.** Borrar `comite_grupal_header_background.dart` y `comite_grupal_user_card_widget.dart`, que solo usa el comité grupal. Borrar `StatusItemCard` y `CustomExpandable` si `grep` confirma que no les queda uso.
9. **Docs.** Agregar el comité grupal HN a la lista de pantallas migradas de "UI redesign (2026)" en `CLAUDE.md`, incluida `ComiteGrupalAprobacionScreen`.

## Acceptance criteria

- [X] `flutter analyze` no reporta issues nuevos en los archivos creados o modificados.
- [X] `flutter test` pasa, incluidos los tests de SPEC 16.
- [X] La pantalla del grupo y la del integrante no usan `AppColors` en los archivos migrados.
- [X] La pantalla del grupo muestra `ScreenHeaderWidget` con el pill de conexión, el resumen del grupo, la configuración compartida, la lista de integrantes con su tag y la barra inferior con "X de N verificados".
- [X] Editar la configuración compartida sin guardar muestra el tag "Cambios sin guardar".
- [X] La pantalla del integrante muestra los chips con su estado, las cinco secciones en orden y el botón fijo "Verificar integrante".
- [X] Todos los campos del formulario del integrante siguen presentes, con las mismas validaciones.
- [X] Al aprobar, se ve `SendingProgressView` y back no hace nada mientras dura.
- [X] En éxito, se ve "Grupo aprobado" con confeti, el monto total y los responsables. "Listo" vuelve a las opciones del grupo.
- [X] En error, se ve el mensaje del backend. "Reintentar" vuelve a aprobar y "Volver" regresa al comité con los verificados intactos.
- [X] El comité individual HN sigue mostrando `ComiteApprovedSuccessTransactionCard` y su "OK" va a Home.
- [X] `V2ServiciosComiteGrupalScreen` no cambia.
- [X] Ninguna pantalla de Nicaragua o Costa Rica cambia.
- [X] Verificación manual en QA HN: recorrido completo de un grupo de al menos 3 integrantes, con aprobación exitosa y con un error forzado.

## Decisions

- **Sí:** spec separada del flujo (SPEC 16). Lo eligió el usuario.
- **Sí:** pantalla del grupo, integrante y recibo. Lo eligió el usuario.
- **No:** pantalla de servicios. No la eligió el usuario.
- **Sí:** recibo nuevo solo para el grupal. Lo eligió el usuario. El individual no cambia.
- **No:** rediseñar el recibo compartido.
- **Sí:** formulario del integrante por secciones con chips compactos y botón fijo. Lo eligió el usuario.
- **No:** multipaso con `FormStepHeaderWidget`, ni solo cambio de colores. Los descartó el usuario.
- **No:** `SearchDropdownV2`. Lo descartó el usuario. Además, varios de esos catálogos (fuentes de financiamiento, tipos de crédito) vienen del backend, y `SearchDropdownV2` solo lee catálogos locales.
- **Sí:** error de aprobación con `SendingStatusView`, "Reintentar" y "Volver". Lo eligió el usuario.
- **Sí:** tras el éxito, volver a las opciones del grupo. Lo eligió el usuario (SPEC 16).
- **Sí:** responsables dentro del `message` de `SendingStatusView`. El widget no tiene un espacio para una lista y no se cambia su API para esto.
- **Sí:** la pantalla de aprobación llama a `aprobarActasGrupal` al abrirse. Así la pantalla de progreso es la única que muestra el envío.

## Risks

| Riesgo | Mitigación |
| --- | --- |
| El formulario del integrante tiene unas 800 líneas, y reestructurarlo puede romper validaciones o el armado de `ComiteGroupMember`. | Solo se cambia el contenedor visual de cada campo. `_handleSubmission` y los validadores no se tocan. Los tests de SPEC 16 cubren la lógica de verificados. |
| Una lista larga de responsables vuelve ilegible el `message`. | Se muestran los nombres separados por coma. Si en QA se ve mal, se ajusta en esta spec. |
| Borrar `StatusItemCard` o `CustomExpandable` rompe otra pantalla. | Solo se borran si `grep` no encuentra otro uso (paso 8). |
| El botón fijo tapa el último campo del formulario con el teclado abierto. | Padding inferior igual a la altura del botón más `viewInsets.bottom`. |

## What is **not** in this spec

- Lógica del flujo (SPEC 16).
- Pantalla de servicios.
- `SearchDropdownV2`.
- Recibo del comité individual.
- Landscape, NI y CR.
