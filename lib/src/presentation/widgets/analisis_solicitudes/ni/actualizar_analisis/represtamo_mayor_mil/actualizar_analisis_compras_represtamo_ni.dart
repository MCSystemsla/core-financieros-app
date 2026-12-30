import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_ni_comun.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_represtamo_mayor_mil_ni/actualizar_analisis_represtamo_mayor_mil_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/nueva_mayor_mil/actualizar_analisis_mayor_a_mil_compras_a_proveedores_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/represtamo_mayor_mil/tables/actualizar_compras_por_proveedor_represtamo_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/represtamo_mayor_mil/tables/actualizar_compras_por_semana_represtamo_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/pop_up/custom_alert_dialog.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custon_elevated_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/cards/analisis_credit/hn/compras_week_card_per_week_hn.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class ActualizarAnalisisComprasReprestamoNI extends StatefulWidget {
  final int numeroSolicitud;
  const ActualizarAnalisisComprasReprestamoNI({
    super.key,
    required this.pageController,
    required this.numeroSolicitud,
  });

  final PageController pageController;

  @override
  State<ActualizarAnalisisComprasReprestamoNI> createState() =>
      _AnalisisComprasReprestamoHNState();
}

class _AnalisisComprasReprestamoHNState
    extends State<ActualizarAnalisisComprasReprestamoNI> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ActualizarAnalisisReprestamoMayorMilNiCubit,
        ActualizarAnalisisReprestamoMayorMilNiState>(
      builder: (context, state) {
        final comprasPorSemana =
            buenoNormalMaloNi(state.cicloDeComprasSemanales);

        final comprasMensuales = state.cicloDeComprasSemanales.periodos
            .fold<num>(0, (sum, e) => sum + e.monto)
            .toInt();

        final totalComprasProveedores = state.comprasProveedorArticulo
            .fold(0.0, (sum, e) => sum + e.totalCompraMensual);
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Gap(20),
              ActualizarAnalisisMayorAMilComprasAProveedoresNi(
                ventasMensuales: totalComprasProveedores.toInt(),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: context.read<
                            ActualizarAnalisisReprestamoMayorMilNiCubit>(),
                        child:
                            const ActualizarComprasPorProveedorReprestamoNi(),
                      ),
                    ),
                  );
                },
              ),
              ComprasWeekCardPerWeekHn(
                semanasBuenas: comprasPorSemana.bueno.toInt(),
                semanasNormales: comprasPorSemana.normal.toInt(),
                semanasMalos: comprasPorSemana.malo.toInt(),
                comprasMensuales: comprasMensuales,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: context.read<
                            ActualizarAnalisisReprestamoMayorMilNiCubit>(),
                        child: const ActualizarComprasPorSemanaReprestamoNi(),
                      ),
                    ),
                  );
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: CustomElevatedButton(
                  onPressed: () {
                    final semanasVacias = state.cicloDeComprasSemanales.periodos
                        .every((e) => e.monto == 0);
                    if (semanasVacias) {
                      CustomAlertDialog(
                        context: context,
                        title: 'Las compras por semana son requeridas',
                        onDone: () => context.pop(),
                      ).showDialog(context);
                      return;
                    }

                    widget.pageController.nextPage(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeInOut,
                    );
                  },
                  text: 'Siguiente',
                  color: Colors.green,
                ),
              ),
              const Gap(10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: CustomElevatedButton(
                  onPressed: () {
                    widget.pageController.previousPage(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeInOut,
                    );
                  },
                  text: 'Anterior',
                  color: Colors.red,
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
