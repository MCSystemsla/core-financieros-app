// ignore_for_file: deprecated_member_use

import 'package:core_financiero_app/src/config/helpers/class_validator/class_validator.dart';
import 'package:core_financiero_app/src/config/helpers/uppercase_text/uppercase_text_formatter.dart';
import 'package:core_financiero_app/src/config/theme/app_colors.dart';
import 'package:core_financiero_app/src/presentation/bloc/solicitudes/solicitud_represtamo/solicitud_represtamo_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/progress/micredito_progress.dart';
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

class ReprestamoForm2 extends StatefulWidget {
  final PageController controller;
  const ReprestamoForm2({super.key, required this.controller});

  @override
  State<ReprestamoForm2> createState() => _ReprestamoForm2State();
}

class _ReprestamoForm2State extends State<ReprestamoForm2>
    with AutomaticKeepAliveClientMixin {
  final formKey = GlobalKey<FormState>();
  String? familiarEmpleado;
  String? familiarEntidad;
  String? tieneFamiliarPeps;
  String? nombreEmpleado;
  String? cedulaEmpleado;
  String? espeps;
  String? nombreDeEntidadPeps;
  Item? paisPeps;
  String? periodoPeps;
  String? cargoOficialPeps;
  String? nombreFamiliarPeps2;
  Item? parentescoFamiliarPeps2;
  String? cargoFamiliarPeps2;
  String? nombreEntidadPeps2;
  String? periodoPeps2;
  Item? paisPeps2;
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SolicitudReprestamoCubit>();
    super.build(context);
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Form(
        key: formKey,
        child: Column(
          children: [
            if (!usaRedisenoSolicitudNi())
              const MiCreditoProgress(
                currentStep: 2,
                steps: 5,
              ),
            SizedBox(height: usaRedisenoSolicitudNi() ? 16 : 20),
            SeccionSolicitudNi(
              titulo: 'Familiar empleado',
              icono: Icons.groups_outlined,
              color: RedesignColors.amber,
              colorFondo: RedesignColors.amberTint,
              espacioFinalLegacy: 20,
              children: [
                Padding(
                  padding: usaRedisenoSolicitudNi()
                      ? EdgeInsets.zero
                      : const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                  child: ListaSolicitudNi(
                    dropdownColor: Colors.white,
                    isContainIcon: true,
                    title: 'Es familiar de un empleado?'.tr(),
                    items: ['input.yes'.tr(), 'input.no'.tr()],
                    onChanged: (item) {
                      if (item == null) return;
                      familiarEmpleado = item;
                      cubit.onFieldChanged(
                        () => cubit.state.copyWith(
                          esFamiliarEmpleado:
                              familiarEmpleado == 'input.yes'.tr(),
                        ),
                      );
                      setState(() {});
                    },
                    validator: (value) =>
                        ClassValidator.validateRequired(value),
                    toStringItem: (item) => item,
                    hintText: 'input.select_option'.tr(),
                  ),
                ),
                if (familiarEmpleado == 'input.yes'.tr()) ...[
                  const Gap(20),
                  CampoTextoSolicitudNi(
                    inputFormatters: [
                      UpperCaseTextFormatter(),
                    ],
                    validator: (value) =>
                        ClassValidator.validateRequired(value),
                    icon: Icon(
                      Icons.person,
                      color: AppColors.getPrimaryColor(),
                    ),
                    title: 'Nombre del empleado',
                    hintText: 'Ingresa Nombre del empleado',
                    isValid: null,
                    onChange: (value) {
                      nombreEmpleado = value;
                      cubit.onFieldChanged(
                        () => cubit.state.copyWith(
                          nombreFamiliar: nombreEmpleado,
                        ),
                      );
                    },
                  ),
                  const Gap(20),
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
                    icon: Icon(
                      Icons.credit_card,
                      color: AppColors.getPrimaryColor(),
                    ),
                    title: 'Cédula del empleado',
                    hintText: 'Ingresa Cédula del empleado',
                    isValid: null,
                    onChange: (value) {
                      cedulaEmpleado = value;
                      cubit.onFieldChanged(
                        () => cubit.state.copyWith(
                          cedulaFamiliar: cedulaEmpleado,
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
            SeccionSolicitudNi(
              titulo: 'Persona expuesta políticamente',
              icono: Icons.shield_outlined,
              color: RedesignColors.indigo,
              colorFondo: RedesignColors.indigoTint,
              espacioFinalLegacy: 20,
              children: [
                Padding(
                  padding: usaRedisenoSolicitudNi()
                      ? EdgeInsets.zero
                      : const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                  child: ListaSolicitudNi(
                    dropdownColor: Colors.white,
                    isContainIcon: true,
                    title:
                        '¿Has desempeñado un cargo público y/o figura pública de alto nivel en los últimos 10 años?'
                            .tr(),
                    items: ['input.yes'.tr(), 'input.no'.tr()],
                    validator: (value) =>
                        ClassValidator.validateRequired(value),
                    onChanged: (item) {
                      if (item == null) return;
                      espeps = item;
                      cubit.onFieldChanged(
                        () => cubit.state.copyWith(
                          esPeps: espeps == 'input.yes'.tr(),
                        ),
                      );
                      setState(() {});
                    },
                    toStringItem: (item) => item,
                    hintText: 'input.select_option'.tr(),
                  ),
                ),
                if (espeps == 'input.yes'.tr()) ...[
                  const Gap(20),
                  CampoTextoSolicitudNi(
                    inputFormatters: [
                      UpperCaseTextFormatter(),
                    ],
                    validator: (value) =>
                        ClassValidator.validateRequired(value),
                    icon: Icon(
                      Icons.account_balance,
                      color: AppColors.getPrimaryColor(),
                    ),
                    title: 'Nombre de la entidad',
                    hintText: 'Ingresa Nombre de la entidad',
                    isValid: null,
                    onChange: (value) {
                      nombreDeEntidadPeps = value;
                      cubit.onFieldChanged(
                        () => cubit.state.copyWith(
                          nombreDeEntidadPeps: nombreDeEntidadPeps,
                        ),
                      );
                    },
                  ),
                  const Gap(20),
                  CatalogoPaisSolicitudNi(
                    hintText: 'input.select_option'.tr(),
                    title: 'Pais',
                    onChanged: (item) {
                      if (item == null) return;
                      paisPeps = Item(name: item.nombre, value: item.valor);
                      cubit.onFieldChanged(
                        () => cubit.state.copyWith(
                          paisPeps: paisPeps?.value,
                          paisPepsVer: paisPeps?.name,
                        ),
                      );
                      setState(() {});
                    },
                    codigo: 'PAIS',
                    validator: (value) =>
                        ClassValidator.validateRequired(value?.valor),
                  ),
                  const Gap(20),
                  CampoTextoSolicitudNi(
                    textInputType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(2),
                    ],
                    validator: (value) =>
                        ClassValidator.validateRequired(value),
                    icon: Icon(
                      Icons.date_range,
                      color: AppColors.getPrimaryColor(),
                    ),
                    title: 'Periodo',
                    hintText: 'Ingrese periodo',
                    isValid: null,
                    onChange: (value) {
                      periodoPeps = value;
                      cubit.onFieldChanged(
                        () => cubit.state.copyWith(
                          periodoPeps: periodoPeps,
                        ),
                      );
                    },
                  ),
                  const Gap(20),
                  CampoTextoSolicitudNi(
                    inputFormatters: [
                      UpperCaseTextFormatter(),
                    ],
                    validator: (value) =>
                        ClassValidator.validateRequired(value),
                    icon: Icon(
                      Icons.work,
                      color: AppColors.getPrimaryColor(),
                    ),
                    title: 'Cargo oficial',
                    hintText: 'Ingrese cargo oficial',
                    isValid: null,
                    onChange: (value) {
                      cargoOficialPeps = value;
                      cubit.onFieldChanged(
                        () => cubit.state.copyWith(
                          cargoOficialPeps: cargoOficialPeps,
                        ),
                      );
                    },
                  ),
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
                      : const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                  child: ListaSolicitudNi(
                    dropdownColor: Colors.white,
                    isContainIcon: true,
                    title:
                        '¿Eres familia de una persona que ha desempeñado un cargo público o figura pública de alto nivel?'
                            .tr(),
                    items: ['input.yes'.tr(), 'input.no'.tr()],
                    onChanged: (item) {
                      if (item == null) return;
                      tieneFamiliarPeps = item;
                      cubit.onFieldChanged(
                        () => cubit.state.copyWith(
                          tieneFamiliarPeps:
                              tieneFamiliarPeps == 'input.yes'.tr(),
                        ),
                      );
                      setState(() {});
                    },
                    validator: (value) =>
                        ClassValidator.validateRequired(value),
                    toStringItem: (item) => item,
                    hintText: 'input.select_option'.tr(),
                  ),
                ),
                if (tieneFamiliarPeps == 'input.yes'.tr()) ...[
                  const Gap(20),
                  CampoTextoSolicitudNi(
                    inputFormatters: [
                      UpperCaseTextFormatter(),
                    ],
                    validator: (value) =>
                        ClassValidator.validateRequired(value),
                    icon: Icon(
                      Icons.person,
                      color: AppColors.getPrimaryColor(),
                    ),
                    title: 'Nombre del familiar',
                    hintText: 'Ingrese Nombre del familiar',
                    isValid: null,
                    onChange: (value) {
                      nombreFamiliarPeps2 = value;
                      cubit.onFieldChanged(
                        () => cubit.state.copyWith(
                          nombreFamiliarPeps2: nombreFamiliarPeps2,
                        ),
                      );
                    },
                  ),
                  const Gap(20),
                  CampoTextoSolicitudNi(
                    inputFormatters: [
                      UpperCaseTextFormatter(),
                    ],
                    validator: (value) =>
                        ClassValidator.validateRequired(value),
                    icon: Icon(
                      Icons.work,
                      color: AppColors.getPrimaryColor(),
                    ),
                    title: 'Cargo Familiar',
                    hintText: 'Ingrese cargo familiar',
                    isValid: null,
                    onChange: (value) {
                      cargoFamiliarPeps2 = value;
                      cubit.onFieldChanged(
                        () => cubit.state.copyWith(
                          cargoFamiliarPeps2: cargoFamiliarPeps2,
                        ),
                      );
                    },
                  ),
                  const Gap(20),
                  CampoTextoSolicitudNi(
                    inputFormatters: [
                      UpperCaseTextFormatter(),
                    ],
                    validator: (value) =>
                        ClassValidator.validateRequired(value),
                    icon: Icon(
                      Icons.account_balance,
                      color: AppColors.getPrimaryColor(),
                    ),
                    title: 'Nombre de la entidad',
                    hintText: 'Ingrese nombre de la entidad',
                    isValid: null,
                    onChange: (value) {
                      nombreEntidadPeps2 = value;
                      cubit.onFieldChanged(
                        () => cubit.state.copyWith(
                          nombreEntidadPeps2: nombreEntidadPeps2,
                        ),
                      );
                    },
                  ),
                  const Gap(20),
                  DropdownSolicitudNi(
                    validator: (value) =>
                        ClassValidator.validateRequired(value?.value),
                    onChanged: (item) {
                      if (item == null) return;
                      parentescoFamiliarPeps2 =
                          Item(name: item.name, value: item.value);
                      cubit.onFieldChanged(
                        () => cubit.state.copyWith(
                          parentescoFamiliarPeps2:
                              parentescoFamiliarPeps2?.value,
                          parentescoFamiliarPeps2Ver:
                              parentescoFamiliarPeps2?.name,
                        ),
                      );
                      setState(() {});
                    },
                    codigo: 'PARENTESCO',
                    title: 'Parentesco',
                    hintText: 'input.select_option'.tr(),
                  ),
                  const Gap(20),
                  CampoTextoSolicitudNi(
                    textInputType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(2),
                    ],
                    validator: (value) =>
                        ClassValidator.validateRequired(value),
                    icon: Icon(
                      Icons.date_range,
                      color: AppColors.getPrimaryColor(),
                    ),
                    title: 'Periodo',
                    hintText: 'Ingrese período',
                    isValid: null,
                    onChange: (value) {
                      periodoPeps2 = value;
                      cubit.onFieldChanged(
                        () => cubit.state.copyWith(
                          periodoPeps2: periodoPeps2,
                        ),
                      );
                    },
                  ),
                  const Gap(20),
                  CatalogoPaisSolicitudNi(
                    hintText: 'input.select_option'.tr(),
                    title: 'País',
                    onChanged: (item) {
                      if (item == null) return;
                      paisPeps2 = Item(name: item.nombre, value: item.valor);
                      cubit.onFieldChanged(
                        () => cubit.state.copyWith(
                          paisPeps2: paisPeps2?.value,
                          paisPeps2Ver: paisPeps2?.name,
                        ),
                      );
                      setState(() {});
                    },
                    codigo: 'PAIS',
                    validator: (value) =>
                        ClassValidator.validateRequired(value?.valor),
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
  }

  @override
  bool get wantKeepAlive => true;
}
