import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_filas_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_nueva_mayor_mil_ni/actualizar_analisis_nueva_mayor_mil_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/shared/tabla_filas_actualizar_ni.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';

/// Compras por proveedor o articulo del formulario de actualizar (ver `TablaFilasActualizarNi`).
class ActualizarTableComprasPorProveedorOArticulosNiWidget
    extends StatelessWidget {
  const ActualizarTableComprasPorProveedorOArticulosNiWidget({super.key});
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ActualizarAnalisisNuevaMayorMilNiCubit>();
    return BlocBuilder<ActualizarAnalisisNuevaMayorMilNiCubit,
        ActualizarAnalisisNuevaMayorMilNiState>(
      builder: (context, state) =>
          TablaFilasActualizarNi<CompraProveedorActualizarNi>(
        titulo: 'Compras por proveedor o articulo',
        textoAgregar: 'Agregar Compra',
        mensajeVacio: 'No hay compras para mostrar',
        filas: state.comprasProveedorArticulo,
        idDe: (f) => f.id,
        campos: const [
          CampoFilaNi(
              'proveedor', 'Proveedor de articulo', TipoCampoFilaNi.texto),
          CampoFilaNi(
            'frecuenciaContado',
            'Frecuencia de contado',
            TipoCampoFilaNi.frecuencia,
          ),
          CampoFilaNi(
              'montoContado', 'Monto de contado', TipoCampoFilaNi.monto),
          CampoFilaNi(
            'frecuenciaCredito',
            'Frecuencia de Credito',
            TipoCampoFilaNi.frecuencia,
          ),
          CampoFilaNi(
              'montoCredito', 'Monto de crédito', TipoCampoFilaNi.monto),
        ],
        tarjeta: (f) => (
          title:
              'Monto Compra crédito: ${f.montoCompraCredito.toCurrencyString()}',
          subtitle: f.proveedorArticulo,
          description:
              'Total compra mensual: ${f.totalCompraMensual.toCurrencyString()}',
        ),
        valoresDe: (f) => {
          'proveedor': f.proveedorArticulo,
          'frecuenciaContado': f.frecuenciaCompraContadoCodigo,
          'montoContado': f.montoCompraContado,
          'frecuenciaCredito': f.frecuenciaCompraCreditoCodigo,
          'montoCredito': f.montoCompraCredito,
        },
        construir: (v, id) => CompraProveedorActualizarNi(
          id: id,
          proveedorArticulo: v['proveedor'] as String,
          frecuenciaCompraContadoCodigo: v['frecuenciaContado'] as String,
          montoCompraContado: v['montoContado'] as num,
          frecuenciaCompraCreditoCodigo: v['frecuenciaCredito'] as String,
          montoCompraCredito: v['montoCredito'] as num,
        ),
        onGuardar: cubit.guardarCompraProveedor,
        onEditar: cubit.editarCompraProveedor,
        onQuitar: cubit.quitarCompraProveedor,
      ),
    );
  }
}
