import 'package:core_financiero_app/src/domain/repository/analisis/ni/analisis_forms_repository_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/get_analisis_data_ni/get_analisis_data_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/screens/cartera/analisis_solicitudes/ni/actualizar_analisis/actualizar_analisis_ni_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_asalariado_ni/actualizar_analisis_asalariado_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/asalariado/actualizar_analisis_asalariado_activos_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/asalariado/actualizar_analisis_asalariado_pasivos_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/asalariado/actualizar_analisis_asalariado_estado_resultado_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/asalariado/actualizar_analisis_asalariado_referencias_ni.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_asalariado_data_ni.dart';

/// Actualizar análisis NI asalariado. Mismos pasos y orden que
/// `AnalisisAsalariadoNiForm`.
class ActualizarAnalisisAsalariadoNiScreen extends StatelessWidget {
  final SolicitudActualizarNi solicitud;

  const ActualizarAnalisisAsalariadoNiScreen({
    super.key,
    required this.solicitud,
  });

  @override
  Widget build(BuildContext context) {
    final repository = AnalisisFormsRepositoryNiImpl();
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => GetAnalisisAsalariadoDataNiCubit(repository)
            ..cargar(
              numeroSolicitud: solicitud.numeroSolicitud,
              tipoSolicitud: solicitud.tipoSolicitud,
            ),
        ),
        BlocProvider(
          create: (_) => ActualizarAnalisisAsalariadoNiCubit(repository),
        ),
      ],
      child: ActualizarAnalisisNiShell<GetAnalisisAsalariadoDataNiCubit,
          AnalisisAsalariadoDataNi>(
        titulo: 'Actualizar Analisis Asalariado',
        solicitud: solicitud,
        alCargar: (context, data) => context
            .read<ActualizarAnalisisAsalariadoNiCubit>()
            .cargarDatosIniciales(
              data,
              numeroSolicitud: solicitud.numeroSolicitud,
            ),
        pasos: (pageController) => [
          ActualizarAnalisisAsalariadoActivosNI(pageController: pageController),
          ActualizarAnalisisAsalariadoPasivosNi(pageController: pageController),
          ActualizarAnalisisAsalariadoEstadoResultadoNi(
            pageController: pageController,
          ),
          ActualizarAnalisisAsalariadoReferenciasNi(
            pageController: pageController,
          ),
        ],
      ),
    );
  }
}
