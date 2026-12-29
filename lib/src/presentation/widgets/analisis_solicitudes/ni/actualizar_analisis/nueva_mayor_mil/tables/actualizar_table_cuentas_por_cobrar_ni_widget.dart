import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_filas_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_nueva_mayor_mil_ni/actualizar_analisis_nueva_mayor_mil_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/shared/tabla_filas_actualizar_ni.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';

/// Cuentas por cobrar del formulario de actualizar (ver `TablaFilasActualizarNi`).
class ActualizarTableCuentasPorCobrarNiWidget extends StatelessWidget {
  const ActualizarTableCuentasPorCobrarNiWidget({super.key});
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ActualizarAnalisisNuevaMayorMilNiCubit>();
    return BlocBuilder<ActualizarAnalisisNuevaMayorMilNiCubit,
        ActualizarAnalisisNuevaMayorMilNiState>(
      builder: (context, state) =>
          TablaFilasActualizarNi<ClienteCreditoActualizarNi>(
        titulo: 'Cuentas por cobrar',
        textoAgregar: 'Agregar Credito',
        mensajeVacio: 'No hay cuentas por cobrar',
        filas: state.cuentasPorCobrar,
        idDe: (f) => f.id,
        campos: const [
          CampoFilaNi('nombre', 'Nombre', TipoCampoFilaNi.texto),
          CampoFilaNi('monto', 'Monto del crédito', TipoCampoFilaNi.monto),
          CampoFilaNi('abono', 'Abono del crédito', TipoCampoFilaNi.monto),
          CampoFilaNi(
            'frecuencia',
            'Frecuenca de Abono a Credito',
            TipoCampoFilaNi.frecuencia,
          ),
        ],
        validarFila: (v) => (v['abono'] as num) > (v['monto'] as num)
            ? 'No puedes abonar más que el monto del crédito'
            : null,
        tarjeta: (f) => (
          title: f.frecuenciaAbonoCodigo,
          subtitle: f.nombre,
          description: f.totalMensualCredito.toCurrencyString(),
        ),
        valoresDe: (f) => {
          'nombre': f.nombre,
          'monto': f.montoCredito,
          'abono': f.abonoCredito,
          'frecuencia': f.frecuenciaAbonoCodigo,
        },
        construir: (v, id) => ClienteCreditoActualizarNi(
          id: id,
          nombre: v['nombre'] as String,
          montoCredito: v['monto'] as num,
          abonoCredito: v['abono'] as num,
          frecuenciaAbonoCodigo: v['frecuencia'] as String,
        ),
        onGuardar: cubit.guardarCuentaPorCobrar,
        onEditar: cubit.editarCuentaPorCobrar,
        onQuitar: cubit.quitarCuentaPorCobrar,
      ),
    );
  }
}
