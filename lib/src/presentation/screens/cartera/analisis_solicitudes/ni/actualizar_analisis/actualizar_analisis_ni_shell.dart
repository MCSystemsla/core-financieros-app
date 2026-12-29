import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/get_analisis_data_ni/get_analisis_data_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/cards/analisis_credit/hn/analisis_credit_card_hn.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/error/on_error_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/loading/loading_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Datos de la solicitud que se muestran en la tarjeta deshabilitada.
class SolicitudActualizarNi {
  final int numeroSolicitud;

  /// `NUEVAMENOR`, `REPRESTAMO` o `ASALARIADO` (`GET data-by-number`).
  final String tipoSolicitud;
  final String title;
  final String subtitle;
  final String description;
  final int index;

  const SolicitudActualizarNi({
    required this.numeroSolicitud,
    required this.tipoSolicitud,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.index,
  });
}

/// Cuerpo común de las pantallas de actualizar análisis NI. Espera que arriba
/// estén el cubit de lectura [G] (que ya arrancó la carga) y el de
/// actualización. Cuando la lectura termina, llama a [alCargar] para pasar los
/// datos al cubit de actualización y muestra la tarjeta de la solicitud y los
/// pasos del formulario.
class ActualizarAnalisisNiShell<G extends GetAnalisisDataNiCubit<T>, T>
    extends StatefulWidget {
  final String titulo;
  final SolicitudActualizarNi solicitud;
  final void Function(BuildContext context, T data) alCargar;
  final List<Widget> Function(PageController pageController) pasos;

  const ActualizarAnalisisNiShell({
    super.key,
    required this.titulo,
    required this.solicitud,
    required this.alCargar,
    required this.pasos,
  });

  @override
  State<ActualizarAnalisisNiShell<G, T>> createState() =>
      _ActualizarAnalisisNiShellState<G, T>();
}

class _ActualizarAnalisisNiShellState<G extends GetAnalisisDataNiCubit<T>, T>
    extends State<ActualizarAnalisisNiShell<G, T>> {
  final pageController = PageController();

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final solicitud = widget.solicitud;
    return Scaffold(
      appBar: AppBar(title: Text(widget.titulo)),
      body: BlocConsumer<G, GetAnalisisDataNiState<T>>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          // BlocConsumer llama al listener antes de reconstruir, así que el
          // cubit de actualización ya tiene los datos cuando se arman los pasos.
          final data = state.data;
          if (state.status == Status.done && data != null) {
            widget.alCargar(context, data);
          }
        },
        builder: (context, state) {
          return switch (state.status) {
            Status.error => OnErrorWidget(
                errorMsg: state.errorMsg,
                onPressed: () => context.read<G>().cargar(
                      numeroSolicitud: solicitud.numeroSolicitud,
                      tipoSolicitud: solicitud.tipoSolicitud,
                    ),
              ),
            Status.done => Column(
                children: [
                  AnalisisCreditCardHn(
                    enabled: false,
                    index: solicitud.index,
                    animate: false,
                    title: solicitud.title,
                    subtitle: solicitud.subtitle,
                    description: solicitud.description,
                    numeroSolicitud: '',
                  ),
                  Expanded(
                    flex: 3,
                    child: SafeArea(
                      child: PageView(
                        controller: pageController,
                        physics: const NeverScrollableScrollPhysics(),
                        children: widget.pasos(pageController),
                      ),
                    ),
                  ),
                ],
              ),
            _ => const LoadingWidget(),
          };
        },
      ),
    );
  }
}
