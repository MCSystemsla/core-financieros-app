import 'package:core_financiero_app/src/domain/repository/analisis/ni/analisis_forms_repository_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/get_analisis_data_ni/get_analisis_data_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/screens/cartera/analisis_solicitudes/ni/actualizar_analisis/actualizar_analisis_ni_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_represtamo_mayor_mil_ni/actualizar_analisis_represtamo_mayor_mil_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/represtamo_mayor_mil/actualizar_analisis_ciclo_ventas_represtamo_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/represtamo_mayor_mil/actualizar_analisis_compras_represtamo_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/represtamo_mayor_mil/actualizar_analisis_balances_general_represtamo_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/represtamo_mayor_mil/actualizar_analisis_estado_resultado_represtamo_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/represtamo_mayor_mil/actualizar_analisis_constancia_permisos_represtamo_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/represtamo_mayor_mil/actualizar_analisis_creditos_permisos_represtamo_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/represtamo_mayor_mil/actualizar_analisis_referencias_represtamo_ni.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_represtamo_mayor_mil_data_ni.dart';

/// Actualizar análisis NI represtamo mayor a mil. Mismos pasos y orden que
/// `AnalisisReprestamoNiForm`.
class ActualizarAnalisisReprestamoMayorMilNiScreen extends StatelessWidget {
  final SolicitudActualizarNi solicitud;

  const ActualizarAnalisisReprestamoMayorMilNiScreen({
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
          create: (_) => GetAnalisisReprestamoMayorMilDataNiCubit(repository)
            ..cargar(
              numeroSolicitud: numeroSolicitud,
              tipoSolicitud: solicitud.tipoSolicitud,
            ),
        ),
        BlocProvider(
          create: (_) =>
              ActualizarAnalisisReprestamoMayorMilNiCubit(repository),
        ),
      ],
      child: ActualizarAnalisisNiShell<GetAnalisisReprestamoMayorMilDataNiCubit,
          AnalisisReprestamoMayorMilDataNi>(
        titulo: 'Actualizar Analisis Represtamo',
        solicitud: solicitud,
        alCargar: (context, data) => context
            .read<ActualizarAnalisisReprestamoMayorMilNiCubit>()
            .cargarDatosIniciales(data, numeroSolicitud: numeroSolicitud),
        pasos: (pageController) => [
          ActualizarAnalisisCicloVentasReprestamoNI(
            pageController: pageController,
            numeroSolicitud: numeroSolicitud,
          ),
          ActualizarAnalisisComprasReprestamoNI(
            pageController: pageController,
            numeroSolicitud: numeroSolicitud,
          ),
          ActualizarAnalisisBalanceGeneralReprestamoNI(
            pageController: pageController,
            numeroSolicitud: numeroSolicitud,
          ),
          ActualizarAnalisisEstadoResultadoReprestamoNI(
            pageController: pageController,
          ),
          ActualizarAnalisisConstanciaPermisosReprestamoNI(
            pageController: pageController,
          ),
          ActualizarAnalisisCreditosPermisosReprestamoNI(
            pageController: pageController,
          ),
          ActualizarAnalisisReferenciasReprestamoNI(
            pageController: pageController,
          ),
        ],
      ),
    );
  }
}
