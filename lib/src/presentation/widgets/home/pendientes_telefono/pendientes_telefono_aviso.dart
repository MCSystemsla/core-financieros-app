import 'dart:async';

import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/config/helpers/pendientes/pendientes_telefono.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/datasource/flavor/flavor.dart';
import 'package:core_financiero_app/src/presentation/bloc/flavor/flavor_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/internet_connection/internet_connection_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

/// Tarjeta del Home que avisa lo guardado en el teléfono sin enviar (ver
/// [PendientesTelefono]). Solo con conexión y si hay algo pendiente. La
/// primera vez que se cumple, en cada proceso de la app, también abre
/// [PendientesTelefonoDialog]. Es informativa: no navega a los módulos.
class PendientesTelefonoAviso extends StatefulWidget {
  const PendientesTelefonoAviso({super.key});

  /// El dialog ya se mostró en este proceso de la app.
  static bool _dialogMostrado = false;

  @override
  State<PendientesTelefonoAviso> createState() =>
      _PendientesTelefonoAvisoState();
}

class _PendientesTelefonoAvisoState extends State<PendientesTelefonoAviso> {
  final _flavor = global<FlavorCubit>().state.flavor;
  PendientesTelefono _pendientes = PendientesTelefono.vacio;
  final _subs = <StreamSubscription<void>>[];
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _recargar();
    // Las tablas cambian al enviar o guardar desde cualquier pantalla; el
    // Home sigue montado debajo, así que el conteo se actualiza solo.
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

  Future<void> _recargar() async {
    final pendientes = await PendientesTelefono.contar(_flavor);
    if (!mounted) return;
    setState(() => _pendientes = pendientes);
    _mostrarDialogSiAplica();
  }

  void _mostrarDialogSiAplica() {
    if (PendientesTelefonoAviso._dialogMostrado) return;
    if (!_pendientes.hayPendientes) return;
    if (!context.read<InternetConnectionCubit>().state.isConnected) return;
    // Solo si el Home es la pantalla visible: no interrumpir otro flujo.
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    PendientesTelefonoAviso._dialogMostrado = true;
    _abrirDialog();
  }

  void _abrirDialog() {
    showDialog<void>(
      context: context,
      builder: (_) => PendientesTelefonoDialog(
        pendientes: _pendientes,
        flavor: _flavor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<InternetConnectionCubit, InternetConnectionState>(
      listenWhen: (antes, ahora) => !antes.isConnected && ahora.isConnected,
      listener: (_, __) => _mostrarDialogSiAplica(),
      buildWhen: (antes, ahora) => antes.isConnected != ahora.isConnected,
      builder: (context, conexion) {
        if (!conexion.isConnected || !_pendientes.hayPendientes) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: _PendientesTarjeta(
            pendientes: _pendientes,
            onTap: _abrirDialog,
          ),
        );
      },
    );
  }
}

class _PendientesTarjeta extends StatelessWidget {
  const _PendientesTarjeta({required this.pendientes, required this.onTap});

  final PendientesTelefono pendientes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final total = pendientes.total;
    return Material(
      color: RedesignColors.amberTint,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: RedesignColors.amber.withValues(alpha: .25)),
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
                  color: RedesignColors.amber.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.cloud_upload_outlined,
                  size: 22,
                  color: RedesignColors.amber,
                ),
              ),
              const Gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      total == 1
                          ? 'Tienes 1 registro sin enviar'
                          : 'Tienes $total registros sin enviar',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: RedesignColors.ink,
                      ),
                    ),
                    const Gap(2),
                    Text(
                      _resumen(pendientes),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: RedesignColors.amber,
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(8),
              const Text(
                'Ver',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: RedesignColors.amber,
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: RedesignColors.amber,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Detalle de lo pendiente y dónde se envía cada cosa.
class PendientesTelefonoDialog extends StatelessWidget {
  const PendientesTelefonoDialog({
    super.key,
    required this.pendientes,
    required this.flavor,
  });

  final PendientesTelefono pendientes;
  final Flavor flavor;

  @override
  Widget build(BuildContext context) {
    final esHn = flavor == Flavor.honduras;
    final filas = <Widget>[
      if (pendientes.solicitudes > 0)
        _FilaPendiente(
          icon: Icons.description_outlined,
          titulo: _plural(pendientes.solicitudes, 'solicitud', 'solicitudes'),
          donde: esHn
              ? 'Cartera → Solicitudes → Solicitudes en proceso offline → '
                  'Finalizados. Ábrela y toca "Enviar" en el último paso.'
              : 'Se envían solas al abrir Cartera → Solicitudes con '
                  'conexión.',
        ),
      if (pendientes.fiadores > 0)
        _FilaPendiente(
          icon: Icons.people_outline_rounded,
          titulo: _plural(pendientes.fiadores, 'fiador', 'fiadores'),
          detalle: _listaSolicitudes(pendientes.fiadoresPorSolicitud),
          donde: esHn
              ? 'Cartera → Análisis → la solicitud → Registrar fiadores → '
                  'Pendientes en el teléfono.'
              : 'Cartera → Análisis → la solicitud → Registrar fiadores.',
        ),
      if (pendientes.planesInversion.isNotEmpty)
        _FilaPendiente(
          icon: Icons.inventory_2_outlined,
          titulo: _plural(
            pendientes.planesInversion.length,
            'plan de inversión',
            'planes de inversión',
          ),
          detalle: 'Solicitud ${pendientes.planesInversion.join(', ')}',
          donde: 'Cartera → Análisis → la solicitud → Plan de inversión → '
              '"Enviar".',
        ),
      if (pendientes.kiva > 0)
        _FilaPendiente(
          icon: Icons.assignment_outlined,
          titulo: _plural(
            pendientes.kiva,
            'formulario Kiva',
            'formularios Kiva',
          ),
          donde: 'Cartera → KIVA Histórico, los que dicen '
              '"Formulario pendiente".',
        ),
    ];

    return Dialog(
      backgroundColor: RedesignColors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: RedesignColors.amberTint,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.cloud_upload_outlined,
                    size: 32,
                    color: RedesignColors.amber,
                  ),
                ),
              ),
              const Gap(16),
              const Text(
                'Tienes datos sin enviar',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.2,
                  color: RedesignColors.ink,
                ),
              ),
              const Gap(8),
              const Text(
                'Están guardados solo en este teléfono. El sistema no los ve '
                'hasta que los envíes. Ya tienes conexión: aprovecha ahora.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 20 / 14,
                  color: RedesignColors.inkMuted,
                ),
              ),
              const Gap(18),
              for (var i = 0; i < filas.length; i++) ...[
                if (i > 0) const Gap(10),
                filas[i],
              ],
              const Gap(22),
              SizedBox(
                height: 48,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: RedesignColors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    'Entendido',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilaPendiente extends StatelessWidget {
  const _FilaPendiente({
    required this.icon,
    required this.titulo,
    required this.donde,
    this.detalle,
  });

  final IconData icon;
  final String titulo;
  final String donde;
  final String? detalle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: RedesignColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: RedesignColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: RedesignColors.amberTint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: RedesignColors.amber),
          ),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: RedesignColors.ink,
                  ),
                ),
                if (detalle != null) ...[
                  const Gap(2),
                  Text(
                    detalle!,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: RedesignColors.amber,
                    ),
                  ),
                ],
                const Gap(4),
                Text(
                  donde,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 18 / 13,
                    color: RedesignColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _plural(int n, String singular, String plural) =>
    '$n ${n == 1 ? singular : plural}';

String _resumen(PendientesTelefono p) => [
      if (p.solicitudes > 0) _plural(p.solicitudes, 'solicitud', 'solicitudes'),
      if (p.fiadores > 0) _plural(p.fiadores, 'fiador', 'fiadores'),
      if (p.planesInversion.isNotEmpty)
        _plural(p.planesInversion.length, 'plan', 'planes'),
      if (p.kiva > 0) _plural(p.kiva, 'Kiva', 'Kiva'),
    ].join(' · ');

/// "Solicitud 123 (2), 456" a partir de número → cantidad.
String _listaSolicitudes(Map<int, int> porSolicitud) {
  final numeros = porSolicitud.keys.toList()..sort();
  final partes = numeros.map((n) {
    final cantidad = porSolicitud[n]!;
    return cantidad > 1 ? '$n ($cantidad)' : '$n';
  });
  return 'Solicitud ${partes.join(', ')}';
}
