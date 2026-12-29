import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_filas_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_represtamo_mayor_mil_ni/actualizar_analisis_represtamo_mayor_mil_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/shared/tabla_filas_actualizar_ni.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';

/// Nivel de Producción del formulario de actualizar (ver `TablaFilasActualizarNi`).
class ActualizarNivelProduccionReprestamoNi extends StatelessWidget {
  const ActualizarNivelProduccionReprestamoNi({super.key});
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ActualizarAnalisisReprestamoMayorMilNiCubit>();
    return BlocBuilder<ActualizarAnalisisReprestamoMayorMilNiCubit,
        ActualizarAnalisisReprestamoMayorMilNiState>(
      builder: (context, state) =>
          TablaFilasActualizarNi<NivelProduccionActualizarNi>(
        titulo: 'Nivel de Producción',
        textoAgregar: 'Agregar Nivel Producción',
        mensajeVacio: 'No hay productos para mostrar',
        filas: state.nivelProduccion,
        idDe: (f) => f.id,
        campos: const [
          CampoFilaNi(
              'articulo', 'Articulo de produccion', TipoCampoFilaNi.texto),
          CampoFilaNi(
              'cantidad', 'Cantidad de productos', TipoCampoFilaNi.monto),
          CampoFilaNi('precio', 'Precio Venta Unidad', TipoCampoFilaNi.monto),
          CampoFilaNi(
            'frecuencia',
            'Frecuenca de Abono a Credito',
            TipoCampoFilaNi.frecuencia,
          ),
        ],
        tarjeta: (f) => (
          title: 'Cantidad: ${f.cantidadProduccion}',
          subtitle: f.articuloProduccion,
          description: f.totalMensualProduccion.toCurrencyString(),
        ),
        valoresDe: (f) => {
          'articulo': f.articuloProduccion,
          'cantidad': f.cantidadProduccion,
          'precio': f.precioVentaUnidad,
          'frecuencia': f.frecuenciaProduccionCodigo,
        },
        construir: (v, id) => NivelProduccionActualizarNi(
          id: id,
          articuloProduccion: v['articulo'] as String,
          cantidadProduccion: v['cantidad'] as num,
          precioVentaUnidad: v['precio'] as num,
          frecuenciaProduccionCodigo: v['frecuencia'] as String,
        ),
        onGuardar: cubit.guardarNivelProduccion,
        onEditar: cubit.editarNivelProduccion,
        onQuitar: cubit.quitarNivelProduccion,
      ),
    );
  }
}
