import 'package:core_financiero_app/src/config/local_storage/local_storage.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/domain/repository/prospecciones/ni/prospecciones_repository_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/prospecciones/ni/prospecciones_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/screens/prospecciones/ni/crear_prospecto_ni_screen.dart';
import 'package:core_financiero_app/src/presentation/widgets/prospecciones/ni/prospecto_card.dart';
import 'package:core_financiero_app/src/presentation/widgets/prospecciones/ni/prospecto_detalle_sheet.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/error_state_view.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/loading/loading_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/loading/modern_loading_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/no_data/empty_list_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/screen_header_widget.dart';
import 'package:core_financiero_app/src/utils/extensions/type_action/type_action.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

/// Listado en línea y paginado de prospectos (solo Nicaragua, SPEC 12).
class ProspeccionesNiScreen extends StatelessWidget {
  const ProspeccionesNiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final puedeCrear = LocalStorage()
        .currentActions
        .contains(TypeAction.prospeccionesCrear.codigo);

    return BlocProvider(
      create: (_) =>
          ProspeccionesNiCubit(ProspeccionesRepositoryNiImpl())..cargar(),
      child: Scaffold(
        backgroundColor: RedesignColors.background,
        floatingActionButton: puedeCrear ? const _NuevoProspectoFab() : null,
        body: const SafeArea(
          bottom: false,
          child: _ProspeccionesView(),
        ),
      ),
    );
  }
}

class _ProspeccionesView extends StatefulWidget {
  const _ProspeccionesView();

  @override
  State<_ProspeccionesView> createState() => _ProspeccionesViewState();
}

class _ProspeccionesViewState extends State<_ProspeccionesView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!mounted || !_scrollController.hasClients) return;
    final cubit = context.read<ProspeccionesNiCubit>();
    // Tras un fallo no se reintenta solo: el asesor usa "Reintentar".
    if (cubit.state.loadMoreError) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 400) {
      cubit.cargarMas();
    }
  }

  String? _subtitulo(ProspeccionesNiState state) {
    // Durante un pull-to-refresh se conserva el total ya mostrado.
    final conTotal = state.status == Status.done ||
        (state.status == Status.inProgress && state.prospectos.isNotEmpty);
    if (!conTotal) return null;
    final total = NumberFormat.decimalPattern('en').format(
      state.registrosTotales,
    );
    return state.registrosTotales == 1 ? '1 prospecto' : '$total prospectos';
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProspeccionesNiCubit, ProspeccionesNiState>(
      builder: (context, state) {
        final cubit = context.read<ProspeccionesNiCubit>();
        final hayLista = state.prospectos.isNotEmpty;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ScreenHeaderWidget(
              title: 'Prospecciones',
              subtitle: _subtitulo(state),
              onBack: () => Navigator.pop(context),
            ),
            const Gap(16),
            Expanded(
              child: switch (state.status) {
                Status.error => ErrorStateView(
                    errorMsg: state.errorMsg,
                    btnTitle: 'Reintentar',
                    onPressed: cubit.cargar,
                  ),
                // Pull-to-refresh con lista: la lista se queda mientras carga.
                Status.inProgress when !hayLista => const ModernLoadingWidget(
                    message: 'Cargando prospectos...',
                  ),
                Status.notStarted => const SizedBox.shrink(),
                _ => RefreshIndicator(
                    color: RedesignColors.teal,
                    onRefresh: cubit.cargar,
                    child: hayLista
                        ? _lista(state, cubit)
                        : ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: const [
                              EmptyListWidget(
                                message: 'No hay prospectos registrados',
                              ),
                            ],
                          ),
                  ),
              },
            ),
          ],
        );
      },
    );
  }

  Widget _lista(ProspeccionesNiState state, ProspeccionesNiCubit cubit) {
    final conPie = state.isLoadingMore || state.loadMoreError;

    return ListView.builder(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      // Espacio para que el FAB no tape la última tarjeta.
      padding: const EdgeInsets.only(bottom: 96),
      itemCount: state.prospectos.length + (conPie ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= state.prospectos.length) {
          return state.loadMoreError
              ? _ReintentarPie(onPressed: cubit.cargarMas)
              : const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: LoadingWidget(),
                );
        }
        final prospecto = state.prospectos[index];
        return ProspectoCard(
          key: ValueKey('${prospecto.id}-$index'),
          prospecto: prospecto,
          onTap: () => ProspectoDetalleSheet.show(context, prospecto),
        );
      },
    );
  }
}

/// Abre el formulario de crear prospecto (SPEC 13). Si vuelve `true`, el
/// prospecto se creó y la lista se recarga desde la página 1.
class _NuevoProspectoFab extends StatelessWidget {
  const _NuevoProspectoFab();

  Future<void> _abrir(BuildContext context) async {
    final cubit = context.read<ProspeccionesNiCubit>();
    final creado = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const CrearProspectoNiScreen()),
    );
    if (creado == true && !cubit.isClosed) cubit.cargar();
  }

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () => _abrir(context),
      backgroundColor: RedesignColors.teal,
      foregroundColor: Colors.white,
      icon: const Icon(Icons.person_add_alt_1_rounded),
      label: const Text(
        'Nuevo prospecto',
        style: TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _ReintentarPie extends StatelessWidget {
  final VoidCallback onPressed;

  const _ReintentarPie({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      child: Column(
        children: [
          const Text(
            'No se pudieron cargar más prospectos.',
            style: TextStyle(fontSize: 13, color: RedesignColors.inkMuted),
          ),
          const Gap(8),
          OutlinedButton.icon(
            onPressed: onPressed,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Reintentar'),
            style: OutlinedButton.styleFrom(
              foregroundColor: RedesignColors.teal,
              side: const BorderSide(color: RedesignColors.border),
            ),
          ),
        ],
      ),
    );
  }
}
