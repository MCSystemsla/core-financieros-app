import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_filas_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_ni_comun.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_represtamo_mayor_mil_ni/actualizar_analisis_represtamo_mayor_mil_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/shared/tabla_filas_actualizar_ni.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';

/// Activos fijos del formulario de actualizar (ver `TablaFilasActualizarNi`).
class ActualizarAnalisisFijosReprestamoNi extends StatelessWidget {
  final int numeroSolicitud;
  const ActualizarAnalisisFijosReprestamoNi(
      {super.key, required this.numeroSolicitud});
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ActualizarAnalisisReprestamoMayorMilNiCubit>();
    return BlocBuilder<ActualizarAnalisisReprestamoMayorMilNiCubit,
        ActualizarAnalisisReprestamoMayorMilNiState>(
      builder: (context, state) =>
          TablaFilasActualizarNi<NombreMontoActualizarNi>(
        titulo: 'Activos fijos',
        textoAgregar: 'Agregar Activo',
        mensajeVacio: 'No hay activos para mostrar',
        filas: state.activos,
        idDe: (f) => f.id,
        campos: const [
          CampoFilaNi('nombre', 'Nombre de activo', TipoCampoFilaNi.texto),
          CampoFilaNi('monto', 'Monto de activo', TipoCampoFilaNi.monto),
        ],
        tarjeta: (f) => (
          title: '',
          subtitle: f.nombre,
          description: 'Monto: ${f.monto.toCurrencyString()}',
        ),
        valoresDe: (f) => {'nombre': f.nombre, 'monto': f.monto},
        construir: (v, id) => NombreMontoActualizarNi(
          id: id,
          claveNombre: claveActivosNi,
          nombre: v['nombre'] as String,
          monto: v['monto'] as num,
        ),
        onGuardar: cubit.guardarActivo,
        onEditar: cubit.editarActivo,
        onQuitar: cubit.quitarActivo,
      ),
    );
  }
}
