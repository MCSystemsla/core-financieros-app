import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_ni_comun.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_nueva_mayor_mil_ni/actualizar_analisis_nueva_mayor_mil_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/nueva_mayor_mil/tables/actualizar_table_ventas_card_days_ni_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/nueva_mayor_mil/tables/actualizar_table_ventas_card_months_ni_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custon_elevated_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/cards/analisis_credit/hn/ventas_card_days_hn.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/cards/analisis_credit/hn/ventas_months_card_hn.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class ActualizarAnalisisMayorAMilCicloDeVentasNI extends StatefulWidget {
  const ActualizarAnalisisMayorAMilCicloDeVentasNI({
    super.key,
    required this.pageController,
  });

  final PageController pageController;

  @override
  State<ActualizarAnalisisMayorAMilCicloDeVentasNI> createState() =>
      _AnalisisMayorAMilCicloDeVentasHNState();
}

class _AnalisisMayorAMilCicloDeVentasHNState
    extends State<ActualizarAnalisisMayorAMilCicloDeVentasNI> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ActualizarAnalisisNuevaMayorMilNiCubit,
        ActualizarAnalisisNuevaMayorMilNiState>(
      builder: (context, state) {
        final cicloMeses = buenoNormalMaloNi(state.cicloVentaMensual);
        final cicloDiarios = buenoNormalMaloNi(state.cicloVentaDiaria);
        final totalVentasMensuales = state.cicloVentaMensual.periodos
                .fold<num>(0, (sum, e) => sum + e.monto) /
            12;
        final totalVentasDiarias = state.cicloVentaDiaria.periodos
                .fold<num>(0, (sum, e) => sum + e.monto) *
            4;

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Gap(20),
              VentasMonthsCardHn(
                mesesBuenos: cicloMeses.bueno.toInt(),
                mesesNormales: cicloMeses.normal.toInt(),
                mesesMalos: cicloMeses.malo.toInt(),
                totalVentasMensuales: totalVentasMensuales.toInt(),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: context
                            .read<ActualizarAnalisisNuevaMayorMilNiCubit>(),
                        child: const ActualizarTableVentasCardMonthsNiWidget(),
                      ),
                    ),
                  );
                },
              ),
              VentasCardDaysHn(
                diasBuenos: cicloDiarios.bueno.toInt(),
                diasNormales: cicloDiarios.normal.toInt(),
                diasMalos: cicloDiarios.malo.toInt(),
                totalVentasDiarias: totalVentasDiarias.toInt(),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: context
                            .read<ActualizarAnalisisNuevaMayorMilNiCubit>(),
                        child: const ActualizarTableVentasCardDaysNiWidget(),
                      ),
                    ),
                  );
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: CustomElevatedButton(
                  onPressed: () {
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
