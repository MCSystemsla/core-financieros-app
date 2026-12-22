// ignore_for_file: deprecated_member_use
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/config/helpers/catalogo/actividad_economica_prellenada.dart';
import 'package:core_financiero_app/src/config/helpers/class_validator/class_validator.dart';
import 'package:core_financiero_app/src/config/helpers/uppercase_text/uppercase_text_formatter.dart';
import 'package:core_financiero_app/src/config/theme/app_colors.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/hn/solicitudes/asalariado/local_db/solicitudes_hn_box_service.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/hn/user_by_document/ahorro_cliente_hn.dart';
import 'package:core_financiero_app/src/presentation/bloc/internet_connection/internet_connection_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/solicitudes/hn/cubit/solicitud_nueva_menor_hn_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/forms/outline_textfield_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/pop_up/custom_alert_dialog.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custom_outline_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custon_elevated_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/search/sheet_search_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/hn/nueva_menor/sending_form_widget.dart';
import 'package:core_financiero_app/src/utils/extensions/lang/lang_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

class NuevaMenorForm8 extends StatefulWidget {
  final PageController controller;

  /// Datos de ahorros del autocompletado V2; `null` si la cédula no vino
  /// de ahorros.
  final AhorroClienteHn? ahorro;
  const NuevaMenorForm8({
    super.key,
    required this.controller,
    this.ahorro,
  });

  @override
  State<NuevaMenorForm8> createState() => _NuevaMenorForm8State();
}

class _NuevaMenorForm8State extends State<NuevaMenorForm8>
    with AutomaticKeepAliveClientMixin {
  final formKey = GlobalKey<FormState>();
  String? actividadEconomica1;
  String? actividadEconomica2;
  String? actividadEconomica3;
  bool isApnfd = false;
  bool isApnfd2 = false;
  bool isApnfd3 = false;

  /// Actividades CNBS 1, 2 y 3 desde el negocio de ahorros (autocompletado V2).
  late final List<ActividadEconomicaPrellenada> actividades;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<SolicitudNuevaMenorHnCubit>();
    final negocio = widget.ahorro?.personaNatural?.personaNaturalNegocio;
    actividades = resolverActividadesEconomicasPrellenadas(
      codigos: [
        negocio?.actividadEconomica1,
        negocio?.actividadEconomica2,
        negocio?.actividadEconomica3,
      ],
      descripciones: [
        negocio?.actividadEconomicaDescripcion1,
        negocio?.actividadEconomicaDescripcion2,
        negocio?.actividadEconomicaDescripcion3,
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
    // Igual que el onChanged de cada dropdown: el código muestra la
    // descripción y `esAPNFD` muestra la pregunta APNFD.
    actividadEconomica1 = a1?.valor;
    isApnfd = a1?.esAPNFD ?? false;
    actividadEconomica2 = a2?.valor;
    isApnfd2 = a2?.esAPNFD ?? false;
    actividadEconomica3 = a3?.nombre;
    isApnfd3 = a3?.esAPNFD ?? false;
    cubit.onFieldChanged(
      () => cubit.state.copyWith(
        actividadEconomicaCnbs1Codigo: a1?.valor,
        actividadEconomicaCnbs1CodigoNombre: a1?.nombre,
        actividaEconomicaDescipcion1: actividades[0].descripcion,
        actividadEconomicaCnbs2Codigo: a2?.valor,
        actividadEconomicaCnbs2CodigoNombre: a2?.nombre,
        actividaEconomicaDescipcion2: actividades[1].descripcion,
        actividadEconomicaCnbs3Codigo: a3?.valor,
        actividaEconomicaDescipcion3: actividades[2].descripcion,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final internetConnectionCubit =
        context.read<InternetConnectionCubit>().state.connectionStatus;
    super.build(context);
    final cubit = context.read<SolicitudNuevaMenorHnCubit>();
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Form(
        key: formKey,
        child: Column(
          children: [
            Column(
              children: [
                CatalogoActividadesCNBSDropdown(
                  selectedItem: actividades[0].actividad,
                  isRequired: true,
                  enabled: true,
                  validator: (value) =>
                      ClassValidator.validateRequired(value?.valor),
                  hintText: 'selecciona actividad económica',
                  onChanged: (item) {
                    if (item == null || !mounted) return;
                    setState(() {
                      actividadEconomica1 = item.valor;
                      isApnfd = item.esAPNFD;
                    });
                    cubit.onFieldChanged(
                      () => cubit.state.copyWith(
                        actividadEconomicaCnbs1Codigo: item.valor,
                        actividadEconomicaCnbs1CodigoNombre: item.nombre,
                      ),
                    );
                  },
                  title: 'Actividad Económica CNBS',
                ),
                if (actividadEconomica1 != null) ...[
                  const Gap(30),
                  OutlineTextfieldWidget(
                    initialValue: actividades[0].descripcion,
                    isRequired: true,
                    inputFormatters: [
                      UpperCaseTextFormatter(),
                    ],
                    validator: (value) =>
                        ClassValidator.validateRequired(value),
                    hintText: 'ingresa descripcion actividad económica',
                    icon: Icon(Icons.description,
                        color: AppColors.getPrimaryColor()),
                    textInputType: TextInputType.text,
                    textCapitalization: TextCapitalization.sentences,
                    title: 'Descripción de la Actividad Económica',
                    onChange: (value) {
                      cubit.onFieldChanged(
                        () => cubit.state.copyWith(
                          actividaEconomicaDescipcion1: value,
                        ),
                      );
                    },
                  ),
                ],
                const Gap(30),
                CatalogoActividadesCNBSDropdown(
                  selectedItem: actividades[1].actividad,
                  onChanged: (item) {
                    if (item == null || !mounted) return;
                    setState(() {
                      actividadEconomica2 = item.valor;
                      isApnfd2 = item.esAPNFD;
                    });
                    cubit.onFieldChanged(
                      () => cubit.state.copyWith(
                        actividadEconomicaCnbs2Codigo: item.valor,
                        actividadEconomicaCnbs2CodigoNombre: item.nombre,
                      ),
                    );
                  },
                  hintText: 'selecciona actividad económica',
                  title: 'Actividad Económica CNBS 2',
                  isRequired: true,
                  enabled: true,
                ),
                if (actividadEconomica2 != null) ...[
                  const Gap(30),
                  OutlineTextfieldWidget(
                    initialValue: actividades[1].descripcion,
                    isRequired: true,
                    inputFormatters: [
                      UpperCaseTextFormatter(),
                    ],
                    validator: (value) =>
                        ClassValidator.validateRequired(value),
                    hintText: 'ingresa descripcion actividad económica',
                    icon: Icon(Icons.description_outlined,
                        color: AppColors.getPrimaryColor()),
                    textInputType: TextInputType.text,
                    textCapitalization: TextCapitalization.sentences,
                    title: 'Descripción de la Actividad Económica',
                    onChange: (value) {
                      cubit.onFieldChanged(
                        () => cubit.state.copyWith(
                          actividaEconomicaDescipcion2: value,
                        ),
                      );
                    },
                  ),
                ],
                const Gap(30),
                CatalogoActividadesCNBSDropdown(
                  selectedItem: actividades[2].actividad,
                  hintText: 'selecciona actividad económica',
                  onChanged: (item) {
                    if (item == null || !mounted) return;
                    setState(() {
                      actividadEconomica3 = item.nombre;
                      isApnfd3 = item.esAPNFD;
                    });
                    cubit.onFieldChanged(
                      () => cubit.state.copyWith(
                        actividadEconomicaCnbs3Codigo: item.valor,
                      ),
                    );
                  },
                  title: 'Actividad Económica CNBS 3',
                  isRequired: true,
                  enabled: true,
                ),
                if (actividadEconomica3 != null) ...[
                  const Gap(30),
                  OutlineTextfieldWidget(
                    initialValue: actividades[2].descripcion,
                    isRequired: true,
                    inputFormatters: [
                      UpperCaseTextFormatter(),
                    ],
                    validator: (value) =>
                        ClassValidator.validateRequired(value),
                    hintText: 'ingresa descripcion actividad económica',
                    icon: Icon(Icons.description_outlined,
                        color: AppColors.getPrimaryColor()),
                    textInputType: TextInputType.text,
                    textCapitalization: TextCapitalization.sentences,
                    title: 'Descripción de la Actividad Económica',
                    onChange: (value) {
                      cubit.onFieldChanged(
                        () => cubit.state.copyWith(
                          actividaEconomicaDescipcion3: value,
                        ),
                      );
                    },
                  ),
                ],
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
            ),
            const Gap(30),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              width: double.infinity,
              child: CustomElevatedButton(
                text: 'Enviar Solicitud',
                color: AppColors.greenLatern.withOpacity(0.4),
                onPressed: () {
                  if (!formKey.currentState!.validate()) return;

                  cubit.onFieldChanged(
                    () => cubit.state.copyWith(
                      isDone: true,
                    ),
                  );
                  if (internetConnectionCubit ==
                      ConnectionStatus.disconnected) {
                    cubit.onFieldChanged(
                      () => cubit.state.copyWith(
                        isOffline: true,
                        errorMsg:
                            'No tienes conexión a internet, La solicitud se a guardado de manera local',
                        isDone: true,
                      ),
                    );
                    CustomAlertDialog(
                      context: context,
                      title:
                          'No tienes conexión a internet, La solicitud se a guardado de manera local',
                      onDone: () => context.pushReplacement('/solicitudes'),
                    ).showDialog(context, dialogType: DialogType.infoReverse);
                    return;
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (ctx) => BlocProvider.value(
                        value: context.read<SolicitudNuevaMenorHnCubit>(),
                        child: const SendingFormWidgetHN(),
                      ),
                    ),
                  );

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
  }

  @override
  bool get wantKeepAlive => true;
}
