# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project overview

Flutter frontend for **MiCrédito**, a multi-country financial (microcredit) core app built by MCSYSTEM. Same codebase ships as three separate country apps (Honduras, Nicaragua, Costa Rica) plus a QA build, distinguished by `Flavor` (`lib/src/datasource/flavor/flavor.dart`), Android product flavors, and a dedicated `main*.dart` entry point per country.

## Setup

```
dart run tool/build_script.dart
```
Runs `flutter pub get` + `flutter pub run build_runner build` (needed for Isar/ObjectBox generated code).

iOS (Mac only):
```
cd ios && pod cache clean --all && pod repo update && pod install && pod update
```

API keys: copy `api-key.json.tpl` to `api-key.json`, `api-key-local.json`, `api-key-prod.json`, `api-key-hn.json`, `api-key-hn-prod.json` and fill in real values (apiUrl, protocol, Cloudflare access creds, Google Sheets log URLs, Google Places key, reporte-service URL/key). These are `--dart-define-from-file` inputs, read via `String.fromEnvironment(...)` (see `lib/src/api/api_repository.dart`) — never hardcode secrets in Dart source.

## Running / building

Entry points map to countries, each with its own flavor:
- `lib/main.dart` → `Flavor.nicaragua`, Android flavor `micreditoNicaragua`
- `lib/main_hn.dart` → `Flavor.honduras`, Android flavor `micreditoHonduras`
- `lib/main_cr.dart` → `Flavor.costaRica`, Android flavor `micreditoCostaRica`
- `micreditoQA` flavor uses `lib/main.dart`

Run/debug (see `.vscode/launch.json` for the full matrix):
```
flutter run --flavor micreditoHonduras --dart-define-from-file=api-key.json --target=lib/main_hn.dart
```

Release builds (repeat per country, swapping target/flavor/key file), always obfuscated:
```
flutter build apk --flavor micreditoHonduras --dart-define-from-file=api-key.json --target=lib/main_hn.dart --release --obfuscate --split-debug-info=../
flutter build appbundle --flavor micreditoNicaragua --dart-define-from-file=api-key-prod.json --target=lib/main.dart --release --obfuscate --split-debug-info=../
flutter build ipa --flavor micreditoHonduras --dart-define-from-file=api-key.json --target=lib/main_hn.dart --release --obfuscate --split-debug-info=../
```

App version scheme: `X.Y.Z` — X for breaking platform changes, Y for new features/modules, Z for bugfixes/small tweaks. Android flavor blocks in `android/app/build.gradle` carry their own independent `versionName`/`versionCode` per country; `versionCode` always goes up by 1 per release of that flavor.

For releases, use the `release-captain` agent (`.claude/agents/release-captain.md`). It bumps the flavor's version, runs `flutter analyze`, flags block issues (missing `dimension "country"`, `signingConfigs.debug` on a production flavor), and gives you the obfuscated build command. It does not build or commit unless asked.

For QA, use the `jarvis` agent (`.claude/agents/jarvis.md`). It looks for real bugs in a screen, module or branch (async/`mounted`, cubit state, nulls and parsing, decimal amounts, HN/NI/CR divergence, offline sync, auth) and returns a report by severity with `file:line`, repro steps, a proposed fix and a suggested test, plus improvement suggestions. It is read-only.

## Lint / analyze

```
flutter analyze
```
`analysis_options.yaml` extends `flutter_lints` with `prefer_single_quotes: true` and `always_specify_types: false`.

## Tests

```
flutter test
```
Unit tests live under `test/`, mirroring the `lib/src/` path of the code they cover (e.g. `test/config/services/pdf/`). Only pure logic is covered so far. There are no widget or integration tests.

## Architecture

`lib/src/` is layered `api → datasource → domain → presentation`, plus `config` and `utils`:

- **`api/`** — transport layer. `DefaultAPIRepository` (`api_repository.dart`) is the single HTTP client: builds the URL from `apiUrl`/`protocol` dart-defines + an `Endpoint`, attaches Cloudflare Access headers, dispatches by `Method`, handles `TypeBody.formData` (multipart file upload) separately, and on a `401` transparently calls `AuthRepositoryImpl().refreshToken()`, persists the new tokens to `LocalStorage`, and retries once (skipped for `RefreshTokenEndpoint` itself to avoid loops). Every request/response is also mirrored to `BitacoraService`/`ErrorReporter`.
- **`Endpoint`** (`api/endpoint.dart`) is the abstract request descriptor (`path`, `method`, `headers`, `body`, `queryParameters`, `files`). When the backend expects a JSON array at the root, override `bodyList` instead of `body`; when it is not null it is sent in place of `body` (raw requests only). Concrete endpoints live under `domain/repository/<feature>/[hn|ni]/endpoint/` and are one-per-call.
- **`datasource/`** — plain Dart models (request/response DTOs) and local persistence services. Two local DB engines are in play: **Isar** (legacy, e.g. `local_db/image_model.dart`, `solicitudes_pendientes.dart` — generated `.g.dart` files) and **ObjectBox** (newer; `*BoxService` classes such as `ObjectBoxService`, `SolicitudesHnBoxService`, `AnalisisBoxServiceHn`, initialized once via `.init()` and registered as GetIt singletons in `global_locator.dart`). Regenerate bindings with build_runner after touching any `@Entity`/Isar collection.
- **`domain/repository/`** — one repository interface + `*Impl` per feature, calling `APIRepository` under the hood. Where a feature diverges by country it is split into `hn/` and `ni/` subfolders with parallel endpoint sets and sometimes parallel repositories (e.g. `solicitudes_credito/hn` vs `solicitudes_credito/ni`, `analisis/hn` vs `analisis/ni`, `comite/hn` vs `comite/ni`, `supervisiones/hn` vs `supervisiones/ni`). Costa Rica currently reuses the `ni` implementations. When adding a feature that differs per country, follow this same `hn`/`ni` split rather than branching inside one class.
- **`presentation/bloc/`** — `flutter_bloc` Cubits/Blocs, one directory per feature, mirroring the domain repository split (e.g. `bloc/solicitudes-pendientes`, `bloc/comite`, `bloc/analisis`). `FlavorCubit` holds the active `Flavor` and is read via `global<FlavorCubit>()` (not `BlocProvider.of`) in places that branch UI/logic by country — see `SolicitudesByFlavorInterceptor` for the standard pattern: `switch (global<FlavorCubit>().state.flavor) { Flavor.honduras => HnScreen(), _ => NiScreen() }`.
- **`presentation/screens/`** and **`presentation/widgets/`** — screens grouped by feature; shared/reusable UI in `widgets/shared`.
- **`config/`** — cross-cutting concerns: `router/router.dart` (`go_router` route table), `theme/`, `local_storage/` (SharedPreferences wrapper — JWT/refresh token/current user/language live here), `services/` (biometric auth, camera, geolocation, Firebase, bitácora/audit logging, and `pdf/ImagesToPdfService`, which combines local images into one A4 PDF for the expediente digital. It is static and shared by all countries, and throws `ImagesToPdfException`. The PDFs are uploaded with `ExpedienteDigitalRepository` in `domain/repository/expediente_digital/`, which is also shared and does `PUT /cartera/digital-files/upload`; every expediente filename is a value of the `DigitalFilename` enum in that same file, so add new ones there), `helpers/` (formatters, validators, error handling/reporting, sync helpers, kiva-specific logic), `data/` (static data such as the Google Maps custom style).
- **`utils/extensions/`** — most enum-like domain concepts (garantía type, artículo type, form type, role, order type, etc.) are modeled as extensions on `String`/enums rather than standalone classes — check here before adding a new type helper.

### UI redesign (2026)

Two visual systems coexist. The legacy one is `config/theme/app_colors.dart` (`AppColors`) + `app_theme.dart` (`AppTheme.getTheme`, Material 3 seeded from `AppColors.getPrimaryColor()`); the new one is `config/theme/redesign_colors.dart` (`RedesignColors`: `background`, `surface`, `border`, `ink`, `inkMuted`, plus tint/solid pairs like `greenTint`/`green`) together with the shared component set in `presentation/widgets/shared/v2_redesign/`:

- `ScreenHeaderWidget` — standard screen header (back button, big title, subtitle, trailing slot defaulting to `ConnectionPillWidget`).
- `ModuleTileWidget` / `ModuleIconTile` / `ModuleEntryCard` — module list rows and entry cards; `tag` surfaces business rules the advisor must see before tapping (e.g. `'Solo en línea'`).
- `SolicitudEstadoCard` + `CardTagWidget` — credit-request cards for the by-state lists in both countries (HN: assigned, reject, update, supervisiones; NI: asignación, autorización, rechazo, análisis). Replaces `CreditProductDynamicHn` / `CreditProductItemHn` (NI's `CreditProductItem` is already deleted).
- `SolicitudClienteHeader` + `InfoRowWidget` — read-only request/client data (step 1 of the supervisiones forms). Use these instead of `OutlineTextfieldWidget(readOnly: true)`.
- `FormStepHeaderWidget` — header for multi-step forms driven by a `PageController`: current/next step label, "Paso X de N" and a segmented progress bar. `steps` must follow the same order as the `PageView` children. Used by the HN supervisiones forms, offline nueva solicitud, asalariado and nueva menor.
- `SectionBlockWidget`, `HeaderBackButton`, `ConnectionPillWidget` (reads `InternetConnectionCubit`), `SendingStatusView` (Lottie-driven send/progress screens).
- `ErrorStateView` (`error_state_view.dart`) — error state of migrated screens: tinted icon circle, title, short message, the error in a tinted box, green retry button. Same API as `OnErrorWidget` (swap the class name to migrate), plus `sinConexion` (amber cloud-off icon, "Sin conexión a internet") and `titulo`. Like `OnErrorWidget` it is a scroll view that does not expand: wrap it in `Expanded` inside a `Column`. Unmigrated screens keep `OnErrorWidget`.
- `SendingProgressView` — "in progress" state for a send/sync (Lottie in a tinted circle, title, message, indeterminate bar, footer hint). Pair of `SendingStatusView`; use it instead of `DownloadCatalogoLoading` in migrated screens.
- `showRuedaFechaSheet` (`rueda_fecha_sheet.dart`) — the app's date picker: a bottom sheet with day / month / year wheels. It is a drop-in for `showDatePicker` (same `initialDate`/`firstDate`/`lastDate`/`selectableDayPredicate`, returns the date or `null`); every former `showDatePicker` call and `pickDate` now go through it. Only the range and the predicate block a date; the business checks after the pick stay in each form. `tipo: TipoFecha.*` (nacimiento, pasada, futura, desembolso, primerPago with `fechaReferencia`, emision, vencimiento; guessed from the range when null) and `titulo` only change texts and quick chips. Its pure logic is `RuedaFechaLogica` (`config/helpers/rueda_fecha/`). Do not call `showDatePicker` in new code.
- `SearchDropdownV2` — searchable catalog selector, same API as `SearchDropdownWidget` (swap the class name to migrate a field). Label above, filled box, red border + message from `validator`, lock + optional `disabledHintText` when disabled. Opens a bottom sheet (92% of the screen height) with the current option marked and an always-visible search box that ignores accents and case. `permitirQuitar` (off by default) adds "Quitar selección", which calls `onChanged(null)`. Use it only in migrated screens; unmigrated ones keep `SearchDropdownWidget`. Both read the catalog through `itemsDeCatalogo` (`widgets/shared/dropdown/catalogo_items.dart`). The sheet itself is the generic `mostrarSearchDropdownSheet<T>` (returns `SearchDropdownSeleccion<T>?`; `null` = dismissed), also used by the login's sucursal field (`SearchBranchSheetDelegate`) for lists that are not local catalogs.
- `CelebrationBurst` — one-shot confetti burst with a haptic, drawn with a `CustomPainter` (no assets), ignores touches. `SendingStatusView` fires it through `celebrate`; when that is null, it fires on success, which it detects from `artTint == RedesignColors.greenTint`. When system animations are off, it only fires the haptic.

Screens are being migrated incrementally (the `rebranding_ui_app` branch). When redesigning or adding a screen, compose these widgets and take colors from `RedesignColors` instead of `AppColors`; do not restyle screens that have not been migrated yet.

Also migrated: `CameraCaptureScreen` (`screens/camera/`, shared by Kiva fotos, HN imágenes de negocio, otros archivos and the HN signature sheet): full-screen black viewfinder (rounded preview, framing corners, optional rule-of-thirds grid, tap-to-focus, pinch or 1×/2×/4× zoom, flash, animated shutter), then a review mode ("Repetir" / "Usar foto", pinch to zoom) with an automatic light/sharpness check (`CalidadFoto` in `config/services/camera/calidad_foto.dart`, runs in an isolate; its thresholds only suggest retaking, never block). Same API plus optional `titulo` and `instruccion`. It releases the camera on `paused` (not `inactive`, which the permission dialog triggers) and reopens it on `resumed`. `ReporteMoraScreenHn` (Cartera → reportes HN). It allows landscape; in landscape, the header and the actions move to a left side panel. `LoginScreenView` (`widgets/auth/login_screen_view.dart`) also allows it; in landscape it shows logo, greeting and version on the left and the form on the right, and keeps the form state across rotations with a `GlobalKey` on `LoginFormWidget`. `CarteraScreen` (header on a left panel, modules on the right) and the Home (`_HomeContenido` in `home_screen.dart`: `HomeBannerWidget(lateral: true)` on the left, module grid on the right; loading, sync, low-storage and the Kiva alert stay portrait) allow it too. The global portrait lock lives in `App`'s `initState`, not in `build`, so a rebuild does not undo it. Orientation goes through `OrientacionPantalla` (`config/helpers/orientacion/`), never through `SystemChrome` directly: a screen opts in with `PermiteLandscapeMixin`, and opens any non-adapted screen with `OrientacionPantalla.abrirEnPortrait(() => push...)`. Requests live in a stack where the latest active one wins, so the order of `dispose`, `initState` and the push `await` does not matter (e.g. login `pushReplacement('/')` mounts Home before login is disposed).

Also migrated: the biometric unlock after login. `BiometricLockView` (`widgets/shared/biometric/`) is the background of the native prompt while the Home checks (`_isChecking`) and the body of `BiometricNeedAuthScreen` after a failed or cancelled attempt (states: esperando, fallo, éxito, bloqueado with a 30 s countdown, bloqueado permanente, sin seguridad; "No soy yo · Cerrar sesión" with a confirmation sheet). The flow is unchanged: the prompt still fires by itself from Home's `initState`. The phone is asked for ONE method only (`MetodoDesbloqueo`: huella or PIN, from `BiometricAuthService.metodoDisponible`); never offer PIN next to biometrics, not even after a lockout. `BiometricAuthService.authenticate` returns a `ResultadoDesbloqueo` (local_auth error codes mapped in `resultadoParaError`; a phone with no screen lock is caught before the prompt with `isDeviceSupported`, because Android answers `NotAvailable` there, and shows "sin seguridad" with a tappable checklist of the steps to turn the lock on; when the app resumes from Settings, or on "Ya lo activé", `BiometricNeedAuthScreen` checks `BiometricCubit.dispositivoTieneBloqueo`, ticks every step and opens the prompt by itself, or shakes and warns if there is still no lock) and sets the Android prompt texts (`AndroidAuthMessages`). The app only ships on Android; iOS is out of scope.

Also migrated, in every country: the offline "Solicitudes pendientes" lists (`SolicitudesPendientesScreen` NI/CR and `SolicitudesPendientesScreenHN`). Their UX is unchanged: the ‹ › type switcher (`SlidePageviewView`), the "En progreso"/"Finalizados" tabs (`SolicitudesPendientesTabBar`), empty states (`SolicitudesPendientesVacio`, both in `widgets/solicitudes/solicitudes_pendientes/solicitudes_pendientes_rediseno.dart`), and `AdvanceCardState`, which keeps the same data and is still tapped as a whole. It uses `conError` instead of a red `backgroundColor`.

Already migrated in HN análisis: garantías (`garantia_screen.dart`, `crear_garantia_screen.dart`, `tipos_garantia_hn_widget.dart`) and plan de inversión (`plan_inversion_screen.dart`). Also migrated: `KivaFormScreen` (online Kiva list; inline search, one `getItemsRecurrents` query per form type to tag each card "Por llenar"/"Lista para enviar", reloaded when coming back from a form), `OfflineFormKivaScreen` (offline Kiva list, same look; sections "Sin número" and "Descargadas"; both lists share `KivaBusquedaField`, `KivaSolicitudTile`, `KivaListaMensaje` and `KivaSeccionTitulo` from `widgets/forms/kiva_redesign/kiva_lista_widgets.dart`) `KivaHistoryRequestScreen` (sent Kiva history: `SolicitudesUploadedWidget` with search, estado chips, tipo/fecha menu chips and a summary; tapping a card opens a detail bottom sheet whose action — resend form or images — runs after the sheet closes) and `ConfirmationOfflineResponsesScreen` (review/send of local Kiva answers); its 14 forms under `widgets/forms/offline_responses/` use the shared pieces in `offline_responses/shared/kiva_respuestas_offline_widgets.dart` (`KivaRespuestaWidget`, `KivaRespuestasBody`, `KivaEnviarActions`, `mostrarKivaEnviadoDialog`) and track their own load result instead of the global `SolicitudesPendientesLocalDbCubit.status`. The 7 online Kiva form screens (`screens/forms/*_screen.dart`) use `KivaFormScaffold` (`widgets/forms/kiva_redesign/kiva_form_widgets.dart`: `FormStepHeaderWidget` + `PageView`; it owns the `PageController`, and `steps` must match `pagesBuilder`). It also owns leaving the form: header back button, system back and `KivaFormScaffold.salir(context)` (the "Salir" of the fotos page) ask for confirmation once the form has data (past step 1, or `KivaFormScaffold.marcarCambios` after a photo), and are blocked while `KivaFirmaAcciones` reports `enviando` (`marcarEnviando`). Do not wrap the screens in another `PopScope`. Their question pages under `widgets/forms/questionaries/` use `KivaPreguntaCard`, `KivaDropdown` (same API as `JLuxDropdown`; with 2–3 short options it shows tap buttons instead of a dropdown), `KivaFormNavegacion` (same API as `ButtonActionsWidget`) and the restyled `CommentaryWidget`/`DatesWidget`/`MotivoPrestamoWidget`, plus the `FormResponses` summary. The 14 firma pages (`questionaries/*/signatures/` and `migrantes_signature.dart`) use the visual pieces in `kiva_redesign/kiva_firma_widgets.dart` (`KivaFirmaEncabezado`, `KivaFirmaLienzo`, `KivaFirmaAcciones`); their local save stays in each file. "Enviar" goes through `iniciarEnvioKiva` (`kiva_redesign/kiva_envio_widgets.dart`): it blocks an empty signature, opens the confirmation bottom sheet (summary plus a required "Leí y confirmé…" checkbox), runs the page's `guardarEnTelefono`, and pushes `KivaEnvioScreen`. That screen sends the answers (`enviarRespuestas`), then `marcarFormularioEnviado`, then the signature and photos (`uploadUserFiles`, at most 3 attempts). It shows steps, a progress ring, success, per-step errors with retry, and "Guardado en el teléfono" when offline. Pages only pass their cubit, `estadoDe`/`errorDe` and the send method; do not bring back the awesome_dialog popups, `NoInternetPopUpOnKiva` or a listener on `Status.done` in the page. The fotos page (`AddKivaImagesWidget`) is migrated around its photo slots: client/número card (`KivaPreguntaCard`), restyled Kiva text and `KivaFormNavegacion`, no `MiCreditoProgress`. The three `UploadImageWidget` slots are intentionally left as they are (out of scope; also shared by HN imágenes de negocio and the HN signature sheet). Garantías use the feature-specific `GarantiaItemCard` (`widgets/analisis_solicitudes/hn/garantia/garantia_item_card.dart`): a dashed "pending slot" while the garantía has no bien assigned (and is not DPF), and a solid card colored by garantía type once assigned.

### NI solicitud forms: redesign (Nicaragua only)

The NI nueva menor, asalariado and represtamo forms, online and offline (`widgets/solicitudes/ni/nueva_menor/`, `widgets/solicitudes/ni/asalariado/`, `widgets/solicitudes/ni/represtamo/` and their `offline/` folders), use the redesign (cards with a colored icon, label above the field, `SearchDropdownV2`, arrow + green "Siguiente" footer) only with `Flavor.nicaragua`. Costa Rica shares these files and keeps the old look. Every widget in `widgets/solicitudes/ni/rediseno/` checks `usaRedisenoSolicitudNi()` and delegates to the old widget when it is `false`. Each one has the same API as the widget it replaces, so migrating a field means renaming the class:

| Old | NI wrapper |
|---|---|
| `OutlineTextfieldWidget` | `CampoTextoSolicitudNi` |
| `SearchDropdownWidget` | `DropdownSolicitudNi` (→ `SearchDropdownV2`) |
| `CatalogoValorNacionalidad` | `CatalogoPaisSolicitudNi` |
| `CountryInput` | `TelefonoSolicitudNi` |
| `JLuxDropdown` | `ListaSolicitudNi` |
| `SheetSearchDropdown` | `ItemsSolicitudNi` |
| `CatalogoProductoDropdown` | `ProductoSolicitudNi` |
| `CatalogoFrecuenciaPagoDropdown` | `FrecuenciaPagoSolicitudNi` |

`SeccionSolicitudNi` groups fields into a card; in CR it returns the children as they were plus `espacioFinalLegacy`, and the `Gap`s inside it only apply in CR. `NavegacionSolicitudNi` is the footer; in CR it draws the old two buttons. `HistorialCreditosSolicitudNi` is the NI historial step. In the Crédito solicitado step, the redesign drops the cuota popup (`CuotaDataDialog`) and the monto/plazo warning popups: `CuotaEstimadaSolicitudNi` shows the estimated first cuota live (`estimarPrimeraCuota` in `config/helpers/cuota/`, same formula as `CalculoCuotaCubit`), the monto min/max/0 and plazo ≥ frecuencia checks are field validators, and "Siguiente" saves the cuota and moves on. CR keeps the popups. In asalariado that is the last step, so the NI button reads "Enviar solicitud" and sends (or saves locally offline) without the popup. Group titles inside a step use `TituloGrupoSolicitudNi`; the old top-level titles are hidden in NI because the card shows the title. The cédula photo step (`AddCedulaPhotosScreen`) is shared with HN and is not migrated. The document lookup before these forms is redesigned too, also only in NI: `AddUserCedulaScreen` and `ReprestamoAddUserCedulaScreen` return `IngresarClienteNiScreen` / `ReprestamoIngresarClienteNiScreen` (`screens/solicitudes/ni/ingresar_cliente/`) when `usaRedisenoSolicitudNi()`, with the same cubits and navigation. Their awesome_dialog popups become full screens through `mostrarResultadoClienteNi` (`widgets/solicitudes/ni/ingresar_cliente/resultado_cliente_ni_screen.dart`: cliente encontrado, sin conexión, no encontrado), which returns an `AccionResultadoClienteNi`. Document lengths and format hints are in `config/helpers/documento/documento_cliente_ni.dart`. The online send screens of the three forms (`SendingFormWidget`, `AsalariadoSendingForm`, `ReprestamoSendingWidget`) return `EnvioSolicitudNiView` (`rediseno/envio_solicitud_ni.dart`: `SendingProgressView` with the old uploading Lottie, `SendingStatusView` with icons, "Reintentar" / "Regresar al formulario" on error, number + "Ir al inicio" on success) in every flavor, Costa Rica included (no `usaRedisenoSolicitudNi()` guard; the old send screen is gone); the send call and the success listener stay in each widget. Represtamo's containers (`ReprestamoForm`, `ReprestamoOfflineView`) show `FormStepHeaderWidget` (`represtamoNiSteps`) only in NI; CR keeps the `Navbar` and the per-page `MiCreditoProgress`, which is hidden in NI. Its Crédito step is not the last one, so it behaves like nueva menor's; its last step (sector and beneficiario) keeps "Enviar Solicitud" and its send flow.

### Field reminders (login and Home)

- `PrimerIngresoDialog` (`widgets/auth/login/primer_ingreso_dialog.dart`) and the `LoginPrimerIngresoAviso` card (in `login_field_widgets.dart`, where `LoginOfflineTile` would go) remind the advisor to log in with a connection before going to the field. Both show only when `LocalStorage().currentUserName` is empty (never logged in, or after `logout()`, which clears prefs). The dialog opens once per app process, can't be dismissed outside, and enables "Entendido" after 4 s.
- `PendientesTelefonoAviso` (`widgets/home/pendientes_telefono/`) is a Home card, plus a dialog once per app process, listing what is saved on the phone and not sent yet, and where each thing is sent. It is informational (no navigation), only shows with a connection, and refreshes by watching the ObjectBox boxes and the Isar Kiva collection. Counting is `PendientesTelefono.contar` (`config/helpers/pendientes/`). It only counts stores with a reliable "not sent" mark: HN nueva/asalariado with `isDone` and no `numeroSolicitud`, NI/CR solicitudes with `isDone && !hasVerified`, the advisor's fiador pendientes (HN or NI/CR) and plan de inversión drafts (HN/NI) with `numeroSolicitud >= 0`, and signed Kiva forms with `formSended == false` (NI/CR, one per `solicitudId`). Análisis, imágenes, ubicación and HN represtamo have no sent flag and are not counted. The Home "Sincronizar" button only downloads; it sends nothing.
- Análisis offline reminder (HN/NI only, gated by `usaBorradorSinNumero`; `widgets/solicitudes/recordatorio_analisis_offline/`): the "La solicitud se a guardado de manera local" popup of every HN/NI solicitud form gets `descripcion: recordatorioAnalisisOfflineNota()` (`CustomAlertDialog.descripcion`) and an "Ir a análisis" button (`accionSecundaria: accionIrAnalisisOffline(context)`, which does `context.go(rutaAnalisisOffline)`: the go_router child route `/analisis-offline` of `/`, so the stack becomes Home → análisis offline and back never returns to the finished form), telling the advisor the análisis can be filled offline in Cartera → Análisis ("Sin número") and sent later. `RecordatorioAnalisisOfflineCard` is a Home card shown only without a connection when `PendientesTelefono.contarSolicitudes` > 0; tapping it opens the offline análisis list of the country. With a connection `PendientesTelefonoAviso` takes over. HN asalariado offline (`solicitud_asalariado_offline_9.dart`) has no popup on purpose: it always goes to `AsalariadoSendingFormWidget`, whose error view already tells the advisor the solicitud was saved on the device. When a send fails without a connection (`fallaEnvioSinConexion`), the error view of the HN nueva menor/asalariado sending screens and of `EnvioSolicitudNiView` (NI only, not CR) adds the same note (`SendingStatusView.extra`) and `BotonIrAnalisisOffline` (pushes the análisis offline, so back returns to retry); a backend error keeps the old view. The online análisis lists (HN `AnalisisSolicitudesHnScreen`, NI `AnalisisSolicitudesScreen`) do the same on load: when `SolicitudesByEstadoHnCubit`/`SolicitudesByEstadoNiCubit` fails with `state.isNetworkError` (`noConnection`/`timeOutError`) or there is no connection, its error view (`OnErrorWidget` in HN, `ErrorStateView` with `sinConexion` in NI) shows `BotonIrAnalisisOffline` through the optional `extra` slot. HN represtamo's sending screen still uses the unmigrated `OnErrorWidget` and has no note.

### Photo stamp ("Creado desde aplicación móvil")

`SelloFoto` (`config/services/camera/sello_foto.dart`) burns a small, semi-transparent "Creado desde aplicación móvil" pill into the bottom-right corner of a photo, right after it is taken, so the review screen already shows it. Sizes are relative to the photo (height 2.4% of the width, capped at 9% of the height; margin 1.5%). The label is drawn once with Flutter (`TextPainter`, because the bitmap fonts of `image` have no accents) and composited in an isolate; on any failure the photo is kept unstamped. It is applied in `CedulaCaptureScreen` (every cédula photo, all countries) and in `CameraCaptureScreen` only with `sellar: true` (imágenes de negocio and otros archivos). Firmas and Kiva are not stamped. Copies that `CameraService.takeAndsavePhoto` writes to the public `Core_Financiero_App` folder stay unstamped.

The public copy goes to the folder that `CarpetaPublicaFoto` names (`config/services/camera/carpeta_publica_foto.dart`), and `RutaCarpetaPublica` builds the path. `CameraCaptureScreen` requires `carpeta`. The folders are `Kiva/<numero>/` (Kiva photos and signatures, through `KivaFile` too), `Solicitudes/` (cédulas and the HN signature sheet), flat, and `Analisis/` (imágenes de negocio and otros archivos), flat. In `Analisis/` the file name starts with the number (`1234_<ts>.jpg`); a negative provisional number is written `sin-numero-5_<ts>.jpg`.

### Christmas season decorations

`TemporadaNavidena` (`config/helpers/temporada/`) gates everything: `activa()` is true from December 1 to January 6, so the decorations turn off on their own. All countries, no `FlavorCubit` guard, no assets (`CustomPainter`), and nothing shows when system animations are off.

- `NevadaNavidenaWidget` (`widgets/home/navidad/`): ~16 s snowfall over the Home (`Positioned.fill` in `_HomeScreenView`), `IgnorePointer`, once per app process (static flag).
- `TarjetaSaludoFestivoWidget` (same folder): card under `_GreetingsWidget` only on Dec 24–25 (Navidad) and Dec 31–Jan 1 (Año Nuevo). Closing it stores `claveSaludo` (e.g. `navidad-2026`) in `LocalStorage.saludosFestivosCerrados`.
- `LogoNavidenoWidget` (`widgets/auth/navidad/`): login logo with a Santa hat on the tip of the green leaf. The tip is a per-asset fraction in `_puntaHoja`; adjust it if a logo changes.

### HN garantías: decimal amounts

Valor comercial and related currency fields in the HN garantía crear/actualizar forms (vehículo, maquinaria, derecho, DPF, hipotecario under `widgets/analisis_solicitudes/hn/garantia/v2/`) accept decimals: `TextInputType.numberWithOptions(decimal: true)`, `CurrencyInputFormatter()` with no `mantissaLength: 0`, and `toNumericString(value, allowPeriod: true)` when parsing. The response model (`analisis_garantia_obtener_bien_response.dart`) parses these values as `double`, not `int`. Keep this when adding a new garantía form.

### HN/NI análisis: plan de inversión offline

`PlanInversionScreen` keeps an automatic local draft in Honduras and Nicaragua, with or without a connection. Sending is never automatic. NI reuses the same HN cubit, entity and endpoint; only Costa Rica stays in memory.

- The draft is one `AnalisisPlanInversionHnLocalDb` row per `numeroSolicitud` + `LocalStorage().userId` (`datasource/analisis/hn/plan_inversion/local_db/`), registered in `AnalisisBoxServiceHn` (`get`/`save`/`removePlanInversionBorrador`). `itemsJson` holds the articles via `PlanInversion.toLocalJson()` (includes `uuid`); `toJson()`, the backend body, does not send `uuid`.
- `AnalisisPlanInversionHnCubit` loads the draft in `serNumeroSolicitud` and saves it on every create/edit/delete. An empty list deletes the row. A `201` deletes it. A failed send keeps it. `state.fechaBorrador` drives the "Borrador en el teléfono" tag.
- Everything is gated by `AnalisisPlanInversionHnCubit.usaBorrador` (`Flavor.honduras` or `Flavor.nicaragua`). Costa Rica also opens this screen from the NI online sheet and keeps the old in-memory behavior.
- Offline (HN/NI), "Enviar" is disabled and an amber notice is shown. The HN offline sheet (`_SelectTypeAnalisis` in `analisis_solicitudes_hn_offline_screen.dart`) shows "Registrar Plan de inversión" only with `Flavor.honduras`, because Costa Rica opens that screen too. The NI offline sheet (`AnalisisSolicitudesNiOfflineScreen`) always shows it.
- Drafts are not deleted on logout. Closing the análisis still uses `TienePlanInversion` from the backend.

Spec: `specs/04-plan-inversion-hn-offline.md`.

### HN análisis: fiadores offline

HN fiadores (`FiadoresHnScreen` → `FiadoresSearchByDocumentScreen` → `FiadoresHnFormScreen` → `AnalisisFiadoresSendingWidget`) can be captured without a connection and sent by hand later. Sending is never automatic.

- Entry: the HN offline sheet (`_SelectTypeAnalisis` in `analisis_solicitudes_hn_offline_screen.dart`) shows "Registrar Fiadores" only with `Flavor.honduras` (Costa Rica shares that screen) and never for grupal requests, like the online sheet.
- Offline, `FiadoresHnScreen` skips `checkFiadorAval` and hides the "Registrado" tags; `FiadoresSearchByDocumentScreen` skips the backend lookup and calls `AnalisisSearchByDocumentCubit.setUserOffline` (same as `isNewUser`). Cónyuge is blocked if the backend says so (online) or the request already has a local `TFD2` pending.
- On the last step, "Enviar" opens `AnalisisFiadoresSendingWidget(guardarLocal: !isConnected)`. With `guardarLocal`, `AnalisisFiadoresCubit.guardarFiadorLocal` copies the cédula photos and the signature to `getApplicationDocumentsDirectory()/fiadores_hn/<uuid>/` (`cedula_frente.jpg`, `cedula_reverso.jpg`, `firma.png`) and saves an `AnalisisFiadorHnLocalDb` row (`datasource/analisis/hn/fiadores/local_db/`, in `AnalisisBoxServiceHn`). `payloadJson` is `AnalisisFiadoresHn.toJson()`; sending rebuilds it with `AnalisisFiadoresHn.fromJson`. Online sending is unchanged; there is no "save for later" on a network error.
- Rows are scoped to `LocalStorage().userId`, are not deleted on logout, and the same cédula cannot be saved twice for the same request.
- `FiadoresHnPendientesScreen` (`FiadoresHnPendientesCubit`) is reached from the "Pendientes en el teléfono (N)" row of `FiadoresHnScreen` (its count watches the ObjectBox box) or after saving. Sending a pending is three steps: create the fiador if `fiadorId` is empty and store the returned `fiadorId` on the row, send the signature, then upload the cédula PDF with `subirCedulaFiadorHn` (failures there are only reported, as online). Once the signature is sent, `removeFiadorHnPendiente` deletes the row and its folder. If the signature fails, the row keeps its `fiadorId` ("Falta la firma" tag) and the next send starts at the signature, so the fiador is never created twice.
- Closing the análisis ignores local pending fiadores.

Spec: `specs/05-fiadores-hn-offline.md`.

### HN análisis: fiadores registrados

`FiadoresHnScreen` lists, under Cónyuge/Aval/Codeudor, the fiadores the request already has in the backend ("Registrados en el sistema"). It is online only: without a connection or with `numeroSolicitud < 0` the section is hidden and nothing is called.

- `GET /cartera/analisis-fiador/fiador-solicitud` (`GetFiadoresSolicitudHNEndpoint`) returns only fiadores with an active link. Without `Cedula`, `data` is a list (`AnalisisRepositoryHn.getFiadoresSolicitud`); with `Cedula`, it is one object that also has `HistorialCredito` (`getFiadorSolicitudByCedula`).
- `FiadorSolicitudHn` (`datasource/analisis/hn/fiadores/`) wraps `AnalisisFiadoresHn.fromJson`, because the fields use the same names as the create body. It also keeps `IdFiador` and the raw JSON, and reads the `...Nombre` of each catalog with `nombre('<Campo>')` (e.g. `nombre('Municipio')`). `HistorialCredito.fromJson` also accepts `MonedaCodigo`/`FrecuenciaCodigo`.
- `FiadoresSolicitudHnCubit` (`bloc/analisis/hn/fiadores_solicitud/`) loads the list and the detail. The section is `FiadoresRegistradosSection` (`widgets/analisis_solicitudes/hn/fiadores/registrados/`). The list reloads when the create flow (`_goToSearch`) returns.
- Tapping a card loads the detail and opens `FiadoresHnFormScreen(fiadorRegistrado: ...)` read-only ("Ver fiador"). That mode skips the cédula photos and signature pages, does not use `AnalisisSearchByDocumentCubit`, does not validate "Siguiente", shows the historial without add/edit/delete, and shows "Cerrar" instead of "Enviar". `AnalisisFiadoresCubit.cargarFiadorRegistrado` fills the state, and the 5 pages (plus `FiadoresHistorialCredito`) take a `readOnly` flag (default `false`). Catalogs show the `...Nombre` from `fiador_registrado_items.dart` and fall back to the code.
- There is no update endpoint yet, so registered fiadores cannot be edited. `checkFiadorAval`, the "Registrado" tags and the Cónyuge block are unchanged.
- Unlinking (SPEC 11): each card has a three-dot button that opens a modal bottom sheet (fiador name, cédula and a "Desvincular" `ModuleTileWidget`; the action runs after the sheet closes) (`onDesvincular` on `FiadoresRegistradosSection`; without it, the card shows the chevron as before). It opens `DesvincularFiadorDialog` (same folder), which provides its own `DesvincularFiadorHnCubit` (`bloc/analisis/hn/desvincular_fiador/`) and asks for a required motivo (10–250 chars, trimmed). It calls `PATCH /cartera/analisis-fiador/desvincular` (`DesvincularFiadorHNEndpoint`, `AnalisisRepositoryHn.desvincularFiador`) with only `NumeroSolicitud`, `FiadorId` (`idFiador`) and `Motivo`, no `database`. Success is `200` with `ok: true`. While sending, the dialog cannot be closed; on error it stays open with the backend message and the motivo. On success it pops the backend `message`, and `FiadoresHnScreen` shows it in a snackbar, reloads the list and calls `checkFiadorAval` again so the "Registrado" tags and the Cónyuge block update.

Specs: `specs/10-fiadores-hn-registrados.md`, `specs/11-desvincular-fiador-hn.md` (unlinking).

### HN análisis: solicitudes sin número

In Honduras, the advisor can fill in the análisis, plan de inversión, fiadores, imágenes and ubicación of a solicitud created offline that has no number yet (not sent, or not authorized). When the AUT solicitud arrives, the data can be moved to it. Sending is never automatic.

- `AnalisisSolicitudesHnOfflineScreen` (only `Flavor.honduras`) also lists the finished local solicitudes (`isDone`) from `SolicitudesHnBoxService` (nueva, asalariado, represtamo), plus orphan drafts whose local solicitud was already deleted by the 30-day cleanup. They show a "Sin número" tag. Nueva and asalariado with a non-empty `grupoCodigo` are grupal (SPEC 07): they also show a "Grupal" tag and open `AnalisisGrupaHnForm` (`getTipoSolicitud(esGrupal: true)`); the sheet offers análisis, plan, imágenes and ubicación, never fiadores. An individual one is hidden when `AnalisisListDataHn` has a non-grupal AUT with the same normalized cédula + base type; a grupal one when it has a grupal AUT (`esSolicitudGrupal`) with the same cédula.
- Tapping one calls `getOrCreateBorradorSinNumero` and opens the usual sheet with a provisional number. The draft is one `AnalisisBorradorSinNumeroHnLocalDb` row (`datasource/analisis/hn/borrador_sin_numero/`, in `AnalisisBoxServiceHn`) per `userId` + cédula + base type for individual ones, or per `userId` + cédula for grupal ones (`esGrupal`, type ignored); the provisional number is `-id`. All existing tables store their data under that negative `numeroSolicitud` (as `'-<id>'` in imágenes and ubicación), so no query changed.
- With `numeroSolicitud < 0` nothing calls the backend, even with a connection: the send buttons of the four análisis forms, plan and fiadores pendientes are disabled, the fiador form always saves locally, `FiadoresHnScreen`/`FiadoresSearchByDocumentScreen` behave as offline, and imágenes only saves locally. `SinNumeroNoticeWidget` shows the amber notice, and `numeroSolicitudLabel` renders "sin número" in subtitles (`widgets/analisis_solicitudes/hn/borrador_sin_numero/`).
- Before opening the sheet of an AUT solicitud (`AnalisisCreditCardHn` online, sync rows of `AnalisisCreditoOfflineCard` offline), `ofrecerBorradorSinNumeroHn` looks for a draft of the user with the same cédula and base type and shows `UsarBorradorSinNumeroDialog`: "Usar", "Ahora no" (asks again next time) or "Descartar" (confirmed, deletes the draft data and fiador folders).
- "Usar" calls `vincularBorradorSinNumero` in one ObjectBox transaction, per module (`ModuloBorradorHn`): if the real number already has local data in that module, the real one wins and the draft's is discarded; otherwise the draft's rows get the real number. If the AUT monto changes the análisis form (`getTipoSolicitud`, menor ↔ mayor de mil), the draft's análisis is discarded and the other modules are still linked; grupal drafts are never discarded by monto. The análisis module includes `AnalisisGrupalHnLocalDb`, whose row also takes the AUT's `tipoSolicitud` when linked. A grupal draft is only offered on a grupal AUT and an individual one only on an individual AUT. `ResumenVinculoBorradorDialog` shows the result.
- Drafts are scoped to `LocalStorage().userId` and are not deleted on logout or by age. Represtamo local rows have no `userId`, so they are listed for any user.

Specs: `specs/06-analisis-hn-solicitud-sin-numero.md`, `specs/07-analisis-grupal-hn-solicitud-sin-numero.md` (grupal).

**Nicaragua (SPEC 08)** has the same flow, reusing the same entity, service methods and dialogs (gated by `usaBorradorSinNumero` in `ofrecer_borrador_sin_numero_hn.dart`: HN or NI, never CR). Differences: `AnalisisSolicitudesNiOfflineScreen` lists the finished NI local solicitudes from `ObjectBoxService` (`ResponseLocalDb` → `NUEVAMENOR`, `AsalariadoResponsesLocalDb` → `ASALARIADO`, `ReprestamoResponsesLocalDb` → `REPRESTAMO`, no user filter); there are no grupales; the monto check uses NI's `getTipoSolicitud` (threshold 1000); the dialog is offered from `AnalisisCreditCard` (NI online, takes `monto`) and the sync rows of the NI offline list; the `fiadores` module also covers `AnalisisFiadorNiLocalDb`. The 4 NI análisis forms and `FiadoresNiPendientesScreen` disable sending with `numeroSolicitud < 0`, and the NI fiador form always saves locally. Pending fiadores (HN and NI) are sent with `NumeroSolicitud` taken from the row, not from `payloadJson`, so a linked fiador uses the real number.

### NI análisis: fiadores

NI has its own fiador flow, separate from HN's: `FiadoresNiFormScreen` → `AnalisisFiadoresNiSendingWidget` (`screens/cartera/analisis_solicitudes/ni/fiadores/`, `widgets/analisis_solicitudes/ni/fiadores/`). There is no fiador-type selection screen. The "Registrar Fiadores" card in `SelectTypeAnalisisModalSheetNiWidget` calls `FiadoresNiPendientesScreen.open`, which opens the form directly unless the request has offline fiadores pending (see below).

- The fields mirror the fiadores screen of the NI desktop system (tabs "Datos personales" and "Otros datos"), not HN's. That screen is the source of truth: do not add HN-only fields such as escolaridad, ocupación or CNBS.
- The form has 4 steps driven by `AnalisisFiadoresNiCubit`. It has no cédula photos, signature, document search or credit history.
- It posts `AnalisisFiadorNi` to `POST /cartera/analisis-fiador/create` through `AnalisisFormsRepositoryNi.createAnalisisFiador` (expects `201`).
- Step sections use `FiadorNiSectionCard` (`fiador_ni_form_layout.dart`) rather than `SectionBlockWidget`, because the inputs bring their own padding.
- NI does not send `TipoFiadorCodigo`; `AnalisisFiadorNi` has no fiador type.
- `RELACIONPERSONAS` (relación con el cliente) is synced for NI in `SolicitudCatalogoCubit._codigosCatalogo`. Before this change, only the HN sync downloaded it.

Spec: `specs/02-fiadores-analisis-ni.md`.

#### Offline fiadores (pending)

NI fiadores can be captured without a connection and sent by hand later. Sending is never automatic.

- When "Enviar" is tapped on step 4 without a connection, `AnalisisFiadoresNiSendingWidget(guardarLocal: true)` calls `AnalisisFiadoresNiCubit.guardarFiadorLocal`. With a connection it sends as before. If that send fails with a network error (`AppException.status` is `noConnection`/`timeOutError`, exposed as `state.isNetworkError`), it also offers "Guardar para enviar después". Backend errors never offer it.
- Pending fiadores are `AnalisisFiadorNiLocalDb` rows (`datasource/analisis/ni/fiadores/local_db/`), registered in `AnalisisBoxServiceHn`. `payloadJson` is the already-built body (`AnalisisFiadorNi.toJson()`), and sending rebuilds it with `AnalisisFiadorNi.fromJson` without recalculating anything. Rows are scoped to `LocalStorage().userId` and are not deleted on logout. The same cédula cannot be saved twice for the same request.
- `FiadoresNiPendientesScreen` (`FiadoresNiPendientesCubit`) lists one request's pending fiadores and lets the advisor send ("Enviar", online only) or delete each one. A `201` deletes the row. Always open it through `FiadoresNiPendientesScreen.route()` or `.open()`: the sending screen uses its `routeName` to pop back to an existing list instead of stacking a second one.
- Offline entry point: without a connection, `CarteraScreen` opens `AnalisisSolicitudesNiOfflineScreen` in NI (HN/CR keep `AnalisisSolicitudesHnOfflineScreen`). Its list is `AnalisisListDataHn`, filled by the NI sync (`SolicitudCatalogoCubit.guardarAnalisisAsignadosNi`, page 1 only, Nicaragua only). Its sheet offers análisis (NI interceptor), imágenes, ubicación, plan de inversión (screens shared with HN, see "HN/NI análisis: plan de inversión offline") and fiadores. It also lists NI solicitudes created offline without a number (see "HN análisis: solicitudes sin número", SPEC 08).
- Closing the análisis ignores local pending fiadores: the dialog still uses `TieneFiadores` from the backend.

Spec: `specs/03-fiadores-ni-offline.md`.

### NI análisis: actualizar análisis

A NI advisor can modify an análisis that was already sent, for the 5 NI types: nueva menor a mil, nueva mayor a mil, represtamo menor a mil, represtamo mayor a mil and asalariado. It follows HN's flow (sheet → interceptor → one screen per type with a read cubit and an update cubit), but every endpoint, repository method, model, cubit and screen is NI's own. HN files were not touched; when something of HN looked reusable it was copied into `ni/`.

- Entry: the "Modificar Analisis" card (`Icons.edit`) under "Registrar Analisis" in `SelectTypeAnalisisModalSheetNiWidget`. It only shows with `Flavor.nicaragua` (Costa Rica shares the sheet), a connection, `numeroSolicitud >= 0` (never with a provisional number, SPEC 08), `state.tieneAnalisis`, a non-grupal type, and an análisis that is not closed. The `checks` response has no closed flag: a closed análisis moves to estado `CERRADA` and leaves the online list (which loads `AUT` only), and the card also hides after "Cerrar Analisis" succeeds in the same sheet. "Registrar Analisis" still shows the "ya figura como registrado" dialog.
- `ActualizarAnalisisNiInterceptor` (`screens/cartera/analisis_solicitudes/ni/actualizar_analisis/`) switches like `AnalisisSolicitudesInterceptor`: represtamo menor a mil uses the menor a mil screen, grupal does not apply. Open it with `ActualizarAnalisisNiInterceptor.route(...)`; it pops `true` after a successful update, and the sheet then calls `onAnalisisActualizado`, which `AnalisisSolicitudesScreen` passes through `AnalisisCreditCard` to reload page 1 of the list.
- One screen per type (`ActualizarAnalisisMenorMilNiScreen`, `...NuevaMayorMilNiScreen`, `...ReprestamoMayorMilNiScreen`, `...AsalariadoNiScreen`) over the shared `ActualizarAnalisisNiShell`: `LoadingWidget`, `OnErrorWidget` with retry, the disabled `AnalisisCreditCardHn` and a `PageView` with `NeverScrollableScrollPhysics`, with the same steps and order as the NI create forms.
- Read: `GET /cartera/solicitudes/general/analisis/data-by-number` (`GetAnalisisDataNiEndpoint`, `AnalisisFormsRepositoryNi.getAnalisisData`) with `TipoSolicitud` `NUEVAMENOR`, `REPRESTAMO` or `ASALARIADO` (`tipoSolicitudDataNi`). The backend picks the menor/mayor a mil query by the current monto; if the monto crossed 1000 after the análisis was created, `GetAnalisisDataNiCubit` shows `analisisOtroRangoNiMsg` instead of mixing forms. Read models live in `datasource/analisis/ni/actualizar/`.
- Update: one `PATCH` per type on the same paths as the create `POST`s (`/cartera/analisis/nueva-menor/menor-mil`, `/represtamo/menor-mil`, `/nueva-menor/mayor-mil`, `/represtamo/mayor-mil`, `/asalariado`), through `_ActualizarAnalisisNiEndpoint`. The app does not send `UsuarioModificacion`/`MaquinaModificacion` (backend sets them). Dates go as ISO UTC and empty optional strings are omitted (zod rejects `''`).
- Cubits (`bloc/analisis/ni/actualizar_analisis_*_ni/`, helpers in `actualizar_analisis_ni_comun.dart`) are full copies of the NI create cubits with the same totals, without local autosave; the create cubits are unchanged. Form pages are copies under `widgets/analisis_solicitudes/ni/actualizar_analisis/<tipo>/` (classes prefixed `Actualizar`), and the last button reads "Actualizar Análisis".
- Child rows (inventario, nivel de producción, cuentas por cobrar, compras, costo de personal, ingresos, activos, pasivos, otros créditos) use the `*ActualizarNi` row models: a new row goes with `ID: 0` (backend inserts it) and an edited row keeps its `ID`. The `PATCH` never deletes rows it does not receive, so rows already in the backend can only be edited; only rows added in the same edit can be removed (`mostrarOpcionesFilaActualizarNi`). The tables are the shared `TablaFilasActualizarNi`, `TablaInventarioActualizarNi` and `TablaCicloActualizarNi` (`actualizar_analisis/shared/`). Mayor a mil cycles keep the `IDs` of their two rows (`CicloActualizarNi`); sending is blocked with `cicloIncompletoNiMsg` if they are missing.
- NI has no referencia 3, permiso de operación or salud; do not add them.
- Sending screens: on success, "Volver a análisis" (and back) calls `ActualizarAnalisisNiInterceptor.volverALista`, which returns to the list; going back to the form after success is blocked because resending would insert the new rows again. On error, "Volver" returns to the form with its data.
- Out of scope: offline, plan de inversión (backend has `PATCH /cartera/analisis-plan-inversion/actualizar`, pending spec), fiadores (no NI edit endpoint) and solicitud updates. Pending with backend: whether a closed análisis may be updated.

Spec: `specs/19-actualizar-analisis-ni.md`.

### NI: supervisiones

Nicaragua only (not Costa Rica), online only. Separate from the HN flow: no HN model, bloc or screen is reused, except the cubit-agnostic `SendingSupervisionView`.

- Entry: one "Supervisiones" tile in `CarteraScreen` (online only) opens `SupervisionesInterceptorByFlavor` (`screens/cartera/supervisiones/`), which opens HN's `SelectTipoSupervisionHnScreen` or NI's `SupervisionesNiScreen` (`SizedBox` elsewhere; `disponible(flavor)` gates the tile). Both countries require `TypeAction.supervisionDeCredito`. Flow (search first, unlike HN, because `GET estado` needs the número and tipo de solicitud): `SupervisionesNiScreen` (search by número or cédula) → `SupervisionSolicitudNiScreen` (client card + type picker) → one form per type (`screens/cartera/supervisiones/ni/`). Coordinador and regional share `SupervisionCoordinadorNiScreen` (`esRegional`), because the backend uses the same body.
- Endpoints `/cartera/supervisiones/*` (`domain/repository/supervisiones/ni/`): `obtener-data-solicitud` (at most one row, `404` when not found), `estado`, `obtener-montos-analisis`, `create-supervision-coordinador|regional|credito|riesgo` (success `201`/`200` with `ok: true`; `404`/`409` come as `AppException` with the backend message). There is no grupal endpoint in NI.
- The type picker reads `GET estado`: a type that already exists (`409` on a second `POST`), or that needs análisis when `TieneAnalisis` is false (every type except crédito), is disabled with a tag. A `TipoSolicitud` that `tipoSolicitudSupervisionNi` cannot map to `NUEVAMENOR`/`ASAL`/`REPRESTAMO` blocks every type.
- Forms run on `SupervisionFormNiScaffold` (`widgets/supervisiones/ni/`: steps header, exit confirmation once there is data, send overlay; pops `true` after success so the picker reloads the estado). Their state lives in the pure drafts `BorradorCoordinadorNi`/`BorradorCreditoNi`/`BorradorRiesgoNi` (`config/helpers/supervisiones/`). Fields reuse the NI solicitud redesign widgets (`CampoTextoSolicitudNi`, `SeccionSolicitudNi`, `ProductoSolicitudNi`, `FrecuenciaPagoSolicitudNi`, `NavegacionSolicitudNi`); one-choice questions use `OpcionesSupervisionNi`.
- Optional texts of coordinador/regional are omitted when empty (backend requires at least 1 char). `RazonCuotaMonto` is typed by hand and required, never prefilled (`Cuota`/`RazonEndeudamiento` arrive `null`: not defined for NI yet). Monto, plazo, producto and frecuencia are prefilled from the solicitud when they match the local catalog; crédito's tasa is prefilled with the product's interés.

### NI/CR Kiva: solicitudes sin número

`OfflineFormKivaScreen` (Cartera → Kiva without a connection) lists at the top the local NI solicitudes with a Kiva product that are finished and not synced yet (`isDone && !hasVerified`, from `ObjectBoxService.getProductosSolicitudesCredito`). Below them are the usual `SolicitudesPendientes`. There is no "Crear nueva solicitud KIVA" FAB anymore. This applies to Nicaragua and Costa Rica without a flavor guard.

- Each row (`_SinNumeroKivaCard`) shows a "Sin número" tag and either "Kiva pendiente" or "Kiva llenado". `kivaLlenado` comes from `SolicitudesPendientesLocalDbCubit.tieneKivaSinNumero`, which checks whether a Kiva form exists with `solicitudCreditoId == uuid`. `SolicitudesOfflineCubit.getSolicitudesKivaSinNumero` loads the list with no delay.
- Tapping a pending row loads `KivaRouteCubit` with the real cédula, `tipoSolicitud` (`NUEVAMENOR`/`ASAL`/`REPRESTAMO`) and `cantidadHijos`, and opens `SolicitudesCreditoKivaOfflineInterceptor`. The list reloads when the advisor comes back. Represtamo has no `cantidadHijos` locally, so it is always 0.
- Tapping a filled row offers "Eliminar y llenar de nuevo", with a confirmation. `eliminarKivaSinNumero` deletes the form row and its `ImageModel` (`solicitudUuid == uuid`).
- The link to the real number is still automatic by `uuid` when the solicitud syncs (`processSolicitud`). If a Kiva solicitud syncs without its form, nothing warns the advisor.

Spec: `specs/09-kiva-solicitud-sin-numero.md`.

### NI: prospecciones

Nicaragua only, online only. Editing a prospecto comes in a later spec.

- Entry: a "Prospecciones" `HomeItemCard` in `HomeItemsWidget`, visible with `Flavor.nicaragua`, a connection and `TypeAction.prospecciones` (`PROSPECCIONES`). The flavor guard matters, because `ni` code also reaches Costa Rica.
- Permissions: `TypeAction.prospeccionesCrear` (`PROSPECCIONESCREAR`) shows the "Nuevo prospecto" FAB; `TypeAction.prospeccionesEditar` (`PROSPECCIONESEDITAR`) must gate editing once it exists.
- `GET /prospecciones` (`GetProspeccionesNiEndpoint`, `domain/repository/prospecciones/ni/`) sends `page`, `pageSize=25` and `direccion=primera` (meaning unknown, kept fixed as backend gave it), with no `database`. `ProspeccionesResponse` computes `hasMore` from `PaginaActual < PaginasTotales`, because the backend does not send it. Do not reuse `MetaDataPagination`.
- `ProspeccionesNiScreen` (`screens/prospecciones/ni/`) provides its own `ProspeccionesNiCubit` (`cargar` = page 1 and pull-to-refresh, `cargarMas` = next page; a failed next page keeps the list and shows "Reintentar" at the bottom). Cards are `ProspectoCard`; tapping one opens `ProspectoDetalleSheet` (read-only, row data only, no HTTP).
- `Fecha` arrives as UTC midnight: format it with `selectorFormat()` without `toLocal()`, or it shows one day earlier in Nicaragua.
- All prospecciones endpoints temporarily point to `ni-core-financiero.mcsystem.net` through `setApiUrl` (`GetProspeccionesNiEndpoint.prospeccionesApiUrl`), not the `apiUrl` from the api-key files. Remove it once backend publishes them on the normal server.

Creating (SPEC 13): the "Nuevo prospecto" FAB of `ProspeccionesNiScreen` opens `CrearProspectoNiScreen` (`screens/prospecciones/ni/`), one screen with sections, driven by `CrearProspectoNiCubit` (`bloc/prospecciones/ni/crear/`, provided by the screen).

- On open it loads two catalogs in parallel, online: origins from `GET /prospecciones/catalogos` (`data.origenes`, `ProspeccionesCatalogos`) and states from the catalog `ESTADOPROSPECCION` (`ProspeccionesRepositoryNi.getEstadosProspeccion`, `GetEstadosProspeccionNiEndpoint`: same `/catalogo/obtener-catalogo-activos` as the general catalog, but temporarily on the prospecciones server, because `ESTADOPROSPECCION` is not migrated on the normal `apiUrl` yet; switch back to `getCatalogoByCodigo` once it is). If either fails, the form shows the error and "Reintentar". Both use `ProspectoOpcionField` (`widgets/prospecciones/ni/crear/`), because `SearchDropdownV2` only reads local catalogs. Nothing is preselected.
- Required: Nombre, Cédula, Celular, Municipio, Origen and Estado. Cédula, Celular and Teléfono validate while typing (`AutovalidateMode.onUserInteraction`) with `ValidacionesProspectoNi` (`config/helpers/prospecciones/`): cédula is 13 digits plus a final letter (`CedulaNiInputFormatter` blocks a letter before digit 13); celular is 8 digits (any first digit); teléfono is optional, 8 digits when filled. Municipio is a Departamento → Municipio cascade (`CatalogoValorNacionalidad`, `DEP` filtered by `NIC`); the departamento is not sent.
- `CrearProspectoRequest` (`datasource/prospecciones/ni/`) sends `Sucursal = LocalStorage().database` and no `database`. It omits `Telefono`, `Direccion`, `Barrio` and `Observacion` when empty.
- Leaving the form with data asks `confirmarDescartarProspecto` ("¿Descartar el prospecto?").
- "Guardar" pushes `CrearProspectoNiEnvioScreen` (`POST /prospecciones`, `CreateProspectoNiEndpoint`; success is 200 or 201 with `data.id`). It shows `SendingProgressView`, then success with the id as folio, or the error with "Reintentar" / "Volver al formulario". "Volver al listado" pops `true` through the form, and the list reloads page 1.

Specs: `specs/12-prospecciones-ni-listado.md`, `specs/13-prospecciones-ni-crear.md` (crear).

### HN: autocompletado V2 (nueva menor and asalariado)

The cédula lookup before creating an HN nueva menor or asalariado request (`AddUserCedulaHnScreen`, `AddUserCedulaAsalariadoScreen`) calls `GET /cartera/solicitudes/general/obtener-auto-completado/V2` (`ObtenerAutoCompletadoV2HnEndpoint`) with `cedula`, `tipoDocumentoCodigo`, `TipoSolicitud` (`NUEVAMENOR` or `ASALARIADO`) and `database`, without `nombre`. The backend searches ahorros, then the branch client (StbCliente), then Personas. Represtamo (`ObtenerAutoCompletadoReprestamoEndpoint`) and fiadores (`AnalisisObtenerAutoCompletadoEndpointHN`) still use V1.

- The response keeps the V1 fields of `UserDocumentDataHN`, plus `aldea`. When the cédula is in ahorros, it also has `ahorro` (`AhorroClienteHn` in `datasource/solicitudes/hn/user_by_document/ahorro_cliente_hn.dart`: `cliente` and `personaNatural`, with cónyuge, `direccionCasa`, negocio, trabajo and references). Everything is nullable. A missing list is empty, and an empty object (`{}`) is `null`. `data: null` is still a new client.
- `UserByDocumentCubit` and `UserByDocumentAsalariadoCubit` keep `aldea` and `ahorro` in state. Each new lookup replaces or clears `ahorro` (`limpiarAhorro`), so data from a previous cédula never leaks into the form.
- Form1 and form2 of both flows prefill from it:
  - form1: correo, celular, teléfono, RTN, escolaridad, hijos, país emisor, país de nacimiento and nacionalidades.
  - form2: país/departamento/municipio/aldea and dirección from the top-level fields (so it also works without `ahorro`), plus barrio, caserío (asalariado only), condición vivienda, años de residir and personas a cargo (nueva menor only) from `direccionCasa`.
- The pure resolvers live in `config/helpers/catalogo/`: `nombreDeCodigo`/`nombreDeCodigoNacionalidad` (`nombre_catalogo.dart`), `resolverUbicacionPrellenada` (`ubicacion_prellenada.dart`, the País → Departamento → Municipio → Aldea cascade), and `resolverDatosGeneralesPrellenados`/`resolverDomicilioPrellenado` (`datos_generales_prellenados.dart`).
- A catalog code is prefilled only if it exists in the local catalog. Dropdowns then show the catalog name. An unknown code leaves the field empty for the advisor to pick. Países fall back to `HN`. From lists (teléfonos, celulares), the first item is used, reduced to its digits (ahorros stores `9999-9999`, and the backend rejects non-digits; the field only strips dashes in `onChange`, which the initial value never triggers).
- Not prefilled yet (SPEC 15): negocio, trabajo, profesión, ocupación, estado civil, cónyuge, personas a cargo in asalariado, and familiar cercano. Ubicación (URB/RUR) is never prefilled.

Spec: `specs/14-autocompletado-v2-hn.md`.

### HN: comité grupal

`V2ComiteGrupalScreenHn` opens from the group's options in `CrearGrupoCreditoGrupalScreen` (permission `aprobarComiteGrupal`), with `Navigator.push(MaterialPageRoute)`, not `pushTransparentRoute`, so the dismiss gesture cannot skip the exit confirmation. Flow: load the group's actas (`ComiteSolicitudesGrupalesCubit`) and the shared configuration (`V2ComiteConfigurationGrupalCubit`) → open each member (`V2ComiteGrupalIntegranteData` + `IntegranteDataForm`) → "Verificar integrante" runs `calcularDatos`, then `V2ServiciosComiteGrupalScreen` creates the services → the member goes into `V2ComiteSolicitudesGrupalesCubit.state.groupMembers` (memory only) → "Aprobar actas de grupo" sends them all to `PATCH /cartera/comite/aprobar/v2`.

- Approval needs every member verified: the button shows "Aprobar actas (X de N verificados)" and stays disabled until `todosVerificados(actas.length)`.
- Verifying a member again replaces its entry (`upsertMember`), and the services are created again. The cubit takes no `BuildContext` and shows no dialogs.
- Tasa corriente, tasa moratoria and seguro memorial are decimals (`num`) in `GrupalModificaActa`; never `toInt()` them.
- One effective plazo (`_plazoEfectivo`: shared, or the member's own when `usaConfiguracionCompartida` is `false`) for the calculation, loading services and creating them. With an individual configuration, `calcularDatos` also uses the member's producto, moneda, forma de pago and fecha de primer pago.
- Editing the shared configuration sets `hayCambiosSinGuardar` (`onFieldChanged`), which blocks "Verificar integrante" until it is saved. Saving it removes the members verified with the shared configuration (`quitarVerificadosCompartidos`) and warns how many.
- While a calculation runs, the member carousel is disabled. The calculation state carries `numeroSolicitud`, and the form ignores results for another member. `ComiteSolicitudCubit` (shared with the individual comité) drops responses from older requests.
- After a successful approval, closing the receipt (`ComiteApprovedSuccessTransactionCard(onOk: ...)`, by "OK" or by gesture) clears the verified members and pops the comité back to the group's options. Without `onOk` the receipt still goes to Home (individual comité).
- With verified members not yet approved, header back and system back ask "¿Salir del comité?" (`confirmarSalirComiteGrupal`, `widgets/comite/hn/modal/`).

Spec: `specs/16-comite-grupal-hn-flujo.md`. The v2 redesign is `specs/17-comite-grupal-hn-rediseno.md`.

### HN: comité individual, créditos pendientes

In the individual HN comité, the approver picks the client's active credits that the new credit pays off (retanqueo). "Agregar Servicios" in `ComiteGeneralForm` validates the form, then opens `ComiteCreditosPendientesScreen` (`screens/cartera/comite/hn/form/`) before the servicios screen.

- `GET /credito/obtener-pendientes?cedula=` (`ObtenerCreditosPendientesHnEndpoint`, no `/cartera` prefix, no `database`) with the cédula from the acta list (`ComiteOnSolicitudData.cedula`, passed through `ComiteFormScreen` and `ComiteGeneralForm`). Amounts arrive as strings and are parsed to `double` in `CreditoPendienteHn` (`datasource/comite/comite_creditos_pendientes_response.dart`). Credits with `SeleccionadoParaCancelar` start checked.
- No credits: the screen replaces itself with servicios at once. A GET error shows `OnErrorWidget` + "Reintentar" and blocks servicios.
- "Guardar y continuar" (`ComiteCreditosPendientesCubit.guardar`) sends `POST /credito/upsert-credito-cancelar` (`UpsertCreditoCancelarHnEndpoint`) with only the credits whose selection changed: checked with `Activo: true`, unchecked with `Activo: false`. Without changes it does not call the backend. Audit fields go empty and `database` is `LocalStorage().database`. Success is `200` or `201` (what backend actually returns) with `ok: true`; any other answer keeps the selection and shows the backend message.
- The button is disabled when the checked total is greater than or equal to the acta monto (`superaMonto`).
- On finish, the screen stores `totalCreditosPendientes`/`cantidadCreditosPendientes` in `ComiteAprobacionState` and replaces itself with servicios (`pushReplacement(TransparentRoute)`), so back from servicios returns to the general form.
- Servicios are requested and created with the acta monto, without subtracting. The approval body (`PATCH /cartera/comite/aprobar/v2`) subtracts: `MontoSinComision` = monto − pendientes (rounded to cents) and `Monto` = that plus servicios when `ComisionFinanciada`. The summary card shows the acta monto as "Monto solicitado" and a "Créditos a cancelar (N)" row in negative. `isMenorMil` still uses the acta monto.
- The upsert body is a JSON array, sent through `Endpoint.bodyList` (see `Endpoint` under Architecture).

Spec: `specs/18-comite-individual-hn-creditos-pendientes.md`.

### Solicitudes by estado (paginated lists)

Lists of credit requests filtered by `EstadoCredito` go through one cubit per country: `SolicitudesByEstadoHnCubit` (`bloc/solicitudes/hn/cubit/solicitudes_by_estado_hn/`) and `SolicitudesByEstadoNiCubit` (`bloc/solicitudes/ni/cubit/solicitudes_by_estado_ni/`, backed by `SolicitudesCreditoRepository.getSolicitudesByEstado` in `domain/repository/solicitudes_credito/ni/`). The NI cubit replaced the old `SolicitudNuevaByEstadoCubit`. Pattern:

- Each screen creates its own instance with `BlocProvider(create: ...)` (not in `app.dart`) and calls `getSolicitudesByEstado(estadoCredito: ..., estadosCredito: [...], filterEstadosCredito: ..., isAsignadaToAsesorCredito: ...)`.
- Pagination is done through `isLoadMore: true`, `hasMore`, and `isLoadingMore`. If a load-more call fails, the list already loaded stays, and `pagina` rolls back so the user can retry.
- Filters by `numeroSolicitud` / `cedulaCliente` are set in state through `onFieldChanged(() => state.copyWith(...))` before the fetch. `cleanState()` resets them.
- Bottom sheets (`show_filter_creditos_by_estado.dart`, `show_asignar_solicitud_bottom_sheet.dart`, `show_autorizar_solicitud_bottom_sheet.dart`, `show_filter_get_by_cedula_and_numero.dart`) get the cubit passed in as a parameter, because they open outside the provider's subtree. Widgets inside the tree, like `filter_content_widget.dart`, read it from `context` instead.

Use this cubit for any new NI list screen instead of writing a separate fetch cubit.

### Auth: expired password (HN only)

`AuthRepositoryImpl.login` throws `PasswordExpiredException` (`domain/exceptions/password_expired_exception.dart`) when the login response is `402` and the flavor is Honduras; other countries still get a plain `AppException`. `AuthCubit` maps it to `AuthStatus.mustChangePassword`, and `LoginFormWidget` (`widgets/auth/login_screen_view.dart`) shows a warning snackbar and pushes `ChangePasswordScreen` (`screens/auth/change_password/`) with the username and selected database. The form uses `ClassValidator.passwordRequirements` / `validateNewPassword` / `validateConfirmPassword` and the widgets in `widgets/auth/change_password/`. The submit goes through `ChangePasswordCubit` (`bloc/auth/change_password/`, provided by the screen itself) into `AuthRepositoryImpl.renovarPasswordVencida` (`RenovarPasswordVencidaEndpoint`, `POST /auth/renovar-password-vencida`, no token). The current password is the one the user just typed in login. On success the screen pops `true`, and login clears the password field and asks the user to sign in again. Still pending: the password rules are placeholders that need to be confirmed with backend.

### Auth: expired session (re-auth dialog)

The backend often wraps auth errors as HTTP 500, for example `{statusCode: 500, message: Unauthorized}` on normal endpoints and `REFRESH TOKEN EXPIRADO` on `/auth/refresh`. That is why `isUnauthorizedResponse()` (`api/api_repository.dart`) also counts a 500 with message `Unauthorized`, and why a refresh counts as rejected on any int status from 400 to 500. Network errors use the string `'500'` from `_handlerError`.

When `/auth/refresh` is rejected (4xx/500, or there is no refresh token), `AuthRepositoryImpl._doRefreshToken` throws `SessionExpiredException` and does not log out. `DefaultAPIRepository.request` then calls `SessionReauthHandler.reauthenticate()` (`config/helpers/session/`). This shows `SessionReauthDialog` (`widgets/auth/session_reauth/`) on the router's root navigator, over the current screen. The dialog shows only the username and asks only for the password; user and database stay fixed from `LocalStorage`, and the database is never shown to the user, and goes through `SessionReauthCubit` (`bloc/auth/session_reauth/`). On success the original request is retried with the new JWT, so the screen keeps its state. "No quiero autenticarme" calls `forceLogout()` and goes to `/login`. Parallel 401s share one dialog. A network error during refresh returns a normal error and keeps the session. `_formData` requests have no 401 handling.

### Module availability per country

`references/app-modules-reference.md` maps which Home / Cartera / Solicitudes modules exist in each country, which are online-only, and which `TypeAction` permission gates them (plus known gaps, e.g. Análisis in Costa Rica is a placeholder). Check it before assuming a module ships in a country, and update it when you add or gate a module.

### Dependency injection

`global_locator.dart` wires app-wide singletons via `get_it` into a top-level `global` (aliased `getIt`). `setUpGlobalLocator(flavor: ...)` runs once at startup from each `main*.dart`, before `runApp`: it initializes the ObjectBox services, registers the `Logger`, `APIRepository` factory, `BiometricCubit`, and the `FlavorCubit` pre-seeded with the current flavor. Feature Cubits that aren't global (most of them) are instead provided per-widget-tree via `MultiBlocProvider` in `lib/app.dart`, constructed with `Repository` instances and/or `global<...>()` services as dependencies.

### Localization

`flutter_translate` with `es` (fallback) and `en`, driven by `LangCubit`/`LocalizationDelegate`; translation JSON lives under `assets/i18n/` (declared in `pubspec.yaml` assets).

### Adding a country-specific feature

`.claude/skills/new-feature-hn/` and `.claude/skills/new-feature-ni/` scaffold the full endpoint + repository + cubit/state chain for a single country, following the existing `hn/`/`ni/` layout. Use them instead of hand-copying an existing feature. Remember Costa Rica reuses the `ni` implementations, so an `ni` feature also ships to Costa Rica unless it is guarded by `FlavorCubit`.

### Spec-driven workflow

For large features, use `/spec <short description>` to design a spec section by section (it asks clarifying questions first and writes to `specs/`), then `/spec-impl <NN-spec-name>` once the spec state is "Approved". `/spec-impl` creates a git branch named after the spec and implements it step by step, pausing to review diffs. Both are user-invoked only (`disable-model-invocation: true`). They come from `Klerith/fernando-skills`, are pinned by hash in `skills-lock.json`, and are mirrored in `.claude/skills/` and `.agents/skills/`. If you change one copy, change the other too.
