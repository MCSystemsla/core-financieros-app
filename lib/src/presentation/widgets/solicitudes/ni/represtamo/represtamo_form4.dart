// ignore_for_file: deprecated_member_use

import 'package:core_financiero_app/src/config/helpers/class_validator/class_validator.dart';
import 'package:core_financiero_app/src/presentation/bloc/solicitudes/solicitud_represtamo/solicitud_represtamo_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/progress/micredito_progress.dart';
import 'package:core_financiero_app/src/utils/extensions/lang/lang_extension.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/dropdown_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/seccion_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/navegacion_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/rediseno_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/lista_solicitud_ni.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class ReprestamoForm4 extends StatefulWidget {
  final PageController controller;
  const ReprestamoForm4({super.key, required this.controller});

  @override
  State<ReprestamoForm4> createState() => _ReprestamoForm4State();
}

class _ReprestamoForm4State extends State<ReprestamoForm4>
    with AutomaticKeepAliveClientMixin {
  List<Item> actividadesPredominantesList = [];
  List<Item> rubrosActividadesPredominanteList = [];
  String? profesion;
  Item? actividad;
  Item? actividad1;
  String? ocupacion;
  String? nombreNegocio;
  Item? condicionNegocio;
  String? funcionamientoNegocio;
  Item? actividadPredominante;
  Item? rubroActividad;
  Item? rubroActividad2;
  Item? rubroActividad3;
  Item? actividadEconomica2;
  Item? sectorEconomico;
  String? sectorEconomico2;
  // String? horarioTrabajo;
  // String? horarioVisita;
  Item? municipioNegocio;
  String? barrioNegocio;
  String? direccionNegocio;
  final formKey = GlobalKey<FormState>();
  TimeOfDay? horarioTrabajo;
  TimeOfDay? horarioTrabajoEndtime;
  TimeOfDay? horarioVisita;
  TimeOfDay? horarioVisitaEndtime;
  Item? objRubroActividadPredominante;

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
                currentStep: 4,
                steps: 5,
              ),
            SizedBox(height: usaRedisenoSolicitudNi() ? 16 : 20),
            SeccionSolicitudNi(
              titulo: 'Actividad económica',
              icono: Icons.insights_rounded,
              color: RedesignColors.teal,
              colorFondo: RedesignColors.tealTint,
              espacioFinalLegacy: 20,
              children: [
                DropdownSolicitudNi(
                  validator: (value) =>
                      ClassValidator.validateRequired(value?.value),
                  codigo: 'ACTIVIDADECONOMICA',
                  title: 'Actividad 1',
                  onChanged: (item) {
                    if (item == null) return;
                    actividadesPredominantesList.removeWhere(
                      (element) => element.value == actividad?.value,
                    );
                    actividad = item;
                    actividadesPredominantesList.add(item);
                    cubit.onFieldChanged(
                      () => cubit.state.copyWith(
                        objActividadId: actividad?.value,
                        objActividadIdVer: actividad?.name,
                      ),
                    );
                    setState(() {});
                  },
                ),
                const Gap(20),
                DropdownSolicitudNi(
                  codigo: 'ACTIVIDADECONOMICA',
                  title: 'Actividad 2',
                  onChanged: (item) {
                    if (item == null) return;
                    actividadesPredominantesList.removeWhere(
                      (element) => element.value == actividad1?.value,
                    );
                    actividad1 = item;
                    actividadesPredominantesList.add(item);
                    cubit.onFieldChanged(
                      () => cubit.state.copyWith(
                        objActividadId1: actividad1?.value,
                        objActividadId1Ver: actividad1?.name,
                      ),
                    );
                    setState(() {});
                  },
                ),
                const Gap(20),
                DropdownSolicitudNi(
                  codigo: 'ACTIVIDADECONOMICA',
                  title: 'Actividad 3',
                  onChanged: (item) {
                    if (item == null) return;
                    actividadesPredominantesList.removeWhere(
                      (element) => element.value == actividadEconomica2?.value,
                    );
                    actividadEconomica2 = item;
                    actividadesPredominantesList.add(item);
                    cubit.onFieldChanged(
                      () => cubit.state.copyWith(
                        objActividadId2: actividadEconomica2?.value,
                        objActividadId2Ver: actividadEconomica2?.name,
                      ),
                    );
                    setState(() {});
                  },
                ),
                if (actividadesPredominantesList.length > 1) ...[
                  const Gap(20),
                  Container(
                    padding: usaRedisenoSolicitudNi()
                        ? EdgeInsets.zero
                        : const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 5),
                    child: ListaSolicitudNi(
                      validator: (value) =>
                          ClassValidator.validateRequired(value?.value),
                      dropdownColor: Colors.white,
                      isContainIcon: true,
                      title: 'Actividad Predominante',
                      items: {
                        for (var item in actividadesPredominantesList)
                          item.value: item
                      }.values.toList(),
                      onChanged: (item) {
                        if (item == null) return;
                        actividadPredominante = item;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objActividadPredominante:
                                actividadPredominante?.value,
                            objActividadPredominanteVer:
                                actividadPredominante?.name,
                          ),
                        );
                      },
                      toStringItem: (item) {
                        return item.name;
                      },
                      hintText: 'input.select_option'.tr(),
                    ),
                  ),
                ],
                if (actividad?.value == 'AGRI') ...[
                  const Gap(20),
                  DropdownSolicitudNi(
                    validator: (value) =>
                        ClassValidator.validateRequired(value?.value),
                    codigo: 'RUBROACTIVIDAD',
                    title: 'Rubro Actividad',
                    onChanged: (item) {
                      if (item == null) return;
                      rubroActividad = item;
                      rubrosActividadesPredominanteList.add(item);
                      cubit.onFieldChanged(
                        () => cubit.state.copyWith(
                          objRubroActividad: rubroActividad?.value,
                          objRubroActividadVer: rubroActividad?.name,
                        ),
                      );
                      setState(() {});
                    },
                  ),
                ],
                if (actividad1?.value == 'AGRI') ...[
                  const Gap(20),
                  DropdownSolicitudNi(
                    validator: (value) =>
                        ClassValidator.validateRequired(value?.value),
                    codigo: 'RUBROACTIVIDAD',
                    title: 'Rubro Actividad 2',
                    onChanged: (item) {
                      if (item == null) return;
                      rubroActividad2 = item;
                      rubrosActividadesPredominanteList.add(item);
                      cubit.onFieldChanged(
                        () => cubit.state.copyWith(
                          objRubroActividad2: rubroActividad2?.value,
                          objRubroActividad2Ver: rubroActividad2?.name,
                        ),
                      );
                      setState(() {});
                    },
                  ),
                ],
                if (actividadEconomica2?.value == 'AGRI') ...[
                  const Gap(20),
                  DropdownSolicitudNi(
                    validator: (value) =>
                        ClassValidator.validateRequired(value?.value),
                    codigo: 'RUBROACTIVIDAD',
                    title: 'Rubro Actividad 3',
                    onChanged: (item) {
                      if (item == null) return;
                      rubroActividad3 = item;
                      rubrosActividadesPredominanteList.add(item);
                      cubit.onFieldChanged(
                        () => cubit.state.copyWith(
                          objRubroActividad3: rubroActividad3?.value,
                          objRubroActividad3Ver: rubroActividad3?.name,
                        ),
                      );
                      setState(() {});
                    },
                  ),
                ],
                if (rubrosActividadesPredominanteList.length > 1) ...[
                  const Gap(20),
                  Container(
                    padding: usaRedisenoSolicitudNi()
                        ? EdgeInsets.zero
                        : const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 5),
                    child: ListaSolicitudNi(
                      validator: (value) =>
                          ClassValidator.validateRequired(value?.value),
                      dropdownColor: Colors.white,
                      isContainIcon: true,
                      title: 'Rubro actividad Predominante',
                      items: {
                        for (var item in rubrosActividadesPredominanteList)
                          item.value: item
                      }.values.toList(),
                      onChanged: (item) {
                        if (item == null) return;
                        objRubroActividadPredominante = item;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objRubroActividadPredominante:
                                objRubroActividadPredominante?.value,
                            objRubroActividadPredominanteVer:
                                objRubroActividadPredominante?.name,
                          ),
                        );
                        setState(() {});
                      },
                      toStringItem: (item) {
                        return item.name;
                      },
                      hintText: 'input.select_option'.tr(),
                    ),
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
