import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_ni_comun.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_nueva_mayor_mil_ni/actualizar_analisis_nueva_mayor_mil_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/nueva_mayor_mil/actualizar_analisis_mayor_a_mil_compras_a_proveedores_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/nueva_mayor_mil/tables/actualizar_table_comprar_por_semana_ni_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/nueva_mayor_mil/tables/actualizar_table_compras_por_proveedor_o_articulos_ni_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custon_elevated_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/cards/analisis_credit/hn/compras_week_card_per_week_hn.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class ActualizarAnalisisMayorAMilCicloDeComprasNi extends StatefulWidget {
  final int numeroSolicitud;
  const ActualizarAnalisisMayorAMilCicloDeComprasNi({
    super.key,
    required this.pageController,
    required this.numeroSolicitud,
  });

  final PageController pageController;

  @override
  State<ActualizarAnalisisMayorAMilCicloDeComprasNi> createState() =>
      _AnalisisMayorAMilCicloDeComprasState();
}

class _AnalisisMayorAMilCicloDeComprasState
    extends State<ActualizarAnalisisMayorAMilCicloDeComprasNi> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ActualizarAnalisisNuevaMayorMilNiCubit,
        ActualizarAnalisisNuevaMayorMilNiState>(
      builder: (context, state) {
        final totalComprasMensualSemanal =
            buenoNormalMaloNi(state.cicloDeComprasSemanales);
        final totalComprasProveedores = state.comprasProveedorArticulo
            .fold(0.0, (sum, e) => sum + e.totalCompraMensual);
        final comprasMensuales = state.cicloDeComprasSemanales.periodos
            .fold<num>(0, (sum, e) => sum + e.monto)
            .toInt();

        return SingleChildScrollView(
          child: Column(
            children: [
              ComprasWeekCardPerWeekHn(
                semanasBuenas: totalComprasMensualSemanal.bueno.toInt(),
                semanasNormales: totalComprasMensualSemanal.normal.toInt(),
                semanasMalos: totalComprasMensualSemanal.malo.toInt(),
                comprasMensuales: comprasMensuales,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: context
                            .read<ActualizarAnalisisNuevaMayorMilNiCubit>(),
                        child: const ActualizarTableComprarPorSemanaNiWidget(),
                      ),
                    ),
                  );
                },
              ),
              ActualizarAnalisisMayorAMilComprasAProveedoresNi(
                ventasMensuales: totalComprasProveedores.toInt(),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: context
                            .read<ActualizarAnalisisNuevaMayorMilNiCubit>(),
                        child:
                            const ActualizarTableComprasPorProveedorOArticulosNiWidget(),
                      ),
                    ),
                  );
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    CustomElevatedButton(
                      onPressed: () {
                        widget.pageController.nextPage(
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeInOut,
                        );
                      },
                      text: 'Siguiente',
                      color: Colors.green,
                    ),
                    const Gap(10),
                    CustomElevatedButton(
                      onPressed: () {
                        widget.pageController.previousPage(
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeInOut,
                        );
                      },
                      text: 'Anterior',
                      color: Colors.red,
                    ),
                  ],
                ),
              ),
              const Gap(20),
            ],
          ),
        );
      },
    );
  }
}
