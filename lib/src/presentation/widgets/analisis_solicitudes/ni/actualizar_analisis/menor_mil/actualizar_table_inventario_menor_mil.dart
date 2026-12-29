import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_menor_mil_ni/actualizar_analisis_menor_mil_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/shared/tabla_inventario_actualizar_ni.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Inventario del formulario de actualizar (ver `TablaInventarioActualizarNi`).
class ActualizarTableInventarioMenorMilNi extends StatelessWidget {
  final int numeroSolicitud;
  const ActualizarTableInventarioMenorMilNi({
    super.key,
    required this.numeroSolicitud,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ActualizarAnalisisMenorMilNiCubit>();
    return BlocBuilder<ActualizarAnalisisMenorMilNiCubit,
        ActualizarAnalisisMenorMilNiState>(
      builder: (context, state) => TablaInventarioActualizarNi(
        filas: state.inventarioTb,
        onGuardar: cubit.guardarInventario,
        onEditar: cubit.editarInventario,
        onQuitar: cubit.quitarInventario,
      ),
    );
  }
}
