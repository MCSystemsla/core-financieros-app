// ignore_for_file: deprecated_member_use

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:core_financiero_app/src/config/helpers/class_validator/class_validator.dart';
import 'package:core_financiero_app/src/config/helpers/format/format_field.dart';
import 'package:core_financiero_app/src/config/helpers/formatter/dash_formater.dart';
import 'package:core_financiero_app/src/config/helpers/uppercase_text/uppercase_text_formatter.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/responses/asalariado_responses_local_db.dart';
import 'package:core_financiero_app/src/presentation/bloc/solicitudes/solicitud_asalariado/solicitud_asalariado_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/pop_up/custom_alert_dialog.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/catalogo/catalogo_valor_nacionalidad.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:core_financiero_app/src/utils/extensions/lang/lang_extension.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/campo_texto_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/dropdown_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/catalogo_pais_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/telefono_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/seccion_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/navegacion_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/rediseno_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/lista_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/titulo_grupo_solicitud_ni.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_multi_formatter/formatters/formatter_extension_methods.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

class AsalariadoOffline6 extends StatefulWidget {
  final PageController controller;
  final AsalariadoResponsesLocalDb? asalariadoResponsesLocalDb;

  const AsalariadoOffline6({
    super.key,
    required this.controller,
    this.asalariadoResponsesLocalDb,
  });

  @override
  State<AsalariadoOffline6> createState() => _AsalariadoOffline6State();
}

class _AsalariadoOffline6State extends State<AsalariadoOffline6>
    with AutomaticKeepAliveClientMixin {
  String? nombreFamiliarCercano;
  String? telefonoFamiliarCercano;
  Item? parentescoFamiliarCercano;
  String? direccionDomicilioFamiiiar;
  String? nombreConyuge;
  String? nacionalidadConyuge;
  String? profesionConyuge;
  String? trabajaConyuge;
  String? salarioNetoMensualConyuge;
  String? otrosIngresosConyuge;
  String? fuenteOtrosIngresosConyuge;
  String? totalIngresosMesConyuge;
  String? observaciones;
  String? nombreDelaEmpresaConyuge;
  String? telefonoOficinaConyuge;
  String telefonoOficinaCodeConyuge = '+503';
  String? direccionTrabajoConyugue;
  String? tiempoLaborarConyugue;
  String? estadoCivil;
  String? estadoCivilVer;

  final formKey = GlobalKey<FormState>();
  void getTotalIngresoMes() {
    final double? salarioNetoMes =
        double.tryParse(salarioNetoMensualConyuge?.replaceAll(',', '') ?? '0');
    final double? otrosIngresosMes =
        double.tryParse(otrosIngresosConyuge?.replaceAll(',', '') ?? '0');
    final totalIngresosMesSum = (salarioNetoMes ?? 0) + (otrosIngresosMes ?? 0);

    setState(() {
      totalIngresosMesConyuge = totalIngresosMesSum.toStringAsFixed(2);
      context.read<SolicitudAsalariadoCubit>().onFieldChanged(
            () => context.read<SolicitudAsalariadoCubit>().state.copyWith(
                  totalIngresoMesConyugue:
                      double.tryParse(totalIngresosMesConyuge ?? '0'),
                ),
          );
    });
  }

  @override
  void initState() {
    super.initState();
    final solicitud = widget.asalariadoResponsesLocalDb;
    nombreFamiliarCercano = solicitud?.nombreFamiliarCercano;
    telefonoFamiliarCercano = solicitud?.telefonoFamiliarCercano;
    parentescoFamiliarCercano = Item(
      name: solicitud?.objParentescoFamiliarCercanoIdVer ??
          solicitud?.objParentescoFamiliarCercanoId ??
          '',
      value: solicitud?.objParentescoFamiliarCercanoId ?? '',
    );
    direccionDomicilioFamiiiar = solicitud?.direccionFamiliarCercano;
    nombreConyuge = solicitud?.nombreConyugue;
    nacionalidadConyuge = solicitud?.nacionalidadConyugue;
    profesionConyuge = solicitud?.profesionConyugue;
    trabajaConyuge = (solicitud?.trabajaConyugue ?? false)
        ? 'input.yes'.tr()
        : 'input.no'.tr();
    salarioNetoMensualConyuge = solicitud?.sueldoMesConyugue.toString();
    otrosIngresosConyuge = solicitud?.otrosIngresosConyugue.toString();
    fuenteOtrosIngresosConyuge = solicitud?.fuenteOtrosIngresosConyugue;
    totalIngresosMesConyuge = solicitud?.totalIngresoMesConyugue.toString();
    observaciones = solicitud?.observacion;
    nombreDelaEmpresaConyuge = solicitud?.trabajoConyugue;
    telefonoOficinaConyuge = solicitud?.telefonoTrabajoConyugue;
    direccionTrabajoConyugue = solicitud?.direccionTrabajoConyugue;
    tiempoLaborarConyugue = solicitud?.tiempoLaborarConyugue;
    estadoCivil = solicitud?.objEstadoCivilId;
    estadoCivilVer = solicitud?.objEstadoCivilIdVer;
    totalIngresosMesConyuge = solicitud?.totalIngresoMesConyugue.toString();

    context.read<SolicitudAsalariadoCubit>().onFieldChanged(
          () => context.read<SolicitudAsalariadoCubit>().state.copyWith(
                nombreFamiliarCercano: nombreFamiliarCercano,
                telefonoFamiliarCercano: telefonoFamiliarCercano,
                objParentescoFamiliarCercanoId:
                    parentescoFamiliarCercano?.value,
                objParentescoFamiliarCercanoIdVer:
                    parentescoFamiliarCercano?.name,
                direccionFamiliarCercano: direccionDomicilioFamiiiar,
                nombreConyugue: nombreConyuge,
                nacionalidadConyugue: nacionalidadConyuge,
                profesionConyugue: profesionConyuge,
                trabajaConyugue: trabajaConyuge == 'input.yes'.tr(),
                sueldoMesConyugue:
                    double.tryParse(salarioNetoMensualConyuge ?? '0'),
                otrosIngresosConyugue:
                    double.tryParse(otrosIngresosConyuge ?? '0'),
                fuenteOtrosIngresosConyugue: fuenteOtrosIngresosConyuge,
                totalIngresoMesConyugue:
                    double.tryParse(totalIngresosMesConyuge ?? '0'),
                observacion: observaciones,
                trabajoConyugue: nombreDelaEmpresaConyuge,
                telefonoTrabajoConyugue: telefonoOficinaConyuge,
                tiempoLaborarConyugue: tiempoLaborarConyugue,
                objEstadoCivilId: estadoCivil,
                objEstadoCivilIdVer: estadoCivilVer,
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
                  titulo: 'Familiar no cercano',
                  icono: Icons.contact_phone_outlined,
                  color: RedesignColors.teal,
                  colorFondo: RedesignColors.tealTint,
                  espacioFinalLegacy: 20,
                  children: [
                    if (!usaRedisenoSolicitudNi()) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Text(
                          'Datos familiar no cercano que no viva con usted',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      const Gap(30),
                    ],
                    CampoTextoSolicitudNi(
                      initialValue: nombreFamiliarCercano,
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                      ],
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      onChange: (value) {
                        nombreFamiliarCercano = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            nombreFamiliarCercano: nombreFamiliarCercano,
                          ),
                        );
                      },
                      title: 'Nombre y Apellido del familiar no cercano',
                      icon: const Icon(Icons.person_outline),
                    ),
                    const Gap(30),
                    TelefonoSolicitudNi(
                      initialValue: telefonoFamiliarCercano,
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      onChange: (value) {
                        telefonoFamiliarCercano = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            telefonoFamiliarCercano:
                                telefonoFamiliarCercano?.replaceAll('-', ''),
                          ),
                        );
                      },
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(9),
                        DashFormatter(),
                      ],
                      maxLength: 9,
                      isRequired: false,
                      hintText: 'Ingresa Teléfono de la persona no cercana',
                      title: 'Teléfono del familiar no cercano',
                      icon: const Icon(Icons.phone_outlined),
                      textInputType: TextInputType.phone,
                    ),
                    const Gap(30),
                    DropdownSolicitudNi(
                      selectedItem: Item(
                        name: parentescoFamiliarCercano?.name ?? '',
                        value: parentescoFamiliarCercano?.value,
                      ),
                      hintText: 'input.select_option'.tr(),
                      validator: (value) =>
                          ClassValidator.validateRequired(value?.value),
                      codigo: 'PARENTESCO',
                      onChanged: (item) {
                        parentescoFamiliarCercano = item;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objParentescoFamiliarCercanoId: item?.value,
                            objParentescoFamiliarCercanoIdVer: item?.name,
                          ),
                        );
                        setState(() {});
                      },
                      title: 'Parentesco del familiar no cercano',
                    ),
                    const Gap(30),
                    CampoTextoSolicitudNi(
                      initialValue: direccionDomicilioFamiiiar,
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                      ],
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      onChange: (value) {
                        direccionDomicilioFamiiiar = value;

                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            direccionFamiliarCercano:
                                direccionDomicilioFamiiiar,
                          ),
                        );
                      },
                      title: 'Dirección Domicilio del familiar no cercano',
                      icon: const Icon(Icons.location_on_outlined),
                    ),
                    if (!usaRedisenoSolicitudNi()) const Divider(),
                  ],
                ),
                SeccionSolicitudNi(
                  titulo: 'Estado civil y cónyuge',
                  icono: Icons.favorite_border_rounded,
                  color: RedesignColors.purple,
                  colorFondo: RedesignColors.purpleTint,
                  espacioFinalLegacy: 20,
                  children: [
                    if (!usaRedisenoSolicitudNi()) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Text(
                          'Datos Civil del solicitante',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      const Gap(30),
                    ],
                    DropdownSolicitudNi(
                      selectedItem: Item(
                        name: estadoCivil ?? '',
                        value: estadoCivilVer,
                      ),
                      hintText: 'input.select.option'.tr(),
                      validator: (value) =>
                          ClassValidator.validateRequired(value?.value),
                      codigo: 'ESTADOCIVIL',
                      onChanged: (item) {
                        estadoCivil = item?.value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objEstadoCivilId: estadoCivil,
                            objEstadoCivilIdVer: item?.name,
                          ),
                        );
                        setState(() {});
                      },
                      title: 'Estado Civil',
                    ),
                    if (estadoCivil == 'CAS' || estadoCivil == 'UNI') ...[
                      const Gap(30),
                      const TituloGrupoSolicitudNi('Datos de Cónyuge'),
                      const Gap(30),
                      CampoTextoSolicitudNi(
                        initialValue: nombreConyuge,
                        inputFormatters: [
                          UpperCaseTextFormatter(),
                        ],
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                        onChange: (value) {
                          nombreConyuge = value;

                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              nombreConyugue: nombreConyuge,
                            ),
                          );
                        },
                        title: 'Nombre y Apellido del Cónyuge',
                        icon: const Icon(Icons.person),
                      ),
                      const Gap(30),
                      CatalogoPaisSolicitudNi(
                        selectedItem: ItemNacionalidad(
                          id: 0,
                          valor: nacionalidadConyuge!,
                          nombre: nacionalidadConyuge ?? '',
                          relacion: '',
                        ),
                        validator: (value) =>
                            ClassValidator.validateRequired(value?.valor),
                        codigo: 'PAIS',
                        title: 'Nacionalidad del Cónyuge',
                        onChanged: (item) {
                          nacionalidadConyuge = item?.valor;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              nacionalidadConyugue: nacionalidadConyuge,
                            ),
                          );
                          setState(() {});
                        },
                        hintText: 'input.select_option'.tr(),
                      ),
                      const Gap(30),
                      CampoTextoSolicitudNi(
                        initialValue: profesionConyuge,
                        inputFormatters: [
                          UpperCaseTextFormatter(),
                        ],
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                        onChange: (value) {
                          profesionConyuge = value;

                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              profesionConyugue: profesionConyuge,
                            ),
                          );
                        },
                        title: 'Profesión del Cónyuge',
                        icon: const Icon(Icons.work_outline),
                      ),
                      const Gap(30),
                      Padding(
                        padding: usaRedisenoSolicitudNi()
                            ? EdgeInsets.zero
                            : const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 5),
                        child: ListaSolicitudNi(
                          initialValue: trabajaConyuge,
                          validator: (value) =>
                              ClassValidator.validateRequired(value),
                          dropdownColor: Colors.white,
                          isContainIcon: true,
                          title: '¿Trabaja su Cónyuge?:',
                          items: ['input.yes'.tr(), 'input.no'.tr()],
                          onChanged: (item) {
                            trabajaConyuge = item;
                            cubit.onFieldChanged(
                              () => cubit.state.copyWith(
                                trabajaConyugue:
                                    trabajaConyuge == 'input.yes'.tr(),
                              ),
                            );
                            setState(() {});
                          },
                          // validator: (value) {},
                          toStringItem: (item) => item,
                          hintText: 'input.select_option'.tr(),
                        ),
                      ),
                      if (trabajaConyuge == 'input.yes'.tr()) ...[
                        const Gap(30),
                        CampoTextoSolicitudNi(
                          initialValue: nombreDelaEmpresaConyuge,
                          validator: (value) =>
                              ClassValidator.validateRequired(value),
                          inputFormatters: [
                            UpperCaseTextFormatter(),
                          ],
                          onChange: (value) {
                            nombreDelaEmpresaConyuge = value;
                            cubit.onFieldChanged(
                              () => cubit.state.copyWith(
                                trabajoConyugue: nombreDelaEmpresaConyuge,
                              ),
                            );
                          },
                          title:
                              'Nombre de la empresa donde trabaja su Cónyuge',
                          icon: const Icon(Icons.business_outlined),
                        ),
                        const Gap(30),
                        CampoTextoSolicitudNi(
                          initialValue: direccionTrabajoConyugue,
                          validator: (value) =>
                              ClassValidator.validateRequired(value),
                          inputFormatters: [
                            UpperCaseTextFormatter(),
                          ],
                          onChange: (value) {
                            direccionTrabajoConyugue = value;

                            cubit.onFieldChanged(
                              () => cubit.state.copyWith(
                                direccionTrabajoConyugue:
                                    direccionTrabajoConyugue,
                              ),
                            );
                          },
                          title:
                              'Dirección de la Empresa donde trabaja su Cónyuge',
                          icon: const Icon(Icons.location_on),
                        ),
                        const Gap(30),
                        CampoTextoSolicitudNi(
                          initialValue: tiempoLaborarConyugue,
                          validator: (value) =>
                              ClassValidator.validateRequired(value),
                          textInputType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(2),
                          ],
                          onChange: (value) {
                            tiempoLaborarConyugue = value;
                            cubit.onFieldChanged(
                              () => cubit.state.copyWith(
                                tiempoLaborarConyugue: tiempoLaborarConyugue,
                              ),
                            );
                          },
                          title: 'Tiempo de laborar su Cónyuge',
                          icon: const Icon(Icons.access_time),
                        ),
                        const Gap(30),
                        CampoTextoSolicitudNi(
                          initialValue: salarioNetoMensualConyuge,
                          validator: (value) =>
                              ClassValidator.validateRequired(value),
                          textInputType: TextInputType.number,
                          inputFormatters: [
                            CurrencyInputFormatter(),
                          ],
                          onChange: (value) {
                            salarioNetoMensualConyuge =
                                value.replaceAll(',', '');

                            cubit.onFieldChanged(
                              () => cubit.state.copyWith(
                                sueldoMesConyugue: double.tryParse(
                                    salarioNetoMensualConyuge ?? '0'),
                              ),
                            );
                            getTotalIngresoMes();
                          },
                          title: 'Salario Neto Mensual Cónyuge (C\$)',
                          icon: const Icon(Icons.attach_money_outlined),
                        ),
                        const Gap(30),
                        CampoTextoSolicitudNi(
                          initialValue: otrosIngresosConyuge,
                          textInputType: TextInputType.number,
                          inputFormatters: [
                            CurrencyInputFormatter(),
                          ],
                          onChange: (value) {
                            otrosIngresosConyuge = value.replaceAll(',', '');

                            cubit.onFieldChanged(
                              () => cubit.state.copyWith(
                                otrosIngresosConyugue: double.tryParse(
                                    otrosIngresosConyuge ?? '0'),
                              ),
                            );
                            getTotalIngresoMes();
                          },
                          title: 'Otros ingresos Cónyuge (C\$)',
                          icon: const Icon(Icons.payments),
                        ),
                        const Gap(30),
                        CampoTextoSolicitudNi(
                          initialValue: fuenteOtrosIngresosConyuge,
                          inputFormatters: [
                            UpperCaseTextFormatter(),
                          ],
                          onChange: (value) {
                            fuenteOtrosIngresosConyuge = value;
                            cubit.onFieldChanged(
                              () => cubit.state.copyWith(
                                fuenteOtrosIngresosConyugue:
                                    fuenteOtrosIngresosConyuge,
                              ),
                            );
                          },
                          title: 'Fuentes otros ingresos Cónyuge',
                          icon: const Icon(Icons.source_outlined),
                        ),
                        const Gap(30),
                        CampoTextoSolicitudNi(
                          readOnly: true,
                          hintText: totalIngresosMesConyuge?.toCurrencyString(),
                          textInputType: TextInputType.number,
                          inputFormatters: [
                            CurrencyInputFormatter(),
                          ],
                          onChange: (value) {
                            totalIngresosMesConyuge = value.replaceAll(',', '');
                            cubit.onFieldChanged(
                              () => cubit.state.copyWith(
                                totalIngresoMesConyugue: double.tryParse(
                                    totalIngresosMesConyuge ?? '0'),
                              ),
                            );
                          },
                          title: 'Total ingresos mes Cónyuge (C\$)',
                          icon: const Icon(Icons.calculate_outlined),
                        ),
                        const Gap(30),
                        CampoTextoSolicitudNi(
                          initialValue: observaciones,
                          inputFormatters: [
                            UpperCaseTextFormatter(),
                          ],
                          onChange: (value) {
                            observaciones = value;
                            cubit.onFieldChanged(
                              () => cubit.state.copyWith(
                                observacion: observaciones,
                              ),
                            );
                          },
                          title: 'Observaciones del Cónyuge',
                          icon: const Icon(Icons.note_alt_outlined),
                        ),
                        const Gap(30),
                        TelefonoSolicitudNi(
                          initialValue: telefonoOficinaConyuge,
                          validator: (value) =>
                              ClassValidator.validateRequired(value),
                          onCountryCodeChange: (value) {},
                          textInputType: TextInputType.phone,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(9),
                            DashFormatter(),
                          ],
                          onChange: (value) {
                            telefonoOficinaConyuge = value;

                            cubit.onFieldChanged(
                              () => cubit.state.copyWith(
                                telefonoTrabajoConyugue:
                                    (telefonoOficinaConyuge ?? '')
                                        .replaceAll('-', ''),
                              ),
                            );
                          },
                          maxLength: 9,
                          isRequired: false,
                          title: 'Teléfono Oficina',
                          icon: const Icon(Icons.phone_iphone_outlined),
                        ),
                      ],
                    ],
                  ],
                ),
                NavegacionSolicitudNi(
                  onSiguiente: () {
                    if (!formKey.currentState!.validate()) return;
                    final totalIngresosConyugueNumber =
                        (double.tryParse(totalIngresosMesConyuge ?? '0') ?? 0);

                    final salarioNetoConyugueNumber =
                        (double.tryParse(salarioNetoMensualConyuge ?? '0') ??
                            0);

                    if (totalIngresosConyugueNumber <
                        salarioNetoConyugueNumber) {
                      CustomAlertDialog(
                        context: context,
                        title:
                            'El total ingresos del mes no puede ser menor al salario neto mensual',
                        onDone: () => context.pop(),
                      ).showDialog(context, dialogType: DialogType.warning);
                      return;
                    }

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
