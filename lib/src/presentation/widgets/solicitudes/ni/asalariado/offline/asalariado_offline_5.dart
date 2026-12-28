// ignore_for_file: deprecated_member_use

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:core_financiero_app/src/config/helpers/class_validator/class_validator.dart';
import 'package:core_financiero_app/src/config/helpers/format/format_field.dart';
import 'package:core_financiero_app/src/config/helpers/formatter/dash_formater.dart';
import 'package:core_financiero_app/src/config/helpers/uppercase_text/uppercase_text_formatter.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/responses/asalariado_responses_local_db.dart';
import 'package:core_financiero_app/src/presentation/bloc/solicitudes/solicitud_asalariado/solicitud_asalariado_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/pop_up/custom_alert_dialog.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/campo_texto_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/telefono_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/seccion_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/navegacion_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/rediseno_solicitud_ni.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

class AsalariadoOffline5 extends StatefulWidget {
  final PageController controller;
  final AsalariadoResponsesLocalDb asalariadoResponsesLocalDb;

  const AsalariadoOffline5({
    super.key,
    required this.controller,
    required this.asalariadoResponsesLocalDb,
  });

  @override
  State<AsalariadoOffline5> createState() => _AsalariadoOffline5State();
}

class _AsalariadoOffline5State extends State<AsalariadoOffline5>
    with AutomaticKeepAliveClientMixin {
  String? nombreEmpresa;
  String? barrioEmpresa;
  String? otrosIngresos;
  String? cargo;
  String? lugarTrabajoAnterior;
  String? fuenteOtrosIngresos;
  String? telefonoOficina;
  String telefonoCodeOficina = '+503';
  String? salarioNetoMensual;
  String? tiempoDeTrabajar;
  String? direccionEmpresa;
  String? totalIngresoMes;
  final formKey = GlobalKey<FormState>();
  void getTotalIngresoMes() {
    final double? salarioNetoMes =
        double.tryParse(salarioNetoMensual?.replaceAll(',', '') ?? '0');
    final double? otrosIngresosMes =
        double.tryParse(otrosIngresos?.replaceAll(',', '') ?? '0');
    final totalIngresosMesSum = (salarioNetoMes ?? 0) + (otrosIngresosMes ?? 0);

    setState(() {
      totalIngresoMes = totalIngresosMesSum.toStringAsFixed(2);
      context.read<SolicitudAsalariadoCubit>().onFieldChanged(
            () => context.read<SolicitudAsalariadoCubit>().state.copyWith(
                  totalIngresoMes: totalIngresosMesSum,
                ),
          );
    });
  }

  @override
  void initState() {
    super.initState();
    final solicitud = widget.asalariadoResponsesLocalDb;
    nombreEmpresa = solicitud.nombreTrabajo;
    barrioEmpresa = solicitud.barrioTrabajo;
    otrosIngresos = solicitud.otrosIngresosCordoba.toString();
    cargo = solicitud.cargo;
    lugarTrabajoAnterior = solicitud.lugarTrabajoAnterior;
    fuenteOtrosIngresos = solicitud.fuenteOtrosIngresos;
    telefonoOficina = solicitud.telefonoTrabajo;
    salarioNetoMensual = solicitud.salarioNetoCordoba.toString();
    tiempoDeTrabajar = solicitud.tiempoLaborar;
    direccionEmpresa = solicitud.direccionTrabajo;
    totalIngresoMes = solicitud.totalIngresoMes.toString();

    context.read<SolicitudAsalariadoCubit>().onFieldChanged(
          () => context.read<SolicitudAsalariadoCubit>().state.copyWith(
                nombreTrabajo: nombreEmpresa,
                barrioTrabajo: barrioEmpresa,
                otrosIngresosCordoba: double.tryParse(otrosIngresos ?? '0'),
                cargo: cargo,
                lugarTrabajoAnterior: lugarTrabajoAnterior,
                fuenteOtrosIngresos: fuenteOtrosIngresos,
                telefonoTrabajo: telefonoOficina,
                salarioNetoCordoba: double.tryParse(salarioNetoMensual ?? '0'),
                tiempoLaborar: tiempoDeTrabajar,
                direccionTrabajo: direccionEmpresa,
                totalIngresoMes: double.tryParse(totalIngresoMes ?? '0'),
              ),
        );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocBuilder<SolicitudAsalariadoCubit, SolicitudAsalariadoState>(
      builder: (context, state) {
        final cubit = context.read<SolicitudAsalariadoCubit>();
        return SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: usaRedisenoSolicitudNi() ? 16 : 30),
                SeccionSolicitudNi(
                  titulo: 'Empleo e ingresos',
                  icono: Icons.work_outline_rounded,
                  color: RedesignColors.indigo,
                  colorFondo: RedesignColors.indigoTint,
                  espacioFinalLegacy: 20,
                  children: [
                    if (!usaRedisenoSolicitudNi()) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Text(
                          'Datos del empleo del solicitante',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      const Gap(30),
                    ],
                    CampoTextoSolicitudNi(
                      initialValue: nombreEmpresa,
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                      ],
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      onChange: (value) {
                        nombreEmpresa = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            nombreTrabajo: nombreEmpresa,
                          ),
                        );
                      },
                      title: 'Nombre de la empresa',
                      icon: const Icon(Icons.business),
                    ),
                    const Gap(30),
                    CampoTextoSolicitudNi(
                      initialValue: direccionEmpresa,
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                      ],
                      onChange: (value) {
                        direccionEmpresa = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            direccionTrabajo: direccionEmpresa,
                          ),
                        );
                      },
                      title: 'Dirección de la empresa',
                      icon: const Icon(Icons.location_on),
                    ),
                    const Gap(30),
                    CampoTextoSolicitudNi(
                      initialValue: barrioEmpresa,
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                      ],
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      onChange: (value) {
                        barrioEmpresa = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            barrioTrabajo: barrioEmpresa,
                          ),
                        );
                      },
                      title: 'Barrio de la empresa',
                      icon: const Icon(Icons.location_city),
                    ),
                    const Gap(30),
                    CampoTextoSolicitudNi(
                      initialValue: otrosIngresos,
                      onChange: (value) {
                        otrosIngresos = value.replaceAll(',', '');

                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            otrosIngresosCordoba:
                                double.tryParse(otrosIngresos ?? '0'),
                          ),
                        );
                        getTotalIngresoMes();
                      },
                      inputFormatters: [
                        CurrencyInputFormatter(),
                      ],
                      textInputType: TextInputType.number,
                      title: 'Otros ingresos (C\$)',
                      icon: const Icon(Icons.wallet),
                    ),
                    const Gap(30),
                    CampoTextoSolicitudNi(
                      initialValue: cargo,
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                      ],
                      onChange: (value) {
                        cargo = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            cargo: cargo,
                          ),
                        );
                      },
                      title: 'Cargo que Ocupa',
                      icon: const Icon(Icons.badge),
                    ),
                    const Gap(30),
                    CampoTextoSolicitudNi(
                      initialValue: lugarTrabajoAnterior,
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                      ],
                      onChange: (value) {
                        lugarTrabajoAnterior = value;

                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            lugarTrabajoAnterior: lugarTrabajoAnterior,
                          ),
                        );
                      },
                      title: 'Lugar trabajo anterior',
                      icon: const Icon(Icons.history),
                    ),
                    const Gap(30),
                    CampoTextoSolicitudNi(
                      initialValue: fuenteOtrosIngresos,
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                      ],
                      onChange: (value) {
                        fuenteOtrosIngresos = value;

                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            fuenteOtrosIngresos: fuenteOtrosIngresos,
                          ),
                        );
                      },
                      title: 'Fuente otros ingresos',
                      icon: const Icon(Icons.source),
                    ),
                    const Gap(30),
                    TelefonoSolicitudNi(
                      initialValue: telefonoOficina,
                      textInputType: TextInputType.phone,
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      onCountryCodeChange: (value) {
                        telefonoCodeOficina = value?.dialCode ?? '+503';
                      },
                      maxLength: 9,
                      isRequired: false,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(9),
                        DashFormatter(),
                      ],
                      onChange: (value) {
                        telefonoOficina = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            telefonoTrabajo: telefonoCodeOficina +
                                telefonoOficina!.replaceAll('-', ''),
                          ),
                        );
                      },
                      title: 'Teléfono Oficina',
                      icon: const Icon(Icons.phone),
                    ),
                    const Gap(30),
                    CampoTextoSolicitudNi(
                      initialValue: salarioNetoMensual,
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      onChange: (value) {
                        salarioNetoMensual = value.replaceAll(',', '');

                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            salarioNetoCordoba:
                                double.tryParse(salarioNetoMensual ?? '0'),
                          ),
                        );
                        getTotalIngresoMes();
                      },
                      textInputType: TextInputType.number,
                      inputFormatters: [
                        CurrencyInputFormatter(),
                      ],
                      title: 'Salario Neto Mensual (C\$)',
                      icon: const Icon(Icons.money),
                    ),
                    const Gap(30),
                    CampoTextoSolicitudNi(
                      readOnly: true,
                      // initialValue: totalIngresoMes,
                      textInputType: TextInputType.number,
                      inputFormatters: [
                        CurrencyInputFormatter(),
                      ],
                      hintText: totalIngresoMes,
                      title: 'Total ingresos mes (C\$)',
                      icon: const Icon(Icons.summarize),
                    ),
                    const Gap(30),
                    CampoTextoSolicitudNi(
                      initialValue: tiempoDeTrabajar,
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      onChange: (value) {
                        tiempoDeTrabajar = value;

                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            tiempoLaborar: tiempoDeTrabajar,
                          ),
                        );
                      },
                      textInputType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(2),
                      ],
                      title: 'Tiempo de Trabajar',
                      icon: const Icon(Icons.schedule),
                    ),
                  ],
                ),
                NavegacionSolicitudNi(
                  onSiguiente: () {
                    if (!formKey.currentState!.validate()) return;

                    if ((double.tryParse(totalIngresoMes ?? '0') ?? 0) <
                        (double.tryParse(salarioNetoMensual ?? '0') ?? 0.0)) {
                      CustomAlertDialog(
                        context: context,
                        title:
                            'El total de ingresos del mes no puede ser menor al salario neto mensual',
                        onDone: () => context.pop(),
                      ).showDialog(context, dialogType: DialogType.warning);
                      return;
                    }
                    cubit.onFieldChanged(
                      () => cubit.state.copyWith(
                        totalIngresoMes:
                            double.tryParse(totalIngresoMes ?? '0'),
                      ),
                    );

                    widget.controller.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeIn,
                    );
                  },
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
