import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_nueva_mayor_mil_ni/actualizar_analisis_nueva_mayor_mil_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/shared/tabla_inventario_actualizar_ni.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Inventario del formulario de actualizar (ver `TablaInventarioActualizarNi`).
class ActualizarTableInventarioNiWidget extends StatelessWidget {
  final int numeroSolicitud;
  const ActualizarTableInventarioNiWidget({
    super.key,
    required this.numeroSolicitud,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ActualizarAnalisisNuevaMayorMilNiCubit>();
    return BlocBuilder<ActualizarAnalisisNuevaMayorMilNiCubit,
        ActualizarAnalisisNuevaMayorMilNiState>(
      builder: (context, state) => TablaInventarioActualizarNi(
        filas: state.inventario,
        onGuardar: cubit.guardarInventario,
        onEditar: cubit.editarInventario,
        onQuitar: cubit.quitarInventario,
      ),
    );
  }
}
