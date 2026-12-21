import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/hn/solicitudes/grupales/grupo_activo_response.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/comite/comite_solicitudes_grupales/comite_solicitudes_grupales_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/info_row_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/section_block_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';

/// Bloque "Grupo" del comité grupal HN (SPEC 17): nombre, integrantes y
/// monto total del grupo, sobre una tarjeta `RedesignColors.surface`.
class ComiteGrupalResumenWidget extends StatelessWidget {
  final GrupoActivoData grupoActivoData;

  const ComiteGrupalResumenWidget({
    super.key,
    required this.grupoActivoData,
  });

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ComiteSolicitudesGrupalesCubit>().state;
    final cargado = state.status == Status.done;

    return ComiteGrupalSurfaceCard(
      child: SectionBlockWidget(
        label: 'GRUPO',
        children: [
          InfoRowWidget(
            icon: Icons.groups_2_outlined,
            color: RedesignColors.teal,
            background: RedesignColors.tealTint,
            label: 'Grupo',
            value: grupoActivoData.nombreCompleto,
          ),
          InfoRowWidget(
            icon: Icons.people_outline,
            color: RedesignColors.indigo,
            background: RedesignColors.indigoTint,
            label: 'Integrantes',
            value: cargado ? '${state.data.length}' : _pendiente(state),
          ),
          InfoRowWidget(
            icon: Icons.payments_outlined,
            color: RedesignColors.green,
            background: RedesignColors.greenTint,
            label: 'Monto total',
            value: cargado
                ? 'L ${state.montoTotalGrupo.toCurrencyString()}'
                : _pendiente(state),
          ),
        ],
      ),
    );
  }

  /// Mientras cargan las actas se ve "Cargando…"; con error, el valor queda
  /// vacío ("Sin información") y el error se muestra en la lista.
  String _pendiente(ComiteSolicitudesGrupalesState state) =>
      state.status == Status.error ? '' : 'Cargando…';
}

/// Tarjeta blanca con borde de los bloques de la pantalla del grupo.
class ComiteGrupalSurfaceCard extends StatelessWidget {
  final Widget child;

  const ComiteGrupalSurfaceCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.only(top: 18),
      decoration: BoxDecoration(
        color: RedesignColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: RedesignColors.border),
      ),
      child: child,
    );
  }
}
