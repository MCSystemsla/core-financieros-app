// ignore_for_file: deprecated_member_use

import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/rueda_fecha_sheet.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/objectbox.g.dart';
import 'package:core_financiero_app/src/config/helpers/class_validator/class_validator.dart';
import 'package:core_financiero_app/src/config/helpers/uppercase_text/uppercase_text_formatter.dart';
import 'package:core_financiero_app/src/config/theme/app_colors.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/catalogo_frecuencia_pago/catalogo_frecuencia_pago.dart';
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
import 'package:core_financiero_app/src/utils/extensions/int/int_extension.dart';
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
import 'package:flutter_multi_formatter/formatters/money_input_enums.dart';
import 'package:flutter_multi_formatter/formatters/money_input_formatter.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

class AsalariadoForm7View extends StatefulWidget {
  final PageController controller;
  const AsalariadoForm7View({super.key, required this.controller});

  @override
  State<AsalariadoForm7View> createState() => _AsalariadoForm7ViewState();
}

class _AsalariadoForm7ViewState extends State<AsalariadoForm7View> {
  @override
  Widget build(BuildContext context) {
    return _FormContent(
      controller: widget.controller,
    );
  }
}

class _FormContent extends StatefulWidget {
  final PageController controller;
  const _FormContent({required this.controller});
  @override
  State<_FormContent> createState() => __FormContentState();
}

// Kept alive so the fields survive going to another step and back: the
// PageView disposes off-screen pages and these values only live here.
class __FormContentState extends State<_FormContent>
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
  int? montoMinimo;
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
      context.read<SolicitudAsalariadoCubit>().onFieldChanged(
            () => context.read<SolicitudAsalariadoCubit>().state.copyWith(
                  fechaDesembolso: fechaDesembolso.toUtc().toIso8601String(),
                ),
          );
      setState(() {});
    }
  }

  final montoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    initFunctions();
  }

  initFunctions() async {
    context.read<InternetConnectionCubit>().getInternetStatusConnection();
    context.read<SolicitudAsalariadoCubit>().onFieldChanged(
          () => context.read<SolicitudAsalariadoCubit>().state.copyWith(
                objMonedaId: 'DOLAR',
                objMonedaIdVer: 'DOLAR',
              ),
        );
  }

  @override
  bool get wantKeepAlive => true;

  double get _montoNumero => double.tryParse(monto ?? '') ?? 0;

  /// Rediseño NI: los límites del monto se avisan bajo el campo en vez de
  /// en un popup al tocar "Siguiente". Mismos textos que esos popups.
  String? _validarMontoNi(dynamic value) {
    final requerido = ClassValidator.validateRequired(value);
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
    final requerido = ClassValidator.validateIntValue(value);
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
    return BlocBuilder<SolicitudAsalariadoCubit, SolicitudAsalariadoState>(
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
                      validator: (value) =>
                          ClassValidator.validateRequired(value?.value),
                      codigo: 'DESTINOCREDITO',
                      title: 'Propósito',
                      hintText: 'input.select_option'.tr(),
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
                      textEditingController: montoController,
                      inputFormatters: [
                        MoneyInputFormatter(
                          leadingSymbol: '',
                          thousandSeparator: ThousandSeparator.Comma,
                          mantissaLength: 0,
                        ),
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
                          : (value) => ClassValidator.validateRequired(value),
                      autovalidateMode: usaRedisenoSolicitudNi()
                          ? AutovalidateMode.onUserInteraction
                          : null,
                      isValid: null,
                      onChange: (value) {
                        monto = value.replaceAll(',', '');
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            monto: double.tryParse(monto ?? '0'),
                          ),
                        );
                      },
                    ),
                    const Gap(20),
                    CampoTextoSolicitudNi(
                      readOnly: true,
                      icon: Icon(
                        Icons.calendar_today,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Fecha Desembolso',
                      hintText: fechaDesembolso.selectorFormat(),
                      validator: (value) => ClassValidator.validateRequired(
                          fechaDesembolso.selectorFormat()),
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
                      validator: (value) =>
                          ClassValidator.validateRequired(value?.value),
                      title: 'Producto',
                      onChanged: (item) {
                        if (item == null) return;
                        producto = item;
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
                      validator: (value) =>
                          ClassValidator.validateRequired(value?.valor),
                      onChanged: (item) {
                        if (item == null) return;
                        frecuenciaDePago = item;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objFrecuenciaId: item.valor,
                            objFrecuenciaIdVer: item.nombre,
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
                      icon: Icon(
                        Icons.schedule,
                        color: AppColors.getPrimaryColor(),
                      ),
                      validator: usaRedisenoSolicitudNi()
                          ? _validarPlazoNi
                          : (value) => ClassValidator.validateIntValue(value),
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
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                      ],
                      icon: Icon(
                        Icons.note,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Observación',
                      hintText: 'Ingresa Observación',
                      isValid: null,
                      onChange: (value) {
                        observacion = value;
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
                BlocBuilder<InternetConnectionCubit, InternetConnectionState>(
                  builder: (context, state) => NavegacionSolicitudNi(
                    onSiguiente: () async {
                      if (!formKey.currentState!.validate()) return;
                      if (double.tryParse(monto ?? '0') == 0) {
                        CustomAlertDialog(
                          context: context,
                          title: 'El monto no puede ser 0',
                          onDone: () => context.pop(),
                        ).showDialog(context, dialogType: DialogType.warning);
                        return;
                      }
                      // A product without montoMinimo/montoMaximo has no
                      // limit on that side.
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
                          (double.tryParse(frecuenciaDePago?.meses ?? '0') ??
                              0);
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
                        saldoPrincipal: double.parse(monto ?? '0'),
                        tasaInteresMensual: tasaInteres ?? 0,
                      );
                      // Guarda la cuota y envía (o guarda local sin conexión).
                      void continuar() {
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            cuota:
                                calcularCuotaProvider.state.montoPrimeraCuota,
                            isDone: true,
                          ),
                        );
                        if (!context.mounted) return;
                        final isOffline = state.connectionStatus ==
                                ConnectionStatus.disconnected ||
                            state.connectionStatus ==
                                ConnectionStatus.handleOfflineActivation;
                        if (isOffline) {
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              isOffline: true,
                              isDone: true,
                              errorMsg:
                                  'No tienes conexion a internet, La solicitud se a guardado de manera local',
                            ),
                          );
                          CustomAlertDialog(
                            context: context,
                            title:
                                'No tienes conexion a internet, La solicitud se a guardado de manera local',
                            descripcion: recordatorioAnalisisOfflineNota(),
                            accionSecundaria: accionIrAnalisisOffline(context),
                            onDone: () =>
                                context.pushReplacement('/solicitudes'),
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
                            'Estimación de la cuota según los datos Ingresados\n${calcularCuotaProvider.state.montoPrimeraCuota.toCurrencyFormat} USD',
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
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
