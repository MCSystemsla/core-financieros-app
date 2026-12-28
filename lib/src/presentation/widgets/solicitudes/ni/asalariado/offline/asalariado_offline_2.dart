// ignore_for_file: deprecated_member_use

import 'package:core_financiero_app/src/config/helpers/class_validator/class_validator.dart';
import 'package:core_financiero_app/src/config/helpers/formatter/dash_formater.dart';
import 'package:core_financiero_app/src/config/helpers/uppercase_text/uppercase_text_formatter.dart';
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
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/lista_solicitud_ni.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class AsalariadoOffline2 extends StatefulWidget {
  final PageController controller;
  final AsalariadoResponsesLocalDb? asalariadoResponsesLocalDb;
  const AsalariadoOffline2({
    super.key,
    required this.controller,
    this.asalariadoResponsesLocalDb,
  });

  @override
  State<AsalariadoOffline2> createState() => _AsalariadoOffline2State();
}

class _AsalariadoOffline2State extends State<AsalariadoOffline2>
    with AutomaticKeepAliveClientMixin {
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
  String? esFamiliarEmpleado;
  String? nombreFamiliarEmpleado;
  String? cedulaFamiliarEmpleado;

  final formKey = GlobalKey<FormState>();
  @override
  void initState() {
    super.initState();
    final solicitud = widget.asalariadoResponsesLocalDb;
    esFamiliarEmpleado = solicitud?.esFamiliarEmpleado;
    nombreFamiliarEmpleado = solicitud?.nombreFamiliar;
    cedulaFamiliarEmpleado = solicitud?.cedulaFamiliar;
    beneficiarioSeguro = solicitud?.beneficiarioSeguro;
    parentesco = Item(
      name: solicitud?.objParentescoBeneficiarioSeguroIdVer ?? '',
      value: solicitud?.objParentescoBeneficiarioSeguroId,
    );
    cedula = solicitud?.cedulaBeneficiarioSeguro;
    telefono = solicitud?.telefonoBeneficiario;
    esPeps = solicitud?.espeps;
    nombreEntidad = solicitud?.nombreDeEntidadPeps;
    paisPeps = solicitud?.paisPeps;
    periodoPeps = solicitud?.periodoPeps;
    cargoOficialPeps = solicitud?.cargoOficialPeps;
    familiarPeps = solicitud?.tieneFamiliarPeps;

    nombreFamiliarPeps = solicitud?.nombreFamiliarPeps2;
    parentescoFamiliarPeps = solicitud?.parentescoFamiliarPeps2;
    cargoFamiliarPeps = solicitud?.cargoFamiliarPeps2;
    nombreEntidadPeps = solicitud?.nombreEntidadPeps2;
    periodoFamiliarPeps = solicitud?.periodoPeps;
    paisPepsFamiliar = solicitud?.paisPeps2;
    context.read<SolicitudAsalariadoCubit>().onFieldChanged(
          () => context.read<SolicitudAsalariadoCubit>().state.copyWith(
                beneficiarioSeguro: beneficiarioSeguro,
                objParentescoBeneficiarioSeguroId: parentesco?.value,
                objParentescoBeneficiarioSeguroIdVer: parentesco?.name,
                cedulaBeneficiarioSeguro: cedula,
                telefonoBeneficiario: telefono,
                espeps: esPeps,
                nombreDeEntidadPeps: nombreEntidad,
                paisPeps: paisPeps,
                periodoPeps: periodoPeps,
                cargoOficialPeps: cargoOficialPeps,
                tieneFamiliarPeps: familiarPeps,
                nombreFamiliarPeps2: nombreFamiliarPeps,
                parentescoFamiliarPeps2: parentescoFamiliarPeps,
                cargoFamiliarPeps2: cargoFamiliarPeps,
                nombreEntidadPeps2: nombreEntidadPeps,
                periodoPeps2: periodoFamiliarPeps,
                paisPeps2: paisPepsFamiliar,
                esFamiliarEmpleado: esFamiliarEmpleado,
                nombreFamiliar: nombreFamiliarEmpleado,
                cedulaFamiliar: cedulaFamiliarEmpleado,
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
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      initialValue: beneficiarioSeguro,
                      onChange: (value) {
                        beneficiarioSeguro = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            beneficiarioSeguro: beneficiarioSeguro,
                          ),
                        );
                      },
                      title: 'Nombre y Apellido',
                      icon: const Icon(Icons.person),
                    ),
                    const Gap(30),
                    DropdownSolicitudNi(
                      selectedItem: Item(
                        name: parentesco?.name ?? '',
                        value: parentesco?.value,
                      ),
                      validator: (value) =>
                          ClassValidator.validateRequired(parentesco?.value),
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
                      title: 'Parentesco',
                      hintText: 'input.select_option'.tr(),
                    ),
                    const Gap(30),
                    CampoTextoSolicitudNi(
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      initialValue: cedula,
                      onChange: (value) {
                        cedula = value;
                        cubit.onFieldChanged(
                          () => cubit.state.copyWith(
                            cedulaBeneficiarioSeguro: cedula,
                          ),
                        );
                      },
                      title: 'Cedula',
                      icon: const Icon(Icons.badge),
                    ),
                    const Gap(30),
                    CampoTextoSolicitudNi(
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      initialValue: telefono,
                      textInputType: TextInputType.number,
                      inputFormatters: [
                        DashFormatter(),
                        LengthLimitingTextInputFormatter(9),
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
                      hintText: 'Ingresa Telefono',
                      maxLength: 15,
                      title: 'Telefono',
                      icon: const Icon(Icons.phone),
                    ),
                  ],
                ),
                SeccionSolicitudNi(
                  titulo: 'Persona expuesta políticamente',
                  icono: Icons.shield_outlined,
                  color: RedesignColors.indigo,
                  colorFondo: RedesignColors.indigoTint,
                  espacioFinalLegacy: 0,
                  children: [
                    if (!usaRedisenoSolicitudNi()) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Text(
                          'Informacion Adicional',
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
                        key: const ValueKey('esPeps'),
                        initialValue: esPeps,
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                        dropdownColor: Colors.white,
                        isContainIcon: true,
                        title:
                            '¿Has desempeñado un cargo público y/o figura pública de alto nivel en los últimos 10 años?',
                        items: ['input.yes'.tr(), 'input.no'.tr()],
                        onChanged: (item) {
                          esPeps = item;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              espeps: esPeps,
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
                        inputFormatters: [
                          UpperCaseTextFormatter(),
                        ],
                        key: const ValueKey('nombreDeEntidadPeps'),
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                        initialValue: nombreEntidad,
                        onChange: (value) {
                          nombreEntidad = value;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              nombreDeEntidadPeps: nombreEntidad,
                            ),
                          );
                        },
                        title: 'Nombre de la Entidad',
                        icon: const Icon(Icons.account_balance),
                      ),
                      const Gap(30),
                      CatalogoPaisSolicitudNi(
                        selectedItem: ItemNacionalidad(
                          id: 0,
                          valor: paisPeps!,
                          nombre: paisPeps ?? '',
                          relacion: '',
                        ),
                        validator: (value) =>
                            ClassValidator.validateRequired(value?.valor),
                        key: const ValueKey('paisPeps'),
                        hintText: 'input.select_option'.tr(),
                        title: 'Pais',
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
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                        key: const ValueKey('periodoPeps'),
                        initialValue: periodoPeps,
                        onChange: (value) {
                          periodoPeps = value;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              periodoPeps: periodoPeps,
                            ),
                          );
                        },
                        title: 'Periodo',
                        icon: const Icon(Icons.date_range),
                      ),
                      const Gap(30),
                      CampoTextoSolicitudNi(
                        key: const ValueKey('cargoOficialPeps'),
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                        initialValue: cargoOficialPeps,
                        onChange: (value) {
                          cargoOficialPeps = value;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              cargoOficialPeps: cargoOficialPeps,
                            ),
                          );
                        },
                        title: 'Cargo Oficial',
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
                        key: const ValueKey('esfamiliarPeps'),
                        initialValue: familiarPeps,
                        dropdownColor: Colors.white,
                        isContainIcon: true,
                        title:
                            '¿Eres familia de una persona que ha desempeñado un cargo público o figura pública de alto nivel?',
                        items: ['input.yes'.tr(), 'input.no'.tr()],
                        onChanged: (item) {
                          familiarPeps = item;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              tieneFamiliarPeps: familiarPeps,
                            ),
                          );
                          setState(() {});
                        },
                        toStringItem: (item) => item,
                        hintText: 'input.select_option'.tr(),
                      ),
                    ),
                    if (familiarPeps == 'input.yes'.tr()) ...[
                      const Gap(30),
                      CampoTextoSolicitudNi(
                        key: const ValueKey('nombreFamiliarPeps'),
                        validator: (value) =>
                            ClassValidator.validateRequired(value),
                        initialValue: nombreFamiliarPeps,
                        onChange: (value) {
                          nombreFamiliarPeps = value;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              nombreFamiliarPeps2: nombreFamiliarPeps,
                            ),
                          );
                        },
                        title: 'Nombre del Familiar',
                        icon: const Icon(Icons.person),
                      ),
                      const Gap(30),
                      DropdownSolicitudNi(
                        selectedItem: Item(
                          name: parentescoFamiliarPeps ?? '',
                          value: parentescoFamiliarPeps,
                        ),
                        key: const ValueKey('parentescoFamiliarPeps'),
                        validator: (value) => ClassValidator.validateRequired(
                            parentescoFamiliarPeps),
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
                        title: 'Parentesco',
                      ),
                      const Gap(30),
                      CampoTextoSolicitudNi(
                        key: const ValueKey('cargoFamiliarPeps'),
                        validator: (value) =>
                            ClassValidator.validateRequired(cargoFamiliarPeps),
                        initialValue: cargoFamiliarPeps,
                        onChange: (value) {
                          cargoFamiliarPeps = value;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              cargoFamiliarPeps2: cargoFamiliarPeps,
                            ),
                          );
                        },
                        title: 'Cargo del Familiar',
                        icon: const Icon(Icons.work),
                      ),
                      const Gap(30),
                      CampoTextoSolicitudNi(
                        key: const ValueKey('nombreEntidadPeps'),
                        initialValue: nombreEntidadPeps,
                        validator: (value) =>
                            ClassValidator.validateRequired(nombreEntidadPeps),
                        onChange: (value) {
                          nombreEntidadPeps = value;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              nombreEntidadPeps2: nombreEntidadPeps,
                            ),
                          );
                        },
                        title: 'Nombre de la Entidad',
                        icon: const Icon(Icons.account_balance),
                      ),
                      const Gap(30),
                      CampoTextoSolicitudNi(
                        key: const ValueKey('periodoFamiliarPeps'),
                        initialValue: periodoFamiliarPeps,
                        onChange: (value) {
                          periodoFamiliarPeps = value;
                          cubit.onFieldChanged(
                            () => cubit.state.copyWith(
                              periodoPeps2: periodoFamiliarPeps,
                            ),
                          );
                        },
                        title: 'Periodo',
                        icon: const Icon(Icons.date_range),
                      ),
                      const Gap(30),
                      CatalogoPaisSolicitudNi(
                        selectedItem: ItemNacionalidad(
                          id: 0,
                          valor: paisPepsFamiliar ?? '',
                          nombre: paisPepsFamiliar ?? '',
                          relacion: '',
                        ),
                        key: const ValueKey('paisPepsFamiliar'),
                        validator: (value) =>
                            ClassValidator.validateRequired(paisPepsFamiliar),
                        hintText: 'input.select_option'.tr(),
                        codigo: 'PAIS',
                        title: 'País',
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
                      selectedItem: Item(
                        name: esFamiliarEmpleado ?? '',
                        value: esFamiliarEmpleado,
                      ),
                      title: 'Es Familiar de un Empleado?',
                      isRequired: true,
                      validator: (value) =>
                          ClassValidator.validateRequired(value?.value),
                      onChanged: (item) {
                        if (item == null || !mounted) return;
                        setState(() {
                          esFamiliarEmpleado = item.value;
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
                    if (esFamiliarEmpleado == 'input.yes'.tr()) ...[
                      const Gap(20),
                      CampoTextoSolicitudNi(
                        initialValue: nombreFamiliarEmpleado,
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
                        initialValue: cedulaFamiliarEmpleado,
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

  @override
  bool get wantKeepAlive => true;
}
