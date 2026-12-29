import 'dart:async';

import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/config/helpers/orientacion/orientacion_pantalla.dart';
import 'package:core_financiero_app/src/config/helpers/pendientes/pendientes_telefono.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/datasource/flavor/flavor.dart';
import 'package:core_financiero_app/src/presentation/bloc/flavor/flavor_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/internet_connection/internet_connection_cubit.dart';
import 'package:core_financiero_app/src/presentation/screens/cartera/analisis_solicitudes/hn/analisis_solicitudes_hn_offline_screen.dart';
import 'package:core_financiero_app/src/presentation/screens/cartera/analisis_solicitudes/ni/analisis_solicitudes_ni_offline_screen.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/hn/borrador_sin_numero/ofrecer_borrador_sin_numero_hn.dart';
import 'package:core_financiero_app/src/presentation/widgets/pop_up/custom_alert_dialog.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custom_outline_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

/// Nota del popup "La solicitud se a guardado de manera local": recuerda que
/// el análisis de esa solicitud se puede llenar sin conexión (solicitudes sin
/// número, SPEC 06/08). `null` en Costa Rica, que no tiene ese flujo.
/// [margin] por defecto deja aire a los lados dentro del popup.
Widget? recordatorioAnalisisOfflineNota({
  EdgeInsetsGeometry margin = const EdgeInsets.symmetric(horizontal: 20),
}) =>
    usaBorradorSinNumero
        ? _RecordatorioAnalisisOfflineNota(margin: margin)
        : null;

/// Abre la lista de análisis offline del país, donde salen las solicitudes
/// "Sin número". Solo HN/NI ([usaBorradorSinNumero]).
void abrirAnalisisOffline(BuildContext context) {
  final flavor = global<FlavorCubit>().state.flavor;
  OrientacionPantalla.abrirEnPortrait(
    () => Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => flavor == Flavor.nicaragua
            ? const AnalisisSolicitudesNiOfflineScreen()
            : const AnalisisSolicitudesHnOfflineScreen(),
      ),
    ),
  );
}

/// Para las pantallas de envío de solicitud: `true` si el país tiene análisis
/// sin número y no hay conexión, es decir, si el error de envío fue por
/// conexión. Llamarlo en `build` (escucha [InternetConnectionCubit]).
bool fallaEnvioSinConexion(BuildContext context) =>
    usaBorradorSinNumero &&
    !context.select<InternetConnectionCubit, bool>(
      (cubit) => cubit.state.isConnected,
    );

/// Botón "Ir a análisis" de las pantallas de envío. Abre el análisis offline
/// encima (con push), así al volver se puede reintentar el envío.
class BotonIrAnalisisOffline extends StatelessWidget {
  const BotonIrAnalisisOffline({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomOutLineButton(
      text: 'Ir a análisis offline',
      color: RedesignColors.teal,
      textColor: RedesignColors.teal,
      borderRadius: 12,
      onPressed: () => abrirAnalisisOffline(context),
    );
  }
}

/// Ruta de go_router (hija de `/`) con el análisis offline del país. Se usa
/// con `go` desde el popup de solicitud guardada: deja la pila en Home →
/// análisis, así volver no regresa al formulario ya terminado.
const rutaAnalisisOffline = '/analisis-offline';

/// Botón "Ir a análisis" del popup de solicitud guardada. `null` en Costa
/// Rica ([usaBorradorSinNumero]).
AccionDialog? accionIrAnalisisOffline(BuildContext context) =>
    usaBorradorSinNumero
        ? AccionDialog(
            texto: 'Ir a análisis',
            color: RedesignColors.teal,
            onPressed: () => context.go(rutaAnalisisOffline),
          )
        : null;

/// Pantalla de [rutaAnalisisOffline]: el análisis offline del país, siempre
/// en portrait (el Home de abajo permite landscape).
class AnalisisOfflineRutaScreen extends StatefulWidget {
  const AnalisisOfflineRutaScreen({super.key});

  @override
  State<AnalisisOfflineRutaScreen> createState() =>
      _AnalisisOfflineRutaScreenState();
}

class _AnalisisOfflineRutaScreenState extends State<AnalisisOfflineRutaScreen> {
  late final Object _portrait;

  @override
  void initState() {
    super.initState();
    _portrait = OrientacionPantalla.forzarPortrait();
  }

  @override
  void dispose() {
    OrientacionPantalla.liberar(_portrait);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      global<FlavorCubit>().state.flavor == Flavor.nicaragua
          ? const AnalisisSolicitudesNiOfflineScreen()
          : const AnalisisSolicitudesHnOfflineScreen();
}

class _RecordatorioAnalisisOfflineNota extends StatelessWidget {
  const _RecordatorioAnalisisOfflineNota({required this.margin});

  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: RedesignColors.tealTint,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: RedesignColors.teal.withValues(alpha: .25)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.bar_chart_rounded, size: 22, color: RedesignColors.teal),
          Gap(10),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'No te muevas a buscar señal: ',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(
                    text: 'puedes llenar el análisis de esta solicitud sin '
                        'conexión en Cartera → Análisis (aparece como '
                        '"Sin número"). Cuando vuelvas a tener internet lo '
                        'envías al servidor.',
                  ),
                ],
              ),
              style: TextStyle(
                fontSize: 13,
                height: 18 / 13,
                color: RedesignColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tarjeta del Home, solo sin conexión y en HN/NI: si hay solicitudes
/// guardadas en el teléfono sin enviar, recuerda que su análisis se puede
/// llenar offline. Al tocarla abre el análisis offline del país. Con conexión
/// se oculta: ahí avisa `PendientesTelefonoAviso`.
class RecordatorioAnalisisOfflineCard extends StatefulWidget {
  const RecordatorioAnalisisOfflineCard({super.key});

  @override
  State<RecordatorioAnalisisOfflineCard> createState() =>
      _RecordatorioAnalisisOfflineCardState();
}

class _RecordatorioAnalisisOfflineCardState
    extends State<RecordatorioAnalisisOfflineCard> {
  final _flavor = global<FlavorCubit>().state.flavor;
  final _subs = <StreamSubscription<void>>[];
  Timer? _debounce;
  int _solicitudes = 0;

  @override
  void initState() {
    super.initState();
    if (!usaBorradorSinNumero) return;
    _recargar();
    for (final stream in PendientesTelefono.cambios(_flavor)) {
      _subs.add(stream.listen((_) => _programarRecarga()));
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    for (final sub in _subs) {
      sub.cancel();
    }
    super.dispose();
  }

  void _programarRecarga() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _recargar);
  }

  void _recargar() {
    final solicitudes = PendientesTelefono.contarSolicitudes(_flavor);
    if (!mounted || solicitudes == _solicitudes) return;
    setState(() => _solicitudes = solicitudes);
  }

  void _abrirAnalisis() => abrirAnalisisOffline(context);

  @override
  Widget build(BuildContext context) {
    if (!usaBorradorSinNumero) return const SizedBox.shrink();
    return BlocBuilder<InternetConnectionCubit, InternetConnectionState>(
      buildWhen: (antes, ahora) => antes.isConnected != ahora.isConnected,
      builder: (context, conexion) {
        if (conexion.isConnected || _solicitudes == 0) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: _Tarjeta(solicitudes: _solicitudes, onTap: _abrirAnalisis),
        );
      },
    );
  }
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({required this.solicitudes, required this.onTap});

  final int solicitudes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final guardadas = solicitudes == 1
        ? 'Tienes 1 solicitud guardada en el teléfono'
        : 'Tienes $solicitudes solicitudes guardadas en el teléfono';
    return Material(
      color: RedesignColors.tealTint,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: RedesignColors.teal.withValues(alpha: .25)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: RedesignColors.teal.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.bar_chart_rounded,
                  size: 22,
                  color: RedesignColors.teal,
                ),
              ),
              const Gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Llena el análisis sin conexión',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: RedesignColors.ink,
                      ),
                    ),
                    const Gap(2),
                    Text(
                      '$guardadas. Su análisis se llena aquí mismo y se envía '
                      'cuando vuelvas a tener internet.',
                      style: const TextStyle(
                        fontSize: 13,
                        height: 18 / 13,
                        color: RedesignColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(8),
              const Icon(
                Icons.chevron_right_rounded,
                color: RedesignColors.teal,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
