import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/hn/solicitudes/grupales/grupo_activo_response.dart';
import 'package:core_financiero_app/src/domain/repository/comite/hn/comite_repository_hn.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:core_financiero_app/src/presentation/screens/cartera/comite/hn/comite_grupal_aprobacion_screen.dart';
import 'package:core_financiero_app/src/presentation/screens/cartera/comite/hn/v2_comite_grupal_integrante_data.dart';
import 'package:core_financiero_app/src/presentation/widgets/comite/hn/comite_grupal_edit_shared_data.dart';
import 'package:core_financiero_app/src/presentation/widgets/comite/hn/grupal/comite_grupal_integrante_card.dart';
import 'package:core_financiero_app/src/presentation/widgets/comite/hn/grupal/comite_grupal_resumen_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/comite/hn/modal/confirmar_salir_comite_grupal_dialog.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custon_elevated_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/error/on_error_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/loading/modern_loading_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/no_data/empty_list_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/screen_header_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import '../../../../bloc/comite/comite_calculo_datos/comite_calculo_datos_cubit.dart';
import '../../../../bloc/comite/comite_solicitudes_grupales/comite_solicitudes_grupales_cubit.dart';
import '../../../../bloc/comite/fuentes_financiamientos/fuentes_financiamientos_cubit.dart';
import '../../../../bloc/comite/tipos_credito/tipos_credito_cubit.dart';
import '../../../../bloc/comite/v2_comite_configuration_grupal/v2_comite_configuration_grupal_cubit.dart';
import '../../../../bloc/comite/v2_comite_solicitudes_grupales/v2_comite_solicitudes_grupales_cubit.dart';

class V2ComiteGrupalScreenHn extends StatelessWidget {
  final GrupoActivoData grupoActivoData;

  const V2ComiteGrupalScreenHn({
    super.key,
    required this.grupoActivoData,
  });

  @override
  Widget build(BuildContext context) {
    final repository = ComiteRepositoryHNImpl();
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (ctx) => ComiteSolicitudesGrupalesCubit(repository)
            ..getSolicitudesGrupalesOnComite(
              grupoId: grupoActivoData.id,
            ),
        ),
        BlocProvider(
          create: (ctx) => ComiteCalculoDatosCubit(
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
        BlocProvider(
          create: (ctx) => V2ComiteSolicitudesGrupalesCubit(
            repository,
          ),
        ),
        BlocProvider(
          create: (ctx) => V2ComiteConfigurationGrupalCubit(
            repository,
          ),
        ),
      ],
      child: BlocConsumer<ComiteSolicitudesGrupalesCubit,
          ComiteSolicitudesGrupalesState>(
        listener: (context, state) {
          if (state.status == Status.done && state.data.isNotEmpty) {
            context
                .read<V2ComiteConfigurationGrupalCubit>()
                .getConfigurationGrupal(
                  cicloGrupoId: state.data.first.cicloGrupoId,
                );
          }
        },
        builder: (context, state) {
          return _ConfirmarSalirComite(
            child: Scaffold(
              backgroundColor: RedesignColors.background,
              // Barra fija: progreso de verificados y botón de aprobar.
              bottomNavigationBar: _ApprovedActasGrupal(
                grupoID: grupoActivoData.id,
                nombreGrupo: grupoActivoData.nombreCompleto,
              ),
              body: SafeArea(
                bottom: false,
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: ScreenHeaderWidget(
                        title: 'Comité grupal',
                        subtitle: grupoActivoData.nombreCompleto,
                        // Pasa por el PopScope de _ConfirmarSalirComite.
                        onBack: () => Navigator.of(context).maybePop(),
                      ),
                    ),
                    const SliverToBoxAdapter(child: Gap(20)),
                    SliverToBoxAdapter(
                      child: ComiteGrupalResumenWidget(
                        grupoActivoData: grupoActivoData,
                      ),
                    ),
                    const SliverToBoxAdapter(child: Gap(20)),
                    const SliverToBoxAdapter(
                      child: ComiteGrupalEditSharedData(),
                    ),
                    const SliverToBoxAdapter(child: Gap(10)),
                    ComiteGrupalUsersOnGrupalWidget(
                      grupoActivoData: grupoActivoData,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Con verificados sin aprobar, el back del header y el del sistema piden
/// confirmación. `Navigator.pop` directo (cierre tras aprobar) no pasa por
/// aquí.
class _ConfirmarSalirComite extends StatefulWidget {
  final Widget child;
  const _ConfirmarSalirComite({required this.child});

  @override
  State<_ConfirmarSalirComite> createState() => _ConfirmarSalirComiteState();
}

class _ConfirmarSalirComiteState extends State<_ConfirmarSalirComite> {
  bool _confirmando = false;

  Future<void> _intentarSalir(int verificados) async {
    if (_confirmando) return;
    _confirmando = true;
    final salir = await confirmarSalirComiteGrupal(
      context,
      verificados: verificados,
    );
    _confirmando = false;
    if (salir == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final verificados = context.select(
      (V2ComiteSolicitudesGrupalesCubit c) => c.state.totalVerificados,
    );
    return PopScope(
      canPop: verificados == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _intentarSalir(verificados);
      },
      child: widget.child,
    );
  }
}

class _ApprovedActasGrupal extends StatelessWidget {
  final int grupoID;
  final String nombreGrupo;
  const _ApprovedActasGrupal({
    required this.grupoID,
    required this.nombreGrupo,
  });

  /// Abre `ComiteGrupalAprobacionScreen`, que aprueba al abrirse. Si vuelve
  /// `true` ("Listo"), se limpian los verificados y se cierra el comité, de
  /// vuelta a las opciones del grupo: así no se puede aprobar dos veces.
  Future<void> _aprobar(BuildContext context) async {
    final navigator = Navigator.of(context);
    final cubit = context.read<V2ComiteSolicitudesGrupalesCubit>();
    final aprobado = await ComiteGrupalAprobacionScreen.open(
      context,
      cubit: cubit,
      grupoID: grupoID,
      nombreGrupo: nombreGrupo,
    );
    if (aprobado != true) return;
    cubit.limpiarVerificados();
    if (navigator.mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<V2ComiteSolicitudesGrupalesCubit,
        V2ComiteSolicitudesGrupalesState>(
      builder: (context, state) {
        final totalActas = context.select(
          (ComiteSolicitudesGrupalesCubit c) => c.state.data.length,
        );
        if (totalActas == 0) {
          return const SizedBox.shrink();
        }
        final todos = state.todosVerificados(totalActas);
        final enviando = state.status == Status.inProgress;
        final verificados = state.totalVerificados.clamp(0, totalActas);
        return Container(
          padding: EdgeInsets.fromLTRB(
            20,
            14,
            20,
            14 + MediaQuery.of(context).padding.bottom,
          ),
          decoration: const BoxDecoration(
            color: RedesignColors.surface,
            border: Border(top: BorderSide(color: RedesignColors.border)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '$verificados de $totalActas verificados',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: RedesignColors.ink,
                      ),
                    ),
                  ),
                  if (!todos)
                    const Text(
                      'Verifica a todos para aprobar',
                      style: TextStyle(
                        fontSize: 12,
                        color: RedesignColors.inkMuted,
                      ),
                    ),
                ],
              ),
              const Gap(8),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: verificados / totalActas,
                  minHeight: 6,
                  color: RedesignColors.green,
                  backgroundColor: RedesignColors.border,
                ),
              ),
              const Gap(12),
              CustomElevatedButton(
                icon: const Icon(
                  Icons.check_circle_outline,
                  color: RedesignColors.surface,
                ),
                color: RedesignColors.green,
                // Solo se aprueba con todos los integrantes verificados.
                enabled: todos && !enviando,
                text:
                    enviando ? 'Aprobando actas...' : 'Aprobar actas de grupo',
                onPressed: () => _aprobar(context),
              ),
            ],
          ),
        );
      },
    );
  }
}

class ComiteGrupalUsersOnGrupalWidget extends StatelessWidget {
  final GrupoActivoData grupoActivoData;

  const ComiteGrupalUsersOnGrupalWidget({
    super.key,
    required this.grupoActivoData,
  });

  @override
  Widget build(BuildContext context) {
    final listaVerificados =
        context.watch<V2ComiteSolicitudesGrupalesCubit>().state.groupMembers;
    return BlocBuilder<ComiteSolicitudesGrupalesCubit,
        ComiteSolicitudesGrupalesState>(
      builder: (context, state) {
        return switch (state.status) {
          Status.inProgress => const SliverFillRemaining(
              child: Center(
                child: ModernLoadingWidget(
                  message: 'Cargando actas de integrantes...',
                ),
              ),
            ),
          Status.error => SliverFillRemaining(
              child: OnErrorWidget(
                errorMsg: state.errorMsg,
                onPressed: () {
                  context
                      .read<ComiteSolicitudesGrupalesCubit>()
                      .getSolicitudesGrupalesOnComite(
                        grupoId: grupoActivoData.id,
                      );
                },
              ),
            ),
          Status.done when state.data.isEmpty => const SliverFillRemaining(
              child: EmptyListWidget(
                message: 'No hay actas de integrantes',
              ),
            ),
          Status.done => SliverPadding(
              padding: EdgeInsets.fromLTRB(
                16,
                0,
                16,
                MediaQuery.of(context).padding.bottom + 10,
              ),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index == 0) {
                      return _TituloIntegrantes(
                        verificados: listaVerificados.length,
                        total: state.data.length,
                      );
                    }
                    final item = state.data[index - 1];
                    final bool estaVerificado = listaVerificados.any(
                      (v) => v.numeroSolicitud == int.parse(item.numero),
                    );
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: ComiteGrupalIntegranteCard(
                        verificado: estaVerificado,
                        nombre: item.nombre,
                        numeroSolicitud: item.numero,
                        monto: item.monto,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (ctx) => MultiBlocProvider(
                                providers: [
                                  BlocProvider.value(
                                    value: context.read<
                                        V2ComiteSolicitudesGrupalesCubit>(),
                                  ),
                                  BlocProvider.value(
                                    value: context.read<
                                        V2ComiteConfigurationGrupalCubit>(),
                                  ),
                                  BlocProvider.value(
                                    value: context
                                        .read<ComiteSolicitudesGrupalesCubit>(),
                                  ),
                                ],
                                child: V2ComiteGrupalIntegranteData(
                                  key: ValueKey(item.id),
                                  numeroSolicitud: int.parse(item.numero),
                                  tipoSolicitud: item.tipoSolicitud,
                                  nombreCliente: item.nombre,
                                  actaId: item.id,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                  // +1 por el título "Integrantes (X de N verificados)".
                  childCount: state.data.length + 1,
                ),
              ),
            ),
          _ => const SliverToBoxAdapter(child: SizedBox.shrink()),
        };
      },
    );
  }
}

class _TituloIntegrantes extends StatelessWidget {
  final int verificados;
  final int total;

  const _TituloIntegrantes({required this.verificados, required this.total});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 12),
      child: Text(
        'Integrantes ($verificados de $total verificados)',
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
          color: RedesignColors.ink,
        ),
      ),
    );
  }
}
