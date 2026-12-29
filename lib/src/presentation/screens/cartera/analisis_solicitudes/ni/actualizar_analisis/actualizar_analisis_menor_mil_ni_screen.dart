import 'package:core_financiero_app/src/domain/repository/analisis/ni/analisis_forms_repository_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/get_analisis_data_ni/get_analisis_data_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/screens/cartera/analisis_solicitudes/ni/actualizar_analisis/actualizar_analisis_ni_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_menor_mil_ni/actualizar_analisis_menor_mil_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/screens/cartera/analisis_solicitudes/analisis_solicitudes_interceptor_type.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/menor_mil/actualizar_analisis_menor_mil_form1.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/menor_mil/actualizar_analisis_menor_form2.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/menor_mil/actualizar_analisis_menor_mil_form3.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/menor_mil/actualizar_analisis_menor_mil_form4.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/menor_mil/actualizar_analisis_menor_mil_form5.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_menor_mil_data_ni.dart';

/// Actualizar análisis NI menor a mil: nueva menor y represtamo menor a mil
/// ([tipoSolicitudType] decide a qué `PATCH` va).
class ActualizarAnalisisMenorMilNiScreen extends StatelessWidget {
  final SolicitudActualizarNi solicitud;
  final AnalisisSolicitudesInterceptorType tipoSolicitudType;

  const ActualizarAnalisisMenorMilNiScreen({
    super.key,
    required this.solicitud,
    required this.tipoSolicitudType,
  });

  @override
  Widget build(BuildContext context) {
    final repository = AnalisisFormsRepositoryNiImpl();
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => GetAnalisisMenorMilDataNiCubit(repository)
            ..cargar(
              numeroSolicitud: solicitud.numeroSolicitud,
              tipoSolicitud: solicitud.tipoSolicitud,
            ),
        ),
        BlocProvider(
          create: (_) => ActualizarAnalisisMenorMilNiCubit(repository),
        ),
      ],
      child: ActualizarAnalisisNiShell<GetAnalisisMenorMilDataNiCubit,
          AnalisisMenorMilDataNi>(
        titulo: 'Actualizar Analisis Menor a Mil',
        solicitud: solicitud,
        alCargar: (context, data) => context
            .read<ActualizarAnalisisMenorMilNiCubit>()
            .cargarDatosIniciales(
              data,
              numeroSolicitud: solicitud.numeroSolicitud,
            ),
        pasos: (pageController) => [
          ActualizarAnalisisMenorMilForm1Ni(
            pageController: pageController,
            numeroSolicitud: solicitud.numeroSolicitud,
          ),
          ActualizarAnalisisMenorMilForm2Ni(
            pageController: pageController,
            tipoSolicitud: tipoSolicitudType,
          ),
          ActualizarAnalisisMenorMilForm3Ni(pageController: pageController),
          ActualizarAnalisisMenorMilForm4Ni(pageController: pageController),
          ActualizarAnalisisMenorMilForm5Ni(
            pageController: pageController,
            tipoSolicitud: tipoSolicitudType,
          ),
        ],
      ),
    );
  }
}
