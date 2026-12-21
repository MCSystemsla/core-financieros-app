import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/datasource/image_asset/image_asset.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/comite/v2_comite_solicitudes_grupales/v2_comite_solicitudes_grupales_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custom_outline_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custon_elevated_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/sending_progress_view.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/sending_status_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';

/// Aprobación de las actas del comité grupal HN (SPEC 17). Usa el
/// `V2ComiteSolicitudesGrupalesCubit` del comité (`BlocProvider.value`) y
/// llama a `aprobarActasGrupal` al abrirse.
///
/// Hace `pop(true)` cuando el grupo se aprobó ("Listo") y `pop(false)` para
/// volver al comité con los verificados intactos.
class ComiteGrupalAprobacionScreen extends StatefulWidget {
  final int grupoID;
  final String nombreGrupo;

  const ComiteGrupalAprobacionScreen({
    super.key,
    required this.grupoID,
    required this.nombreGrupo,
  });

  /// Abre la pantalla con el cubit del comité. Devuelve `true` si el grupo
  /// se aprobó.
  static Future<bool?> open(
    BuildContext context, {
    required V2ComiteSolicitudesGrupalesCubit cubit,
    required int grupoID,
    required String nombreGrupo,
  }) {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: ComiteGrupalAprobacionScreen(
            grupoID: grupoID,
            nombreGrupo: nombreGrupo,
          ),
        ),
      ),
    );
  }

  @override
  State<ComiteGrupalAprobacionScreen> createState() =>
      _ComiteGrupalAprobacionScreenState();
}

class _ComiteGrupalAprobacionScreenState
    extends State<ComiteGrupalAprobacionScreen> {
  @override
  void initState() {
    super.initState();
    _aprobar();
  }

  void _aprobar() {
    context
        .read<V2ComiteSolicitudesGrupalesCubit>()
        .aprobarActasGrupal(grupoID: widget.grupoID);
  }

  void _listo() => Navigator.of(context).pop(true);

  void _volver() => Navigator.of(context).pop(false);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<V2ComiteSolicitudesGrupalesCubit,
        V2ComiteSolicitudesGrupalesState>(
      buildWhen: (anterior, actual) => anterior.status != actual.status,
      builder: (context, state) {
        return PopScope(
          // Mientras aprueba no se sale. Con éxito, "atrás" equivale a
          // "Listo"; con error, a "Volver".
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            switch (state.status) {
              case Status.done:
                _listo();
              case Status.error:
                _volver();
              default:
                break;
            }
          },
          child: Scaffold(
            backgroundColor: RedesignColors.background,
            body: SafeArea(child: _contenido(state)),
          ),
        );
      },
    );
  }

  Widget _contenido(V2ComiteSolicitudesGrupalesState state) {
    return switch (state.status) {
      Status.done => SendingStatusView(
          artTint: RedesignColors.greenTint,
          art: const SendingStatusLottie(
            asset: ImageAsset.nuevaMenorSuccess,
            repeat: false,
          ),
          title: 'Grupo aprobado',
          message: _mensajeExito(state),
          label: 'Monto total aprobado',
          value: 'L ${_montoTotal(state).toCurrencyString()}',
          actions: [
            CustomElevatedButton(
              text: 'Listo',
              color: RedesignColors.green,
              onPressed: _listo,
            ),
          ],
        ),
      Status.error => SendingStatusView(
          artTint: RedesignColors.indigoTint,
          art: const Icon(
            Icons.warning_amber_rounded,
            size: 58,
            color: RedesignColors.indigo,
          ),
          title: 'Las actas no se pudieron aprobar',
          message: 'Los integrantes verificados se conservan. Puedes '
              'reintentar o volver al comité.',
          errorDetail: state.errorMsg,
          actions: [
            CustomElevatedButton(
              text: 'Reintentar',
              color: RedesignColors.green,
              onPressed: _aprobar,
            ),
            CustomOutLineButton(
              text: 'Volver',
              color: RedesignColors.border,
              textColor: RedesignColors.ink,
              borderRadius: 12,
              onPressed: _volver,
            ),
          ],
        ),
      _ => SendingProgressView(
          lottieAsset: ImageAsset.nuevaMenorUploading,
          title: 'Aprobando actas del grupo',
          message: 'Enviando ${state.groupMembers.length} '
              '${state.groupMembers.length == 1 ? 'integrante' : 'integrantes'}'
              ' de ${widget.nombreGrupo}.',
          tint: RedesignColors.greenTint,
          accent: RedesignColors.green,
        ),
    };
  }

  double _montoTotal(V2ComiteSolicitudesGrupalesState state) =>
      state.groupMembers.fold(
        0.0,
        (suma, miembro) => suma + miembro.modificaActa.monto,
      );

  /// `successMsg` del backend, más los responsables del siguiente nivel de
  /// aprobación separados por coma.
  String _mensajeExito(V2ComiteSolicitudesGrupalesState state) {
    final mensaje = state.successMsg.trim().isNotEmpty
        ? state.successMsg.trim()
        : 'Las actas del grupo se aprobaron.';
    final nombres = state.responsables
        .map((r) => r.nombre.trim())
        .where((n) => n.isNotEmpty)
        .toList();
    if (nombres.isEmpty) return mensaje;
    final etiqueta = nombres.length > 1 ? 'Responsables' : 'Responsable';
    return '$mensaje\n\n$etiqueta de siguiente nivel de aprobación: '
        '${nombres.join(', ')}.';
  }
}
