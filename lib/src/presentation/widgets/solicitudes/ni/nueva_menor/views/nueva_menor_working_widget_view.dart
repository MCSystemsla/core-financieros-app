// ignore_for_file: deprecated_member_use
import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/config/helpers/class_validator/class_validator.dart';
import 'package:core_financiero_app/src/config/helpers/formatter/dash_formater.dart';
import 'package:core_financiero_app/src/config/helpers/uppercase_text/uppercase_text_formatter.dart';
import 'package:core_financiero_app/src/config/theme/app_colors.dart';
import 'package:core_financiero_app/src/presentation/bloc/flavor/flavor_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/solicitudes/solicitud_nueva_menor/solicitud_nueva_menor_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:core_financiero_app/src/utils/extensions/lang/lang_extension.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/campo_texto_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/dropdown_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/catalogo_pais_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/seccion_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/navegacion_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/rediseno_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/lista_solicitud_ni.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class NuevaMenorMontoWidgetView extends StatefulWidget {
  final PageController controller;
  const NuevaMenorMontoWidgetView({
    super.key,
    required this.controller,
  });

  @override
  State<NuevaMenorMontoWidgetView> createState() =>
      _NuevaMenorMontoWidgetViewState();
}

class _NuevaMenorMontoWidgetViewState extends State<NuevaMenorMontoWidgetView> {
  @override
  Widget build(BuildContext context) {
    return _FormContent(
      pageController: widget.controller,
    );
  }
}

class _FormContent extends StatefulWidget {
  final PageController pageController;
  const _FormContent({required this.pageController});

  @override
  State<_FormContent> createState() => __FormContentState();
}

class __FormContentState extends State<_FormContent> {
  Item? estadoCivil;
  String? nacionalidadConyuge;
  String? nombreConyuge;
  String? trabajaConyuge;
  String? trabajoConyuge;
  String? direccionTrabajoConyuge;
  String? telefonoTrabajoConyuge;
  String? esFamiliarEmpleado;
  String? nombreFamiliarEmpleado;
  String? cedulaFamiliarEmpleado;
  String? personasACargo;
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
                  titulo: 'Estado civil y cónyuge',
                  icono: Icons.favorite_border_rounded,
                  color: RedesignColors.purple,
                  colorFondo: RedesignColors.purpleTint,
                  espacioFinalLegacy: 20,
                  children: [
                    DropdownSolicitudNi(
                      title: 'Estado Civil',
                      codigo: 'ESTADOCIVIL',
                      onChanged: (item) {
                        if (item == null) return;
                        estadoCivil = Item(name: item.name, value: item.value);
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objEstadoCivilId: item.value,
                            objEstadoCivilIdVer: item.name,
                          ),
                        );
                        setState(() {});
                      },
                      validator: (value) =>
                          ClassValidator.validateRequired(value?.value),
                    ),
                    if (estadoCivil?.value == 'UNI' ||
                        estadoCivil?.value == 'CAS') ...[
                      const Gap(20),
                      CatalogoPaisSolicitudNi(
                        validator: (value) =>
                            ClassValidator.validateRequired(value?.valor),
                        codigo: 'PAIS',
                        onChanged: (item) {
                          if (item == null) return;
                          nacionalidadConyuge = item.valor;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              nacionalidadConyugue: item.valor,
                              nacionalidadConyugueVer: item.nombre,
                            ),
                          );
                        },
                        title: 'Nacionalidad Cónyuge',
                        hintText: 'input.select_option'.tr(),
                      ),
                      const Gap(20),
                      CampoTextoSolicitudNi(
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                        inputFormatters: [
                          UpperCaseTextFormatter(),
                        ],
                        key: const ValueKey('nombreConyuge'),
                        maxLength: 50,
                        icon: Icon(
                          Icons.person,
                          color: AppColors.getPrimaryColor(),
                        ),
                        title: 'Nombre Cónyuge',
                        hintText: 'Ingresa Nombre Cónyuge',
                        onChange: (value) {
                          nombreConyuge = value;
                          cubit.onFieldChanged(
                            () => cubit.state
                                .copyWith(nombreConyugue: nombreConyuge),
                          );
                        },
                        isValid: null,
                      ),
                      const Gap(20),
                      Container(
                        padding: usaRedisenoSolicitudNi()
                            ? EdgeInsets.zero
                            : const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 5),
                        child: ListaSolicitudNi(
                          dropdownColor: Colors.white,
                          validator: (value) =>
                              ClassValidator.validateRequired(value),
                          isContainIcon: true,
                          title: '¿Trabaja su cónyuge?',
                          items: ['input.yes'.tr(), 'input.no'.tr()],
                          onChanged: (item) {
                            if (item == null) return;
                            trabajaConyuge = item;
                            cubit.onFieldChanged(
                              () => cubit.state.copyWith(
                                trabajaConyugue: item == 'input.yes'.tr(),
                              ),
                            );
                            setState(() {});
                          },
                          toStringItem: (item) {
                            return item;
                          },
                          hintText: 'input.select_option'.tr(),
                        ),
                      ),
                      if (trabajaConyuge == 'input.yes'.tr()) ...[
                        const Gap(20),
                        CampoTextoSolicitudNi(
                          inputFormatters: [
                            UpperCaseTextFormatter(),
                          ],
                          key: const ValueKey('trabajoConyuge'),
                          maxLength: 50,
                          icon: Icon(
                            Icons.work_outline,
                            color: AppColors.getPrimaryColor(),
                          ),
                          title: 'Trabajo de Cónyuge',
                          hintText: 'Ingresa el Trabajo de Cónyuge',
                          isValid: null,
                          validator: (value) =>
                              ClassValidator.validateRequired(value),
                          onChange: (value) {
                            trabajoConyuge = value;
                            cubit.onFieldChanged(
                              () => cubit.state
                                  .copyWith(trabajoConyugue: trabajoConyuge),
                            );
                          },
                        ),
                        const Gap(20),
                        CampoTextoSolicitudNi(
                          inputFormatters: [
                            UpperCaseTextFormatter(),
                          ],
                          key: const ValueKey('direccionTrabajoConyuge'),
                          maxLength: 50,
                          icon: Icon(
                            Icons.location_on,
                            color: AppColors.getPrimaryColor(),
                          ),
                          title: 'Dirección Trabajo Cónyuge',
                          hintText: 'Ingresa Dirección Trabajo Cónyuge',
                          isValid: null,
                          onChange: (value) {
                            direccionTrabajoConyuge = value;
                            cubit.onFieldChanged(
                              () => cubit.state.copyWith(
                                  direccionTrabajoConyugue:
                                      direccionTrabajoConyuge),
                            );
                          },
                          validator: (value) =>
                              ClassValidator.validateRequired(value),
                        ),
                        const Gap(20),
                        CampoTextoSolicitudNi(
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(9),
                            DashFormatter(),
                          ],
                          key: const ValueKey('telefonoTrabajoConyuge'),
                          maxLength: 9,
                          icon: Icon(
                            Icons.phone,
                            color: AppColors.getPrimaryColor(),
                          ),
                          title: 'Teléfono Trabajo Cónyuge',
                          hintText: 'Ingresa el Teléfono Trabajo Cónyuge',
                          validator: (value) =>
                              ClassValidator.validateRequired(value),
                          textInputType: TextInputType.phone,
                          isValid: null,
                          onChange: (value) {
                            telefonoTrabajoConyuge = value;
                            cubit.onFieldChanged(
                              () => cubit.state.copyWith(
                                  telefonoTrabajoConyugue:
                                      telefonoTrabajoConyuge),
                            );
                          },
                        ),
                      ],
                    ],
                  ],
                ),
                SeccionSolicitudNi(
                  titulo: 'Familia',
                  icono: Icons.groups_outlined,
                  color: RedesignColors.teal,
                  colorFondo: RedesignColors.tealTint,
                  espacioFinalLegacy: 20,
                  children: [
                    Container(
                      padding: usaRedisenoSolicitudNi()
                          ? EdgeInsets.zero
                          : const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 5),
                      child: ListaSolicitudNi(
                        dropdownColor: Colors.white,
                        isContainIcon: true,
                        title: 'Es familiar empleado',
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                        items: ['input.yes'.tr(), 'input.no'.tr()],
                        onChanged: (item) {
                          if (item == null) return;
                          esFamiliarEmpleado = item;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              esFamiliarEmpleado: item,
                            ),
                          );
                          setState(() {});
                        },
                        toStringItem: (item) {
                          return item;
                        },
                        hintText: 'input.select_option'.tr(),
                      ),
                    ),
                    if (esFamiliarEmpleado == 'input.yes'.tr()) ...[
                      const Gap(20),
                      CampoTextoSolicitudNi(
                        maxLength: 50,
                        inputFormatters: [
                          UpperCaseTextFormatter(),
                        ],
                        key: const ValueKey('nombreFamiliarEmpleado'),
                        icon: Icon(
                          Icons.family_restroom,
                          color: AppColors.getPrimaryColor(),
                        ),
                        title: 'Nombre familiar de empleado',
                        hintText: 'Ingresa el nombre de empleado',
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                        isValid: null,
                        onChange: (value) {
                          nombreFamiliarEmpleado = value;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                                nombreFamiliar: nombreFamiliarEmpleado),
                          );
                        },
                      ),
                      const Gap(20),
                      CampoTextoSolicitudNi(
                        maxLength: 16,
                        inputFormatters: [
                          UpperCaseTextFormatter(),
                        ],
                        key: const ValueKey('cedulaFamiliarEmpleado'),
                        icon: Icon(
                          Icons.credit_card,
                          color: AppColors.getPrimaryColor(),
                        ),
                        title: 'Cedula familiar de empleado',
                        hintText: 'Ingresa la cedula de empleado',
                        validator: (value) =>
                            ClassValidator.validateCedulaByFlavor(
                          value,
                          global<FlavorCubit>().state.flavor,
                        ),
                        isValid: null,
                        onChange: (value) {
                          cedulaFamiliarEmpleado = value;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                                cedulaFamiliar: cedulaFamiliarEmpleado),
                          );
                        },
                      ),
                    ],
                    const Gap(20),
                    CampoTextoSolicitudNi(
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(2),
                      ],
                      key: const ValueKey('personasACargo'),
                      icon: Icon(
                        Icons.group,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Persona a cargo',
                      hintText: 'Ingresa la persona a cargo',
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      textInputType: TextInputType.number,
                      isValid: null,
                      onChange: (value) {
                        personasACargo = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                              personasACargo: int.tryParse(value) ?? 0),
                        );
                      },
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
}
