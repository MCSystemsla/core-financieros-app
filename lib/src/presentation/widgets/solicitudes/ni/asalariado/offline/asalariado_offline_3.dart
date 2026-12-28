// ignore_for_file: deprecated_member_use

import 'package:core_financiero_app/src/config/helpers/class_validator/class_validator.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/responses/asalariado_responses_local_db.dart';
import 'package:core_financiero_app/src/presentation/bloc/solicitudes/solicitud_asalariado/solicitud_asalariado_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/catalogo/catalogo_valor_nacionalidad.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:core_financiero_app/src/utils/extensions/lang/lang_extension.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/campo_texto_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/dropdown_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/catalogo_pais_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/seccion_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/navegacion_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/rediseno_solicitud_ni.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class AsalariadoOffline3 extends StatefulWidget {
  final PageController controller;
  final AsalariadoResponsesLocalDb? asalariadoResponsesLocalDb;

  const AsalariadoOffline3({
    super.key,
    required this.controller,
    this.asalariadoResponsesLocalDb,
  });

  @override
  State<AsalariadoOffline3> createState() => _AsalariadoOffline3State();
}

class _AsalariadoOffline3State extends State<AsalariadoOffline3>
    with AutomaticKeepAliveClientMixin {
  Item? paisCasa;

  Item? depCasa;

  Item? munCasa;

  Item? condicionCasa;

  String? nombreDuenoCasa;

  String? pagoAlquiler;

  String? anosResidir;

  String? direccionDomicilio;

  String? barrio;

  Item? sector;

  final formKey = GlobalKey<FormState>();
  @override
  void initState() {
    super.initState();
    final solicitud = widget.asalariadoResponsesLocalDb;
    paisCasa = Item(
      name: solicitud?.objPaisCasaIdVer ?? '',
      value: solicitud?.objPaisCasaId,
    );
    depCasa = Item(
      name: solicitud?.objDepartamentoCasaIdVer ?? '',
      value: solicitud?.objDepartamentoCasaId,
    );
    munCasa = Item(
      name: solicitud?.objMunicipioCasaIdVer ?? '',
      value: solicitud?.objMunicipioCasaId,
    );
    condicionCasa = Item(
      name: solicitud?.objCondicionCasaIdVer ?? '',
      value: solicitud?.objCondicionCasaId,
    );
    nombreDuenoCasa = solicitud?.duenoVivienda;
    pagoAlquiler = solicitud?.pagoAlquiler.toString();
    anosResidir = solicitud?.anosResidirCasa.toString();
    direccionDomicilio = solicitud?.direccionCasa;
    barrio = solicitud?.barrioCasa;
    sector = Item(
      name: solicitud?.objSectorIdVer ?? '',
      value: solicitud?.objSectorId,
    );
    context.read<SolicitudAsalariadoCubit>().onFieldChanged(
          () => context.read<SolicitudAsalariadoCubit>().state.copyWith(
                objMunicipioCasaId: paisCasa?.value,
                objMunicipioCasaIdVer: paisCasa?.name,
                objDepartamentoCasaId: depCasa?.value,
                objDepartamentoCasaIdVer: depCasa?.name,
                objPaisCasaId: paisCasa?.value,
                objPaisCasaIdVer: paisCasa?.name,
                objCondicionCasaId: condicionCasa?.value,
                objCondicionCasaIdVer: condicionCasa?.name,
                anosResidirCasa: int.tryParse(anosResidir ?? '0'),
                duenoVivienda: nombreDuenoCasa,
                pagoAlquiler: int.tryParse(pagoAlquiler ?? '0'),
                direccionCasa: direccionDomicilio,
                barrioCasa: barrio,
                objSectorId: sector?.value,
                objSectorIdVer: sector?.name,
              ),
        );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocBuilder<SolicitudAsalariadoCubit, SolicitudAsalariadoState>(
      builder: (context, state) {
        final cubit = context.read<SolicitudAsalariadoCubit>();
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
                  espacioFinalLegacy: 30,
                  children: [
                    CatalogoPaisSolicitudNi(
                      selectedItem: ItemNacionalidad(
                        id: 0,
                        valor: paisCasa?.value,
                        nombre: paisCasa?.name ?? '',
                        relacion: '',
                      ),
                      validator: (value) =>
                          ClassValidator.validateRequired(paisCasa?.value),
                      codigo: 'PAIS',
                      title: 'País',
                      onChanged: (item) {
                        paisCasa =
                            Item(name: item?.nombre ?? '', value: item?.valor);

                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objPaisCasaId: paisCasa?.value,
                            objPaisCasaIdVer: paisCasa?.name,
                          ),
                        );
                        setState(() {});
                      },
                      hintText: 'input.select_option'.tr(),
                    ),
                    const Gap(30),
                    CatalogoPaisSolicitudNi(
                      selectedItem: ItemNacionalidad(
                        id: 0,
                        valor: depCasa?.value,
                        nombre: depCasa?.name ?? '',
                        relacion: '',
                      ),
                      validator: (value) =>
                          ClassValidator.validateRequired(depCasa?.value),
                      codigo: 'DEP',
                      title: 'Departamento',
                      hintText: 'input.select_option'.tr(),
                      onChanged: (item) {
                        depCasa = Item(
                          name: item?.nombre ?? '',
                          value: item?.valor,
                        );
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objDepartamentoCasaId: depCasa?.value,
                            objDepartamentoCasaIdVer: depCasa?.name,
                          ),
                        );

                        setState(() {});
                      },
                    ),
                    const Gap(30),
                    CatalogoPaisSolicitudNi(
                      selectedItem: ItemNacionalidad(
                        id: 0,
                        valor: munCasa?.value,
                        nombre: munCasa?.name ?? '',
                        relacion: '',
                      ),
                      validator: (value) =>
                          ClassValidator.validateRequired(munCasa?.value),
                      codigo: 'MUN',
                      title: 'Municipio',
                      hintText: 'input.select_option'.tr(),
                      onChanged: (item) {
                        munCasa = Item(
                          name: item?.nombre ?? '',
                          value: item?.valor,
                        );
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objMunicipioCasaId: munCasa?.value,
                            objMunicipioCasaIdVer: munCasa?.name,
                          ),
                        );
                        setState(() {});
                      },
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
                      selectedItem: Item(
                        name: condicionCasa?.name ?? '',
                        value: condicionCasa?.value,
                      ),
                      validator: (value) =>
                          ClassValidator.validateRequired(condicionCasa?.value),
                      hintText: 'input.select_option'.tr(),
                      codigo: 'TIPOVIVIENDA',
                      title: 'Condicion Casa',
                      onChanged: (item) {
                        condicionCasa = Item(
                          name: item?.name ?? '',
                          value: item?.value,
                        );
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objCondicionCasaId: condicionCasa?.value,
                            objCondicionCasaIdVer: condicionCasa?.name,
                          ),
                        );
                        setState(() {});
                      },
                    ),
                    if (condicionCasa?.value != 'ALQ') ...[
                      const Gap(30),
                      CampoTextoSolicitudNi(
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                        initialValue: nombreDuenoCasa,
                        onChange: (value) {
                          nombreDuenoCasa = value;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              duenoVivienda: nombreDuenoCasa,
                            ),
                          );
                        },
                        title: 'Nombre dueno de casa',
                        icon: const Icon(Icons.person),
                      ),
                      const Gap(30),
                      CampoTextoSolicitudNi(
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                        initialValue: anosResidir,
                        textInputType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(2),
                        ],
                        onChange: (value) {
                          anosResidir = value;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              anosResidirCasa: int.tryParse(anosResidir ?? '0'),
                            ),
                          );
                        },
                        title: 'Años de residir',
                        icon: const Icon(Icons.house),
                      ),
                    ],
                    if (condicionCasa?.value == 'ALQ') ...[
                      const Gap(30),
                      CampoTextoSolicitudNi(
                        initialValue: pagoAlquiler,
                        onChange: (value) {
                          pagoAlquiler = value;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              pagoAlquiler: int.tryParse(pagoAlquiler ?? '0'),
                            ),
                          );
                        },
                        title: 'Pago de alquiler',
                        icon: const Icon(Icons.money),
                      ),
                    ],
                    const Gap(30),
                    CampoTextoSolicitudNi(
                      initialValue: direccionDomicilio,
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      onChange: (value) {
                        direccionDomicilio = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            direccionCasa: direccionDomicilio,
                          ),
                        );
                      },
                      title: 'Direccion Domicilio',
                      icon: const Icon(Icons.house),
                    ),
                    const Gap(30),
                    CampoTextoSolicitudNi(
                      initialValue: barrio,
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      onChange: (value) {
                        barrio = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            barrioCasa: barrio,
                          ),
                        );
                      },
                      title: 'Barrio',
                      icon: const Icon(Icons.house),
                    ),
                    const Gap(30),
                    DropdownSolicitudNi(
                      selectedItem: Item(
                        name: sector?.name ?? '',
                        value: sector?.value,
                      ),
                      validator: (value) =>
                          ClassValidator.validateRequired(sector?.value),
                      hintText: 'input.select_option'.tr(),
                      codigo: 'SECTORECONOMICO',
                      title: 'Sector',
                      onChanged: (item) {
                        sector = item;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            objSectorId: sector?.value,
                            objSectorIdVer: sector?.name,
                          ),
                        );

                        setState(() {});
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
