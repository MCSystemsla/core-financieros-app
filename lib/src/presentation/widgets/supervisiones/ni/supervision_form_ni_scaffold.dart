import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/datasource/supervisiones/ni/supervision_data_ni.dart';
import 'package:core_financiero_app/src/domain/repository/supervisiones/ni/supervisiones_repository_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/supervisiones/ni/crear_supervision_ni/crear_supervision_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/form_step_header_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/supervisiones/ni/supervision_ni_widgets.dart';
import 'package:core_financiero_app/src/presentation/widgets/supervisiones/sending_supervision_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Navegación entre pasos que el scaffold da a cada página.
class SupervisionFormNiControl {
  final VoidCallback siguiente;
  final VoidCallback anterior;

  /// Envía con el cubit del scaffold (lo que haga `enviar` del scaffold).
  final VoidCallback enviar;

  const SupervisionFormNiControl({
    required this.siguiente,
    required this.anterior,
    required this.enviar,
  });
}

/// Estructura común de los formularios de supervisión NI: cabecera con pasos,
/// `PageView` sin deslizar, confirmación al salir con datos y la vista de
/// envío encima del formulario (si falla, los datos siguen ahí).
///
/// Provee su propio [CrearSupervisionNiCubit]. Al cerrar tras un envío
/// exitoso hace `pop(true)`, para que quien lo abrió recargue el estado.
class SupervisionFormNiScaffold extends StatefulWidget {
  final String titulo;

  /// Tipo en minúscula para la vista de envío, p. ej. `'de crédito'`.
  final String tipoEnvio;
  final SupervisionDataNi data;

  /// Mismo orden que las páginas de [paginas].
  final List<String> steps;
  final List<Widget> Function(SupervisionFormNiControl control) paginas;

  /// Si hay datos que se perderían al salir.
  final bool Function() tieneDatos;
  final Future<void> Function(CrearSupervisionNiCubit cubit) enviar;

  const SupervisionFormNiScaffold({
    super.key,
    required this.titulo,
    required this.tipoEnvio,
    required this.data,
    required this.steps,
    required this.paginas,
    required this.tieneDatos,
    required this.enviar,
  });

  @override
  State<SupervisionFormNiScaffold> createState() =>
      _SupervisionFormNiScaffoldState();
}

class _SupervisionFormNiScaffoldState extends State<SupervisionFormNiScaffold> {
  final _controller = PageController();
  final _cubit = CrearSupervisionNiCubit(SupervisionesRepositoryNiImpl());
  bool _confirmando = false;

  @override
  void dispose() {
    _controller.dispose();
    _cubit.close();
    super.dispose();
  }

  void _irA(int delta) {
    if (!_controller.hasClients) return;
    final actual = _controller.page?.round() ?? 0;
    final destino = (actual + delta).clamp(0, widget.steps.length - 1);
    _controller.animateToPage(
      destino,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _intentarSalir() async {
    final status = _cubit.state.status;
    if (status == Status.inProgress) return;
    if (status == Status.done) {
      Navigator.of(context).pop(true);
      return;
    }
    if (!widget.tieneDatos()) {
      Navigator.of(context).pop(false);
      return;
    }
    if (_confirmando) return;
    _confirmando = true;
    final salir = await confirmarSalirSupervisionNi(context);
    _confirmando = false;
    if (salir == true && mounted) Navigator.of(context).pop(false);
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final control = SupervisionFormNiControl(
      siguiente: () => _irA(1),
      anterior: () => _irA(-1),
      enviar: () => widget.enviar(_cubit),
    );

    return BlocProvider.value(
      value: _cubit,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _intentarSalir();
        },
        child: Scaffold(
          backgroundColor: RedesignColors.background,
          body: Stack(
            children: [
              SafeArea(
                child: Column(
                  children: [
                    FormStepHeaderWidget(
                      title: widget.titulo,
                      subtitle:
                          'Solicitud #${data.numeroSolicitud} · ${data.nombreCliente}',
                      tag: 'Supervisión',
                      controller: _controller,
                      onBack: _intentarSalir,
                      steps: widget.steps,
                    ),
                    Expanded(
                      child: PageView(
                        physics: const NeverScrollableScrollPhysics(),
                        controller: _controller,
                        children: widget.paginas(control),
                      ),
                    ),
                  ],
                ),
              ),
              BlocBuilder<CrearSupervisionNiCubit, CrearSupervisionNiState>(
                buildWhen: (a, b) => a.status != b.status,
                builder: (context, state) => SendingSupervisionView(
                  status: state.status,
                  errorMsg: state.errorMsg,
                  numeroSolicitud: data.numeroSolicitud,
                  tipo: widget.tipoEnvio,
                  onRetry: () => widget.enviar(_cubit),
                  onReview: _cubit.volverAlFormulario,
                  onClose: () =>
                      Navigator.of(context).pop(state.status == Status.done),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
