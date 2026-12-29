import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_filas_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_nueva_mayor_mil_ni/actualizar_analisis_nueva_mayor_mil_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/shared/tabla_filas_actualizar_ni.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';

/// Ingresos familiares fuera del negocio del formulario de actualizar (ver `TablaFilasActualizarNi`).
class ActualizarTableIngresosFamiliaresFueraNegocioNiWidget
    extends StatelessWidget {
  const ActualizarTableIngresosFamiliaresFueraNegocioNiWidget({super.key});
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ActualizarAnalisisNuevaMayorMilNiCubit>();
    return BlocBuilder<ActualizarAnalisisNuevaMayorMilNiCubit,
        ActualizarAnalisisNuevaMayorMilNiState>(
      builder: (context, state) =>
          TablaFilasActualizarNi<IngresoFamiliarActualizarNi>(
        titulo: 'Ingresos familiares fuera del negocio',
        textoAgregar: 'Agregar Ingreso',
        mensajeVacio: 'No hay personal para mostrar',
        filas: state.ingresosFamiliaresFueraNegocio,
        idDe: (f) => f.id,
        campos: const [
          CampoFilaNi(
            'fuente',
            'Ingreso familiar fuera del negocio',
            TipoCampoFilaNi.texto,
          ),
          CampoFilaNi('monto', 'Monto ingreso', TipoCampoFilaNi.monto),
        ],
        tarjeta: (f) => (
          title: '',
          subtitle: f.fuente,
          description: 'Ingresos ${f.monto.toCurrencyString()}',
        ),
        valoresDe: (f) => {'fuente': f.fuente, 'monto': f.monto},
        construir: (v, id) => IngresoFamiliarActualizarNi(
          id: id,
          fuente: v['fuente'] as String,
          monto: v['monto'] as num,
        ),
        onGuardar: cubit.guardarIngresoFamiliar,
        onEditar: cubit.editarIngresoFamiliar,
        onQuitar: cubit.quitarIngresoFamiliar,
      ),
    );
  }
}
