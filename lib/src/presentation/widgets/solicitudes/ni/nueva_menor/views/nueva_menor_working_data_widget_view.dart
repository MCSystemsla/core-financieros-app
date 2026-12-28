// ignore_for_file: deprecated_member_use
import 'package:core_financiero_app/src/config/helpers/class_validator/class_validator.dart';
import 'package:core_financiero_app/src/config/helpers/uppercase_text/uppercase_text_formatter.dart';
import 'package:core_financiero_app/src/config/theme/app_colors.dart';
import 'package:core_financiero_app/src/datasource/origin/origin.dart';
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

class NuevaMenorWorkingDataWidgetView extends StatefulWidget {
  final PageController controller;
  const NuevaMenorWorkingDataWidgetView({
    super.key,
    required this.controller,
  });

  @override
  State<NuevaMenorWorkingDataWidgetView> createState() =>
      _NuevaMenorWorkingDataWidgetViewState();
}

class _NuevaMenorWorkingDataWidgetViewState
    extends State<NuevaMenorWorkingDataWidgetView> {
  @override
  Widget build(BuildContext context) {
    return _FormContent(
      controller: widget.controller,
    );
  }
}

class _FormContent extends StatefulWidget {
  final PageController controller;
  const _FormContent({
    required this.controller,
  });

  @override
  State<_FormContent> createState() => __FormContentState();
}

class __FormContentState extends State<_FormContent> {
  String? initialValue;
  Item? paisDomicilio;
  Item? departamentoDomicilio;
  Item? municipioDomicilio;
  String? barrioCasa;
  Item? condicionCasa;
  String? anosResidirCasa;
  String? comunidad;
  String? direccionCasa;
  String? depWhereClause;
  String? munWhereClause;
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
                SizedBox(height: usaRedisenoSolicitudNi() ? 16 : 30),
                SeccionSolicitudNi(
                  titulo: 'Ubicación',
                  icono: Icons.location_on_outlined,
                  color: RedesignColors.green,
                  colorFondo: RedesignColors.greenTint,
                  espacioFinalLegacy: 20,
                  children: [
                    CatalogoPaisSolicitudNi(
                      hintText: 'Selecciona Pais de Casa',
                      title: 'País Domicilio',
                      onChanged: (item) {
                        if (item == null) return;
                        paisDomicilio =
                            Item(name: item.nombre, value: item.valor);
                        depWhereClause = item.valor;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objPaisCasaId: item.valor,
                            objPaisCasaIdVer: item.nombre,
                          ),
                        );

                        setState(() {});
                      },
                      codigo: 'PAIS',
                      validator: (value) =>
                          ClassValidator.validateRequired(paisDomicilio?.value),
                    ),
                    if (paisDomicilio != null) ...[
                      const Gap(30),
                      CatalogoPaisSolicitudNi(
                        hintText: 'Selecciona Departamento de Casa',
                        title: 'Departamento Domicilio',
                        onChanged: (item) {
                          if (item == null) return;
                          departamentoDomicilio =
                              Item(name: item.nombre, value: item.valor);
                          munWhereClause = item.valor;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              objDepartamentoCasaId: item.valor,
                              objDepartamentoCasaIdVer: item.nombre,
                            ),
                          );

                          setState(() {});
                        },
                        codigo: 'DEP',
                        where: depWhereClause,
                        validator: (value) => ClassValidator.validateRequired(
                            departamentoDomicilio?.value),
                      ),
                    ],
                    if (munWhereClause != null) ...[
                      const Gap(30),
                      CatalogoPaisSolicitudNi(
                        where: munWhereClause,
                        hintText: 'Selecciona Municipio de Casa',
                        title: 'Municipio Domicilio',
                        validator: (value) => ClassValidator.validateRequired(
                            municipioDomicilio?.value),

                        onChanged: (item) {
                          if (item == null) return;
                          municipioDomicilio =
                              Item(name: item.nombre, value: item.valor);
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              objMunicipioCasaId: item.valor,
                              objMunicipioCasaIdVer: item.nombre,
                            ),
                          );
                        },
                        codigo: 'MUN',
                        // initialValue: paisEmisor ?? '',
                      ),
                    ],
                    const Gap(30),
                    CampoTextoSolicitudNi(
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                      ],
                      maxLength: 50,
                      icon: Icon(
                        Icons.house,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Dirección Casa',
                      hintText: 'Ingresa Dirección Casa',
                      onChange: (value) {
                        direccionCasa = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(direccionCasa: value),
                        );
                      },
                      isValid: null,
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                    ),
                    const Gap(30),
                    CampoTextoSolicitudNi(
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                      ],
                      icon: Icon(
                        Icons.location_city,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Barrio Casa',
                      maxLength: 50,
                      hintText: 'Ingresa Barrio Casa',
                      onChange: (value) {
                        barrioCasa = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(barrioCasa: value),
                        );
                      },
                      isValid: null,
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                    ),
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
                      title: 'Condición Casa',
                      codigo: 'TIPOVIVIENDA',
                      onChanged: (item) {
                        if (item == null) return;
                        condicionCasa =
                            Item(name: item.name, value: item.value);
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objCondicionCasaId: item.value,
                            objCondicionCasaIdVer: item.name,
                          ),
                        );
                      },
                      validator: (value) =>
                          ClassValidator.validateRequired(condicionCasa?.value),
                    ),
                    const Gap(20),
                    CampoTextoSolicitudNi(
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(2),
                      ],
                      icon: Icon(
                        Icons.calendar_today,
                        color: AppColors.getPrimaryColor(),
                      ),
                      title: 'Años Residir Casa',
                      validator: (value) => ClassValidator.validateMaxIntValue(
                        value,
                        100,
                      ),
                      textInputType: TextInputType.number,
                      hintText: 'Ingresa Años Residir Casa',
                      isValid: null,
                      onChange: (value) {
                        anosResidirCasa = value;
                        cubit.onFieldChanged(
                          () => cubit.state
                              .copyWith(anosResidirCasa: int.tryParse(value)),
                        );
                      },
                    ),
                    const Gap(20),
                    Container(
                      padding: usaRedisenoSolicitudNi()
                          ? EdgeInsets.zero
                          : const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 5),
                      child: ListaSolicitudNi(
                        dropdownColor: Colors.white,
                        isContainIcon: true,
                        title: 'Ubicación',
                        items: Origin.comunidades,
                        onChanged: (item) {
                          if (item == null) return;
                          comunidad = item.nombre;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              ubicacion: item.nombre,
                            ),
                          );
                        },
                        toStringItem: (item) {
                          return item.nombre;
                        },
                        hintText: 'input.select_option'.tr(),
                        validator: (value) =>
                            ClassValidator.validateRequired(value?.valor),
                      ),
                    ),
                  ],
                ),
                NavegacionSolicitudNi(
                  onSiguiente: () async {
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
