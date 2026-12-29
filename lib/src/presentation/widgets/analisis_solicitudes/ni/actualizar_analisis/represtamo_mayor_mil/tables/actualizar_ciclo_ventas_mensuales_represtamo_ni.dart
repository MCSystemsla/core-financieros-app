import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_filas_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_represtamo_mayor_mil_ni/actualizar_analisis_represtamo_mayor_mil_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/shared/tabla_ciclo_actualizar_ni.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Ciclo de ventas mensuales del formulario de actualizar (ver `TablaCicloActualizarNi`).
class ActualizarCicloVentasMensualesReprestamoNi extends StatelessWidget {
  const ActualizarCicloVentasMensualesReprestamoNi({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ActualizarAnalisisReprestamoMayorMilNiCubit>();
    return BlocBuilder<ActualizarAnalisisReprestamoMayorMilNiCubit,
        ActualizarAnalisisReprestamoMayorMilNiState>(
      builder: (context, state) => TablaCicloActualizarNi(
        titulo: 'Ciclo de ventas mensuales',
        tituloMonto: 'Venta',
        ciclo: state.cicloVentaMensual,
        onActualizar: ({
          required String periodo,
          required num monto,
          required String valorizacion,
        }) =>
            cubit.actualizarPeriodo(
          TipoCicloNi.ventaMensual,
          periodo: periodo,
          monto: monto,
          valorizacion: valorizacion,
        ),
      ),
    );
  }
}
