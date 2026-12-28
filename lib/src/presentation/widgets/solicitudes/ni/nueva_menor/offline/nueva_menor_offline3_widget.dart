// ignore_for_file: deprecated_member_use

import 'package:core_financiero_app/src/config/helpers/class_validator/class_validator.dart';
import 'package:core_financiero_app/src/config/helpers/uppercase_text/uppercase_text_formatter.dart';
import 'package:core_financiero_app/src/config/theme/app_colors.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/responses/responses_local_db.dart';
import 'package:core_financiero_app/src/presentation/bloc/solicitudes/solicitud_nueva_menor/solicitud_nueva_menor_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/catalogo/catalogo_valor_nacionalidad.dart';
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

class NuevaMenorOffline3Widget extends StatefulWidget {
  final PageController controller;
  final ResponseLocalDb responseLocalDb;
  const NuevaMenorOffline3Widget({
    super.key,
    required this.controller,
    required this.responseLocalDb,
  });

  @override
  State<NuevaMenorOffline3Widget> createState() =>
      _NuevaMenorOffline3WidgetState();
}

class _NuevaMenorOffline3WidgetState extends State<NuevaMenorOffline3Widget>
    with AutomaticKeepAliveClientMixin {
  String? estadoCivil;
  String? objEstadoCivilIdVer;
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
  String? nacionalidadConyugueVer;
  final formKey = GlobalKey<FormState>();
  @override
  void initState() {
    super.initState();
    estadoCivil = widget.responseLocalDb.objEstadoCivilId;
    objEstadoCivilIdVer = widget.responseLocalDb.objEstadoCivilIdVer;
    esFamiliarEmpleado = widget.responseLocalDb.esFamiliarEmpleado;

    nombreConyuge = widget.responseLocalDb.nombreConyugue;
    personasACargo = widget.responseLocalDb.personasACargo.toString();
    nacionalidadConyuge = widget.responseLocalDb.nacionalidadConyugue;
    nombreConyuge = widget.responseLocalDb.nombreConyugue;
    trabajaConyuge = (widget.responseLocalDb.trabajaConyugue ?? false)
        ? 'input.yes'.tr()
        : 'input.no'.tr();
    trabajoConyuge = widget.responseLocalDb.trabajoConyugue;
    direccionTrabajoConyuge = widget.responseLocalDb.direccionTrabajoConyugue;
    telefonoTrabajoConyuge = widget.responseLocalDb.telefonoTrabajoConyugue;

    nombreFamiliarEmpleado = widget.responseLocalDb.nombreFamiliar;
    cedulaFamiliarEmpleado = widget.responseLocalDb.cedulaFamiliar;
    nacionalidadConyugueVer = widget.responseLocalDb.nacionalidadConyugueVer;

    context.read<SolicitudNuevaMenorCubit>().onFieldChanged(
          () => context.read<SolicitudNuevaMenorCubit>().state.copyWith(
                objEstadoCivilId: estadoCivil,
                objEstadoCivilIdVer: objEstadoCivilIdVer,
                esFamiliarEmpleado: esFamiliarEmpleado,
                nombreConyugue: nombreConyuge,
                personasACargo: int.tryParse(personasACargo ?? '0'),
                nacionalidadConyugue: nacionalidadConyuge,
                trabajaConyugue: trabajaConyuge == 'input.yes'.tr(),
                trabajoConyugue: trabajoConyuge,
                direccionTrabajoConyugue: direccionTrabajoConyuge,
                telefonoTrabajoConyugue: telefonoTrabajoConyuge,
                nombreFamiliar: nombreFamiliarEmpleado,
                cedulaFamiliar: cedulaFamiliarEmpleado,
                nacionalidadConyugueVer: nacionalidadConyugueVer,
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
                SizedBox(height: usaRedisenoSolicitudNi() ? 16 : 20),
                SeccionSolicitudNi(
                  titulo: 'Estado civil y cónyuge',
                  icono: Icons.favorite_border_rounded,
                  color: RedesignColors.purple,
                  colorFondo: RedesignColors.purpleTint,
                  espacioFinalLegacy: 20,
                  children: [
                    DropdownSolicitudNi(
                      key: const Key('estadoCivil'),
                      selectedItem: Item(
                        name: objEstadoCivilIdVer ?? '',
                        value: estadoCivil,
                      ),
                      hintText: 'input.select_option'.tr(),
                      title: 'Estado Civil',
                      codigo: 'ESTADOCIVIL',
                      onChanged: (item) {
                        if (item == null) return;
                        estadoCivil = item.value;
                        objEstadoCivilIdVer = item.name;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objEstadoCivilId: estadoCivil,
                            objEstadoCivilIdVer: objEstadoCivilIdVer,
                          ),
                        );
                        setState(() {});
                      },
                      validator: (value) =>
                          ClassValidator.validateRequired(value?.value),
                    ),
                    if (estadoCivil == 'UNI' || estadoCivil == 'CAS') ...[
                      const Gap(20),
                      CatalogoPaisSolicitudNi(
                        key: const Key('nacionalidadConyuge'),
                        validator: (value) => ClassValidator.validateRequired(
                          value?.valor,
                        ),
                        selectedItem: ItemNacionalidad(
                          id: 0,
                          valor: nacionalidadConyuge ?? '',
                          nombre: nacionalidadConyugueVer ?? '',
                          relacion: '',
                        ),
                        codigo: 'PAIS',
                        onChanged: (item) {
                          if (item == null) return;
                          nacionalidadConyuge = item.valor;
                          nacionalidadConyugueVer = item.nombre;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              nacionalidadConyugue: nacionalidadConyuge,
                              nacionalidadConyugueVer: nacionalidadConyugueVer,
                            ),
                          );
                        },
                        hintText: 'input.select_option'.tr(),
                        title: 'Nacionalidad Conyuge',
                      ),
                      const Gap(20),
                      CampoTextoSolicitudNi(
                        key: const Key('nombreConyuge'),
                        validator: (value) => ClassValidator.validateRequired(
                          value,
                        ),
                        inputFormatters: [
                          UpperCaseTextFormatter(),
                        ],
                        initialValue: nombreConyuge,
                        maxLength: 50,
                        icon: Icon(
                          Icons.person,
                          color: AppColors.getPrimaryColor(),
                        ),
                        title: 'Nombre Conyuge',
                        hintText: 'Ingresa nombre conyuge',
                        onChange: (value) {
                          nombreConyuge = value;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              nombreConyugue: nombreConyuge,
                            ),
                          );
                        },
                        isValid: null,
                      ),
                      const Gap(20),
                      Container(
                        key: const Key('trabajaConyuge'),
                        padding: usaRedisenoSolicitudNi()
                            ? EdgeInsets.zero
                            : const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 5),
                        child: ListaSolicitudNi(
                          validator: (value) => ClassValidator.validateRequired(
                            trabajaConyuge,
                          ),
                          dropdownColor: Colors.white,
                          isContainIcon: true,
                          title: 'Trabaja su conyuge',
                          items: ['input.yes'.tr(), 'input.no'.tr()],
                          onChanged: (item) {
                            if (item == null) return;
                            trabajaConyuge = item;
                            cubit.onFieldChanged(
                              () => cubit.state.copyWith(
                                trabajaConyugue:
                                    trabajaConyuge == 'input.yes'.tr(),
                              ),
                            );
                          },
                          toStringItem: (item) {
                            return item;
                          },
                          hintText:
                              trabajaConyuge ?? 'input.select_option'.tr(),
                        ),
                      ),
                      if (trabajaConyuge == 'input.yes'.tr()) ...[
                        const Gap(20),
                        CampoTextoSolicitudNi(
                          key: const Key('trabajoConyuge'),
                          validator: (value) => ClassValidator.validateRequired(
                            value,
                          ),
                          inputFormatters: [
                            UpperCaseTextFormatter(),
                          ],
                          initialValue: trabajoConyuge,
                          maxLength: 50,
                          icon: Icon(
                            Icons.work_outline,
                            color: AppColors.getPrimaryColor(),
                          ),
                          title: 'Trabajo de Conyuge',
                          hintText: 'Ingresa el Trabajo de Conyuge',
                          isValid: null,
                          onChange: (value) {
                            trabajoConyuge = value;
                            cubit.onFieldChanged(
                              () => cubit.state.copyWith(
                                trabajoConyugue: trabajoConyuge,
                              ),
                            );
                          },
                        ),
                        const Gap(20),
                        CampoTextoSolicitudNi(
                          key: const Key('direccionTrabajoConyuge'),
                          validator: (value) => ClassValidator.validateRequired(
                            value,
                          ),
                          inputFormatters: [
                            UpperCaseTextFormatter(),
                          ],
                          initialValue: direccionTrabajoConyuge,
                          maxLength: 50,
                          icon: Icon(
                            Icons.location_on,
                            color: AppColors.getPrimaryColor(),
                          ),
                          title: 'Direccion Trabajo Conyuge',
                          hintText: 'Ingresa el Trabajo de Conyuge',
                          isValid: null,
                          onChange: (value) {
                            direccionTrabajoConyuge = value;
                            cubit.onFieldChanged(
                              () => cubit.state.copyWith(
                                direccionTrabajoConyugue:
                                    direccionTrabajoConyuge,
                              ),
                            );
                          },
                        ),
                        const Gap(20),
                        CampoTextoSolicitudNi(
                          key: const Key('telefonoTrabajoConyuge'),
                          validator: (value) => ClassValidator.validateRequired(
                            value,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(9),
                          ],
                          initialValue: telefonoTrabajoConyuge,
                          maxLength: 15,
                          icon: Icon(
                            Icons.phone,
                            color: AppColors.getPrimaryColor(),
                          ),
                          title: 'Telefono Trabajo Conyuge',
                          hintText: 'Ingresa el Telefono de Conyuge',
                          textInputType: TextInputType.phone,
                          isValid: null,
                          onChange: (value) {
                            telefonoTrabajoConyuge = value;
                            cubit.onFieldChanged(
                              () => cubit.state.copyWith(
                                telefonoTrabajoConyugue: telefonoTrabajoConyuge,
                              ),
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
                    ItemsSolicitudNi(
                      selectedItem: Item(
                        name: esFamiliarEmpleado ?? '',
                        value: esFamiliarEmpleado,
                      ),
                      enabled: true,
                      items: [
                        Item(name: 'input.yes'.tr(), value: 'input.yes'.tr()),
                        Item(name: 'input.no'.tr(), value: 'input.no'.tr()),
                      ],
                      key: const Key('esFamiliarEmpleado'),
                      isRequired: true,
                      title: 'Es familiar empleado?',
                      hintText: 'input.select_option'.tr(),
                      onChanged: (item) {
                        if (item == null) return;
                        esFamiliarEmpleado = item.value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            esFamiliarEmpleado: esFamiliarEmpleado,
                          ),
                        );
                        setState(() {});
                      },
                      validator: (value) =>
                          ClassValidator.validateRequired(value?.value),
                    ),
                    if (esFamiliarEmpleado == 'input.yes'.tr()) ...[
                      const Gap(20),
                      CampoTextoSolicitudNi(
                        key: const Key('nombreFamiliarEmpleado'),
                        validator: (value) => ClassValidator.validateRequired(
                          value,
                        ),
                        inputFormatters: [
                          UpperCaseTextFormatter(),
                        ],
                        initialValue: nombreFamiliarEmpleado,
                        icon: Icon(
                          Icons.family_restroom,
                          color: AppColors.getPrimaryColor(),
                        ),
                        title: 'Nombre familiar de empleado',
                        hintText: 'Ingresa el nombre de empleado',
                        isValid: null,
                        onChange: (value) {
                          nombreFamiliarEmpleado = value;

                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              nombreFamiliar: nombreFamiliarEmpleado,
                            ),
                          );
                        },
                      ),
                      const Gap(20),
                      CampoTextoSolicitudNi(
                        key: const Key('cedulaFamiliarEmpleado'),
                        validator: (value) => ClassValidator.validateRequired(
                          value,
                        ),
                        inputFormatters: [
                          UpperCaseTextFormatter(),
                        ],
                        initialValue: cedulaFamiliarEmpleado,
                        icon: Icon(
                          Icons.credit_card,
                          color: AppColors.getPrimaryColor(),
                        ),
                        title: 'Cedula familiar de empleado',
                        hintText: 'Ingresa la cedula de empleado',
                        isValid: null,
                        onChange: (value) {
                          cedulaFamiliarEmpleado = value;

                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              cedulaFamiliar: cedulaFamiliarEmpleado,
                            ),
                          );
                        },
                      ),
                    ],
                    const Gap(20),
                    CampoTextoSolicitudNi(
                      key: const Key('personasACargo'),
                      validator: (value) => ClassValidator.validateIntValue(
                        value,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(2),
                      ],
                      initialValue: personasACargo,
                      icon: Icon(
                        Icons.group,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Persona a cargo',
                      hintText: 'Ingresa la persona a cargo',
                      textInputType: TextInputType.number,
                      isValid: null,
                      onChange: (value) {
                        personasACargo = value;

                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            personasACargo: int.tryParse(personasACargo ?? '0'),
                          ),
                        );
                      },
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

  @override
  bool get wantKeepAlive => true;
}
