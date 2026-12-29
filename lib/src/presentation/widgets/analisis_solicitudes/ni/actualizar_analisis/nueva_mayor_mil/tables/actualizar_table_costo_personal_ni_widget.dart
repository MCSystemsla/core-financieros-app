import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_filas_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_nueva_mayor_mil_ni/actualizar_analisis_nueva_mayor_mil_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/shared/tabla_filas_actualizar_ni.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';

/// Costos de personal del formulario de actualizar (ver `TablaFilasActualizarNi`).
class ActualizarTableCostoPersonalNiWidget extends StatelessWidget {
  const ActualizarTableCostoPersonalNiWidget({super.key});
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ActualizarAnalisisNuevaMayorMilNiCubit>();
    return BlocBuilder<ActualizarAnalisisNuevaMayorMilNiCubit,
        ActualizarAnalisisNuevaMayorMilNiState>(
      builder: (context, state) =>
          TablaFilasActualizarNi<CostoPersonalActualizarNi>(
        titulo: 'Costos de personal',
        textoAgregar: 'Agregar Personal',
        mensajeVacio: 'No hay personal para mostrar',
        filas: state.costoDePersonal,
        idDe: (f) => f.id,
        campos: const [
          CampoFilaNi('numero', 'Número de empleado', TipoCampoFilaNi.digitos),
          CampoFilaNi('lugar', 'Lugar de proceso', TipoCampoFilaNi.texto),
          CampoFilaNi(
            'permanente',
            'Permanente',
            TipoCampoFilaNi.interruptor,
            subtitulo: 'El empleado es permanente?',
            excluye: ['temporal'],
          ),
          CampoFilaNi(
            'temporal',
            'Temporal',
            TipoCampoFilaNi.interruptor,
            subtitulo: 'El empleado es temporal?',
            excluye: ['permanente'],
          ),
          CampoFilaNi(
            'formaPago',
            'Forma de pago a empleado',
            TipoCampoFilaNi.textoLibre,
          ),
          CampoFilaNi('salario', 'Salario Mensual', TipoCampoFilaNi.monto),
        ],
        validarFila: (v) => v['permanente'] != true && v['temporal'] != true
            ? 'El tipo de empleado es obligatorio'
            : null,
        tarjeta: (f) => (
          title: 'Numero de empleado: ${f.numeroEmpleado.toCurrencyString()}',
          subtitle: f.lugarProceso,
          description: 'Salario: ${f.salarioMensual.toCurrencyString()}',
        ),
        valoresDe: (f) => {
          'numero': f.numeroEmpleado,
          'lugar': f.lugarProceso,
          'permanente': f.permanente,
          'temporal': f.temporal,
          'formaPago': f.formaDePago,
          'salario': f.salarioMensual,
        },
        construir: (v, id) => CostoPersonalActualizarNi(
          id: id,
          numeroEmpleado: v['numero'] as String,
          lugarProceso: v['lugar'] as String,
          permanente: v['permanente'] as bool,
          temporal: v['temporal'] as bool,
          formaDePago: v['formaPago'] as String,
          salarioMensual: v['salario'] as num,
        ),
        onGuardar: cubit.guardarCostoPersonal,
        onEditar: cubit.editarCostoPersonal,
        onQuitar: cubit.quitarCostoPersonal,
      ),
    );
  }
}
