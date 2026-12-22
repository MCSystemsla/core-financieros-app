// ignore_for_file: deprecated_member_use

import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/config/helpers/catalogo/negocio_prellenado.dart';
import 'package:core_financiero_app/src/config/helpers/class_validator/class_validator.dart';
import 'package:core_financiero_app/src/config/helpers/uppercase_text/uppercase_text_formatter.dart';
import 'package:core_financiero_app/src/config/theme/app_colors.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/hn/solicitudes/asalariado/local_db/solicitudes_hn_box_service.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/hn/user_by_document/ahorro_cliente_hn.dart';
import 'package:core_financiero_app/src/presentation/bloc/flavor/flavor_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/solicitudes/hn/cubit/solicitud_nueva_menor_hn_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/forms/outline_textfield_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custom_outline_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custon_elevated_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/catalogo/catalogo_valor_nacionalidad.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/catalogo_items.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/search_dropdown_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/inputs/country_input.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/time_picker/time_picker_bottom_sheet.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class NuevaMenorForm3 extends StatefulWidget {
  final PageController controller;

  /// Datos de ahorros del autocompletado V2; `null` si la cédula no vino
  /// de ahorros.
  final AhorroClienteHn? ahorro;
  const NuevaMenorForm3({
    super.key,
    required this.controller,
    this.ahorro,
  });

  @override
  State<NuevaMenorForm3> createState() => _NuevaMenorForm3State();
}

class _NuevaMenorForm3State extends State<NuevaMenorForm3>
    with AutomaticKeepAliveClientMixin {
  final formKey = GlobalKey<FormState>();
  String? depWhereClause;
  String? munWhereClause;
  String? aldeaWhereClause;
  late final NegocioPrellenado negocio;

  /// Departamento, municipio y aldea del negocio ya validados contra el
  /// catálogo. Solo se usan si el país del negocio es el de la casa, porque
  /// el dropdown de departamento filtra por `paisCasaCodigo`.
  ItemNacionalidad? departamento;
  ItemNacionalidad? municipio;
  ItemNacionalidad? aldea;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<SolicitudNuevaMenorHnCubit>();
    negocio = resolverNegocioPrellenado(
      negocio: widget.ahorro?.personaNatural?.personaNaturalNegocio,
      tiposVivienda: itemsDeCatalogo('TIPOVIVIENDA'),
      catalogo: (codigo, where) => global<SolicitudesHnBoxService>()
          .getNacionalidadPaises(codigo: codigo, whereClause: where),
    );
    final ubicacion = negocio.ubicacion;
    if (ubicacion != null &&
        ubicacion.pais.valor == cubit.state.paisCasaCodigo) {
      departamento = ubicacion.departamento;
      municipio = ubicacion.municipio;
      aldea = ubicacion.aldea;
    }
    depWhereClause = departamento?.valor;
    munWhereClause = municipio?.valor;
    cubit.onFieldChanged(
      () => cubit.state.copyWith(
        nombreNegocio: negocio.nombre,
        departamentoNegocioCodigo: departamento?.valor,
        departamentoNegocioCodigoNombre: departamento?.nombre,
        municipioNegocioCodigo: municipio?.valor,
        municipioNegocioCodigoNombre: municipio?.nombre,
        aldeaNegocioCodigo: aldea?.valor,
        aldeaNegocioCodigoNombre: aldea?.nombre,
        caserioNegocio: negocio.caserio,
        direccionNegocio: negocio.direccion,
        barrioNegocio: negocio.barrio,
        tiempoFuncionamientoNegocio: negocio.aniosOperacion?.toString(),
        condicionNegocioCodigo: negocio.condicion?.value,
        condicionNegocioCodigoNombre: negocio.condicion?.name,
        telefonoNegocio: negocio.telefono,
        puestoNegocio: negocio.puesto,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final cubit = context.read<SolicitudNuevaMenorHnCubit>();
    return BlocBuilder<SolicitudNuevaMenorHnCubit, SolicitudNuevaMenorHnState>(
      builder: (context, state) {
        return SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Form(
            key: formKey,
            child: Column(
              children: [
                Column(
                  children: [
                    OutlineTextfieldWidget(
                      key: const ValueKey('nombreNegocio'),
                      initialValue: negocio.nombre,
                      isRequired: true,
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                        LengthLimitingTextInputFormatter(50),
                      ],
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      hintText: 'Ingresa Nombre Negocio',
                      icon: Icon(Icons.business,
                          color: AppColors.getPrimaryColor()),
                      textInputType: TextInputType.text,
                      textCapitalization: TextCapitalization.words,
                      title: 'Nombre del negocio',
                      onChange: (value) {
                        cubit.onFieldChanged(
                          () => state.copyWith(
                            nombreNegocio: value,
                          ),
                        );
                      },
                    ),
                    if (state.paisCasaCodigo == 'HN') ...[
                      const Gap(30),
                      CatalogoValorNacionalidad(
                        key: const ValueKey('departamentoNegocioCodigo'),
                        selectedItem: departamento,
                        where: state.paisCasaCodigo,
                        validator: (value) =>
                            ClassValidator.validateRequired(value?.valor),
                        hintText: 'Ingresa Departamento Negocio',
                        title: 'Departamento donde Opera el Negocio',
                        codigo: 'DEP',
                        onChanged: (item) {
                          if (item == null || !mounted) return;
                          setState(() {
                            depWhereClause = item.valor;
                          });
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              departamentoNegocioCodigo: item.valor,
                              departamentoNegocioCodigoNombre: item.nombre,
                            ),
                          );
                        },
                      ),
                      const Gap(30),
                      CatalogoValorNacionalidad(
                        key: const ValueKey('municipioNegocioCodigo'),
                        selectedItem: municipio,
                        where: depWhereClause,
                        validator: (value) =>
                            ClassValidator.validateRequired(value?.valor),
                        onChanged: (item) {
                          if (item == null || !mounted) return;
                          setState(() {
                            munWhereClause = item.valor;
                          });
                          cubit.onFieldChanged(
                            () => state.copyWith(
                              municipioNegocioCodigo: item.valor,
                              municipioNegocioCodigoNombre: item.nombre,
                            ),
                          );
                        },
                        codigo: 'MUN',
                        hintText: 'Ingresa Municipio Negocio',
                        title: 'Municipio donde Opera el Negocio',
                      ),
                      const Gap(30),
                      CatalogoValorNacionalidad(
                        key: const ValueKey('aldeaNegocioCodigo'),
                        selectedItem: aldea,
                        where: munWhereClause,
                        codigo: 'ALD',
                        validator: (value) =>
                            ClassValidator.validateRequired(value?.valor),
                        hintText: 'Ingresa Aldea Negocio',
                        onChanged: (value) {
                          cubit.onFieldChanged(
                            () => state.copyWith(
                              aldeaNegocioCodigo: value?.valor,
                              aldeaNegocioCodigoNombre: value?.nombre,
                            ),
                          );
                        },
                        title: 'Aldea del Negocio',
                      ),
                    ],
                    const Gap(30),
                    OutlineTextfieldWidget(
                      key: const ValueKey('caserioNegocio'),
                      initialValue: negocio.caserio,
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                      ],
                      hintText: 'Ingresa Caserío Negocio',
                      title: 'Caserío del Negocio',
                      onChange: (value) {
                        cubit.onFieldChanged(
                          () => state.copyWith(
                            caserioNegocio: value,
                          ),
                        );
                      },
                    ),
                    const Gap(30),
                    OutlineTextfieldWidget(
                      key: const ValueKey('direccionNegocio'),
                      initialValue: negocio.direccion,
                      isRequired: true,
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                      ],
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      hintText: 'Ingresa Dirección Negocio',
                      icon: Icon(Icons.location_on,
                          color: AppColors.getPrimaryColor()),
                      textInputType: TextInputType.streetAddress,
                      textCapitalization: TextCapitalization.words,
                      title: 'Dirección Comercial Completa del negocio',
                      onChange: (value) {
                        cubit.onFieldChanged(
                          () => state.copyWith(
                            direccionNegocio: value,
                          ),
                        );
                      },
                    ),
                    const Gap(30),
                    OutlineTextfieldWidget(
                      key: const ValueKey('barrioNegocio'),
                      initialValue: negocio.barrio,
                      isRequired: true,
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                        LengthLimitingTextInputFormatter(40),
                      ],
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      hintText: 'Ingresa Barrio Negocio',
                      icon: Icon(Icons.apartment,
                          color: AppColors.getPrimaryColor()),
                      textInputType: TextInputType.text,
                      textCapitalization: TextCapitalization.words,
                      title: 'Barrio o Colonia del Negocio',
                      onChange: (value) {
                        cubit.onFieldChanged(
                          () => state.copyWith(
                            barrioNegocio: value,
                          ),
                        );
                      },
                    ),
                    const Gap(30),
                    OutlineTextfieldWidget(
                      key: const ValueKey('tiempoFuncionamientoNegocio'),
                      initialValue: negocio.aniosOperacion?.toString(),
                      isRequired: true,
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      hintText: 'Ingresa Tiempo de Funcionamiento',
                      icon: Icon(Icons.access_time,
                          color: AppColors.getPrimaryColor()),
                      textInputType: TextInputType.number,
                      textCapitalization: TextCapitalization.none,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(2),
                      ],
                      title: 'Años de Operación del Negocio',
                      onChange: (value) {
                        cubit.onFieldChanged(
                          () => state.copyWith(
                            tiempoFuncionamientoNegocio: value,
                          ),
                        );
                      },
                    ),
                    const Gap(30),
                    SearchDropdownWidget(
                      key: const ValueKey('sectorCodigo'),
                      isRequired: true,
                      validator: (value) =>
                          ClassValidator.validateRequired(value?.value),
                      codigo: 'SECTORECONOMICO',
                      flavor: global<FlavorCubit>().state.flavor,
                      onChanged: (item) {
                        if (item == null || !mounted) return;
                        cubit.onFieldChanged(
                          () => state.copyWith(
                            sectorCodigo: item.value,
                            sectorCodigoNombre: item.name,
                          ),
                        );
                      },
                      hintText: 'Ingresa Sector',
                      title: 'Sector Económico del Negocio',
                    ),
                    const Gap(30),
                    SearchDropdownWidget(
                      key: const ValueKey('condicionNegocioCodigo'),
                      selectedItem: negocio.condicion,
                      isRequired: true,
                      validator: (value) =>
                          ClassValidator.validateRequired(value?.value),
                      codigo: 'TIPOVIVIENDA',
                      flavor: global<FlavorCubit>().state.flavor,
                      onChanged: (item) {
                        if (item == null || !mounted) return;
                        cubit.onFieldChanged(
                          () => state.copyWith(
                            condicionNegocioCodigo: item.value,
                            condicionNegocioCodigoNombre: item.name,
                          ),
                        );
                      },
                      hintText: 'Ingresa Condición Negocio',
                      title: 'Condición del negocio',
                    ),
                    const Gap(30),
                    CountryInput(
                      key: const ValueKey('telefonoNegocio'),
                      initialValue: negocio.telefono,
                      maxLength: 15,
                      countryCodeInput: CountryCodeInput.hn,
                      isRequired: true,
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      hintText: 'Ingresa Teléfono Negocio',
                      icon:
                          Icon(Icons.phone, color: AppColors.getPrimaryColor()),
                      textInputType: TextInputType.phone,
                      textCapitalization: TextCapitalization.none,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      title: 'Teléfono del Negocio',
                      onChange: (value) {
                        cubit.onFieldChanged(
                          () => state.copyWith(
                            telefonoNegocio: value,
                          ),
                        );
                      },
                    ),
                    const Gap(30),
                    CountryInput(
                      key: const ValueKey('celularNegocio'),
                      countryCodeInput: CountryCodeInput.hn,
                      isRequired: true,
                      maxLength: 15,
                      hintText: 'Ingresa Celular Negocio',
                      icon: Icon(Icons.smartphone,
                          color: AppColors.getPrimaryColor()),
                      textInputType: TextInputType.phone,
                      textCapitalization: TextCapitalization.none,
                      title: 'Celular del Negocio',
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      onChange: (value) {
                        cubit.onFieldChanged(
                          () => state.copyWith(
                            celularNegocio: value,
                          ),
                        );
                      },
                    ),
                    const Gap(30),
                    OutlineTextfieldWidget(
                      key: const ValueKey('puestoNegocio'),
                      initialValue: negocio.puesto,
                      isRequired: true,
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      hintText: 'Ingresa Puesto Negocio',
                      icon: Icon(Icons.work,
                          color: AppColors.getPrimaryColor()),
                      textInputType: TextInputType.text,
                      textCapitalization: TextCapitalization.words,
                      title: 'Puesto o Cargo dentro del Negocio',
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                        LengthLimitingTextInputFormatter(100),
                      ],
                      onChange: (value) {
                        cubit.onFieldChanged(
                          () => state.copyWith(
                            puestoNegocio: value,
                          ),
                        );
                      },
                    ),
                    const Gap(30),
                    BlocBuilder<SolicitudNuevaMenorHnCubit,
                        SolicitudNuevaMenorHnState>(
                      builder: (context, state) {
                        return OutlineTextfieldWidget(
                          key: const ValueKey('horarioTrabajo'),
                          hintText: state.horarioTrabajo,
                          icon: Icon(Icons.schedule,
                              color: AppColors.getPrimaryColor()),
                          textInputType: TextInputType.text,
                          textCapitalization: TextCapitalization.words,
                          title: 'Horario de Atención',
                          validator: (value) => ClassValidator.validateRequired(
                              state.horarioTrabajo),
                          inputFormatters: [
                            UpperCaseTextFormatter(),
                            LengthLimitingTextInputFormatter(50),
                          ],
                          readOnly: true,
                          onTap: () => {
                            showCupertinoModalPopup(
                              context: context,
                              builder: (_) => TimePickerBottomSheet(
                                initial: DateTime.now(),
                                use24hFormat: false,
                                onSelected: (time) {
                                  cubit.onFieldChanged(
                                    () => state.copyWith(
                                      horarioTrabajo: time,
                                    ),
                                  );
                                },
                              ),
                            ),
                          },
                        );
                      },
                    ),
                    const Gap(30),
                    OutlineTextfieldWidget(
                      key: const ValueKey('horarioVisita'),
                      hintText: 'Ingresa Horario Visita',
                      icon: Icon(Icons.schedule,
                          color: AppColors.getPrimaryColor()),
                      textInputType: TextInputType.text,
                      textCapitalization: TextCapitalization.words,
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                        LengthLimitingTextInputFormatter(50),
                      ],
                      title: 'Horario de Visita al Negocio',
                      onChange: (value) {
                        cubit.onFieldChanged(
                          () => state.copyWith(
                            horarioVisita: value,
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const Gap(30),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  width: double.infinity,
                  child: CustomElevatedButton(
                    text: 'Siguiente',
                    color: AppColors.greenLatern.withOpacity(0.4),
                    onPressed: () {
                      if (!formKey.currentState!.validate()) return;

                      widget.controller.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeIn,
                      );
                    },
                  ),
                ),
                const Gap(20),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: CustomOutLineButton(
                    onPressed: () {
                      widget.controller.previousPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeIn,
                      );
                    },
                    text: 'Anterior',
                    textColor: AppColors.red,
                    color: AppColors.red,
                  ),
                ),
                const Gap(20),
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
