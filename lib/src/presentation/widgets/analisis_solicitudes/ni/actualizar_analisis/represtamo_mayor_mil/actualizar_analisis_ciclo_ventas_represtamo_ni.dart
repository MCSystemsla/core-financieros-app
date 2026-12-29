import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_ni_comun.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_represtamo_mayor_mil_ni/actualizar_analisis_represtamo_mayor_mil_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/nueva_mayor_mil/actualizar_analisis_mayor_a_mil_nivel_produccion_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/represtamo_mayor_mil/tables/actualizar_ciclo_ventas_diarias_represtamo_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/represtamo_mayor_mil/tables/actualizar_ciclo_ventas_mensuales_represtamo_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/represtamo_mayor_mil/tables/actualizar_nivel_produccion_represtamo_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/pop_up/custom_alert_dialog.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custon_elevated_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/cards/analisis_credit/hn/ventas_card_days_hn.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/cards/analisis_credit/hn/ventas_months_card_hn.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

class ActualizarAnalisisCicloVentasReprestamoNI extends StatefulWidget {
  const ActualizarAnalisisCicloVentasReprestamoNI({
    super.key,
    required this.pageController,
    required this.numeroSolicitud,
  });

  final PageController pageController;
  final int numeroSolicitud;

  @override
  State<ActualizarAnalisisCicloVentasReprestamoNI> createState() =>
      _AnalisisCicloVentasReprestamoHNState();
}

class _AnalisisCicloVentasReprestamoHNState
    extends State<ActualizarAnalisisCicloVentasReprestamoNI> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ActualizarAnalisisReprestamoMayorMilNiCubit,
        ActualizarAnalisisReprestamoMayorMilNiState>(
      builder: (context, state) {
        final cicloVenta = buenoNormalMaloNi(state.cicloVentaMensual);
        final cicloVentaDiario = buenoNormalMaloNi(state.cicloVentaDiaria);
        final totalVentasMensuales = state.cicloVentaMensual.periodos
                .fold<num>(0, (sum, e) => sum + e.monto) /
            12;
        final totalVentasDiarias = state.cicloVentaDiaria.periodos
                .fold<num>(0, (sum, e) => sum + e.monto) *
            4;

        final totalNivelProduccionCalc = state.nivelProduccion
            .fold<double>(0, (sum, e) => sum + e.totalMensualProduccion);
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Gap(20),
              VentasMonthsCardHn(
                mesesBuenos: cicloVenta.bueno.toInt(),
                mesesNormales: cicloVenta.normal.toInt(),
                mesesMalos: cicloVenta.malo.toInt(),
                totalVentasMensuales: totalVentasMensuales.toInt(),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: context.read<
                            ActualizarAnalisisReprestamoMayorMilNiCubit>(),
                        child:
                            const ActualizarCicloVentasMensualesReprestamoNi(),
                      ),
                    ),
                  );
                },
              ),
              VentasCardDaysHn(
                diasBuenos: cicloVentaDiario.bueno.toInt(),
                diasNormales: cicloVentaDiario.normal.toInt(),
                diasMalos: cicloVentaDiario.malo.toInt(),
                totalVentasDiarias: totalVentasDiarias.toInt(),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: context.read<
                            ActualizarAnalisisReprestamoMayorMilNiCubit>(),
                        child: const ActualizarCicloVentasDiariasReprestamoNi(),
                      ),
                    ),
                  );
                },
              ),
              ActualizarAnalisisMayorAMilNivelProduccionNi(
                ventasMensuales: totalNivelProduccionCalc.toInt(),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: context.read<
                            ActualizarAnalisisReprestamoMayorMilNiCubit>(),
                        child: const ActualizarNivelProduccionReprestamoNi(),
                      ),
                    ),
                  );
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: CustomElevatedButton(
                  onPressed: () {
                    final mensualVacias = state.cicloVentaMensual.periodos
                        .every((e) => e.monto == 0);
                    final diariaVacias = state.cicloVentaDiaria.periodos
                        .every((e) => e.monto == 0);

                    if (mensualVacias || diariaVacias) {
                      CustomAlertDialog(
                        context: context,
                        title: 'Los ciclos de ventas son obligatorios.',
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
              const Gap(20),
            ],
          ),
        );
      },
    );
  }
}
