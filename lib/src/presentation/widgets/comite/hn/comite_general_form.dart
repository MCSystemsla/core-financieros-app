import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:core_financiero_app/src/config/theme/app_colors.dart';
import 'package:core_financiero_app/src/datasource/comite/comite_solicitud_response.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:core_financiero_app/src/presentation/screens/cartera/comite/hn/form/comite_creditos_pendientes_screen.dart';
import 'package:core_financiero_app/src/presentation/widgets/comite/hn/comite_datos_del_credito_form.dart';
import 'package:core_financiero_app/src/presentation/widgets/comite/hn/comite_parametros_form_2.dart';
import 'package:core_financiero_app/src/presentation/widgets/comite/hn/comite_parametros_form_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/comite/hn/comite_servicios_acta_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/comite/hn/comite_user_info.dart';
import 'package:core_financiero_app/src/presentation/widgets/comite/hn/modal/open_motivo_rechazo_sheet.dart';
import 'package:core_financiero_app/src/presentation/widgets/pop_up/custom_alert_dialog.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custon_elevated_button.dart';
import 'package:dismissible_page/dismissible_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../bloc/comite/comite_aprobacion/comite_aprobacion_cubit.dart';
import '../../../bloc/comite/comite_calculo_datos/comite_calculo_datos_cubit.dart';
import '../../../bloc/comite/comite_rechazar_acta/comite_rechazar_acta_cubit.dart';

class ComiteGeneralForm extends StatefulWidget {
  final PageController pageController;
  final ComiteSolicitudData data;
  final int actaId;

  /// Cédula del cliente; se usa para pedir sus créditos pendientes.
  final String cedula;
  final String tipoSolicitud;
  const ComiteGeneralForm({
    super.key,
    required this.pageController,
    required this.data,
    required this.actaId,
    required this.cedula,
    required this.tipoSolicitud,
  });
  @override
  State<ComiteGeneralForm> createState() => _ComiteGeneralFormState();
}

class _ComiteGeneralFormState extends State<ComiteGeneralForm>
    with AutomaticKeepAliveClientMixin {
  final formKey = GlobalKey<FormState>();
  bool isCalcularDatosClicked = false;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return SafeArea(
      child: Form(
        key: formKey,
        child: Column(
          children: [
            Expanded(child: _buildFormContent()),
            _buildFooterButtons(
              numeroSolicitud: widget.data.numeroSolicitud ?? '',
              tipoSolicitud: widget.tipoSolicitud,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormContent() {
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Gap(20),
          Padding(
            padding: const EdgeInsets.only(left: 16, top: 20),
            child: Text(
              'General',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
          ComiteUserInfoWidget(data: widget.data),
          ComiteParametrosForm(data: widget.data),
          const Gap(12),
          ComiteDatosDelCreditoForm(data: widget.data),
          // const Gap(12),
          // ComiteComisionEnDesembolsoForm(
          //   data: widget.data,
          //   numeroSolicitud:
          //       int.tryParse(widget.data.numeroSolicitud ?? '') ?? 0,
          //   tipoSolicitud: widget.tipoSolicitud,
          // ),
          const Gap(12),
          ComiteParametrosForm2(data: widget.data),
        ],
      ),
    );
  }

  Widget _buildFooterButtons({
    required String numeroSolicitud,
    required String tipoSolicitud,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          // _buildCalcularButton(),
          const Gap(20),
          _buildAgregarServiciosButton(),
          const Gap(20),
          _buildRechazarActaButton(
            numeroSolicitud: numeroSolicitud,
            tipoSolicitud: tipoSolicitud,
          ),
        ],
      ),
    );
  }

  Widget _buildAgregarServiciosButton() {
    return BlocBuilder<ComiteAprobacionCubit, ComiteAprobacionState>(
      builder: (context, state) {
        return SizedBox(
          width: double.infinity,
          child: CustomElevatedButton(
            // ignore: deprecated_member_use
            color: AppColors.greenLatern.withOpacity(0.4),
            text: 'Agregar Servicios',
            onPressed: () => _onAgregarServiciosPressed(state),
          ),
        );
      },
    );
  }

  Widget _buildRechazarActaButton({
    required String numeroSolicitud,
    required String tipoSolicitud,
  }) {
    return BlocConsumer<ComiteRechazarActaCubit, ComiteRechazarActaState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == Status.done) {
          CustomAlertDialog(
            context: context,
            title: state.successMessage,
            onDone: () => context.pop(),
          ).showDialog(
            context,
            dialogType: DialogType.success,
          );
        }
        if (state.status == Status.error) {
          CustomAlertDialog(
            context: context,
            title: state.errorMsg,
            onDone: () => context.pop(),
          ).showDialog(
            context,
            dialogType: DialogType.warning,
          );
        }
      },
      builder: (context, state) {
        return SizedBox(
          width: double.infinity,
          child: CustomElevatedButton(
              enabled: state.status != Status.inProgress,
              icon: const Icon(
                Icons.close,
                color: Colors.white,
              ),
              // ignore: deprecated_member_use
              color: Colors.red,
              text: state.status == Status.inProgress
                  ? 'Rechazando...'
                  : 'Rechazar Acta',
              onPressed: () async {
                final motivoRechazo = await openMotivoRechazoSheet(context);
                if (motivoRechazo == null) return;
                if (!context.mounted) return;
                context.read<ComiteRechazarActaCubit>().rechazarActa(
                      numeroSolicitud: int.parse(numeroSolicitud),
                      observacion: motivoRechazo,
                      tipoSolicitud: tipoSolicitud,
                    );
              }),
        );
      },
    );
  }

  void _onAgregarServiciosPressed(ComiteAprobacionState state) {
    if (!formKey.currentState!.validate()) {
      CustomAlertDialog(
        context: context,
        title: 'Debes completar los campos requeridos para continuar.',
        onDone: () => context.pop(),
      ).showDialog(context, dialogType: DialogType.warning);
      return;
    }

    // Primero los créditos pendientes (SPEC 18). Al terminar, esa pantalla se
    // reemplaza por la de servicios, así el back desde servicios vuelve aquí.
    final aprobacionCubit = context.read<ComiteAprobacionCubit>();
    context.pushTransparentRoute(
      ComiteCreditosPendientesScreen(
        cedula: widget.cedula,
        numeroSolicitud: state.numeroSolicitud,
        montoActa: state.monto,
        onContinuar: (creditosContext, total, cantidad) {
          if (!mounted) return;
          aprobacionCubit.onFieldChanged(
            () => aprobacionCubit.state.copyWith(
              totalCreditosPendientes: total,
              cantidadCreditosPendientes: cantidad,
            ),
          );
          final serviciosActa = _buildServiciosActa();
          Navigator.of(creditosContext).pushReplacement(
            TransparentRoute(
              builder: (_) => serviciosActa,
              backgroundColor: Colors.transparent,
              transitionDuration: _transicion,
              reverseTransitionDuration: _transicion,
            ),
          );
        },
      ),
    );
    setState(() {
      isCalcularDatosClicked = false;
    });
  }

  /// La misma duración que usa `pushTransparentRoute` por defecto.
  static const _transicion = Duration(milliseconds: 250);

  /// Pantalla de servicios del acta con los cubits de este formulario. Lee el
  /// estado de aprobación al momento de llamarla. Los servicios usan el monto
  /// del acta, sin restar los créditos pendientes (SPEC 18).
  Widget _buildServiciosActa() {
    final aprobacionCubit = context.read<ComiteAprobacionCubit>();
    final cubitCalculos = context.read<ComiteCalculoDatosCubit>();
    final state = aprobacionCubit.state;

    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: aprobacionCubit),
        BlocProvider.value(value: cubitCalculos),
      ],
      child: ComiteServiciosActaWidget(
        actaId: widget.actaId,
        fechaPrimerPago: DateTime.parse(cubitCalculos.state.fechaPrimerPago),
        comiteId: widget.data.id ?? 0,
        numeroSolicitud: state.numeroSolicitud,
        capitalAdeudado: 0,
        montoCredito: state.monto,
        plazoCredito: state.plazo,
        primaSegurosDanios: 0,
        tipoSolicitud: state.tipoSolicitudCodigo,
        // Values come from the acta; the calcular-datos step was removed.
        porcentajeComision: widget.data.tasaComision?.toDouble() ?? 0,
        montoSeguro: widget.data.montoSeguroVida?.toDouble() ?? 0,
        montoSinComision: state.monto,
        // Not available in the acta.
        montoTelemedicinaAprobada: 0,
        seguroMapfre: 0,
        porcentajeSaldoDeudorAprobado: widget.data.tasaSaldoDeudor ?? 0,
        tasaInteresCorriente: state.tasaInteresCorriente,
        tasaInteresMoratorio:
            widget.data.tasaInteresMoratorio?.toDouble() ?? 0,
        seguoMemorialMensual: 0,
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}
