// ignore_for_file: deprecated_member_use

import 'package:core_financiero_app/src/config/helpers/class_validator/class_validator.dart';
import 'package:core_financiero_app/src/config/helpers/uppercase_text/uppercase_text_formatter.dart';
import 'package:core_financiero_app/src/config/theme/app_colors.dart';
import 'package:core_financiero_app/src/presentation/bloc/solicitudes/solicitud_nueva_menor/solicitud_nueva_menor_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:core_financiero_app/src/utils/extensions/lang/lang_extension.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/campo_texto_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/dropdown_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/catalogo_pais_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/seccion_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/navegacion_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/rediseno_solicitud_ni.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/lista_solicitud_ni.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class NuevaMenorEspepsWidgetView extends StatefulWidget {
  final PageController controller;
  const NuevaMenorEspepsWidgetView({
    super.key,
    required this.controller,
  });

  @override
  State<NuevaMenorEspepsWidgetView> createState() =>
      _NuevaMenorEspepsWidgetViewState();
}

class _NuevaMenorEspepsWidgetViewState
    extends State<NuevaMenorEspepsWidgetView> {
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
  String? esPeps;
  String? nombreEntidadPeps;
  String? paisPeps;
  String? periodoPeps;
  String? cargoOficialPeps;
  String? tieneFamiliarPeps;
  String? nombreFamiliarPeps;
  String? parentesco;
  String? cargoParentesco;
  String? nombreEntidadPeps2;
  String? periodoPeps2;
  String? paisPeps2;
  String? nombreFamiliarPeps2;
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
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
                  titulo: 'Persona expuesta políticamente',
                  icono: Icons.shield_outlined,
                  color: RedesignColors.indigo,
                  colorFondo: RedesignColors.indigoTint,
                  espacioFinalLegacy: 20,
                  children: [
                    ItemsSolicitudNi(
                      key: const Key('esPeps'),
                      title: 'Es PEPS',
                      isRequired: true,
                      onChanged: (item) {
                        if (item == null) return;
                        esPeps = item.value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            espeps: esPeps,
                          ),
                        );

                        setState(() {});
                      },
                      hintText: 'input.select_option'.tr(),
                      enabled: true,
                      items: [
                        Item(name: 'input.yes'.tr(), value: 'input.yes'.tr()),
                        Item(name: 'input.no'.tr(), value: 'input.no'.tr()),
                      ],
                      validator: (value) =>
                          ClassValidator.validateRequired(value?.value),
                    ),
                    if (esPeps == 'input.yes'.tr()) ...[
                      const Gap(20),
                      CampoTextoSolicitudNi(
                        maxLength: 50,
                        inputFormatters: [
                          UpperCaseTextFormatter(),
                        ],
                        key: const ValueKey('nombreEntidadPeps'),
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                        icon: Icon(
                          Icons.business,
                          color: AppColors.getPrimaryColor(),
                        ),
                        title: 'Nombre de Entidad PEPS',
                        hintText: 'Ingresa Nombre de Entidad PEPs',
                        isValid: null,
                        onChange: (value) {
                          nombreEntidadPeps = value;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                                nombreDeEntidadPeps: nombreEntidadPeps),
                          );
                        },
                      ),
                      const Gap(20),
                      CatalogoPaisSolicitudNi(
                        hintText: 'input.select_option'.tr(),
                        validator: (value) =>
                            ClassValidator.validateRequired(value?.valor),
                        title: 'País PEPs',
                        onChanged: (item) {
                          if (item == null || !mounted) return;
                          paisPeps = item.valor;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              paisPeps: paisPeps,
                              paisPepsVer: item.nombre,
                            ),
                          );
                        },
                        codigo: 'PAIS',
                      ),
                      const Gap(20),
                      CampoTextoSolicitudNi(
                        maxLength: 50,
                        inputFormatters: [
                          UpperCaseTextFormatter(),
                        ],
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                        key: const ValueKey('cargoOficialPeps'),
                        icon: Icon(
                          Icons.work,
                          color: AppColors.getPrimaryColor(),
                        ),
                        title: 'Cargo Oficial PEPS',
                        hintText: 'Ingresa Cargo Oficial PEPS',
                        isValid: null,
                        onChange: (value) {
                          cargoOficialPeps = value;
                          cubit.onFieldChanged(
                            () => cubit.state
                                .copyWith(cargoOficialPeps: cargoOficialPeps),
                          );
                        },
                      ),
                      const Gap(20),
                      CampoTextoSolicitudNi(
                        textInputType: TextInputType.number,
                        inputFormatters: [
                          UpperCaseTextFormatter(),
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(2),
                        ],
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                        key: const ValueKey('periodoPeps'),
                        icon: Icon(
                          Icons.calendar_today,
                          color: AppColors.getPrimaryColor(),
                        ),
                        title: 'Período PEPS',
                        hintText: 'Período PEPS',
                        isValid: null,
                        onChange: (value) {
                          periodoPeps = value;
                          cubit.onFieldChanged(
                            () =>
                                cubit.state.copyWith(periodoPeps: periodoPeps),
                          );
                        },
                      ),
                      const Gap(20),
                    ],
                  ],
                ),
                SeccionSolicitudNi(
                  titulo: 'Familiar PEPS',
                  icono: Icons.people_outline_rounded,
                  color: RedesignColors.purple,
                  colorFondo: RedesignColors.purpleTint,
                  espacioFinalLegacy: 20,
                  children: [
                    ItemsSolicitudNi(
                      key: const Key('tieneFamiliarPeps'),
                      title: '¿Tiene Familiar PEPS?',
                      isRequired: true,
                      onChanged: (item) {
                        if (item == null) return;
                        tieneFamiliarPeps = item.value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            tieneFamiliarPeps: tieneFamiliarPeps,
                          ),
                        );
                        setState(() {});
                      },
                      hintText: 'input.select_option'.tr(),
                      enabled: true,
                      items: [
                        Item(name: 'input.yes'.tr(), value: 'input.yes'.tr()),
                        Item(name: 'input.no'.tr(), value: 'input.no'.tr()),
                      ],
                      validator: (value) =>
                          ClassValidator.validateRequired(value?.value),
                    ),
                    if (tieneFamiliarPeps == 'input.yes'.tr()) ...[
                      const Gap(20),
                      CampoTextoSolicitudNi(
                        maxLength: 50,
                        inputFormatters: [
                          UpperCaseTextFormatter(),
                        ],
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                        key: const ValueKey('nombreFamiliarPeps2'),
                        icon: Icon(
                          Icons.person,
                          color: AppColors.getPrimaryColor(),
                        ),
                        title: 'Nombre Familiar PEPS',
                        hintText: 'Ingresa Nombre Familiar PEPS',
                        isValid: null,
                        onChange: (value) {
                          nombreFamiliarPeps2 = value;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                                nombreFamiliarPeps2: nombreFamiliarPeps2),
                          );
                        },
                      ),
                      const Gap(20),
                      DropdownSolicitudNi(
                        hintText: 'input.select_option'.tr(),
                        validator: (value) =>
                            ClassValidator.validateRequired(value?.value),
                        codigo: 'PARENTESCO',
                        onChanged: (item) {
                          if (item == null) return;
                          parentesco = item.value;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              parentescoFamiliarPeps2: parentesco,
                              parentescoFamiliarPeps2Ver: item.name,
                            ),
                          );
                        },
                        title: 'Parentesco Familiar PEPS',
                      ),
                      const Gap(20),
                      CampoTextoSolicitudNi(
                        maxLength: 50,
                        inputFormatters: [
                          UpperCaseTextFormatter(),
                        ],
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                        key: const ValueKey('cargoParentesco'),
                        icon: Icon(
                          Icons.work,
                          color: AppColors.getPrimaryColor(),
                        ),
                        title: 'Cargo Familiar PEPS',
                        hintText: 'Ingresa Cargo Familiar',
                        isValid: null,
                        onChange: (value) {
                          cargoParentesco = value;
                          cubit.onFieldChanged(
                            () => cubit.state
                                .copyWith(cargoFamiliarPeps2: cargoParentesco),
                          );
                        },
                      ),
                      const Gap(20),
                      CampoTextoSolicitudNi(
                        maxLength: 50,
                        inputFormatters: [
                          UpperCaseTextFormatter(),
                        ],
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                        key: const ValueKey('nombreEntidadPeps2'),
                        icon: Icon(
                          Icons.business,
                          color: AppColors.getPrimaryColor(),
                        ),
                        title: 'Nombre de la Entidad PEPS',
                        hintText: 'Ingresa Nombre Entidad PEPS',
                        isValid: null,
                        onChange: (value) {
                          nombreEntidadPeps2 = value;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                                nombreEntidadPeps2: nombreEntidadPeps2),
                          );
                        },
                      ),
                      const Gap(20),
                      CampoTextoSolicitudNi(
                        textInputType: TextInputType.number,
                        inputFormatters: [
                          UpperCaseTextFormatter(),
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(2),
                        ],
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                        key: const ValueKey('periodoPeps2'),
                        icon: Icon(
                          Icons.calendar_today,
                          color: AppColors.getPrimaryColor(),
                        ),
                        title: 'Periodo Familiar PEPS',
                        hintText: 'Ingresa Periodo Familiar PEPS',
                        isValid: null,
                        onChange: (value) {
                          periodoPeps2 = value;
                          cubit.onFieldChanged(
                            () => cubit.state
                                .copyWith(periodoPeps2: periodoPeps2),
                          );
                        },
                      ),
                      const Gap(20),
                      CatalogoPaisSolicitudNi(
                        validator: (value) =>
                            ClassValidator.validateRequired(value?.valor),
                        title: 'País Familiar PEPS',
                        hintText: 'input.select_option'.tr(),
                        onChanged: (item) {
                          if (item == null) return;
                          paisPeps2 = item.valor;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              paisPeps2: paisPeps2,
                              paisPeps2Ver: item.nombre,
                            ),
                          );
                        },
                        codigo: 'PAIS',
                      ),
                    ],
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
