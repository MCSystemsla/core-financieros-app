// ignore_for_file: deprecated_member_use

import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/config/helpers/catalogo/actividad_economica_prellenada.dart';
import 'package:core_financiero_app/src/config/helpers/class_validator/class_validator.dart';
import 'package:core_financiero_app/src/config/helpers/uppercase_text/uppercase_text_formatter.dart';
import 'package:core_financiero_app/src/config/theme/app_colors.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/hn/solicitudes/asalariado/local_db/solicitudes_hn_box_service.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/hn/user_by_document/ahorro_cliente_hn.dart';
import 'package:core_financiero_app/src/presentation/bloc/solicitudes/hn/cubit/solicitud_aslariado_hn_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/forms/outline_textfield_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custom_outline_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custon_elevated_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/search/sheet_search_dropdown.dart';
import 'package:core_financiero_app/src/utils/extensions/lang/lang_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class AsalariadoHnForm8 extends StatefulWidget {
  final PageController controller;

  /// Datos de ahorros del autocompletado V2; `null` si la cédula no vino
  /// de ahorros.
  final AhorroClienteHn? ahorro;
  const AsalariadoHnForm8({
    super.key,
    required this.controller,
    this.ahorro,
  });

  @override
  State<AsalariadoHnForm8> createState() => _AsalariadoHnForm8State();
}

class _AsalariadoHnForm8State extends State<AsalariadoHnForm8>
    with AutomaticKeepAliveClientMixin {
  final formKey = GlobalKey<FormState>();
  String? actividadEconomica1;
  String? actividadEconomica2;
  String? actividadEconomica3;
  bool isApnfd = false;
  bool isApnfd2 = false;
  bool isApnfd3 = false;

  /// Actividades CIIU 1, 2 y 3 desde el trabajo de ahorros (autocompletado V2).
  late final List<ActividadEconomicaPrellenada> actividades;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<SolicitudAslariadoHnCubit>();
    final trabajo = widget.ahorro?.personaNatural?.personaNaturalTrabajo;
    actividades = resolverActividadesEconomicasPrellenadas(
      codigos: [
        trabajo?.actividadEconomica1,
        trabajo?.actividadEconomica2,
        trabajo?.actividadEconomica3,
      ],
      descripciones: [
        trabajo?.actividadEconomicaDescripcion1,
        trabajo?.actividadEconomicaDescripcion2,
        trabajo?.actividadEconomicaDescripcion3,
      ],
      catalogo: global<SolicitudesHnBoxService>()
          .catalogoActividadCnbsBox
          .getAll()
          .map((e) => ActiivdadCNBS(
                nombre: e.nombre,
                valor: e.valor,
                esAPNFD: e.isApnfd ?? false,
              ))
          .toList(),
    );
    final a1 = actividades[0].actividad;
    final a2 = actividades[1].actividad;
    final a3 = actividades[2].actividad;
    // Igual que el onChanged de cada dropdown: el nombre muestra la
    // descripción y `esAPNFD` muestra la pregunta APNFD.
    actividadEconomica1 = a1?.nombre;
    isApnfd = a1?.esAPNFD ?? false;
    actividadEconomica2 = a2?.nombre;
    isApnfd2 = a2?.esAPNFD ?? false;
    actividadEconomica3 = a3?.nombre;
    isApnfd3 = a3?.esAPNFD ?? false;
    cubit.onFieldChanged(
      () => cubit.state.copyWith(
        actividadEconomicaCiuu1Codigo: a1?.valor,
        actividadEconomicaDescripcion1: actividades[0].descripcion,
        actividadEconomicaCiuu2Codigo: a2?.valor,
        actividadEconomicaDescripcion2: actividades[1].descripcion,
        actividadEconomicaCiuu3Codigo: a3?.valor,
        actividadEconomicaDescripcion3: actividades[2].descripcion,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final cubit = context.read<SolicitudAslariadoHnCubit>();
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Form(
        key: formKey,
        child: Column(
          children: [
            Column(
              children: [
                CatalogoActividadesCNBSDropdown(
                  validator: (value) => ClassValidator.validateRequired(
                    value?.valor,
                  ),
                  isRequired: true,
                  enabled: true,
                  hintText: 'Actividad Económica CIUU 1',
                  selectedItem: actividades[0].actividad,
                  title: 'Actividad Económica CIUU 1',
                  onChanged: (value) {
                    if (value == null || !mounted) return;
                    setState(() {
                      actividadEconomica1 = value.nombre;
                      isApnfd = value.esAPNFD;
                    });
                    cubit.onFieldChanged(
                      () => cubit.state.copyWith(
                        actividadEconomicaCiuu1Codigo: value.valor,
                      ),
                    );
                  },
                ),
                if (actividadEconomica1 != null) ...[
                  const Gap(30),
                  OutlineTextfieldWidget(
                    validator: (value) =>
                        ClassValidator.validateRequired(value),
                    hintText: 'Descripción Actividad Económica 1',
                    initialValue: actividades[0].descripcion,
                    title: 'Descripción Actividad Económica 1',
                    inputFormatters: [
                      UpperCaseTextFormatter(),
                      LengthLimitingTextInputFormatter(100),
                    ],
                    onChange: (value) {
                      if (value == null || !mounted) return;
                      cubit.onFieldChanged(
                        () => cubit.state.copyWith(
                          actividadEconomicaDescripcion1: value,
                        ),
                      );
                    },
                  ),
                ],
                const Gap(30),
                CatalogoActividadesCNBSDropdown(
                  enabled: true,
                  isRequired: true,
                  hintText: 'Actividad Económica CIUU 2',
                  selectedItem: actividades[1].actividad,
                  title: 'Actividad Económica CIUU 2',
                  onChanged: (value) {
                    if (value == null || !mounted) return;
                    setState(() {
                      actividadEconomica2 = value.nombre;
                      isApnfd2 = value.esAPNFD;
                    });
                    cubit.onFieldChanged(
                      () => cubit.state.copyWith(
                        actividadEconomicaCiuu2Codigo: value.valor,
                      ),
                    );
                  },
                ),
                if (actividadEconomica2 != null) ...[
                  const Gap(30),
                  OutlineTextfieldWidget(
                    validator: (value) =>
                        ClassValidator.validateRequired(value),
                    inputFormatters: [
                      UpperCaseTextFormatter(),
                      LengthLimitingTextInputFormatter(100),
                    ],
                    hintText: 'Descripción Actividad Económica 2',
                    initialValue: actividades[1].descripcion,
                    title: 'Descripción Actividad Económica 2',
                    onChange: (value) {
                      if (value == null || !mounted) return;
                      cubit.onFieldChanged(
                        () => cubit.state.copyWith(
                          actividadEconomicaDescripcion2: value,
                        ),
                      );
                    },
                  ),
                ],
                const Gap(30),
                CatalogoActividadesCNBSDropdown(
                  enabled: true,
                  isRequired: true,
                  hintText: 'Actividad Económica CIUU 3',
                  selectedItem: actividades[2].actividad,
                  title: 'Actividad Económica CIUU 3',
                  onChanged: (value) {
                    if (value == null || !mounted) return;
                    setState(() {
                      actividadEconomica3 = value.nombre;
                      isApnfd3 = value.esAPNFD;
                    });
                    cubit.onFieldChanged(
                      () => cubit.state.copyWith(
                        actividadEconomicaCiuu3Codigo: value.valor,
                      ),
                    );
                  },
                ),
                if (actividadEconomica3 != null) ...[
                  const Gap(30),
                  OutlineTextfieldWidget(
                    validator: (value) => ClassValidator.validateRequired(
                      value,
                    ),
                    hintText: 'Descripción Actividad Económica 3',
                    initialValue: actividades[2].descripcion,
                    title: 'Descripción Actividad Económica 3',
                    inputFormatters: [
                      UpperCaseTextFormatter(),
                      LengthLimitingTextInputFormatter(100),
                    ],
                    onChange: (value) {
                      if (value == null || !mounted) return;
                      cubit.onFieldChanged(
                        () => cubit.state.copyWith(
                          actividadEconomicaDescripcion3: value,
                        ),
                      );
                    },
                  ),
                  if (isApnfd || isApnfd2 || isApnfd3) ...[
                    const Gap(30),
                    SheetSearchDropdown(
                      isRequired: true,
                      validator: (value) =>
                          ClassValidator.validateRequired(value?.value),
                      enabled: true,
                      items: [
                        Item(name: 'input.yes'.tr(), value: 'input.yes'.tr()),
                        Item(name: 'input.no'.tr(), value: 'input.no'.tr()),
                      ],
                      hintText: '¿Ejerce APNFD?',
                      title: '¿Ejerce APNFD?',
                      onChanged: (value) {
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            ejerceApnfd: value?.value,
                            esApnfd: 'input.yes'.tr(),
                          ),
                        );
                      },
                    ),
                  ],
                ],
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
                text: 'Cancelar',
                textColor: AppColors.red,
                color: AppColors.red,
              ),
            ),
            const Gap(20),
          ],
        ),
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}
