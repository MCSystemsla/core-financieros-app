import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_filas_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_nueva_mayor_mil_ni/actualizar_analisis_nueva_mayor_mil_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/shared/tabla_ciclo_actualizar_ni.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Ciclo de ventas diarios del formulario de actualizar (ver `TablaCicloActualizarNi`).
class ActualizarTableVentasCardDaysNiWidget extends StatelessWidget {
  const ActualizarTableVentasCardDaysNiWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ActualizarAnalisisNuevaMayorMilNiCubit>();
    return BlocBuilder<ActualizarAnalisisNuevaMayorMilNiCubit,
        ActualizarAnalisisNuevaMayorMilNiState>(
      builder: (context, state) => TablaCicloActualizarNi(
        titulo: 'Ciclo de ventas diarios',
        tituloMonto: 'Venta',
        ciclo: state.cicloVentaDiaria,
        onActualizar: ({
          required String periodo,
          required num monto,
          required String valorizacion,
        }) =>
            cubit.actualizarPeriodo(
          TipoCicloNi.ventaDiaria,
          periodo: periodo,
          monto: monto,
          valorizacion: valorizacion,
        ),
      ),
    );
  }
}
