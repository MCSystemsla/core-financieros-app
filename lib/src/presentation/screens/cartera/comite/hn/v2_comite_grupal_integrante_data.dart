import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/domain/repository/comite/hn/comite_repository_hn.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/comite/hn/comite_grupal_integrante_data_form.dart';
import 'package:core_financiero_app/src/presentation/widgets/comite/hn/grupal/comite_grupal_integrante_chips.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/error/on_error_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/loading/modern_loading_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/screen_header_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import '../../../../bloc/comite/comite_solicitud/comite_solicitud_cubit.dart';
import '../../../../bloc/comite/comite_solicitudes_grupales/comite_solicitudes_grupales_cubit.dart';
import '../../../../bloc/comite/fuentes_financiamientos/fuentes_financiamientos_cubit.dart';
import '../../../../bloc/comite/tipos_credito/tipos_credito_cubit.dart';
import '../../../../bloc/comite/v2_comite_calculo_datos_grupal/v2_comite_calculo_datos_grupal_cubit.dart';
import '../../../../bloc/comite/v2_comite_solicitudes_grupales/v2_comite_solicitudes_grupales_cubit.dart';

class V2ComiteGrupalIntegranteData extends StatefulWidget {
  final int numeroSolicitud;
  final String tipoSolicitud;
  final String nombreCliente;
  final int actaId;
  const V2ComiteGrupalIntegranteData({
    super.key,
    required this.numeroSolicitud,
    required this.tipoSolicitud,
    required this.nombreCliente,
    required this.actaId,
  });

  @override
  State<V2ComiteGrupalIntegranteData> createState() =>
      _V2ComiteGrupalIntegranteDataState();
}

class _V2ComiteGrupalIntegranteDataState
    extends State<V2ComiteGrupalIntegranteData> {
  int? currentNumeroSolicitud;
  String? currentTipoSolicitud;
  String? currentNombreCliente;

  @override
  void initState() {
    super.initState();
    currentNumeroSolicitud = widget.numeroSolicitud;
    currentTipoSolicitud = widget.tipoSolicitud;
    currentNombreCliente = widget.nombreCliente;
  }

  @override
  Widget build(BuildContext context) {
    final repository = ComiteRepositoryHNImpl();
    final listaVerificados =
        context.watch<V2ComiteSolicitudesGrupalesCubit>().state.groupMembers;

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (ctx) => ComiteSolicitudCubit(
            repository,
          )..getComiteSolicitud(
              numeroSolicitud: currentNumeroSolicitud ?? 0,
              tipoSolicitud: currentTipoSolicitud ?? '',
            ),
        ),
        BlocProvider(
          create: (ctx) => V2ComiteCalculoDatosGrupalCubit(
            repository,
          ),
        ),
        BlocProvider(
          create: (ctx) => FuentesFinanciamientosCubit(
            repository,
          )..getFuentesFinanciamientos(),
        ),
        BlocProvider(
          create: (ctx) => TiposCreditoCubit(
            repository,
          )..getTiposCredito(),
        ),
      ],
      child: Scaffold(
        backgroundColor: RedesignColors.background,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              ScreenHeaderWidget(
                title: currentNombreCliente ?? 'Verificar integrante',
                subtitle: 'Solicitud ${currentNumeroSolicitud ?? ''}',
                onBack: () => Navigator.of(context).maybePop(),
              ),
              const Gap(16),
              BlocBuilder<ComiteSolicitudesGrupalesCubit,
                  ComiteSolicitudesGrupalesState>(
                builder: (context, state) {
                  // Mientras se calcula, los chips quedan bloqueados para que
                  // el resultado no caiga en el formulario de otro integrante.
                  final calculando = context.select(
                    (V2ComiteCalculoDatosGrupalCubit c) =>
                        c.state.status == Status.inProgress,
                  );
                  return ComiteGrupalIntegranteChips(
                    enabled: state.status != Status.inProgress && !calculando,
                    seleccionado: currentNumeroSolicitud,
                    integrantes: [
                      for (final item in state.data)
                        ComiteGrupalIntegranteChip(
                          numeroSolicitud: int.parse(item.numero),
                          nombre: item.nombre,
                          verificado: listaVerificados.any(
                            (v) => v.numeroSolicitud == int.parse(item.numero),
                          ),
                        ),
                    ],
                    onSelected: (chip) {
                      if (chip.numeroSolicitud == currentNumeroSolicitud) {
                        return;
                      }
                      final item = state.data.firstWhere(
                        (d) => int.parse(d.numero) == chip.numeroSolicitud,
                      );
                      context.read<ComiteSolicitudCubit>().getComiteSolicitud(
                            numeroSolicitud: chip.numeroSolicitud,
                            tipoSolicitud: item.tipoSolicitud,
                          );
                      setState(() {
                        currentNumeroSolicitud = chip.numeroSolicitud;
                        currentTipoSolicitud = item.tipoSolicitud;
                        currentNombreCliente = item.nombre;
                      });
                    },
                  );
                },
              ),
              const Gap(16),
              Expanded(
                child: BlocBuilder<ComiteSolicitudCubit, ComiteSolicitudState>(
                  builder: (context, state) {
                    return switch (state.status) {
                      Status.inProgress => const ModernLoadingWidget(
                          message: 'Cargando datos de integrante...',
                        ),
                      Status.error => OnErrorWidget(
                          errorMsg: state.errorMsg,
                          btnTitle: 'Reintentar',
                          onPressed: () {
                            context
                                .read<ComiteSolicitudCubit>()
                                .getComiteSolicitud(
                                  numeroSolicitud: currentNumeroSolicitud ?? 0,
                                  tipoSolicitud: currentTipoSolicitud ?? '',
                                );
                          },
                        ),
                      Status.done => SingleChildScrollView(
                          child: IntegranteDataForm(
                            data: state.data,
                            tipoSolicitud: currentTipoSolicitud ?? '',
                            numeroSolicitud: currentNumeroSolicitud ?? 0,
                            actaId: widget.actaId,
                          ),
                        ),
                      _ => const SizedBox.shrink(),
                    };
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
