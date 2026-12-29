// ignore_for_file: deprecated_member_use

import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/rueda_fecha_sheet.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/objectbox.g.dart';
import 'package:core_financiero_app/src/config/helpers/class_validator/class_validator.dart';
import 'package:core_financiero_app/src/config/helpers/format/format_field.dart';
import 'package:core_financiero_app/src/config/theme/app_colors.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/catalogo_frecuencia_pago/catalogo_frecuencia_pago.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/responses/asalariado_responses_local_db.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/solicitudes_db_service.dart';
import 'package:core_financiero_app/src/presentation/bloc/internet_connection/internet_connection_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/lang/lang_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/solicitudes/calculo_cuota/calculo_cuota_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/solicitudes/solicitud_asalariado/solicitud_asalariado_cubit.dart';
import 'package:core_financiero_app/src/presentation/screens/solicitudes/ni/crear_solicitud_screen.dart';
import 'package:core_financiero_app/src/presentation/widgets/pop_up/cuota_data_dialog.dart';
import 'package:core_financiero_app/src/presentation/widgets/pop_up/custom_alert_dialog.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/asalariado/sending/asalariado_sending_form.dart';
import 'package:core_financiero_app/src/utils/extensions/date/date_extension.dart';
import 'package:core_financiero_app/src/utils/extensions/double/double_extension.dart';
import 'package:core_financiero_app/src/utils/extensions/lang/lang_extension.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/campo_texto_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/dropdown_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/seccion_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/navegacion_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/rediseno_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/lista_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/catalogos_credito_solicitud_ni.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/config/helpers/cuota/estimacion_cuota.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/cuota_estimada_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/recordatorio_analisis_offline/recordatorio_analisis_offline.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

class AsalariadoOffline7 extends StatefulWidget {
  final PageController controller;
  final AsalariadoResponsesLocalDb? asalariadoResponsesLocalDb;

  const AsalariadoOffline7({
    super.key,
    required this.controller,
    this.asalariadoResponsesLocalDb,
  });

  @override
  State<AsalariadoOffline7> createState() => _AsalariadoOffline7State();
}

class _AsalariadoOffline7State extends State<AsalariadoOffline7>
    with AutomaticKeepAliveClientMixin {
  Item? moneda;
  String? monto;
  Item? proposito;
  Item? producto;
  CatalogoFrecuenciaItem? frecuenciaDePago;
  String? plazoSolicitud;
  String? cuota;
  String? observacion;
  String? ubicacion;
  DateTime? fechaPrimerPago;
  DateTime fechaDesembolso = DateTime.now();
  double? tasaInteres;
  num? montoMinimo;
  double? montoMaximo;
  final formKey = GlobalKey<FormState>();

  final List<DateTime> holidays = [
    DateTime(DateTime.now().year, 1, 1), // Año Nuevo
    DateTime(DateTime.now().year, 5, 1), // Día del Trabajo
    DateTime(DateTime.now().year, 5, 30), // Día de la Madre
    DateTime(DateTime.now().year, 7, 19), // Revolución
    DateTime(DateTime.now().year, 9, 14), // Batalla de San Jacinto
    DateTime(DateTime.now().year, 9, 15), // Independencia
    DateTime(DateTime.now().year, 12, 8), // Inmaculada Concepción
    DateTime(DateTime.now().year, 12, 25), // Navidad
  ];
  bool _isHoliday(DateTime date) {
    return holidays.any((h) =>
        h.year == date.year && h.month == date.month && h.day == date.day);
  }

  DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  Future<void> selectDate(BuildContext context) async {
    DateTime now = DateTime.now();
    final DateTime? picked = await showRuedaFechaSheet(
      tipo: TipoFecha.primerPago,
      fechaReferencia: fechaDesembolso,
      context: context,
      initialDate: fechaPrimerPago,
      firstDate: now,
      lastDate: DateTime(2101),
      locale: Locale(context.read<LangCubit>().state.currentLang.languageCode),
      selectableDayPredicate: (day) {
        if (day.weekday == DateTime.sunday) return false;
        if (_isHoliday(day)) return false;
        return true;
      },
    );
    if (picked != null && picked != fechaPrimerPago) {
      if (!context.mounted) return;
      if (picked.isBefore(now)) {
        CustomAlertDialog(
          onDone: () => context.pop(),
          context: context,
          title: 'La Fecha no puede ser antes a la fecha actual',
        ).showDialog(context, dialogType: DialogType.warning);
        return;
      }
      if (!_dateOnly(picked).isAfter(_dateOnly(fechaDesembolso))) {
        CustomAlertDialog(
          onDone: () => context.pop(),
          context: context,
          title:
              'La Fecha de primer pago debe ser posterior a la fecha de desembolso',
        ).showDialog(context, dialogType: DialogType.warning);
        return;
      }
      fechaPrimerPago = picked;
      context.read<SolicitudAsalariadoCubit>().onFieldChanged(
            () => context.read<SolicitudAsalariadoCubit>().state.copyWith(
                  fechaPrimerPagoSolicitud:
                      fechaPrimerPago?.toUtc().toIso8601String(),
                ),
          );
      setState(() {});
    }
  }

  Future<void> selectFechaDesembolso(BuildContext context) async {
    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime? picked = await showRuedaFechaSheet(
      tipo: TipoFecha.desembolso,
      context: context,
      initialDate: fechaDesembolso,
      firstDate: now,
      lastDate: DateTime(2101),
      locale: Locale(context.read<LangCubit>().state.currentLang.languageCode),
      selectableDayPredicate: (day) {
        if (day.weekday == DateTime.sunday) return false;
        if (_isHoliday(day)) return false;
        return true;
      },
    );
    if (picked != null && picked != fechaDesembolso) {
      if (!context.mounted) return;
      if (picked.isBefore(today)) {
        CustomAlertDialog(
          onDone: () => context.pop(),
          context: context,
          title: 'La Fecha no puede ser antes a la fecha actual',
        ).showDialog(context, dialogType: DialogType.warning);
        return;
      }
      if (fechaPrimerPago != null &&
          !_dateOnly(picked).isBefore(_dateOnly(fechaPrimerPago!))) {
        CustomAlertDialog(
          onDone: () => context.pop(),
          context: context,
          title:
              'La Fecha de desembolso debe ser anterior a la fecha de primer pago',
        ).showDialog(context, dialogType: DialogType.warning);
        return;
      }

      fechaDesembolso = picked;
      context.read<SolicitudAsalariadoCubit>().onFieldChanged(
            () => context.read<SolicitudAsalariadoCubit>().state.copyWith(
                  fechaDesembolso: fechaDesembolso.toUtc().toIso8601String(),
                ),
          );
      setState(() {});
    }
  }

  String? montoController;
  @override
  void initState() {
    super.initState();
    context.read<InternetConnectionCubit>().getInternetStatusConnection();
    final solicitud = widget.asalariadoResponsesLocalDb;
    moneda = Item(
        name: solicitud?.objMonedaIdVer ?? '', value: solicitud?.objMonedaId);
    monto = solicitud?.monto.toString();
    proposito = Item(
      name: solicitud?.objPropositoIdVer ?? '',
      value: solicitud?.objPropositoId,
    );
    producto = Item(
      name: solicitud?.objProductoIdVer ?? '',
      value: solicitud?.objProductoId,
    );
    frecuenciaDePago = CatalogoFrecuenciaItem(
      nombre: solicitud?.objFrecuenciaIdVer ?? '',
      valor: solicitud?.objFrecuenciaId ?? '',
      meses: solicitud?.frecuenciaPagoMeses ?? '0',
    );
    plazoSolicitud = solicitud?.plazoSolicitud.toString();
    cuota = solicitud?.cuota.toString();
    observacion = solicitud?.observacion;
    ubicacion = solicitud?.ubicacion;
    fechaPrimerPago = solicitud?.fechaPrimerPagoSolicitud;
    fechaDesembolso = solicitud?.fechaDesembolso ?? DateTime.now();
    tasaInteres = solicitud?.tasaInteres;
    montoMinimo = solicitud?.montoMinimo;
    montoMaximo = solicitud?.montoMaximo?.toDouble();
    montoController = solicitud?.monto.toString() ?? '0';

    context.read<SolicitudAsalariadoCubit>().onFieldChanged(
          () => context.read<SolicitudAsalariadoCubit>().state.copyWith(
                objMonedaId: 'DOLAR',
                objMonedaIdVer: 'DOLAR',
                monto: double.tryParse(montoController ?? '0'),
                objPropositoId: proposito?.value,
                objPropositoIdVer: proposito?.name,
                frecuenciaPagoMeses: frecuenciaDePago?.meses,
                objFrecuenciaId: frecuenciaDePago?.valor,
                objFrecuenciaIdVer: frecuenciaDePago?.nombre,
                plazoSolicitud: int.tryParse(plazoSolicitud ?? '0'),
                fechaPrimerPagoSolicitud:
                    fechaPrimerPago?.toUtc().toIso8601String(),
                fechaDesembolso: fechaDesembolso.toUtc().toIso8601String(),
                tasaInteres: tasaInteres,
                montoMinimo: montoMinimo?.toInt(),
                montoMaximo: montoMaximo?.toInt(),
                cuota: double.tryParse(cuota ?? '0'),
                observacion: observacion,
                ubicacion: ubicacion,
                objProductoId: producto?.value,
                objProductoIdVer: producto?.name,
              ),
        );
  }

  double get _montoNumero => double.tryParse(montoController ?? '') ?? 0;

  /// Rediseño NI: los límites del monto se avisan bajo el campo en vez de
  /// en un popup al tocar "Siguiente". Mismos textos que esos popups.
  String? _validarMontoNi(dynamic value) {
    final requerido = ClassValidator.validateRequired(montoController);
    if (requerido != null) return requerido;
    if (_montoNumero == 0) return 'El monto no puede ser 0';
    // Un producto sin montoMinimo/montoMaximo no tiene límite de ese lado.
    if (montoMinimo != null && _montoNumero < montoMinimo!.toDouble()) {
      return 'El monto minimo debe ser mayor a ${montoMinimo?.toString()}';
    }
    if (montoMaximo != null && _montoNumero > montoMaximo!.toDouble()) {
      return 'El monto maximo debe ser menor o igual a ${montoMaximo?.toDoubleFormat}';
    }
    return null;
  }

  String? _validarPlazoNi(dynamic value) {
    final requerido = ClassValidator.validateRequired(value);
    if (requerido != null) return requerido;
    final plazo = int.tryParse(plazoSolicitud ?? '0') ?? 0;
    final meses = double.tryParse(frecuenciaDePago?.meses ?? '0') ?? 0;
    if (plazo < meses) {
      return 'El plazo solicitud debe ser mayor o igual a la frecuencia de pago';
    }
    return null;
  }

  EstimacionCuota? get _estimacion => estimarPrimeraCuota(
        monto: _montoNumero,
        plazoMeses: int.tryParse(plazoSolicitud ?? ''),
        frecuenciaMeses: double.tryParse(frecuenciaDePago?.meses ?? ''),
        fechaDesembolso: fechaDesembolso,
        fechaPrimerPago: fechaPrimerPago,
        tasaInteresMensual: tasaInteres,
      );

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final calcularCuotaProvider = context.read<CalculoCuotaCubit>();
    final localDbProvider = global<ObjectBoxService>();

    return BlocBuilder<InternetConnectionCubit, InternetConnectionState>(
      builder: (context, state) {
        final cubit = context.read<SolicitudAsalariadoCubit>();
        return SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Form(
            key: formKey,
            child: Column(
              children: [
                SizedBox(height: usaRedisenoSolicitudNi() ? 16 : 20),
                SeccionSolicitudNi(
                  titulo: 'Monto y destino',
                  icono: Icons.payments_outlined,
                  color: RedesignColors.green,
                  colorFondo: RedesignColors.greenTint,
                  espacioFinalLegacy: 20,
                  children: [
                    DropdownSolicitudNi(
                      selectedItem: proposito,
                      validator: (value) =>
                          ClassValidator.validateRequired(proposito?.value),
                      hintText: 'input.select_option'.tr(),
                      codigo: 'DESTINOCREDITO',
                      title: 'Proposito',
                      onChanged: (item) {
                        if (item == null) return;
                        proposito = item;

                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objPropositoId: item.value,
                            objPropositoIdVer: item.name,
                          ),
                        );
                      },
                    ),
                    const Gap(20),
                    CampoTextoSolicitudNi(
                      initialValue: montoController,
                      inputFormatters: [
                        CurrencyInputFormatter(),
                      ],
                      icon: Icon(
                        Icons.price_change,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Monto',
                      hintText: 'Ingresa Monto',
                      textInputType: TextInputType.number,
                      validator: usaRedisenoSolicitudNi()
                          ? _validarMontoNi
                          : (value) =>
                              ClassValidator.validateRequired(montoController),
                      autovalidateMode: usaRedisenoSolicitudNi()
                          ? AutovalidateMode.onUserInteraction
                          : null,
                      isValid: null,
                      onChange: (value) {
                        montoController = value.replaceAll(',', '');
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            monto: double.tryParse(montoController ?? '0'),
                          ),
                        );
                      },
                    ),
                    const Gap(20),
                    CampoTextoSolicitudNi(
                      initialValue: fechaDesembolso.selectorFormat(),
                      readOnly: true,
                      icon: Icon(
                        Icons.calendar_today,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Fecha Desembolso',
                      hintText: fechaDesembolso.selectorFormat(),
                      validator: (value) => ClassValidator.validateRequired(
                          fechaPrimerPago?.selectorFormat()),
                      isValid: null,
                      onTap: () => selectFechaDesembolso(context),
                    ),
                  ],
                ),
                SeccionSolicitudNi(
                  titulo: 'Condiciones de pago',
                  icono: Icons.calendar_month_outlined,
                  color: RedesignColors.teal,
                  colorFondo: RedesignColors.tealTint,
                  espacioFinalLegacy: 20,
                  children: [
                    ProductoSolicitudNi(
                      typeForm: TypeForm.asalariado,
                      selectedItem: Item(
                        name: producto?.name ?? '',
                        value: producto?.value,
                        interes: tasaInteres,
                        montoMaximo: montoMinimo?.toDouble(),
                        montoMinimo: montoMaximo?.toInt(),
                      ),
                      hintText: 'input.select_option'.tr(),
                      validator: (value) =>
                          ClassValidator.validateRequired(value?.value),
                      title: 'Producto',
                      onChanged: (item) {
                        if (item == null) return;
                        producto = item;
                        tasaInteres = item.interes;
                        montoMinimo = item.montoMinimo;
                        montoMaximo = item.montoMaximo;
                        final nombreFormularioKiva =
                            localDbProvider.kivaConfiguracionBox
                                .query(
                                  KivaConfiguracionLocalDb_.productoCodigo
                                      .equals(item.value),
                                )
                                .build()
                                .findFirst();
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objProductoId: item.value,
                            objProductoIdVer: item.name,
                            tasaInteres: item.interes,
                            montoMinimo: item.montoMinimo?.toInt(),
                            montoMaximo: item.montoMaximo?.toInt(),
                            nombreFormularioKiva:
                                nombreFormularioKiva?.formularioKiva,
                          ),
                        );
                      },
                    ),
                    const Gap(20),
                    FrecuenciaPagoSolicitudNi(
                      hintText: frecuenciaDePago?.nombre ??
                          'input.select_option'.tr(),
                      validator: (value) => ClassValidator.validateRequired(
                          frecuenciaDePago?.nombre),
                      onChanged: (item) {
                        if (item == null) return;
                        frecuenciaDePago = item;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objFrecuenciaIdVer: item.nombre,
                            objFrecuenciaId: item.valor,
                            frecuenciaPagoMeses: item.meses,
                          ),
                        );
                      },
                      title: 'Frecuencia de Pago',
                    ),
                    const Gap(20),
                    CampoTextoSolicitudNi(
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(2),
                      ],
                      initialValue: plazoSolicitud,
                      icon: Icon(
                        Icons.schedule,
                        color: AppColors.getPrimaryColor(),
                      ),
                      validator: usaRedisenoSolicitudNi()
                          ? _validarPlazoNi
                          : (value) => ClassValidator.validateRequired(value),
                      title: 'Plazo en meses',
                      hintText: 'Ingresa en meses',
                      textInputType: TextInputType.number,
                      isValid: null,
                      onChange: (value) {
                        plazoSolicitud = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            plazoSolicitud: int.tryParse(plazoSolicitud ?? '0'),
                          ),
                        );
                      },
                    ),
                    const Gap(20),
                    CampoTextoSolicitudNi(
                      initialValue: fechaPrimerPago?.selectorFormat(),
                      validator: (value) => ClassValidator.validateRequired(
                          fechaPrimerPago?.selectorFormat()),
                      readOnly: true,
                      onTap: () => selectDate(context),
                      icon: Icon(
                        Icons.calendar_today,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Fecha de Primer Pago Solicitud',
                      hintText: fechaPrimerPago?.selectorFormat() ??
                          'Ingresar fecha primer pago',
                      isValid: null,
                    ),
                  ],
                ),
                if (usaRedisenoSolicitudNi())
                  // Se redibuja con cada cambio del formulario: los campos guardan su valor
                  // antes de avisar al cubit.
                  BlocBuilder<SolicitudAsalariadoCubit,
                      SolicitudAsalariadoState>(
                    builder: (context, _) => CuotaEstimadaSolicitudNi(
                      estimacion: _estimacion,
                      frecuencia: frecuenciaDePago?.nombre,
                    ),
                  ),
                SeccionSolicitudNi(
                  titulo: 'Observación y ubicación',
                  icono: Icons.notes_rounded,
                  color: RedesignColors.amber,
                  colorFondo: RedesignColors.amberTint,
                  espacioFinalLegacy: 20,
                  children: [
                    CampoTextoSolicitudNi(
                      initialValue: observacion,
                      icon: Icon(
                        Icons.note,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Observacion',
                      hintText: 'Ingresa Observacion',
                      isValid: null,
                      onChange: (value) {
                        observacion = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            observacion: observacion,
                          ),
                        );
                      },
                    ),
                    const Gap(20),
                    ItemsSolicitudNi(
                      validator: (value) => ClassValidator.validateRequired(
                        value?.value,
                      ),
                      enabled: true,
                      isRequired: true,
                      items: const [
                        Item(name: 'Urbano', value: 'URB'),
                        Item(name: 'Rural', value: 'RUR'),
                      ],
                      hintText: 'Ubicación',
                      title: 'Ubicacion',
                      onChanged: (value) {
                        if (value == null || !mounted) return;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            ubicacion: value.value,
                          ),
                        );
                      },
                    ),
                  ],
                ),
                NavegacionSolicitudNi(
                  onSiguiente: () async {
                    if (!formKey.currentState!.validate()) return;
                    if (double.tryParse(montoController ?? '0') == 0) {
                      CustomAlertDialog(
                        context: context,
                        title: 'El monto no puede ser 0',
                        onDone: () => context.pop(),
                      ).showDialog(context, dialogType: DialogType.warning);
                      return;
                    }
                    if (montoMinimo != null &&
                        (double.tryParse(montoController ?? '0') ?? 0) <
                            montoMinimo!.toDouble()) {
                      CustomAlertDialog(
                        context: context,
                        title:
                            'El monto minimo debe ser mayor a ${montoMinimo?.toString()}',
                        onDone: () => context.pop(),
                      ).showDialog(context, dialogType: DialogType.warning);
                      return;
                    }
                    if (montoMaximo != null &&
                        (double.tryParse(montoController ?? '0') ?? 0) >
                            montoMaximo!.toDouble()) {
                      CustomAlertDialog(
                        context: context,
                        title:
                            'El monto maximo debe ser menor o igual a ${montoMaximo?.toDoubleFormat}',
                        onDone: () => context.pop(),
                      ).showDialog(context, dialogType: DialogType.warning);
                      return;
                    }
                    final plazoSolicitudMount =
                        (int.tryParse(plazoSolicitud ?? '0') ?? 0);
                    final frecuenciaPagoMesesMount =
                        (double.tryParse(frecuenciaDePago?.meses ?? '0') ?? 0);
                    if (plazoSolicitudMount < frecuenciaPagoMesesMount) {
                      CustomAlertDialog(
                        context: context,
                        title:
                            'El plazo solicitud debe ser mayor o igual a la frecuencia de pago',
                        onDone: () => context.pop(),
                      ).showDialog(context, dialogType: DialogType.warning);
                      return;
                    }
                    calcularCuotaProvider.calcularCantidadCuotas(
                      fechaDesembolso: fechaDesembolso,
                      fechaPrimeraCuota: fechaPrimerPago!,
                      plazoSolicitud: int.parse(plazoSolicitud ?? '0'),
                      frecuenciaPago: frecuenciaDePago?.meses ?? '0',
                      saldoPrincipal: double.parse(montoController ?? '0'),
                      tasaInteresMensual: tasaInteres ?? 0,
                    );
                    // Guarda la cuota y envía (o guarda local sin conexión).
                    void continuar() {
                      if (!context.mounted) return;
                      cubit.onFieldChanged(
                        () => cubit.state.copyWith(
                          isDone: true,
                          cuota: calcularCuotaProvider.state.montoPrimeraCuota,
                        ),
                      );
                      final isOffline = state.connectionStatus ==
                              ConnectionStatus.disconnected ||
                          state.connectionStatus ==
                              ConnectionStatus.handleOfflineActivation;
                      if (isOffline) {
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            errorMsg:
                                'No tienes conexion a internet, La solicitud se a guardado de manera local',
                            isDone: true,
                          ),
                        );
                        CustomAlertDialog(
                          context: context,
                          title:
                              'No tienes conexion a internet, La solicitud se a guardado de manera local',
                          descripcion: recordatorioAnalisisOfflineNota(),
                          accionSecundaria: accionIrAnalisisOffline(context),
                          onDone: () => context.pushReplacement('/solicitudes'),
                        ).showDialog(context,
                            dialogType: DialogType.infoReverse);
                        return;
                      }
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (ctx) => BlocProvider.value(
                            value: context.read<SolicitudAsalariadoCubit>(),
                            child: AsalariadoSendingForm(
                              solicitudId: context
                                  .read<SolicitudAsalariadoCubit>()
                                  .state
                                  .idLocalResponse,
                            ),
                          ),
                        ),
                      );
                    }

                    if (usaRedisenoSolicitudNi()) {
                      // Rediseño NI: sin popup; la cuota ya está a la vista.
                      continuar();
                      return;
                    }
                    await CuotaDataDialog(
                      context: context,
                      title:
                          'Estimación de la Cuota según los Datos Ingresados\n${calcularCuotaProvider.state.montoPrimeraCuota.toCurrencyFormat} L.',
                      onDone: () {
                        context.pop();
                        continuar();
                      },
                    ).showDialog(context);
                  },
                  onAtras: () {
                    widget.controller.previousPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeIn,
                    );
                  },
                  textoSiguiente: usaRedisenoSolicitudNi()
                      ? 'Enviar solicitud'
                      : 'Siguiente',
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
