// ignore_for_file: deprecated_member_use

import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/rueda_fecha_sheet.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:core_financiero_app/src/config/helpers/class_validator/class_validator.dart';
import 'package:core_financiero_app/src/config/helpers/formatter/dash_formater.dart';
import 'package:core_financiero_app/src/config/helpers/snackbar/custom_snackbar.dart';
import 'package:core_financiero_app/src/config/helpers/uppercase_text/uppercase_text_formatter.dart';
import 'package:core_financiero_app/src/config/theme/app_colors.dart';
import 'package:core_financiero_app/src/datasource/origin/origin.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/responses/represtamo_responses_local_db.dart';
import 'package:core_financiero_app/src/presentation/bloc/geolocation/geolocation_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/lang/lang_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/solicitudes/solicitud_represtamo/solicitud_represtamo_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/pop_up/custom_alert_dialog.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/expandable/expansion_tile.dart';
import 'package:core_financiero_app/src/utils/extensions/lang/lang_extension.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/campo_texto_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/dropdown_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/seccion_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/navegacion_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/rediseno_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/lista_solicitud_ni.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

class ReprestamoOfflineForm1 extends StatefulWidget {
  final PageController controller;
  final ReprestamoResponsesLocalDb solicitud;
  const ReprestamoOfflineForm1({
    super.key,
    required this.controller,
    required this.solicitud,
  });

  @override
  State<ReprestamoOfflineForm1> createState() => _ReprestamoOfflineForm1State();
}

class _ReprestamoOfflineForm1State extends State<ReprestamoOfflineForm1>
    with AutomaticKeepAliveClientMixin {
  DateTime? _selectedDate;

  Future<void> selectDate(BuildContext context) async {
    final DateTime? picked = await showRuedaFechaSheet(
      tipo: TipoFecha.vencimiento,
      titulo: 'Vencimiento del documento',
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1930),
      lastDate: DateTime(2101),
      locale: Locale(context.read<LangCubit>().state.currentLang.languageCode),
    );
    if (picked != null && picked != _selectedDate) {
      if (!context.mounted) return;
      if (picked.isBefore(DateTime.now())) {
        CustomAlertDialog(
          onDone: () => context.pop(),
          context: context,
          title: 'La Fecha no puede ser antes a la fecha actual',
        ).showDialog(context, dialogType: DialogType.warning);
        return;
      }
      _selectedDate = picked;
      setState(() {});
    }
  }

  String? initialValue;
  String? departamentoEmisor;

  String? tipoPersonaCredito;
  Item? tipoDocumento;
  String? tipoPersonaCreditoVer;
  String? celularReprestamo;
  String? locationLatitude;
  String? locationLongitude;
  String? cedula;
  String? ubicacion;
  String? nombreCliente;

  @override
  void initState() {
    super.initState();
    tipoPersonaCredito = widget.solicitud.objTipoPersonaId;
    tipoPersonaCreditoVer = widget.solicitud.objTipoPersonaIdVer;
    tipoDocumento = Item(
      name: widget.solicitud.objTipoDocumentoIdVer ?? '',
      value: widget.solicitud.objTipoDocumentoId,
    );
    celularReprestamo = widget.solicitud.celularReprestamo;
    cedula = widget.solicitud.cedula;
    ubicacion = widget.solicitud.ubicacion;
    nombreCliente = widget.solicitud.nombreCompletoCliente;
    context.read<SolicitudReprestamoCubit>().initAutoSave(
          uuid: widget.solicitud.uuid,
        );

    context.read<SolicitudReprestamoCubit>().onFieldChanged(
          () => context.read<SolicitudReprestamoCubit>().state.copyWith(
                objTipoPersonaId: tipoPersonaCredito,
                objTipoPersonaIdVer: tipoPersonaCreditoVer,
                objTipoDocumentoId: tipoDocumento?.value,
                objTipoDocumentoIdVer: tipoDocumento?.name,
                celularReprestamo: celularReprestamo,
                cedula: cedula,
                ubicacion: ubicacion,
                nombreCompletoCliente: nombreCliente,
              ),
        );
  }

  final formKey = GlobalKey<FormState>();
  String countryCode = '+505';
  String celularCode = '+505';
  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocConsumer<GeolocationCubit, GeolocationState>(
      listener: (context, state) {
        if (state is OnGeolocationPermissionDenied) {
          CustomAlertDialog(
            context: context,
            title: 'No se ha concedido el permiso de ubicación',
            onDone: () => context.pop(),
          ).showDialog(context);
        }
        if (state is OnGeolocationServiceDisabled) {
          CustomAlertDialog(
            context: context,
            title: 'Gps de dispositivo desactivado',
            onDone: () => context.pop(),
          ).showDialog(context);
        }
        if (state is OnGeolocationServiceError) {
          CustomAlertDialog(
            context: context,
            title: state.errorMsg,
            onDone: () => context.pop(),
          ).showDialog(context, dialogType: DialogType.error);
        }
        if (state is OnGeolocationSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            customSnackbar(
              icon: const Icon(
                Icons.location_pin,
                color: Colors.white,
              ),
              title: 'Ubicacion registrada exitosamente',
            ),
          );
        }
      },
      builder: (context, state) {
        final cubit = context.read<SolicitudReprestamoCubit>();
        return SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Form(
            key: formKey,
            child: Column(
              children: [
                if ((widget.solicitud.errorMsg ?? '').isNotEmpty) ...[
                  const Gap(30),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                    child: ExpansionTitleCustom(
                      title: Text(
                        'Motivo de error de la solicitud',
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                      finalStep: true,
                      children: [
                        Text(widget.solicitud.errorMsg ?? 'N/A'),
                      ],
                    ),
                  ),
                ],
                SizedBox(height: usaRedisenoSolicitudNi() ? 16 : 30),
                SeccionSolicitudNi(
                  titulo: 'Datos del cliente',
                  icono: Icons.badge_outlined,
                  color: RedesignColors.purple,
                  colorFondo: RedesignColors.purpleTint,
                  espacioFinalLegacy: 30,
                  children: [
                    CampoTextoSolicitudNi(
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                      ],
                      initialValue: nombreCliente,
                      onChange: (value) {
                        nombreCliente = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            nombreCompletoCliente: nombreCliente,
                          ),
                        );
                        setState(() {});
                      },
                      icon: Icon(
                        Icons.person,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Nombre del cliente',
                      isRequired: false,
                      isValid: null,
                    ),
                    const Gap(30),
                    DropdownSolicitudNi(
                      selectedItem: Item(
                        name: tipoPersonaCredito ?? '',
                        value: tipoPersonaCredito,
                      ),
                      hintText: 'Tipo de Persona',
                      codigo: 'TIPOSPERSONACREDITO',
                      onChanged: (item) {
                        if (item == null || !mounted) return;
                        tipoPersonaCredito = item.value;
                        tipoPersonaCreditoVer = item.name;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objTipoPersonaId: tipoPersonaCredito,
                            objTipoPersonaIdVer: tipoPersonaCreditoVer,
                          ),
                        );
                      },
                      title: 'Tipo de Persona',
                      validator: (value) =>
                          ClassValidator.validateRequired(value?.value),
                    ),
                    const Gap(30),
                    DropdownSolicitudNi(
                      selectedItem: Item(
                        name: tipoDocumento?.value ?? '',
                        value: tipoDocumento?.value,
                      ),
                      hintText: 'Tipo de Documento',
                      codigo: 'TIPODOCUMENTOPERSONA',
                      onChanged: (item) {
                        if (item == null || !mounted) return;
                        tipoDocumento = item;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objTipoDocumentoId: tipoDocumento?.value,
                            objTipoDocumentoIdVer: tipoDocumento?.name,
                          ),
                        );
                      },
                      title: 'Tipo de Documento',
                      validator: (value) =>
                          ClassValidator.validateRequired(value?.value),
                    ),
                    const Gap(30),
                    CampoTextoSolicitudNi(
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      initialValue: cedula,
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                      ],
                      icon: Icon(
                        Icons.credit_card,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Cedula',
                      isRequired: true,
                      hintText: 'Ingresa Cedula',
                      isValid: null,
                      onChange: (value) {
                        cedula = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            cedula: cedula,
                          ),
                        );
                        setState(() {});
                      },
                    ),
                  ],
                ),
                SeccionSolicitudNi(
                  titulo: 'Contacto y ubicación',
                  icono: Icons.phone_outlined,
                  color: RedesignColors.teal,
                  colorFondo: RedesignColors.tealTint,
                  espacioFinalLegacy: 30,
                  children: [
                    CampoTextoSolicitudNi(
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      initialValue: celularReprestamo!,
                      icon: Icon(
                        Icons.smartphone,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Celular',
                      textInputType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        DashFormatter(),
                        LengthLimitingTextInputFormatter(9),
                      ],
                      onChange: (value) {
                        celularReprestamo = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            celularReprestamo: celularReprestamo,
                          ),
                        );
                        setState(() {});
                      },
                      hintText: 'Ingresa Celular Represtamo',
                      isValid: null,
                      isRequired: true,
                    ),
                    const Gap(30),
                    Container(
                      padding: usaRedisenoSolicitudNi()
                          ? EdgeInsets.zero
                          : const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 5,
                            ),
                      child: ListaSolicitudNi(
                        dropdownColor: Colors.white,
                        isContainIcon: true,
                        title: 'Ubicación',
                        items: Origin.comunidades,
                        onChanged: (item) {
                          if (item == null) return;
                          ubicacion = item.nombre;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              ubicacion: item.nombre,
                            ),
                          );
                          setState(() {});
                        },
                        toStringItem: (item) {
                          return item.nombre;
                        },
                        hintText: ubicacion ?? 'input.select_option'.tr(),
                        validator: (value) =>
                            ClassValidator.validateRequired(ubicacion),
                      ),
                    ),
                  ],
                ),
                NavegacionSolicitudNi(
                  onSiguiente: () async {
                    if (!formKey.currentState!.validate()) return;

                    widget.controller.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeIn,
                    );
                  },
                  onSalir: () {
                    context.pushReplacement('/solicitudes');
                  },
                  textoSecundarioLegacy: 'Cancelar',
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
