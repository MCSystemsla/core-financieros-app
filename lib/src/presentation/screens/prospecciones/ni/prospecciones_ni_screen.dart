import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/domain/repository/prospecciones/ni/prospecciones_repository_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/prospecciones/ni/prospecciones_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/prospecciones/ni/prospecto_card.dart';
import 'package:core_financiero_app/src/presentation/widgets/prospecciones/ni/prospecto_detalle_sheet.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/error/on_error_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/no_data/empty_list_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/screen_header_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

/// Listado en línea y paginado de prospectos (solo Nicaragua, SPEC 12).
class ProspeccionesNiScreen extends StatelessWidget {
  const ProspeccionesNiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ProspeccionesNiCubit(ProspeccionesRepositoryNiImpl())..cargar(),
      child: const Scaffold(
        backgroundColor: RedesignColors.background,
        body: SafeArea(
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
                Status.error => OnErrorWidget(
                    errorMsg: state.errorMsg,
                    btnTitle: 'Reintentar',
                    onPressed: cubit.cargar,
                  ),
                // Pull-to-refresh con lista: la lista se queda mientras carga.
                Status.inProgress when !hayLista => const Align(
                    alignment: Alignment.topCenter,
                    child: LinearProgressIndicator(
                      color: RedesignColors.teal,
                      backgroundColor: RedesignColors.tealTint,
                    ),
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
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: state.prospectos.length + (conPie ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= state.prospectos.length) {
          return state.loadMoreError
              ? _ReintentarPie(onPressed: cubit.cargarMas)
              : const _CargandoPie();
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

class _CargandoPie extends StatelessWidget {
  const _CargandoPie();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 20),
      child: Center(
        child: SizedBox(
          height: 26,
          width: 26,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: RedesignColors.teal,
          ),
        ),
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
