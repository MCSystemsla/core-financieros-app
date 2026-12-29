// ignore_for_file: deprecated_member_use

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:core_financiero_app/src/config/helpers/formatter/dash_formater.dart';
import 'package:core_financiero_app/src/config/helpers/uppercase_text/uppercase_text_formatter.dart';
import 'package:core_financiero_app/src/config/theme/app_colors.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/responses/represtamo_responses_local_db.dart';
import 'package:core_financiero_app/src/presentation/bloc/internet_connection/internet_connection_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/solicitudes/solicitud_represtamo/solicitud_represtamo_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/pop_up/custom_alert_dialog.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/represtamo/sending/represtamo_sending_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/campo_texto_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/dropdown_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/seccion_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/navegacion_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/rediseno_solicitud_ni.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/recordatorio_analisis_offline/recordatorio_analisis_offline.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

class ReprestamoOfflineForm5 extends StatefulWidget {
  final PageController controller;
  final ReprestamoResponsesLocalDb solicitud;
  const ReprestamoOfflineForm5(
      {super.key, required this.controller, required this.solicitud});

  @override
  State<ReprestamoOfflineForm5> createState() => _ReprestamoOfflineForm5State();
}

class _ReprestamoOfflineForm5State extends State<ReprestamoOfflineForm5>
    with AutomaticKeepAliveClientMixin {
  String? beneficiarioSeguro;
  String? cedulaBeneficiarioSeguro;
  Item? parentesco;
  String? beneficiarioSeguro1;
  String? cedulaBeneficiarioSeguro1;
  String? parentescoBeneficiarioSeguro1;
  String? telefonoBeneficiario;
  String? telefonoBeneficiario1;
  final formKey = GlobalKey<FormState>();
  String telefonoBeneficiarioCode = '+505';
  String telefonoBeneficiario1Code = '+505';
  Item? sector;
  @override
  void initState() {
    super.initState();
    final solicitud = widget.solicitud;
    sector = Item(
      name: solicitud.objSectorIdVer!,
      value: solicitud.objSectorId,
    );
    beneficiarioSeguro = solicitud.beneficiarioSeguro;
    cedulaBeneficiarioSeguro = solicitud.cedulaBeneficiarioSeguro;
    parentesco = Item(
      name: solicitud.objParentescoBeneficiarioSeguroIdVer!,
      value: solicitud.objParentescoBeneficiarioSeguroId,
    );
    telefonoBeneficiario = solicitud.telefonoBeneficiario;

    context.read<SolicitudReprestamoCubit>().onFieldChanged(
          () => context.read<SolicitudReprestamoCubit>().state.copyWith(
                objSectorId: sector?.value,
                objSectorIdVer: sector?.name,
                beneficiarioSeguro: beneficiarioSeguro,
                cedulaBeneficiarioSeguro: cedulaBeneficiarioSeguro,
                objParentescoBeneficiarioSeguroId: parentesco?.value,
                objParentescoBeneficiarioSeguroIdVer: parentesco?.name,
                telefonoBeneficiario: telefonoBeneficiario,
              ),
        );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final cubit = context.read<SolicitudReprestamoCubit>();
    return BlocBuilder<InternetConnectionCubit, InternetConnectionState>(
      builder: (context, state) {
        return SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Form(
            key: formKey,
            child: Column(
              children: [
                SizedBox(height: usaRedisenoSolicitudNi() ? 16 : 20),
                SeccionSolicitudNi(
                  titulo: 'Sector',
                  icono: Icons.category_outlined,
                  color: RedesignColors.indigo,
                  colorFondo: RedesignColors.indigoTint,
                  espacioFinalLegacy: 20,
                  children: [
                    DropdownSolicitudNi(
                      selectedItem: sector,
                      hintText: 'Selecciona una opcion',
                      codigo: 'SECTORECONOMICO',
                      title: 'Sector',
                      onChanged: (item) {
                        if (item == null) return;
                        sector = item;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objSectorId: item.value,
                            objSectorIdVer: item.name,
                          ),
                        );
                      },
                    ),
                  ],
                ),
                SeccionSolicitudNi(
                  titulo: 'Beneficiario del seguro',
                  icono: Icons.health_and_safety_outlined,
                  color: RedesignColors.teal,
                  colorFondo: RedesignColors.tealTint,
                  espacioFinalLegacy: 20,
                  children: [
                    CampoTextoSolicitudNi(
                      initialValue: beneficiarioSeguro,
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                      ],
                      maxLength: 40,
                      icon: Icon(
                        Icons.family_restroom,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Nombre Beneficiario Seguro',
                      hintText: 'Ingresa Nombre Beneficiario Seguro',
                      isValid: null,
                      onChange: (value) {
                        beneficiarioSeguro = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            beneficiarioSeguro: beneficiarioSeguro,
                          ),
                        );
                      },
                    ),
                    const Gap(20),
                    CampoTextoSolicitudNi(
                      initialValue: cedulaBeneficiarioSeguro,
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                      ],
                      maxLength: 16,
                      icon: Icon(
                        Icons.credit_card,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Cedula Beneficiario Seguro',
                      hintText: 'Ingresa Cedula Beneficiario Seguro',
                      isValid: null,
                      onChange: (value) {
                        cedulaBeneficiarioSeguro = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            cedulaBeneficiarioSeguro: cedulaBeneficiarioSeguro,
                          ),
                        );
                      },
                    ),
                    const Gap(20),
                    DropdownSolicitudNi(
                      selectedItem: parentesco,
                      hintText: 'Selecciona una opcion',
                      codigo: 'PARENTESCO',
                      title: 'Parentesco Beneficiario Seguro',
                      // hintText: 'Ingresa Parentesco Beneficiario Seguro',
                      onChanged: (item) {
                        if (item == null) return;
                        parentesco = item;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objParentescoBeneficiarioSeguroId: item.value,
                            objParentescoBeneficiarioSeguroIdVer: item.name,
                          ),
                        );
                      },
                    ),
                    const Gap(20),
                    CampoTextoSolicitudNi(
                      initialValue: telefonoBeneficiario,
                      isRequired: false,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        DashFormatter(),
                        LengthLimitingTextInputFormatter(9),
                      ],
                      icon: Icon(
                        Icons.phone,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Telefono Beneficiario',
                      textInputType: TextInputType.phone,
                      hintText: 'Ingresa Telefono Beneficiario',
                      isValid: null,
                      onChange: (value) {
                        telefonoBeneficiario = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            telefonoBeneficiario: telefonoBeneficiario,
                          ),
                        );
                      },
                    ),
                  ],
                ),
                NavegacionSolicitudNi(
                  onSiguiente: () {
                    if (!formKey.currentState!.validate()) return;
                    cubit.onFieldChanged(
                      () => cubit.state.copyWith(
                        isDone: true,
                        isOffline: !state.isConnected,
                      ),
                    );
                    final isOffline = state.connectionStatus ==
                            ConnectionStatus.disconnected ||
                        state.connectionStatus ==
                            ConnectionStatus.handleOfflineActivation;
                    if (isOffline) {
                      cubit.onFieldChanged(
                        () => cubit.state.copyWith(
                          errorMsg: 'No tienes conexion a internet',
                        ),
                      );
                      CustomAlertDialog(
                        context: context,
                        title:
                            'No tienes conexion a internet, La solicitud se a guardado de manera local',
                        descripcion: recordatorioAnalisisOfflineNota(),
                        accionSecundaria: accionIrAnalisisOffline(context),
                        onDone: () => context.pushReplacement('/solicitudes'),
                      ).showDialog(context, dialogType: DialogType.infoReverse);
                      return;
                    }

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (ctx) => BlocProvider.value(
                          value: context.read<SolicitudReprestamoCubit>(),
                          child: ReprestamoSendingWidget(
                            solicitudId: context
                                .read<SolicitudReprestamoCubit>()
                                .state
                                .idLocalResponse,
                          ),
                        ),
                      ),
                    );
                  },
                  textoSiguiente: 'Enviar Solicitud',
                  onAtras: () {
                    widget.controller.previousPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeIn,
                    );
                  },
                  textoSecundarioLegacy: 'Atras',
                  espacioEntreBotonesLegacy: 10,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  bool get wantKeepAlive => true;
}
