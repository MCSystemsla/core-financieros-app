// ignore_for_file: deprecated_member_use

import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/config/helpers/catalogo/datos_generales_prellenados.dart';
import 'package:core_financiero_app/src/config/helpers/catalogo/ubicacion_prellenada.dart';
import 'package:core_financiero_app/src/config/helpers/class_validator/class_validator.dart';
import 'package:core_financiero_app/src/config/helpers/uppercase_text/uppercase_text_formatter.dart';
import 'package:core_financiero_app/src/config/theme/app_colors.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/hn/solicitudes/asalariado/local_db/solicitudes_hn_box_service.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/hn/user_by_document/user_by_document.dart';
import 'package:core_financiero_app/src/presentation/bloc/flavor/flavor_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/solicitudes/hn/cubit/solicitud_nueva_menor_hn_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/forms/outline_textfield_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custom_outline_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custon_elevated_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/catalogo/catalogo_valor_nacionalidad.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/catalogo_items.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/search_dropdown_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/search/sheet_search_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class NuevaMenorForm2 extends StatefulWidget {
  final PageController controller;
  final UserDocumentDataHN userByDocumentHn;

  const NuevaMenorForm2({
    super.key,
    required this.controller,
    required this.userByDocumentHn,
  });

  @override
  State<NuevaMenorForm2> createState() => _NuevaMenorForm2State();
}

class _NuevaMenorForm2State extends State<NuevaMenorForm2>
    with AutomaticKeepAliveClientMixin {
  final formKey = GlobalKey<FormState>();
  String? depWhereClause;
  String? munWhereClause;
  String? aldeaWhereClause;
  late final UbicacionPrellenada ubicacion;
  late final DomicilioPrellenado domicilio;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<SolicitudNuevaMenorHnCubit>();
    ubicacion = resolverUbicacionPrellenada(
      pais: widget.userByDocumentHn.pais,
      departamento: widget.userByDocumentHn.departamento,
      municipio: widget.userByDocumentHn.municipio,
      aldea: widget.userByDocumentHn.aldea,
      catalogo: (codigo, where) => global<SolicitudesHnBoxService>()
          .getNacionalidadPaises(codigo: codigo, whereClause: where),
    );
    depWhereClause = ubicacion.pais.valor;
    munWhereClause = ubicacion.departamento?.valor;
    aldeaWhereClause = ubicacion.municipio?.valor;
    cubit.onFieldChanged(
      () => cubit.state.copyWith(
        paisCasaCodigo: ubicacion.pais.valor,
        paisCasaCodigoNombre: ubicacion.pais.nombre,
        departamentoCasaCodigo: ubicacion.departamento?.valor ?? '',
        departamentoCasaCodigoNombre: ubicacion.departamento?.nombre ?? '',
        municipioCasaCodigo: ubicacion.municipio?.valor ?? '',
        municipioCasaCodigoNombre: ubicacion.municipio?.nombre ?? '',
        aldeaCasaCodigo: ubicacion.aldea?.valor ?? '',
        aldeaCasaCodigoNombre: ubicacion.aldea?.nombre ?? '',
      ),
    );
    domicilio = resolverDomicilioPrellenado(
      ahorro: widget.userByDocumentHn.ahorro,
      tiposVivienda: itemsDeCatalogo('TIPOVIVIENDA'),
    );
    cubit.onFieldChanged(
      () => cubit.state.copyWith(
        barrioCasa: domicilio.barrio,
        condicionCasaCodigo: domicilio.condicionVivienda?.value,
        condicionCasaCodigoNombre: domicilio.condicionVivienda?.name,
        anosResidirCasa: domicilio.anosResidir,
        personasACargo: domicilio.personasACargo,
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
                    CatalogoValorNacionalidad(
                      key: const ValueKey('paisCasaCodigo'),
                      selectedItem: ubicacion.pais,
                      validator: (value) =>
                          ClassValidator.validateRequired(value?.valor),
                      hintText: 'Ingresa País Casa',
                      title: 'País de domicilio del cliente',
                      codigo: 'PAIS',
                      onChanged: (item) {
                        if (item == null || !mounted) return;
                        setState(() {
                          depWhereClause = item.valor;
                        });
                        if (item.valor != 'HN') {
                          cubit.onFieldChanged(
                            () => state.copyWith(
                              departamentoCasaCodigo: item.valor,
                              municipioCasaCodigo: item.valor,
                              aldeaCasaCodigo: item.valor,
                              departamentoNegocioCodigo: item.valor,
                              municipioNegocioCodigo: item.valor,
                              aldeaNegocioCodigo: item.valor,
                              departamentoDestinoCodigo: item.valor,
                              municipioDestinoCodigo: item.valor,
                              aldeaDestinoCodigo: item.valor,
                            ),
                          );
                        }

                        cubit.onFieldChanged(
                          () => state.copyWith(
                            paisCasaCodigo: item.valor,
                            paisCasaCodigoNombre: item.nombre,
                          ),
                        );
                      },
                    ),
                    if (state.paisCasaCodigo == 'HN') ...[
                      const Gap(30),
                      CatalogoValorNacionalidad(
                        key: const ValueKey('departamentoCasaCodigo'),
                        selectedItem: ubicacion.departamento,
                        validator: (value) =>
                            ClassValidator.validateRequired(value?.valor),
                        hintText: 'Ingresa Departamento Casa',
                        title: 'Departamento de domicilio del cliente',
                        codigo: 'DEP',
                        where: depWhereClause,
                        onChanged: (item) {
                          if (item == null || !mounted) return;
                          setState(() {
                            munWhereClause = item.valor;
                          });

                          cubit.onFieldChanged(
                            () => state.copyWith(
                              departamentoCasaCodigo: item.valor,
                              departamentoCasaCodigoNombre: item.nombre,
                            ),
                          );
                        },
                      ),
                      const Gap(30),
                      CatalogoValorNacionalidad(
                        key: const ValueKey('municipioCasaCodigo'),
                        selectedItem: ubicacion.municipio,
                        where: munWhereClause,
                        validator: (value) =>
                            ClassValidator.validateRequired(value?.valor),
                        hintText: 'Ingresa Municipio Casa',
                        title: 'Municipio de domicilio del cliente',
                        codigo: 'MUN',
                        onChanged: (item) {
                          if (item == null || !mounted) return;
                          setState(() {
                            aldeaWhereClause = item.valor;
                          });
                          cubit.onFieldChanged(
                            () => state.copyWith(
                              municipioCasaCodigo: item.valor,
                              municipioCasaCodigoNombre: item.nombre,
                            ),
                          );
                        },
                      ),
                      const Gap(30),
                      CatalogoValorNacionalidad(
                        key: const ValueKey('aldeaCasaCodigo'),
                        selectedItem: ubicacion.aldea,
                        where: aldeaWhereClause,
                        enabled: true,
                        validator: (value) =>
                            ClassValidator.validateRequired(value?.valor),
                        hintText: 'Ingresa Aldea Casa',
                        title: 'Aldea de domicilio del cliente',
                        onChanged: (value) {
                          cubit.onFieldChanged(
                            () => state.copyWith(
                              aldeaCasaCodigo: value?.valor,
                              aldeaCasaCodigoNombre: value?.nombre,
                            ),
                          );
                        },
                        codigo: 'ALD',
                      ),
                    ],
                    const Gap(30),
                    OutlineTextfieldWidget(
                      key: const ValueKey('direccionCasa'),
                      isRequired: true,
                      initialValue: widget.userByDocumentHn.direccion,
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                      ],
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      hintText: 'Ingresa Dirección Casa',
                      icon:
                          Icon(Icons.home, color: AppColors.getPrimaryColor()),
                      textInputType: TextInputType.streetAddress,
                      textCapitalization: TextCapitalization.words,
                      title: 'Dirección de domicilio del cliente',
                      onChange: (value) {
                        cubit.onFieldChanged(
                          () => state.copyWith(
                            direccionCasa: value,
                          ),
                        );
                      },
                    ),
                    const Gap(30),
                    OutlineTextfieldWidget(
                      key: const ValueKey('barrioCasa'),
                      initialValue: domicilio.barrio,
                      isRequired: true,
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                        LengthLimitingTextInputFormatter(50),
                      ],
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      hintText: 'Ingresa Barrio Casa',
                      title: 'Barrio o colonia de residencia',
                      onChange: (value) {
                        cubit.onFieldChanged(
                          () => state.copyWith(
                            barrioCasa: value,
                          ),
                        );
                      },
                    ),
                    const Gap(30),
                    SearchDropdownWidget(
                      key: const ValueKey('condicionCasaCodigo'),
                      selectedItem: domicilio.condicionVivienda,
                      isRequired: true,
                      validator: (value) =>
                          ClassValidator.validateRequired(value?.value),
                      hintText: 'Ingresa Condición Casa',
                      title: 'Condición de vivienda',
                      codigo: 'TIPOVIVIENDA',
                      flavor: global<FlavorCubit>().state.flavor,
                      onChanged: (item) {
                        if (item == null || !mounted) return;
                        cubit.onFieldChanged(
                          () => state.copyWith(
                            condicionCasaCodigo: item.value,
                            condicionCasaCodigoNombre: item.name,
                          ),
                        );
                      },
                    ),
                    const Gap(30),
                    OutlineTextfieldWidget(
                      key: const ValueKey('anosResidirCasa'),
                      initialValue: domicilio.anosResidir?.toString(),
                      isRequired: true,
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      hintText: 'Ingresa Años Residir Casa',
                      icon: Icon(Icons.calendar_today,
                          color: AppColors.getPrimaryColor()),
                      textInputType: TextInputType.number,
                      textCapitalization: TextCapitalization.none,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(2),
                      ],
                      title: 'Años de residencia en el domicilio actual',
                      onChange: (value) {
                        final newValue = value.replaceAll(',', '');
                        cubit.onFieldChanged(
                          () => state.copyWith(
                            anosResidirCasa: int.tryParse(newValue) ?? 0,
                          ),
                        );
                      },
                    ),
                    const Gap(30),
                    OutlineTextfieldWidget(
                      key: const ValueKey('personasACargo'),
                      initialValue: domicilio.personasACargo?.toString(),
                      isRequired: true,
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      hintText: 'Ingresa Personas a cargo',
                      icon:
                          Icon(Icons.group, color: AppColors.getPrimaryColor()),
                      textInputType: TextInputType.number,
                      textCapitalization: TextCapitalization.none,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(2),
                      ],
                      title: 'Personas a cargo',
                      onChange: (value) {
                        final newValue = value.replaceAll(',', '');
                        cubit.onFieldChanged(
                          () => state.copyWith(
                            personasACargo: int.tryParse(newValue) ?? 0,
                          ),
                        );
                      },
                    ),
                    const Gap(30),
                    SheetSearchDropdown(
                      key: const ValueKey('ubicacion'),
                      validator: (value) =>
                          ClassValidator.validateRequired(value?.value),
                      hintText: 'Ingresa Ubicación',
                      title: 'Ubicación del domicilio',
                      enabled: true,
                      isRequired: true,
                      items: const [
                        Item(name: 'Urbano', value: 'URB'),
                        Item(name: 'Rural', value: 'RUR'),
                      ],
                      onChanged: (value) {
                        if (value == null || !mounted) return;
                        cubit.onFieldChanged(
                          () => state.copyWith(
                            ubicacion: value.value,
                            ubicacionCodigo: value.value,
                            ubicacionCodigoNombre: value.name,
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
