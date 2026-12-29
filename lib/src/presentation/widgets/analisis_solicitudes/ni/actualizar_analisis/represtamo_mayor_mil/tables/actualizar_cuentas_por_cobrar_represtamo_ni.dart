import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_filas_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_ni_comun.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_represtamo_mayor_mil_ni/actualizar_analisis_represtamo_mayor_mil_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/shared/tabla_filas_actualizar_ni.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';

/// Ventas por cobrar del formulario de actualizar (ver `TablaFilasActualizarNi`).
class ActualizarCuentasPorCobrarReprestamoNi extends StatelessWidget {
  const ActualizarCuentasPorCobrarReprestamoNi({super.key});
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ActualizarAnalisisReprestamoMayorMilNiCubit>();
    return BlocBuilder<ActualizarAnalisisReprestamoMayorMilNiCubit,
        ActualizarAnalisisReprestamoMayorMilNiState>(
      builder: (context, state) =>
          TablaFilasActualizarNi<NombreMontoActualizarNi>(
        titulo: 'Ventas por cobrar',
        textoAgregar: 'Agregar Credito',
        mensajeVacio: 'No hay cuentas por cobrar',
        filas: state.cuentasPorCobrar,
        idDe: (f) => f.id,
        campos: const [
          CampoFilaNi('nombre', 'Cliente', TipoCampoFilaNi.texto),
          CampoFilaNi('monto', 'Monto del crédito', TipoCampoFilaNi.monto),
        ],
        tarjeta: (f) => (
          title: '',
          subtitle: f.nombre,
          description: f.monto.toCurrencyString(),
        ),
        valoresDe: (f) => {'nombre': f.nombre, 'monto': f.monto},
        construir: (v, id) => NombreMontoActualizarNi(
          id: id,
          claveNombre: claveClienteNi,
          nombre: v['nombre'] as String,
          monto: v['monto'] as num,
        ),
        onGuardar: cubit.guardarCuentaPorCobrar,
        onEditar: cubit.editarCuentaPorCobrar,
        onQuitar: cubit.quitarCuentaPorCobrar,
      ),
    );
  }
}
