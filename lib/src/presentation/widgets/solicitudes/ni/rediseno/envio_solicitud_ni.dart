import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/datasource/image_asset/image_asset.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/pop_up/exit_confirmation_dialog.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custom_outline_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custon_elevated_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/sending_progress_view.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/sending_status_view.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/recordatorio_analisis_offline/recordatorio_analisis_offline.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Pantalla de envío de una solicitud NI (nueva menor, asalariado,
/// represtamo) con el rediseño 2026: enviando, error y éxito.
///
/// Nicaragua y Costa Rica, sin guarda de flavor: reemplaza para siempre a
/// `DownloadCatalogoLoading` + `OnErrorWidget` en estos envíos. Solo dibuja:
/// el envío, el listener de éxito y las fotos de cédula siguen en cada
/// sending widget.
class EnvioSolicitudNiView extends StatelessWidget {
  /// Etiqueta del AppBar, p. ej. `NUEVA MENOR`.
  final String tipoSolicitud;
  final Status status;
  final String mensajeExito;
  final String numeroSolicitud;
  final String mensajeError;
  final VoidCallback onReintentar;

  const EnvioSolicitudNiView({
    super.key,
    required this.tipoSolicitud,
    required this.status,
    required this.mensajeExito,
    required this.numeroSolicitud,
    required this.mensajeError,
    required this.onReintentar,
  });

  void _irAlInicio(BuildContext context) => context.pushReplacement('/');

  @override
  Widget build(BuildContext context) {
    final sinConexion = fallaEnvioSinConexion(context);
    return Scaffold(
      backgroundColor: RedesignColors.background,
      appBar: AppBar(
        backgroundColor: RedesignColors.background,
        surfaceTintColor: RedesignColors.background,
        elevation: 0,
        titleSpacing: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16, top: 6, bottom: 6),
          child: SendingCloseButton(
            onPressed: () {
              ExitConfirmationDialog(
                context: context,
                title: '¿Estás seguro de que quieres salir?',
                onYes: () => _irAlInicio(context),
              ).showDialog(context);
            },
          ),
        ),
        title: Text(
          tipoSolicitud,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
            color: RedesignColors.inkMuted,
          ),
        ),
      ),
      body: switch (status) {
        Status.inProgress => const SendingProgressView(
            lottieAsset: ImageAsset.nuevaMenorUploading,
            title: 'Enviando solicitud…',
            tint: RedesignColors.tealTint,
            accent: RedesignColors.teal,
          ),
        Status.done => SendingStatusView(
            artTint: RedesignColors.greenTint,
            art: const Icon(
              Icons.check_circle_outline_rounded,
              size: 60,
              color: RedesignColors.green,
            ),
            title: 'Solicitud enviada',
            message: mensajeExito.trim().isEmpty
                ? 'La solicitud quedó registrada correctamente.'
                : mensajeExito.trim(),
            steps: const [
              SendingStep(
                label: 'Solicitud registrada en el servidor',
                state: SendingStepState.done,
              ),
            ],
            value: numeroSolicitud,
            actions: [
              CustomElevatedButton(
                text: 'Ir al inicio',
                color: RedesignColors.green,
                onPressed: () => _irAlInicio(context),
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
            title: 'La solicitud no se pudo enviar',
            message: 'Los datos siguen en el formulario. Puedes reintentar o '
                'regresar para revisarlos.',
            errorDetail: mensajeError,
            // Falló por falta de conexión (solo NI, no CR): el análisis se
            // puede llenar offline mientras tanto (solicitud sin número).
            extra: sinConexion
                ? recordatorioAnalisisOfflineNota(margin: EdgeInsets.zero)
                : null,
            actions: [
              CustomElevatedButton(
                text: 'Reintentar',
                color: RedesignColors.green,
                onPressed: onReintentar,
              ),
              if (sinConexion) const BotonIrAnalisisOffline(),
              CustomOutLineButton(
                text: 'Regresar al formulario',
                color: RedesignColors.border,
                textColor: RedesignColors.ink,
                borderRadius: 12,
                onPressed: () => context.pop(),
              ),
            ],
          ),
        _ => const SizedBox.shrink(),
      },
    );
  }
}
