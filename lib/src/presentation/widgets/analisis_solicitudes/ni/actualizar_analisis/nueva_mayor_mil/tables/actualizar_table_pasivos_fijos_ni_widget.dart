import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_filas_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_ni_comun.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_nueva_mayor_mil_ni/actualizar_analisis_nueva_mayor_mil_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/shared/tabla_filas_actualizar_ni.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';

/// Pasivos del formulario de actualizar (ver `TablaFilasActualizarNi`).
class ActualizarTablePasivosFijosNiWidget extends StatelessWidget {
  const ActualizarTablePasivosFijosNiWidget({super.key});
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ActualizarAnalisisNuevaMayorMilNiCubit>();
    return BlocBuilder<ActualizarAnalisisNuevaMayorMilNiCubit,
        ActualizarAnalisisNuevaMayorMilNiState>(
      builder: (context, state) =>
          TablaFilasActualizarNi<NombreMontoActualizarNi>(
        titulo: 'Pasivos',
        textoAgregar: 'Agregar Pasivo',
        mensajeVacio: 'No hay pasivos para mostrar',
        filas: state.pasivos,
        idDe: (f) => f.id,
        campos: const [
          CampoFilaNi('nombre', 'Nombre', TipoCampoFilaNi.texto),
          CampoFilaNi('monto', 'Monto', TipoCampoFilaNi.monto),
        ],
        tarjeta: (f) => (
          title: '',
          subtitle: f.nombre,
          description: 'Monto: ${f.monto.toCurrencyString()}',
        ),
        valoresDe: (f) => {'nombre': f.nombre, 'monto': f.monto},
        construir: (v, id) => NombreMontoActualizarNi(
          id: id,
          claveNombre: clavePasivosNi,
          nombre: v['nombre'] as String,
          monto: v['monto'] as num,
        ),
        onGuardar: cubit.guardarPasivo,
        onEditar: cubit.editarPasivo,
        onQuitar: cubit.quitarPasivo,
      ),
    );
  }
}
