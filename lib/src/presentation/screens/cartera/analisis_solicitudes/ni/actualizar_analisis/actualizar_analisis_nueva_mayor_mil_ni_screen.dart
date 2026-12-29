import 'package:core_financiero_app/src/domain/repository/analisis/ni/analisis_forms_repository_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/get_analisis_data_ni/get_analisis_data_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/screens/cartera/analisis_solicitudes/ni/actualizar_analisis/actualizar_analisis_ni_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_nueva_mayor_mil_ni/actualizar_analisis_nueva_mayor_mil_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/nueva_mayor_mil/actualizar_analisis_mayor_a_mil_ciclo_de_ventas_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/nueva_mayor_mil/actualizar_analisis_mayor_a_mil_cuentas_por_cobrar_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/nueva_mayor_mil/actualizar_analisis_mayor_a_mil_ciclo_de_compras_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/nueva_mayor_mil/actualizar_analisis_mayor_a_mil_consumo_familiar_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/nueva_mayor_mil/actualizar_analisis_mayor_a_mil_constancias_licencias_permisos_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/nueva_mayor_mil/actualizar_analisis_mayor_a_mil_creditos_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/nueva_mayor_mil/actualizar_analisis_mayor_a_mil_referencias_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/nueva_mayor_mil/actualizar_analisis_nueva_mayor_a_mil_balance_general_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/nueva_mayor_mil/actualizar_analisis_mayor_a_mil_estado_resultado_ni.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_nueva_mayor_mil_data_ni.dart';

/// Actualizar análisis NI nueva mayor a mil. Mismos pasos y orden que
/// `AnalisisSolicitudNuevaMayorAMilNi`.
class ActualizarAnalisisNuevaMayorMilNiScreen extends StatelessWidget {
  final SolicitudActualizarNi solicitud;

  const ActualizarAnalisisNuevaMayorMilNiScreen({
    super.key,
    required this.solicitud,
  });

  @override
  Widget build(BuildContext context) {
    final repository = AnalisisFormsRepositoryNiImpl();
    final numeroSolicitud = solicitud.numeroSolicitud;
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => GetAnalisisNuevaMayorMilDataNiCubit(repository)
            ..cargar(
              numeroSolicitud: numeroSolicitud,
              tipoSolicitud: solicitud.tipoSolicitud,
            ),
        ),
        BlocProvider(
          create: (_) => ActualizarAnalisisNuevaMayorMilNiCubit(repository),
        ),
      ],
      child: ActualizarAnalisisNiShell<GetAnalisisNuevaMayorMilDataNiCubit,
          AnalisisNuevaMayorMilDataNi>(
        titulo: 'Actualizar Analisis Solicitud Nueva',
        solicitud: solicitud,
        alCargar: (context, data) => context
            .read<ActualizarAnalisisNuevaMayorMilNiCubit>()
            .cargarDatosIniciales(data, numeroSolicitud: numeroSolicitud),
        pasos: (pageController) => [
          ActualizarAnalisisMayorAMilCicloDeVentasNI(
            pageController: pageController,
          ),
          ActualizarAnalisisMayorAMilCuentasPorCobrarNI(
            pageController: pageController,
            numeroSolicitud: numeroSolicitud,
          ),
          ActualizarAnalisisMayorAMilCicloDeComprasNi(
            pageController: pageController,
            numeroSolicitud: numeroSolicitud,
          ),
          ActualizarAnalisisMayorAMilConsumoFamiliaresNi(
            pageController: pageController,
            numeroSolicitud: numeroSolicitud,
          ),
          ActualizarAnalisisMayorAMilConstanciasLicenciasPermisosNI(
            pageController: pageController,
          ),
          ActualizarAnalisisMayorAMilCreditosNI(
            pageController: pageController,
            numeroSolicitud: numeroSolicitud,
          ),
          ActualizarAnalisisMayorAMilReferenciasNI(
            pageController: pageController,
          ),
          ActualizarAnalisisMayorAMilBalanceGeneralNI(
            pageController: pageController,
            numeroSolicitud: numeroSolicitud,
          ),
          ActualizarAnalisisMayorAMilEstadoResultadoNI(
            pageController: pageController,
            numeroSolicitud: numeroSolicitud,
          ),
        ],
      ),
    );
  }
}
