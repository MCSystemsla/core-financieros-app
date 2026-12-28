// ignore_for_file: deprecated_member_use

import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/campo_texto_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/dropdown_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/catalogo_pais_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/seccion_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/navegacion_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/rediseno_solicitud_ni.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:flutter/material.dart';
import 'package:core_financiero_app/src/config/helpers/format/format_field.dart';
import 'package:core_financiero_app/src/config/helpers/class_validator/class_validator.dart';
import 'package:core_financiero_app/src/config/helpers/uppercase_text/uppercase_text_formatter.dart';
import 'package:core_financiero_app/src/presentation/bloc/solicitudes/solicitud_asalariado/solicitud_asalariado_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:core_financiero_app/src/utils/extensions/lang/lang_extension.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class AsalariadoForm3View extends StatefulWidget {
  final PageController controller;
  const AsalariadoForm3View({super.key, required this.controller});

  @override
  State<AsalariadoForm3View> createState() => _AsalariadoForm3ViewState();
}

class _AsalariadoForm3ViewState extends State<AsalariadoForm3View> {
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

class __FormContentState extends State<_FormContent> {
  Item? paisCasa;
  Item? depCasa;
  Item? munCasa;
  Item? condicionCasa;
  String? nombreDuenoCasa;
  String? pagoAlquiler;
  String? anosResidir;
  String? direccionDomicilio;
  String? barrio;
  Item? sector;
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SolicitudAsalariadoCubit, SolicitudAsalariadoState>(
      builder: (context, state) {
        final cubit = context.read<SolicitudAsalariadoCubit>();
        return SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Form(
            key: formKey,
            child: Column(
              children: [
                SizedBox(height: usaRedisenoSolicitudNi() ? 16 : 30),
                SeccionSolicitudNi(
                  titulo: 'Ubicación',
                  icono: Icons.location_on_outlined,
                  color: RedesignColors.green,
                  colorFondo: RedesignColors.greenTint,
                  espacioFinalLegacy: 30,
                  children: [
                    CatalogoPaisSolicitudNi(
                      validator: (value) =>
                          ClassValidator.validateRequired(value?.valor),
                      codigo: 'PAIS',
                      title: 'País de residencia',
                      onChanged: (item) {
                        paisCasa =
                            Item(name: item?.nombre ?? '', value: item?.valor);
                        depCasa = Item(name: item!.nombre, value: item.valor);

                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objPaisCasaId: paisCasa?.value,
                            objPaisCasaIdVer: paisCasa?.name,
                          ),
                        );
                        setState(() {});
                      },
                      hintText: 'input.select_option'.tr(),
                    ),
                    if (paisCasa?.value != null) ...[
                      const Gap(30),
                      CatalogoPaisSolicitudNi(
                        where: depCasa?.value,
                        codigo: 'DEP',
                        title: 'Departamento de residencia',
                        hintText: 'input.select_option'.tr(),
                        validator: (value) =>
                            ClassValidator.validateRequired(value?.valor),
                        onChanged: (item) {
                          depCasa = Item(
                              name: item?.nombre ?? '', value: item?.valor);
                          munCasa = Item(
                              name: item?.nombre ?? '', value: item?.valor);
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              objDepartamentoCasaId: depCasa?.value,
                              objDepartamentoCasaIdVer: depCasa?.name,
                            ),
                          );
                          setState(() {});
                        },
                      ),
                    ],
                    if (depCasa?.value != null) ...[
                      const Gap(30),
                      CatalogoPaisSolicitudNi(
                        where: munCasa?.value,
                        codigo: 'MUN',
                        title: 'Municipio de residencia',
                        hintText: 'input.select_option'.tr(),
                        validator: (value) =>
                            ClassValidator.validateRequired(value?.valor),
                        onChanged: (item) {
                          munCasa = Item(
                              name: item?.nombre ?? '', value: item?.valor);

                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              objMunicipioCasaId: paisCasa?.value,
                              objMunicipioCasaIdVer: paisCasa?.name,
                            ),
                          );
                          setState(() {});
                        },
                      ),
                    ],
                  ],
                ),
                SeccionSolicitudNi(
                  titulo: 'Vivienda',
                  icono: Icons.home_outlined,
                  color: RedesignColors.amber,
                  colorFondo: RedesignColors.amberTint,
                  espacioFinalLegacy: 20,
                  children: [
                    DropdownSolicitudNi(
                      codigo: 'TIPOVIVIENDA',
                      title: 'Condición Casa',
                      hintText: 'input.select_option'.tr(),
                      validator: (value) =>
                          ClassValidator.validateRequired(value?.value),
                      onChanged: (item) {
                        condicionCasa = item;

                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objCondicionCasaId: condicionCasa?.value,
                            objCondicionCasaIdVer: condicionCasa?.name,
                          ),
                        );
                        setState(() {});
                      },
                    ),
                    if (condicionCasa?.value == 'ALQ') ...[
                      const Gap(30),
                      CampoTextoSolicitudNi(
                        key: const Key('pago_alquiler'),
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                        textInputType: TextInputType.number,
                        inputFormatters: [
                          CurrencyInputFormatter(),
                        ],
                        onChange: (value) {
                          pagoAlquiler = value.replaceAll(',', '');

                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              pagoAlquiler:
                                  double.tryParse(pagoAlquiler ?? '0')?.round(),
                            ),
                          );
                        },
                        title: 'Pago de alquiler',
                        icon: const Icon(Icons.money),
                      ),
                    ],
                    if (condicionCasa?.value != 'ALQ') ...[
                      const Gap(30),
                      CampoTextoSolicitudNi(
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                        key: const Key('nombre_dueno_casa'),
                        inputFormatters: [
                          UpperCaseTextFormatter(),
                        ],
                        onChange: (value) {
                          nombreDuenoCasa = value;

                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              duenoVivienda: nombreDuenoCasa,
                            ),
                          );
                        },
                        title: 'Nombre del dueño de la casa',
                        icon: const Icon(Icons.person),
                      ),
                    ],
                    const Gap(30),
                    CampoTextoSolicitudNi(
                      key: const Key('anos_residir'),
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      textInputType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(2),
                      ],
                      onChange: (value) {
                        anosResidir = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            anosResidirCasa: int.tryParse(anosResidir ?? '0'),
                          ),
                        );
                      },
                      title: 'Años de residencia',
                      icon: const Icon(Icons.house),
                    ),
                    const Gap(30),
                    CampoTextoSolicitudNi(
                      key: const Key('direccion_domicilio'),
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                      ],
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      onChange: (value) {
                        direccionDomicilio = value;

                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            direccionCasa: direccionDomicilio,
                          ),
                        );
                      },
                      title: 'Dirección Domicilio',
                      icon: const Icon(Icons.house),
                    ),
                    const Gap(30),
                    CampoTextoSolicitudNi(
                      key: const Key('barrio'),
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                      ],
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      onChange: (value) {
                        barrio = value;

                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            barrioCasa: barrio,
                          ),
                        );
                      },
                      title: 'Barrio de domicilio',
                      icon: const Icon(Icons.house),
                    ),
                  ],
                ),
                NavegacionSolicitudNi(
                  onSiguiente: () {
                    if (!formKey.currentState!.validate()) return;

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
}
