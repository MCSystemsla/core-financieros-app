// ignore_for_file: deprecated_member_use

import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/rueda_fecha_sheet.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/config/helpers/class_validator/class_validator.dart';
import 'package:core_financiero_app/src/config/helpers/uppercase_text/uppercase_text_formatter.dart';
import 'package:core_financiero_app/src/config/theme/app_colors.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/catalogo/catalogo_local_db.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/responses/responses_local_db.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/solicitudes_db_service.dart';
import 'package:core_financiero_app/src/presentation/bloc/lang/lang_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/solicitudes/solicitud_nueva_menor/solicitud_nueva_menor_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/pop_up/custom_alert_dialog.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/catalogo/catalogo_valor_nacionalidad.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/expandable/expansion_tile.dart';
import 'package:core_financiero_app/src/utils/extensions/date/date_extension.dart';
import 'package:core_financiero_app/src/utils/extensions/lang/lang_extension.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/campo_texto_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/dropdown_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/catalogo_pais_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/seccion_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/navegacion_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/rediseno_solicitud_ni.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

class NuevaMenorOffline1 extends StatefulWidget {
  final PageController pageController;
  final ResponseLocalDb responseLocalDb;
  const NuevaMenorOffline1({
    super.key,
    required this.responseLocalDb,
    required this.pageController,
  });

  @override
  State<NuevaMenorOffline1> createState() => _NuevaMenorOffline1State();
}

class _NuevaMenorOffline1State extends State<NuevaMenorOffline1>
    with AutomaticKeepAliveClientMixin {
  String? initialValue;
  String? departamentoEmisor;
  DateTime? _selectedDate;
  DateTime? selectedDateFechaVencimiento;

  String? tipoPersonaCredito;
  String? tipoPersonaCreditoVer;
  String? nombre1;
  String? nombre2;
  String? apellido1;
  String? apellido2;
  String? tipoDocumento;
  String? tipoDocumentoVer;
  String? paisEmisor;
  String? paisEmisorVer;
  String? paisNacimiento;
  String? paisNacimientoVer;
  String? fechaVencimientoCedula;
  String? sexo;
  String? sexoVer;
  String? escolaridad;
  String? escolaridadVer;
  String? email;
  String? cedula;
  String? fechaEmisionCedula;
  String? fechaNacimiento;
  String? nacionalidad;
  String? cantidadHijos;
  String? nombrePublicoController;
  String? telefonoController;
  String? celularController;
  String? emailController;
  String? uuid;
  CatalogoLocalDb? edadMinima;
  CatalogoLocalDb? edadMaxima;
  final formKey = GlobalKey<FormState>();

  Future<void> selectDate(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime eighteenYearsAgo =
        DateTime(now.year - 18, now.month, now.day);
    final DateTime? picked = await showRuedaFechaSheet(
      tipo: TipoFecha.nacimiento,
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1930),
      lastDate: eighteenYearsAgo,
      locale: Locale(context.read<LangCubit>().state.currentLang.languageCode),
    );
    if (picked != null && picked != _selectedDate) {
      if (!context.mounted) return;
      if (picked.isAfter(DateTime.now())) {
        CustomAlertDialog(
          onDone: () => context.pop(),
          context: context,
          title: 'La Fecha no puede ser antes a la fecha actual',
        ).showDialog(context, dialogType: DialogType.warning);
        return;
      }

      _selectedDate = picked;
      fechaNacimiento = picked.toUtc().toIso8601String();
      context.read<SolicitudNuevaMenorCubit>().onFieldChanged(
            () => context.read<SolicitudNuevaMenorCubit>().state.copyWith(
                  fechaNacimiento: fechaNacimiento,
                ),
          );
      setState(() {});
    }
  }

  Future<void> selectFechaEmisionDate(BuildContext context) async {
    final DateTime? picked = await showRuedaFechaSheet(
      tipo: TipoFecha.emision,
      titulo: 'Emisión del documento',
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1930),
      lastDate: DateTime(2101),
      locale: Locale(context.read<LangCubit>().state.currentLang.languageCode),
    );
    if (picked != null && picked != _selectedDate) {
      if (!context.mounted) return;
      if (picked.isAfter(DateTime.now())) {
        CustomAlertDialog(
          onDone: () => context.pop(),
          context: context,
          title: 'La Fecha no puede ser despues a la fecha actual',
        ).showDialog(context, dialogType: DialogType.warning);
        return;
      }
      fechaEmisionCedula = picked.toUtc().toIso8601String();
      context.read<SolicitudNuevaMenorCubit>().onFieldChanged(
            () => context.read<SolicitudNuevaMenorCubit>().state.copyWith(
                  fechaEmisionCedula: fechaEmisionCedula,
                ),
          );
      setState(() {});
    }
  }

  Future<void> selectDateFechaVencimiento(BuildContext context) async {
    final DateTime? fechaEmisionCedulaDate =
        DateTime.tryParse(fechaEmisionCedula ?? '0');
    final DateTime minFechaVencimiento = DateTime(
      fechaEmisionCedulaDate!.year + 10,
      fechaEmisionCedulaDate.month,
      fechaEmisionCedulaDate.day,
    );
    final DateTime? picked = await showRuedaFechaSheet(
      tipo: TipoFecha.vencimiento,
      titulo: 'Vencimiento del documento',
      context: context,
      initialDate: selectedDateFechaVencimiento,
      firstDate: tipoDocumento == 'CEDULAIDENTIDAD' && paisEmisor == 'NIC'
          ? minFechaVencimiento
          : DateTime(1930),
      lastDate: DateTime(2101),
      locale: Locale(context.read<LangCubit>().state.currentLang.languageCode),
    );
    if (picked != null && picked != selectedDateFechaVencimiento) {
      if (!context.mounted) return;
      if (picked.isBefore(DateTime.now())) {
        CustomAlertDialog(
          onDone: () => context.pop(),
          context: context,
          title: 'La Fecha no puede ser antes a la fecha actual',
        ).showDialog(context, dialogType: DialogType.warning);
        return;
      }
      setState(() {
        fechaVencimientoCedula = picked.toUtc().toIso8601String();
      });
      context.read<SolicitudNuevaMenorCubit>().onFieldChanged(
            () => context.read<SolicitudNuevaMenorCubit>().state.copyWith(
                  fechaVencimientoCedula: fechaVencimientoCedula,
                ),
          );
    }
  }

  @override
  void initState() {
    super.initState();
    uuid = widget.responseLocalDb.uuid;
    sexo = widget.responseLocalDb.objSexoId;
    sexoVer = widget.responseLocalDb.objSexoIdVer;
    fechaVencimientoCedula = widget.responseLocalDb.fechaVencimientoCedula;
    email = widget.responseLocalDb.email;
    tipoPersonaCredito = widget.responseLocalDb.tipoPersona;
    nombre1 = widget.responseLocalDb.nombre1;
    nombre2 = widget.responseLocalDb.nombre2;
    apellido1 = widget.responseLocalDb.apellido1;
    apellido2 = widget.responseLocalDb.apellido2;
    nombrePublicoController = widget.responseLocalDb.nombrePublico;
    telefonoController = widget.responseLocalDb.telefono;
    celularController = widget.responseLocalDb.celular;
    emailController = widget.responseLocalDb.email;
    tipoDocumento = widget.responseLocalDb.objTipoDocumentoId;
    cedula = widget.responseLocalDb.cedula;
    paisEmisor = widget.responseLocalDb.objPaisEmisorCedula;
    fechaEmisionCedula = widget.responseLocalDb.fechaEmisionCedula;
    fechaNacimiento = widget.responseLocalDb.fechaNacimiento;
    nacionalidad = widget.responseLocalDb.nacionalidad;
    paisNacimiento = widget.responseLocalDb.objPaisNacimientoId;
    escolaridad = widget.responseLocalDb.objEscolaridadId;
    tipoPersonaCreditoVer = widget.responseLocalDb.objTipoPersonaIdVer;
    tipoDocumentoVer = widget.responseLocalDb.objTipoDocumentoIdVer;
    paisEmisorVer = widget.responseLocalDb.objPaisEmisorCedulaVer;
    paisNacimientoVer = widget.responseLocalDb.objPaisNacimientoIdVer;
    escolaridadVer = widget.responseLocalDb.objEscolaridadIdVer;
    cantidadHijos = widget.responseLocalDb.cantidadHijos?.toString();
    edadMinima = global<ObjectBoxService>()
        .getParametroByName(nombre: 'EDADMINIMACLIENTE');
    edadMaxima = global<ObjectBoxService>()
        .getParametroByName(nombre: 'EDADMAXIMACLIENTE');
    context.read<SolicitudNuevaMenorCubit>().initAutoSave(uuid: uuid);

    context.read<SolicitudNuevaMenorCubit>().onFieldChanged(
          () => context.read<SolicitudNuevaMenorCubit>().state.copyWith(
                cantidadHijos: int.tryParse(cantidadHijos ?? '0'),
                objTipoDocumentoId: tipoDocumento,
                objTipoDocumentoIdVer: tipoDocumentoVer,
                tipoPersona: tipoPersonaCredito,
                objTipoPersonaId: tipoPersonaCredito,
                objTipoPersonaIdVer: tipoPersonaCreditoVer,
                cedula: cedula,
                objPaisEmisorCedula: paisEmisor,
                objPaisEmisorCedulaVer: paisEmisorVer,
                fechaEmisionCedula: fechaEmisionCedula,
                fechaVencimientoCedula: fechaVencimientoCedula,
                fechaNacimiento: fechaNacimiento,
                nacionalidad: nacionalidad,
                objPaisNacimientoId: paisNacimiento,
                objPaisNacimientoIdVer: paisNacimientoVer,
                objSexoId: sexo,
                objSexoIdVer: sexoVer,
                telefono: telefonoController,
                celular: celularController,
                email: emailController,
                objEscolaridadId: escolaridad,
                objEscolaridadIdVer: escolaridadVer,
                nombre1: nombre1,
                nombre2: nombre2,
                apellido1: apellido1,
                apellido2: apellido2,
                nombrePublico: nombrePublicoController,
              ),
        );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocBuilder<SolicitudNuevaMenorCubit, SolicitudNuevaMenorState>(
      builder: (context, state) {
        final cubit = context.read<SolicitudNuevaMenorCubit>();
        return SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Form(
            key: formKey,
            child: Column(
              children: [
                if ((widget.responseLocalDb.errorMsg ?? '').isNotEmpty) ...[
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
                        Text(widget.responseLocalDb.errorMsg ?? ''),
                      ],
                    ),
                  ),
                ],
                SizedBox(height: usaRedisenoSolicitudNi() ? 16 : 10),
                SeccionSolicitudNi(
                  titulo: 'Identidad',
                  icono: Icons.badge_outlined,
                  color: RedesignColors.purple,
                  colorFondo: RedesignColors.purpleTint,
                  espacioFinalLegacy: 30,
                  children: [
                    DropdownSolicitudNi(
                      selectedItem: Item(
                        name: tipoPersonaCreditoVer ?? '',
                        value: tipoPersonaCredito,
                      ),
                      hintText:
                          tipoPersonaCreditoVer ?? 'input.select_option'.tr(),
                      codigo: 'TIPOSPERSONACREDITO',
                      onChanged: (item) {
                        if (item == null || !mounted) return;
                        tipoPersonaCredito = item.value;
                        tipoPersonaCreditoVer = item.name;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            tipoPersona: tipoPersonaCredito,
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
                    CampoTextoSolicitudNi.withCounter(
                      maxLength: 40,
                      initialValue: nombre1,
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                      ],
                      icon: Icon(
                        Icons.person,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Nombre1',
                      textCapitalization: TextCapitalization.words,
                      onChange: (value) {
                        nombre1 = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            nombre1: nombre1,
                          ),
                        );

                        setState(() {});
                      },
                      hintText: 'Ingresa Nombre1',
                      isValid: null,
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                    ),
                    const Gap(30),
                    CampoTextoSolicitudNi.withCounter(
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                      ],
                      maxLength: 40,
                      icon: Icon(
                        Icons.person,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Nombre2',
                      initialValue: nombre2,
                      hintText: 'Ingresa Nombre2',
                      textCapitalization: TextCapitalization.words,
                      isValid: null,
                      onChange: (value) {
                        nombre2 = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            nombre2: nombre2,
                          ),
                        );
                        setState(() {});
                      },
                    ),
                    const Gap(30),
                    CampoTextoSolicitudNi.withCounter(
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                      ],
                      initialValue: apellido1,
                      maxLength: 40,
                      icon: Icon(
                        Icons.badge,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Apellido1',
                      hintText: 'Ingresa Apellido1',
                      textCapitalization: TextCapitalization.words,
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      isValid: null,
                      onChange: (value) {
                        apellido1 = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            apellido1: apellido1,
                          ),
                        );
                        setState(() {});
                      },
                    ),
                    const Gap(30),
                    CampoTextoSolicitudNi.withCounter(
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                      ],
                      initialValue: apellido2,
                      maxLength: 40,
                      icon: Icon(
                        Icons.badge,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Apellido2',
                      hintText: 'Ingresa Apellido2',
                      textCapitalization: TextCapitalization.words,
                      isValid: null,
                      onChange: (value) {
                        apellido2 = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            apellido2: apellido2,
                          ),
                        );
                        setState(() {});
                      },
                    ),
                    const Gap(30),
                    CampoTextoSolicitudNi(
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                      ],
                      icon: Icon(
                        Icons.person_2_rounded,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Nombre Publico',
                      textCapitalization: TextCapitalization.words,
                      // initialValue: nombrePublicoController.text,
                      hintText: 'Ingresa tu nombre publico',
                      isValid: null,
                      initialValue: nombrePublicoController,
                      onChange: (value) {
                        nombrePublicoController = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            nombrePublico: nombrePublicoController,
                          ),
                        );
                      },
                    ),
                  ],
                ),
                SeccionSolicitudNi(
                  titulo: 'Documento de identidad',
                  icono: Icons.credit_card_rounded,
                  color: RedesignColors.indigo,
                  colorFondo: RedesignColors.indigoTint,
                  espacioFinalLegacy: 30,
                  children: [
                    DropdownSolicitudNi(
                      enabled: true,
                      selectedItem: Item(
                        name: tipoDocumentoVer ?? '',
                        value: tipoDocumento,
                      ),
                      // initialValue: '',
                      hintText: tipoDocumentoVer ?? 'input.select_option'.tr(),
                      codigo: 'TIPODOCUMENTOPERSONA',
                      onChanged: (item) {
                        if (item == null || !mounted) return;
                        tipoDocumento = item.value;
                        tipoDocumentoVer = item.name;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objTipoDocumentoId: tipoDocumento,
                            objTipoDocumentoIdVer: tipoDocumentoVer,
                          ),
                        );
                        setState(() {});
                      },
                      title: 'Tipo Documento',
                    ),
                    const Gap(30),
                    CampoTextoSolicitudNi.withCounter(
                      maxLength: 16,
                      readOnly: true,
                      initialValue: cedula,
                      onChange: (value) {
                        cedula = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            cedula: value,
                          ),
                        );
                      },
                      icon: Icon(
                        Icons.credit_card,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Cedula',
                      hintText: 'Ingresa Cedula',
                      textInputType: TextInputType.text,
                      isValid: null,
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                    ),
                    const Gap(30),
                    CatalogoPaisSolicitudNi(
                      enabled: true,
                      selectedItem: ItemNacionalidad(
                        id: 0,
                        valor: paisEmisor ?? '',
                        nombre: paisEmisorVer ?? '',
                        relacion: '',
                      ),

                      hintText: 'Selecciona un Pais',
                      // hintText: state.userCedulaResponse.pais,
                      title: 'Pais Emisor',
                      onChanged: (item) {
                        if (item == null || !mounted) return;
                        paisEmisor = item.valor;
                        paisEmisorVer = item.nombre;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objPaisEmisorCedula: paisEmisor,
                            objPaisEmisorCedulaVer: paisNacimientoVer,
                          ),
                        );
                        setState(() {});
                      },
                      codigo: 'PAIS',
                    ),
                    const Gap(30),
                    CampoTextoSolicitudNi(
                      validator: (value) =>
                          ClassValidator.validateRequired(fechaEmisionCedula),
                      onTap: () => selectFechaEmisionDate(context),
                      readOnly: true,
                      icon: Icon(
                        Icons.calendar_today,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Fecha Emision Cedula',
                      hintText: DateTime.tryParse(fechaEmisionCedula ?? '0')
                              ?.selectorFormat() ??
                          'Ingrese fecha de Emision',
                      isValid: null,
                    ),
                    const Gap(30),
                    CampoTextoSolicitudNi(
                      validator: (value) => ClassValidator.validateRequired(
                        fechaVencimientoCedula,
                      ),
                      hintText: DateTime.tryParse(fechaVencimientoCedula ?? '0')
                              ?.selectorFormat() ??
                          'Ingrese Fecha Vencimiento',
                      // initialValue: _selectedDate?.selectorFormat() ?? '',
                      icon: Icon(
                        Icons.calendar_today,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Fecha Vencimiento Cedula',
                      isValid: null,
                      readOnly: true,
                      onTap: () => selectDateFechaVencimiento(context),
                    ),
                  ],
                ),
                SeccionSolicitudNi(
                  titulo: 'Nacimiento y nacionalidad',
                  icono: Icons.cake_outlined,
                  color: RedesignColors.amber,
                  colorFondo: RedesignColors.amberTint,
                  espacioFinalLegacy: 30,
                  children: [
                    CampoTextoSolicitudNi(
                      validator: (value) =>
                          ClassValidator.validateRequired(fechaNacimiento),
                      onTap: () => selectDate(context),
                      readOnly: true,
                      icon: Icon(
                        Icons.calendar_month,
                        color: AppColors.getPrimaryColor(),
                      ),

                      title: 'Fecha Nacimiento',
                      hintText: DateTime.tryParse(fechaNacimiento ?? '0')
                          ?.selectorFormat(),
                      isValid: null,

                      // textEditingController: fechaNacimientoController,
                    ),
                    const Gap(30),
                    CatalogoPaisSolicitudNi(
                      hintText: 'input.select_option'.tr(),
                      selectedItem: ItemNacionalidad(
                        id: 0,
                        valor: nacionalidad ?? '',
                        nombre: nacionalidad ?? '',
                        relacion: '',
                      ),

                      title: 'Nacionalidad',
                      onChanged: (item) {
                        if (item == null || !mounted) return;
                        nacionalidad = item.valor;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            nacionalidad: nacionalidad,
                          ),
                        );
                      },
                      codigo: 'PAIS',
                      validator: (value) =>
                          ClassValidator.validateRequired(value?.valor),
                      // initialValue: paisEmisor ?? '',
                    ),
                    const Gap(30),
                    CatalogoPaisSolicitudNi(
                      hintText: 'input.select_option'.tr(),
                      selectedItem: ItemNacionalidad(
                        id: 0,
                        valor: paisNacimiento ?? '',
                        nombre: paisNacimientoVer ?? '',
                        relacion: '',
                      ),

                      title: 'Pais de Nacimiento',
                      onChanged: (item) {
                        if (item == null || !mounted) return;
                        paisNacimiento = item.valor;
                        paisNacimientoVer = item.nombre;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objPaisNacimientoId: paisNacimiento,
                            objPaisNacimientoIdVer: paisNacimientoVer,
                          ),
                        );
                      },
                      codigo: 'PAIS',
                      validator: (value) =>
                          ClassValidator.validateRequired(value?.valor),
                      // initialValue: paisEmisor ?? '',
                    ),
                    const Gap(30),
                    DropdownSolicitudNi(
                      validator: (value) =>
                          ClassValidator.validateRequired(sexo),
                      hintText: sexoVer ?? 'input.select_option'.tr(),
                      codigo: 'SEXO',
                      onChanged: (item) {
                        if (item == null || !mounted) return;
                        sexo = item.value;
                        sexoVer = item.name;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objSexoId: sexo,
                            objSexoIdVer: sexoVer,
                          ),
                        );
                      },
                      title: 'Sexo',
                      selectedItem:
                          Item(name: sexoVer ?? '', value: sexo ?? ''),
                    ),
                  ],
                ),
                SeccionSolicitudNi(
                  titulo: 'Contacto',
                  icono: Icons.phone_outlined,
                  color: RedesignColors.teal,
                  colorFondo: RedesignColors.tealTint,
                  espacioFinalLegacy: 20,
                  children: [
                    CampoTextoSolicitudNi(
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(9),
                      ],
                      initialValue: telefonoController,
                      maxLength: 9,
                      icon: Icon(
                        Icons.phone,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Telefono',
                      hintText: 'Ingresa Telefono',
                      textInputType: TextInputType.phone,
                      isValid: null,
                      onChange: (value) {
                        telefonoController = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            telefono: telefonoController,
                          ),
                        );
                      },
                    ),
                    const Gap(30),
                    CampoTextoSolicitudNi.withCounter(
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(9),
                      ],
                      initialValue: celularController,
                      // initialValue: widget.responseLocalDb.celular,
                      maxLength: 9,
                      icon: Icon(
                        Icons.phone_android,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Celular',
                      hintText: 'Ingresa Celular',
                      textInputType: TextInputType.phone,
                      isValid: null,
                      onChange: (value) {
                        celularController = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            celular: celularController,
                          ),
                        );
                      },
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                    ),
                    const Gap(30),
                    CampoTextoSolicitudNi(
                      initialValue: emailController,
                      textCapitalization: TextCapitalization.none,
                      // initialValue: widget.responseLocalDb.email,
                      maxLength: 50,
                      icon: Icon(
                        Icons.email,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Email',
                      hintText: 'Ingresa Email',
                      onChange: (value) {
                        emailController = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            email: emailController,
                          ),
                        );
                      },
                      textInputType: TextInputType.emailAddress,
                      isValid: null,
                      validator: (value) => ClassValidator.validateEmail(value),
                    ),
                  ],
                ),
                SeccionSolicitudNi(
                  titulo: 'Perfil',
                  icono: Icons.person_outline_rounded,
                  color: RedesignColors.green,
                  colorFondo: RedesignColors.greenTint,
                  espacioFinalLegacy: 30,
                  children: [
                    CampoTextoSolicitudNi(
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(2),
                      ],
                      initialValue: cantidadHijos,
                      icon: Icon(
                        Icons.child_care,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Cantidad Hijos',
                      hintText: 'Ingresa Cantida de Hijos',
                      textInputType: TextInputType.number,
                      isValid: null,
                      onChange: (value) {
                        cantidadHijos = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            cantidadHijos: int.tryParse(value) ?? 0,
                          ),
                        );
                      },
                    ),
                    const Gap(30),
                    DropdownSolicitudNi(
                      selectedItem:
                          Item(name: escolaridadVer!, value: escolaridad),
                      hintText: 'input.select_option'.tr(),
                      codigo: 'ESCOLARIDAD',
                      onChanged: (item) {
                        if (item == null || !mounted) return;
                        escolaridad = item.value;
                        escolaridadVer = item.name;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objEscolaridadId: escolaridad,
                            objEscolaridadIdVer: escolaridadVer,
                          ),
                        );
                      },
                      title: 'Escolaridad',
                      validator: (value) =>
                          ClassValidator.validateRequired(escolaridad),
                    ),
                  ],
                ),
                NavegacionSolicitudNi(
                  onSiguiente: () {
                    if (!formKey.currentState!.validate()) return;
                    widget.pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeIn,
                    );
                  },
                  onSalir: () {
                    context
                        .pushReplacement('/solicitudes/solicitudes-pendientes');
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
