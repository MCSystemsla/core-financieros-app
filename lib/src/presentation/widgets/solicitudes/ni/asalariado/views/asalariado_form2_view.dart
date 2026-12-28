// ignore_for_file: deprecated_member_use

import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/campo_texto_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/dropdown_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/catalogo_pais_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/telefono_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/seccion_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/navegacion_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/rediseno_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/lista_solicitud_ni.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:flutter/material.dart';
import 'package:core_financiero_app/src/config/helpers/class_validator/class_validator.dart';
import 'package:core_financiero_app/src/config/helpers/formatter/dash_formater.dart';
import 'package:core_financiero_app/src/config/helpers/uppercase_text/uppercase_text_formatter.dart';
import 'package:core_financiero_app/src/presentation/bloc/solicitudes/solicitud_asalariado/solicitud_asalariado_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:core_financiero_app/src/utils/extensions/lang/lang_extension.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class AsalariadoForm2View extends StatefulWidget {
  final PageController controller;
  const AsalariadoForm2View({
    super.key,
    required this.controller,
  });

  @override
  State<AsalariadoForm2View> createState() => _AsalariadoForm2ViewState();
}

class _AsalariadoForm2ViewState extends State<AsalariadoForm2View> {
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
  String telefonoCodeBeneficiario = '+503';
  String? beneficiarioSeguro;
  Item? parentesco;
  String? cedula;
  String? telefono;
  String? esPeps;
  String? nombreEntidad;
  String? paisPeps;
  String? periodoPeps;
  String? cargoOficialPeps;
  String? familiarPeps;
  String? nombreFamiliarPeps;
  String? parentescoFamiliarPeps;
  String? cargoFamiliarPeps;
  String? nombreEntidadPeps;
  String? periodoFamiliarPeps;
  String? paisPepsFamiliar;
  bool esFamiliarEmpleado = false;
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: usaRedisenoSolicitudNi() ? 16 : 30),
                SeccionSolicitudNi(
                  titulo: 'Beneficiario del seguro',
                  icono: Icons.health_and_safety_outlined,
                  color: RedesignColors.teal,
                  colorFondo: RedesignColors.tealTint,
                  espacioFinalLegacy: 30,
                  children: [
                    if (!usaRedisenoSolicitudNi()) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Text(
                          'Beneficiarios del Seguro',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      const Gap(30),
                    ],
                    CampoTextoSolicitudNi(
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                      ],
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      onChange: (value) {
                        beneficiarioSeguro = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            beneficiarioSeguro: beneficiarioSeguro,
                          ),
                        );
                      },
                      title: 'Nombre y Apellido Beneficiario del Seguro',
                      icon: const Icon(Icons.person),
                    ),
                    const Gap(30),
                    DropdownSolicitudNi(
                      validator: (value) =>
                          ClassValidator.validateRequired(value?.value),
                      onChanged: (item) {
                        parentesco = item;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objParentescoBeneficiarioSeguroId:
                                parentesco?.value,
                            objParentescoBeneficiarioSeguroIdVer:
                                parentesco?.name,
                          ),
                        );
                        setState(() {});
                      },
                      codigo: 'PARENTESCO',
                      title: 'Paréntesco  del beneficiario del Seguro',
                      hintText: 'input.select_option'.tr(),
                    ),
                    const Gap(30),
                    CampoTextoSolicitudNi(
                      inputFormatters: [
                        UpperCaseTextFormatter(),
                      ],
                      validator: (value) =>
                          ClassValidator.validateMaxIntValueAndMinValue(
                        value,
                        14,
                        isNicaraguaCedula: true,
                        isRequired: true,
                      ),
                      onChange: (value) {
                        cedula = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            cedulaBeneficiarioSeguro: value,
                          ),
                        );
                      },
                      title: 'Cédula Beneficiario del Seguro',
                      icon: const Icon(Icons.badge),
                    ),
                    const Gap(30),
                    TelefonoSolicitudNi(
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      onCountryCodeChange: (value) {
                        telefonoCodeBeneficiario = value?.dialCode ?? '';
                      },
                      textInputType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(9),
                        DashFormatter(),
                      ],
                      onChange: (value) {
                        telefono = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            telefonoBeneficiario: value,
                          ),
                        );
                      },
                      isRequired: false,
                      hintText: 'Ingresa Teléfono',
                      maxLength: 9,
                      title: 'Teléfono Beneficiario del Seguro',
                      icon: const Icon(Icons.phone),
                    ),
                  ],
                ),
                SeccionSolicitudNi(
                  titulo: 'Persona expuesta políticamente',
                  icono: Icons.shield_outlined,
                  color: RedesignColors.indigo,
                  colorFondo: RedesignColors.indigoTint,
                  espacioFinalLegacy: 30,
                  children: [
                    if (!usaRedisenoSolicitudNi()) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Text(
                          'Información Adicional',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      const Gap(30),
                    ],
                    Padding(
                      padding: usaRedisenoSolicitudNi()
                          ? EdgeInsets.zero
                          : const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 5),
                      child: ListaSolicitudNi(
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                        dropdownColor: Colors.white,
                        isContainIcon: true,
                        title:
                            '¿Has desempeñado un cargo público y/o figura pública de alto nivel en los últimos 10 años? (PEPS)',
                        items: ['input.yes'.tr(), 'input.no'.tr()],
                        onChanged: (item) {
                          esPeps = item;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              espeps: item,
                            ),
                          );
                          setState(() {});
                        },
                        // validator: (value) {},
                        toStringItem: (item) => item,
                        hintText: 'input.select_option'.tr(),
                      ),
                    ),
                    if (esPeps == 'input.yes'.tr()) ...[
                      const Gap(30),
                      CampoTextoSolicitudNi(
                        key: const ValueKey('nombreEntidad'),
                        inputFormatters: [
                          UpperCaseTextFormatter(),
                        ],
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                        onChange: (value) {
                          nombreEntidad = value;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              nombreDeEntidadPeps: nombreEntidad,
                            ),
                          );
                        },
                        title: 'Nombre de la Entidad PEPS',
                        icon: const Icon(Icons.account_balance),
                      ),
                      const Gap(30),
                      CatalogoPaisSolicitudNi(
                        key: const ValueKey('paisPeps'),
                        validator: (value) =>
                            ClassValidator.validateRequired(value?.valor),
                        hintText: 'input.select_option'.tr(),
                        title: 'País PEPS',
                        onChanged: (item) {
                          if (item == null) return;
                          paisPeps = item.valor;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              paisPeps: paisPeps,
                            ),
                          );

                          setState(() {});
                        },
                        codigo: 'PAIS',
                      ),
                      const Gap(30),
                      CampoTextoSolicitudNi(
                        key: const ValueKey('periodoPeps'),
                        textInputType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(2),
                        ],
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                        onChange: (value) {
                          periodoPeps = value;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              periodoPeps: periodoPeps,
                            ),
                          );
                        },
                        title: 'Período PEPS',
                        icon: const Icon(Icons.date_range),
                      ),
                      const Gap(30),
                      CampoTextoSolicitudNi(
                        key: const ValueKey('cargoOficialPeps'),
                        inputFormatters: [
                          UpperCaseTextFormatter(),
                        ],
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                        onChange: (value) {
                          cargoOficialPeps = value;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              cargoOficialPeps: cargoOficialPeps,
                            ),
                          );
                        },
                        title: 'Cargo Oficial PEPS',
                        icon: const Icon(Icons.work),
                      ),
                      const Gap(30),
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
                    Padding(
                      padding: usaRedisenoSolicitudNi()
                          ? EdgeInsets.zero
                          : const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 5),
                      child: ListaSolicitudNi(
                        key: const ValueKey('tieneFamiliarPeps'),
                        dropdownColor: Colors.white,
                        isContainIcon: true,
                        title:
                            '¿Eres familia de una persona que ha desempeñado un cargo público o figura pública de alto nivel? (PEPS)',

                        items: ['input.yes'.tr(), 'input.no'.tr()],
                        onChanged: (item) {
                          familiarPeps = item;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              tieneFamiliarPeps: item,
                            ),
                          );
                          setState(() {});
                        },
                        // validator: (value) {},
                        toStringItem: (item) => item,
                        hintText: 'input.select_option'.tr(),
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                      ),
                    ),
                    if (familiarPeps == 'input.yes'.tr()) ...[
                      const Gap(30),
                      CampoTextoSolicitudNi(
                        key: const ValueKey('nombreFamiliarPeps'),
                        inputFormatters: [
                          UpperCaseTextFormatter(),
                        ],
                        onChange: (value) {
                          nombreFamiliarPeps = value;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              nombreFamiliarPeps2: nombreFamiliarPeps,
                            ),
                          );
                        },
                        title: 'Nombre del Familiar PEPS',
                        icon: const Icon(Icons.person),
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                      ),
                      const Gap(30),
                      DropdownSolicitudNi(
                        key: const ValueKey('parentescoFamiliarPeps'),
                        validator: (value) =>
                            ClassValidator.validateRequired(value?.value),
                        hintText: 'input.select_option'.tr(),
                        onChanged: (item) {
                          parentescoFamiliarPeps = item?.value;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              parentescoFamiliarPeps2: parentescoFamiliarPeps,
                            ),
                          );
                          setState(() {});
                        },
                        codigo: 'PARENTESCO',
                        title: 'Parentesco familiar PEPS',
                      ),
                      const Gap(30),
                      CampoTextoSolicitudNi(
                        key: const ValueKey('cargoFamiliarPeps'),
                        inputFormatters: [
                          UpperCaseTextFormatter(),
                        ],
                        onChange: (value) {
                          cargoFamiliarPeps = value;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              cargoFamiliarPeps2: cargoFamiliarPeps,
                            ),
                          );
                        },
                        title: 'Cargo del Familiar PEPS',
                        icon: const Icon(Icons.work),
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                      ),
                      const Gap(30),
                      CampoTextoSolicitudNi(
                        key: const ValueKey('nombreEntidadPeps'),
                        inputFormatters: [
                          UpperCaseTextFormatter(),
                        ],
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                        onChange: (value) {
                          nombreEntidadPeps = value;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              nombreEntidadPeps2: nombreEntidadPeps,
                            ),
                          );
                        },
                        title: 'Nombre de la Entidad familiar PEPS',
                        icon: const Icon(Icons.account_balance),
                      ),
                      const Gap(30),
                      CampoTextoSolicitudNi(
                        key: const ValueKey('periodoFamiliarPeps'),
                        textInputType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(2),
                        ],
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                        onChange: (value) {
                          periodoFamiliarPeps = value;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              periodoPeps2: periodoFamiliarPeps,
                            ),
                          );
                        },
                        title: 'Período familiar PEPS',
                        icon: const Icon(Icons.date_range),
                      ),
                      const Gap(30),
                      CatalogoPaisSolicitudNi(
                        key: const ValueKey('paisPepsFamiliar'),
                        validator: (value) =>
                            ClassValidator.validateRequired(value?.valor),
                        hintText: 'input.select_option'.tr(),
                        codigo: 'PAIS',
                        title: 'País familiar PEPS',
                        onChanged: (item) {
                          paisPepsFamiliar = item?.valor;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              paisPeps2: paisPepsFamiliar,
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
                SeccionSolicitudNi(
                  titulo: 'Familiar empleado',
                  icono: Icons.groups_outlined,
                  color: RedesignColors.amber,
                  colorFondo: RedesignColors.amberTint,
                  espacioFinalLegacy: 20,
                  children: [
                    ItemsSolicitudNi(
                      title: 'Es Familiar de un Empleado?',
                      isRequired: true,
                      validator: (value) =>
                          ClassValidator.validateRequired(value?.value),
                      onChanged: (item) {
                        if (item == null || !mounted) return;
                        setState(() {
                          esFamiliarEmpleado = item.value == 'input.yes'.tr();
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              esFamiliarEmpleado: item.value,
                            ),
                          );
                        });
                      },
                      hintText: 'input.select_option'.tr(),
                      enabled: true,
                      items: [
                        Item(name: 'input.yes'.tr(), value: 'input.yes'.tr()),
                        Item(name: 'input.no'.tr(), value: 'input.no'.tr()),
                      ],
                    ),
                    if (esFamiliarEmpleado) ...[
                      const Gap(20),
                      CampoTextoSolicitudNi(
                        key: const ValueKey('nombreFamiliarEmpleado'),
                        inputFormatters: [
                          UpperCaseTextFormatter(),
                        ],
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                        onChange: (value) {
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              nombreFamiliar: value,
                            ),
                          );
                        },
                        title: 'Nombre familiar',
                        icon: const Icon(Icons.person),
                      ),
                      const Gap(20),
                      CampoTextoSolicitudNi(
                        key: const ValueKey('cedulaFamiliarEmpleado'),
                        inputFormatters: [
                          UpperCaseTextFormatter(),
                        ],
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                        onChange: (value) {
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              cedulaFamiliar: value,
                            ),
                          );
                        },
                        title: 'Cedula familiar',
                        icon: const Icon(Icons.credit_card),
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
