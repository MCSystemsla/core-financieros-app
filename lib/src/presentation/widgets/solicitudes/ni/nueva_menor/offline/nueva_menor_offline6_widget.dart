// ignore_for_file: deprecated_member_use

import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/rueda_fecha_sheet.dart';
import 'dart:developer';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/objectbox.g.dart';
import 'package:core_financiero_app/src/config/helpers/class_validator/class_validator.dart';
import 'package:core_financiero_app/src/config/helpers/cuota/estimacion_cuota.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/cuota_estimada_solicitud_ni.dart';
import 'package:core_financiero_app/src/config/helpers/format/format_field.dart';
import 'package:core_financiero_app/src/config/helpers/uppercase_text/uppercase_text_formatter.dart';
import 'package:core_financiero_app/src/config/theme/app_colors.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/responses/responses_local_db.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/solicitudes_db_service.dart';
import 'package:core_financiero_app/src/presentation/bloc/lang/lang_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/solicitudes/calculo_cuota/calculo_cuota_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/solicitudes/solicitud_nueva_menor/solicitud_nueva_menor_cubit.dart';
import 'package:core_financiero_app/src/presentation/screens/solicitudes/ni/crear_solicitud_screen.dart';
import 'package:core_financiero_app/src/presentation/widgets/pop_up/cuota_data_dialog.dart';
import 'package:core_financiero_app/src/presentation/widgets/pop_up/custom_alert_dialog.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:core_financiero_app/src/utils/extensions/date/date_extension.dart';
import 'package:core_financiero_app/src/utils/extensions/double/double_extension.dart';
import 'package:core_financiero_app/src/utils/extensions/int/int_extension.dart';
import 'package:core_financiero_app/src/utils/extensions/lang/lang_extension.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/campo_texto_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/dropdown_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/seccion_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/navegacion_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/rediseno_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/catalogos_credito_solicitud_ni.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

class NuevaMenorOffline6Widget extends StatefulWidget {
  final PageController pageController;
  final ResponseLocalDb responseLocalDb;
  const NuevaMenorOffline6Widget(
      {super.key, required this.pageController, required this.responseLocalDb});

  @override
  State<NuevaMenorOffline6Widget> createState() =>
      _NuevaMenorOffline6WidgetState();
}

class _NuevaMenorOffline6WidgetState extends State<NuevaMenorOffline6Widget>
    with AutomaticKeepAliveClientMixin {
  String? moneda;
  String? monedaVer;
  String? monto;
  String? proposito;
  String? propositoVer;
  String? producto;
  String? productoVer;
  String? frecuenciaDePago;
  String? frecuenciaDePagoVer;
  String? plazoSolicitud;
  String? cuota;
  String? observacion;
  DateTime? fechaPrimerPago;
  DateTime? fechaDesembolso;
  double? tasaInteres;
  int? montoMinimo;
  double? montoMaximo;
  String? frecuenciaPagoMeses;
  final formKey = GlobalKey<FormState>();
  final List<DateTime> holidays = [
    DateTime(2025, 1, 1), // Año Nuevo
    DateTime(2025, 5, 1), // Día del Trabajo
    DateTime(2025, 5, 30), // Día de la Madre
    DateTime(2025, 7, 19), // Revolución
    DateTime(2025, 9, 14), // Batalla de San Jacinto
    DateTime(2025, 9, 15), // Independencia
    DateTime(2025, 12, 8), // Inmaculada Concepción
    DateTime(2025, 12, 25), // Navidad
  ];
  bool _isHoliday(DateTime date) {
    return holidays.any((h) =>
        h.year == date.year && h.month == date.month && h.day == date.day);
  }

  DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  Future<void> selectDate(BuildContext context) async {
    final DateTime? picked = await showRuedaFechaSheet(
      tipo: TipoFecha.primerPago,
      fechaReferencia: fechaDesembolso,
      context: context,
      initialDate: fechaPrimerPago,
      firstDate: DateTime.now(),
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
      if (picked.isBefore(DateTime.now())) {
        CustomAlertDialog(
          onDone: () => context.pop(),
          context: context,
          title: 'La Fecha no puede ser antes a la fecha actual',
        ).showDialog(context, dialogType: DialogType.warning);
        return;
      }
      if (!_dateOnly(picked)
          .isAfter(_dateOnly(fechaDesembolso ?? DateTime.now()))) {
        CustomAlertDialog(
          onDone: () => context.pop(),
          context: context,
          title:
              'La Fecha de primer pago debe ser posterior a la fecha de desembolso',
        ).showDialog(context, dialogType: DialogType.warning);
        return;
      }
      fechaPrimerPago = picked;
      context.read<SolicitudNuevaMenorCubit>().onFieldChanged(
            () => context.read<SolicitudNuevaMenorCubit>().state.copyWith(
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
      firstDate: DateTime.now(),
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
      context.read<SolicitudNuevaMenorCubit>().onFieldChanged(
            () => context.read<SolicitudNuevaMenorCubit>().state.copyWith(
                  fechaDesembolso: fechaDesembolso?.toUtc().toIso8601String(),
                ),
          );
      setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    propositoVer = widget.responseLocalDb.objPropositoIdVer;
    monedaVer = widget.responseLocalDb.objMonedaIdVer;
    productoVer = widget.responseLocalDb.objProductoIdVer;
    frecuenciaDePagoVer = widget.responseLocalDb.objFrecuenciaIdVer;
    moneda = widget.responseLocalDb.objMonedaId;
    monto = widget.responseLocalDb.monto.toString();
    proposito = widget.responseLocalDb.objPropositoId;
    producto = widget.responseLocalDb.objProductoId;
    frecuenciaDePago = widget.responseLocalDb.objFrecuenciaId;
    plazoSolicitud = widget.responseLocalDb.plazoSolicitud.toString();
    fechaPrimerPago = DateTime.tryParse(
        widget.responseLocalDb.fechaPrimerPagoSolicitud ?? '');
    observacion = widget.responseLocalDb.observacion;
    fechaDesembolso = DateTime.tryParse(
        widget.responseLocalDb.fechaDesembolso ??
            DateTime.now().toIso8601String());
    tasaInteres = widget.responseLocalDb.prestamoInteres;
    montoMinimo = widget.responseLocalDb.montoMinimo;
    montoMaximo = widget.responseLocalDb.montoMaximo?.toDouble();
    frecuenciaPagoMeses = widget.responseLocalDb.frecuenciaPagoMeses;
    context.read<SolicitudNuevaMenorCubit>().onFieldChanged(
          () => context.read<SolicitudNuevaMenorCubit>().state.copyWith(
                objPropositoId: proposito,
                objPropositoIdVer: propositoVer,
                objProductoId: producto,
                objProductoIdVer: productoVer,
                objFrecuenciaIdVer: frecuenciaDePagoVer,
                objFrecuenciaId: frecuenciaDePago,
                objMonedaId: 'DOLAR',
                objMonedaIdVer: 'DOLAR',
                monto: int.tryParse(monto ?? '0'),
                plazoSolicitud: int.tryParse(plazoSolicitud ?? '0'),
                fechaPrimerPagoSolicitud:
                    fechaPrimerPago?.toUtc().toIso8601String(),
                observacion: observacion,
                fechaDesembolso: fechaDesembolso?.toUtc().toIso8601String(),
                prestamoInteres: tasaInteres ?? 0,
                montoMinimo: montoMinimo,
                montoMaximo: montoMaximo?.toInt(),
                frecuenciaPagoMeses: frecuenciaPagoMeses,
              ),
        );
  }

  final montoController = TextEditingController();

  double get _montoNumero => double.tryParse(monto ?? '') ?? 0;

  /// Rediseño NI: los límites del monto se avisan bajo el campo en vez de
  /// en un popup al tocar "Siguiente". Mismos textos que esos popups.
  String? _validarMontoNi(dynamic _) {
    final requerido = ClassValidator.validateRequired(monto);
    if (requerido != null) return requerido;
    if (_montoNumero == 0) return 'El monto no puede ser 0';
    // Un producto sin montoMinimo/montoMaximo no tiene límite de ese lado.
    if (montoMinimo != null && _montoNumero < montoMinimo!.toDouble()) {
      return 'El monto minimo debe ser mayor a ${montoMinimo?.toIntFormat}';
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
    final meses = double.tryParse(frecuenciaPagoMeses ?? '0') ?? 0;
    if (plazo < meses) {
      return 'El plazo solicitud debe ser mayor o igual a la frecuencia de pago';
    }
    return null;
  }

  EstimacionCuota? get _estimacion => estimarPrimeraCuota(
        monto: _montoNumero,
        plazoMeses: int.tryParse(plazoSolicitud ?? ''),
        frecuenciaMeses: double.tryParse(frecuenciaPagoMeses ?? ''),
        fechaDesembolso: fechaDesembolso,
        fechaPrimerPago: fechaPrimerPago,
        tasaInteresMensual: tasaInteres,
      );

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final calcularCuotaProvider = context.read<CalculoCuotaCubit>();
    final localDbProvider = global<ObjectBoxService>();
    return BlocBuilder<SolicitudNuevaMenorCubit, SolicitudNuevaMenorState>(
      builder: (context, state) {
        final cubit = context.read<SolicitudNuevaMenorCubit>();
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
                    CampoTextoSolicitudNi(
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                        CurrencyInputFormatter(),
                      ],
                      initialValue: monto,
                      icon: Icon(
                        Icons.price_change,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Monto',
                      hintText: 'Ingresa Monto',
                      textInputType: TextInputType.number,
                      validator: usaRedisenoSolicitudNi()
                          ? _validarMontoNi
                          : (value) => ClassValidator.validateRequired(monto),
                      autovalidateMode: usaRedisenoSolicitudNi()
                          ? AutovalidateMode.onUserInteraction
                          : null,
                      isValid: null,
                      onChange: (value) {
                        monto = value.replaceAll(',', '');
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            monto: int.tryParse(monto ?? '0'),
                          ),
                        );
                        setState(() {});
                      },
                    ),
                    CampoTextoSolicitudNi(
                      readOnly: true,
                      icon: Icon(
                        Icons.calendar_today,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Fecha Desembolso',
                      hintText: fechaDesembolso?.selectorFormat() ??
                          'Ingresar fecha desembolso',
                      validator: (value) => ClassValidator.validateRequired(
                          fechaDesembolso?.selectorFormat()),
                      isValid: null,
                      onTap: () => selectFechaDesembolso(context),
                    ),
                    const Gap(20),
                    DropdownSolicitudNi(
                      selectedItem: Item(
                        name: propositoVer ?? '',
                        value: proposito,
                      ),
                      hintText: 'input.select_option'.tr(),
                      codigo: 'DESTINOCREDITO',
                      title: 'Proposito',
                      onChanged: (item) {
                        if (item == null) return;
                        proposito = item.value;
                        propositoVer = item.name;

                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objPropositoId: proposito,
                            objPropositoIdVer: propositoVer,
                          ),
                        );
                      },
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
                      typeForm: TypeForm.nueva,
                      selectedItem: Item(
                        name: productoVer ?? '',
                        value: producto,
                        interes: tasaInteres,
                        montoMaximo: montoMaximo?.toDouble(),
                        montoMinimo: montoMinimo?.toInt(),
                      ),
                      validator: (value) =>
                          ClassValidator.validateRequired(value?.value),
                      hintText: 'input.select_option'.tr(),
                      title: 'Producto',
                      onChanged: (item) {
                        if (item == null) return;
                        producto = item.value;
                        productoVer = item.name;
                        tasaInteres = item.interes;
                        montoMinimo = item.montoMinimo?.toInt();
                        montoMaximo = item.montoMaximo;
                        final nombreFormularioKiva =
                            localDbProvider.kivaConfiguracionBox
                                .query(
                                  KivaConfiguracionLocalDb_.productoCodigo
                                      .equals(item.value),
                                )
                                .build()
                                .findFirst();
                        log('nombreFormularioKiva: ${nombreFormularioKiva?.formularioKiva}');

                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objProductoId: producto,
                            objProductoIdVer: productoVer,
                            prestamoInteres: tasaInteres ?? 0,
                            montoMinimo: montoMinimo,
                            montoMaximo: montoMaximo?.toInt(),
                            nombreFormularioKiva:
                                nombreFormularioKiva?.formularioKiva,
                          ),
                        );
                        setState(() {});
                      },
                    ),
                    const Gap(20),
                    FrecuenciaPagoSolicitudNi(
                      hintText:
                          frecuenciaDePagoVer ?? 'input.select_option'.tr(),
                      validator: (value) =>
                          ClassValidator.validateRequired(frecuenciaDePago),
                      onChanged: (item) {
                        if (item == null) return;
                        frecuenciaDePagoVer = item.nombre;
                        frecuenciaDePago = item.valor;
                        frecuenciaPagoMeses = item.meses;

                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objFrecuenciaId: frecuenciaDePago,
                            objFrecuenciaIdVer: frecuenciaDePagoVer,
                            frecuenciaPagoMeses: frecuenciaPagoMeses,
                          ),
                        );
                        setState(() {});
                      },
                      title: 'Frecuencia de Pago',
                    ),
                    const Gap(20),
                    CampoTextoSolicitudNi(
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(2),
                      ],
                      initialValue:
                          plazoSolicitud == '0' ? null : plazoSolicitud,
                      icon: Icon(
                        Icons.schedule,
                        color: AppColors.getPrimaryColor(),
                      ),
                      validator: usaRedisenoSolicitudNi()
                          ? _validarPlazoNi
                          : (value) => ClassValidator.validateRequired(value),
                      title: 'Plazo Solicitud (meses)',
                      hintText: 'Ingresa Plazo Solicitud (meses)',
                      textInputType: TextInputType.number,
                      isValid: null,
                      onChange: (value) {
                        plazoSolicitud = value;

                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            plazoSolicitud: int.tryParse(plazoSolicitud ?? '0'),
                          ),
                        );
                        setState(() {});
                      },
                    ),
                    const Gap(20),
                    CampoTextoSolicitudNi(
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
                  CuotaEstimadaSolicitudNi(
                    estimacion: _estimacion,
                    frecuencia: frecuenciaDePagoVer,
                  ),
                SeccionSolicitudNi(
                  titulo: 'Observación',
                  icono: Icons.notes_rounded,
                  color: RedesignColors.amber,
                  colorFondo: RedesignColors.amberTint,
                  espacioFinalLegacy: 20,
                  children: [
                    CampoTextoSolicitudNi(
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                      ],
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
                  ],
                ),
                NavegacionSolicitudNi(
                  onSiguiente: () {
                    if (!formKey.currentState!.validate()) return;
                    if (usaRedisenoSolicitudNi()) {
                      // Rediseño NI: sin popup. Los límites ya los validó el
                      // formulario y la cuota ya está a la vista.
                      final estimacion = _estimacion;
                      if (estimacion == null) return;
                      calcularCuotaProvider.calcularCantidadCuotas(
                        fechaDesembolso: fechaDesembolso!,
                        fechaPrimeraCuota: fechaPrimerPago!,
                        plazoSolicitud: int.parse(plazoSolicitud ?? '0'),
                        frecuenciaPago: frecuenciaPagoMeses ?? '0',
                        saldoPrincipal: _montoNumero,
                        tasaInteresMensual: tasaInteres ?? 0,
                      );
                      cubit.onFieldChanged(
                        () => cubit.state.copyWith(
                          cuota: estimacion.montoPrimeraCuota.toInt(),
                        ),
                      );
                      widget.pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeIn,
                      );
                      return;
                    }

                    if (double.tryParse(monto ?? '0') == 0) {
                      CustomAlertDialog(
                        context: context,
                        title: 'El monto no puede ser 0',
                        onDone: () => context.pop(),
                      ).showDialog(context, dialogType: DialogType.warning);
                      return;
                    }
                    if (montoMinimo != null &&
                        (double.tryParse(monto ?? '0') ?? 0) <
                            montoMinimo!.toDouble()) {
                      CustomAlertDialog(
                        context: context,
                        title:
                            'El monto minimo debe ser mayor a ${montoMinimo?.toIntFormat}',
                        onDone: () => context.pop(),
                      ).showDialog(context, dialogType: DialogType.warning);
                      return;
                    }
                    if (montoMaximo != null &&
                        (double.tryParse(monto ?? '0') ?? 0) >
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
                        (double.tryParse(frecuenciaPagoMeses ?? '0') ?? 0);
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
                      fechaDesembolso: fechaDesembolso!,
                      fechaPrimeraCuota: fechaPrimerPago!,
                      plazoSolicitud: int.parse(plazoSolicitud ?? '0'),
                      frecuenciaPago: frecuenciaPagoMeses ?? '0',
                      saldoPrincipal: double.tryParse(monto ?? '0') ?? 0,
                      tasaInteresMensual: tasaInteres ?? 0,
                    );
                    CuotaDataDialog(
                      context: context,
                      title:
                          'Estimación de la cuota final según los datos ingresados\n${calcularCuotaProvider.state.montoPrimeraCuota.toCurrencyFormat} USD',
                      onDone: () {
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            cuota: calcularCuotaProvider.state.montoPrimeraCuota
                                .toInt(),
                          ),
                        );
                        widget.pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeIn,
                        );
                        context.pop();
                      },
                    ).showDialog(context);
                  },
                  onAtras: () {
                    widget.pageController.previousPage(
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
