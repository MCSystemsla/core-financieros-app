import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_filas_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_represtamo_mayor_mil_ni/actualizar_analisis_represtamo_mayor_mil_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/shared/tabla_ciclo_actualizar_ni.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Ciclo de compras semanales del formulario de actualizar (ver `TablaCicloActualizarNi`).
class ActualizarComprasPorSemanaReprestamoNi extends StatelessWidget {
  const ActualizarComprasPorSemanaReprestamoNi({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ActualizarAnalisisReprestamoMayorMilNiCubit>();
    return BlocBuilder<ActualizarAnalisisReprestamoMayorMilNiCubit,
        ActualizarAnalisisReprestamoMayorMilNiState>(
      builder: (context, state) => TablaCicloActualizarNi(
        titulo: 'Ciclo de compras semanales',
        tituloMonto: 'Valor de compra',
        ciclo: state.cicloDeComprasSemanales,
        onActualizar: ({
          required String periodo,
          required num monto,
          required String valorizacion,
        }) =>
            cubit.actualizarPeriodo(
          TipoCicloNi.compraSemanal,
          periodo: periodo,
          monto: monto,
          valorizacion: valorizacion,
        ),
      ),
    );
  }
}
