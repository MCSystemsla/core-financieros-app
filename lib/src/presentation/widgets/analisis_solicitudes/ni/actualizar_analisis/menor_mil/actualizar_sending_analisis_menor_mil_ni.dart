import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/datasource/image_asset/image_asset.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_menor_mil_ni/actualizar_analisis_menor_mil_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:core_financiero_app/src/presentation/screens/cartera/analisis_solicitudes/ni/actualizar_analisis/actualizar_analisis_ni_interceptor.dart';
import 'package:core_financiero_app/src/presentation/screens/cartera/analisis_solicitudes/analisis_solicitudes_interceptor_type.dart';
import 'package:core_financiero_app/src/presentation/widgets/pop_up/exit_confirmation_dialog.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custom_outline_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custon_elevated_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/sending_status_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ActualizarSendingAnalisisMenorMilNi extends StatefulWidget {
  final AnalisisSolicitudesInterceptorType tipoSolicitud;
  const ActualizarSendingAnalisisMenorMilNi(
      {super.key, required this.tipoSolicitud});

  @override
  State<ActualizarSendingAnalisisMenorMilNi> createState() =>
      _SendingAnalisisReprestamoHnState();
}

class _SendingAnalisisReprestamoHnState
    extends State<ActualizarSendingAnalisisMenorMilNi> {
  @override
  void initState() {
    super.initState();
    context.read<ActualizarAnalisisMenorMilNiCubit>().enviar(
          esReprestamo: widget.tipoSolicitud ==
              AnalisisSolicitudesInterceptorType.represtamo,
        );
  }

  /// Con éxito: cierra el formulario y vuelve a la lista, que se refresca.
  void _volverALista() => ActualizarAnalisisNiInterceptor.volverALista(context);

  /// Sin éxito: vuelve al formulario, que conserva los datos.
  void _volverAlFormulario() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ActualizarAnalisisMenorMilNiCubit,
        ActualizarAnalisisMenorMilNiState>(
      listener: (context, state) {},
      builder: (context, state) {
        final numeroSolicitud =
            state.numeroSolicitud == 0 ? '' : state.numeroSolicitud.toString();

        return PopScope(
          // Tras el éxito no se vuelve al formulario: reenviarlo duplicaría las
          // filas nuevas (van con ID 0).
          canPop: state.status != Status.done,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _volverALista();
          },
          child: Scaffold(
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
                      onYes: () {
                        Navigator.of(context).pop();
                        state.status == Status.done
                            ? _volverALista()
                            : _volverAlFormulario();
                      },
                    ).showDialog(context);
                  },
                ),
              ),
              title: const Text(
                'ANÁLISIS NUEVAMENOR',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                  color: RedesignColors.inkMuted,
                ),
              ),
            ),
            body: switch (state.status) {
              Status.inProgress => SendingStatusView(
                  artTint: RedesignColors.tealTint,
                  art: const SendingStatusLottie(
                    asset: ImageAsset.nuevaMenorUploading,
                  ),
                  title: 'Actualizando análisis…',
                  message:
                      'No cierres la app. Esto suele tardar menos de un minuto.',
                  steps: const [
                    SendingStep(
                      label: 'Enviando cambios al servidor',
                      state: SendingStepState.active,
                    ),
                    SendingStep(label: 'Registrando inventario'),
                    SendingStep(label: 'Registrando referencias'),
                  ],
                  value: numeroSolicitud,
                ),
              Status.done => SendingStatusView(
                  artTint: RedesignColors.greenTint,
                  art: const SendingStatusLottie(
                    asset: ImageAsset.nuevaMenorSuccess,
                    repeat: false,
                  ),
                  title: 'Análisis actualizado',
                  message:
                      'Los cambios del análisis quedaron guardados en el servidor.',
                  steps: const [
                    SendingStep(
                      label: 'Cambios enviados al servidor',
                      state: SendingStepState.done,
                    ),
                    SendingStep(
                      label: 'Inventario registrado',
                      state: SendingStepState.done,
                    ),
                    SendingStep(
                      label: 'Referencias registradas',
                      state: SendingStepState.done,
                    ),
                  ],
                  value: numeroSolicitud,
                  actions: [
                    CustomElevatedButton(
                      text: 'Volver a análisis',
                      color: RedesignColors.green,
                      onPressed: _volverALista,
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
                  title: 'Análisis no se pudo actualizar',
                  message:
                      'Los cambios siguen en el formulario: puedes reintentar sin perder los datos.',
                  errorDetail: state.errorMsg,
                  value: numeroSolicitud,
                  actions: [
                    CustomElevatedButton(
                      text: 'Reintentar envío',
                      color: RedesignColors.green,
                      onPressed: () {
                        context
                            .read<ActualizarAnalisisMenorMilNiCubit>()
                            .enviar(
                              esReprestamo: widget.tipoSolicitud ==
                                  AnalisisSolicitudesInterceptorType.represtamo,
                            );
                      },
                    ),
                    CustomOutLineButton(
                      text: 'Volver',
                      color: RedesignColors.border,
                      textColor: RedesignColors.ink,
                      borderRadius: 12,
                      onPressed: _volverAlFormulario,
                    ),
                  ],
                ),
              _ => const SizedBox.shrink(),
            },
          ),
        );
      },
    );
  }
}
