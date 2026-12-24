import 'package:animate_do/animate_do.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:core_financiero_app/src/datasource/comite/comite_creditos_pendientes_response.dart';
import 'package:core_financiero_app/src/domain/repository/comite/hn/comite_repository_hn.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/comite/comite_creditos_pendientes/comite_creditos_pendientes_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/pop_up/custom_alert_dialog.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custon_elevated_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/cards/skeleton_card/skeleton_card.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/error/on_error_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

/// Se llama una sola vez cuando el paso termina: sin créditos (total 0) o tras
/// guardar la selección. Recibe el total y la cantidad de créditos marcados.
typedef OnCreditosPendientesListos = void Function(
  BuildContext context,
  double total,
  int cantidad,
);

/// Paso del comité individual HN entre el formulario general y los servicios:
/// el aprobador marca los créditos vigentes del cliente que se cancelan con el
/// nuevo crédito (retanqueo). Ver SPEC 18.
class ComiteCreditosPendientesScreen extends StatelessWidget {
  final String cedula;
  final int numeroSolicitud;

  /// Monto del acta. Los créditos marcados no pueden sumar este monto o más.
  final double montoActa;
  final OnCreditosPendientesListos onContinuar;

  const ComiteCreditosPendientesScreen({
    super.key,
    required this.cedula,
    required this.numeroSolicitud,
    required this.montoActa,
    required this.onContinuar,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ComiteCreditosPendientesCubit(ComiteRepositoryHNImpl())
        ..cargar(cedula: cedula),
      child: _CreditosPendientesView(
        cedula: cedula,
        numeroSolicitud: numeroSolicitud,
        montoActa: montoActa,
        onContinuar: onContinuar,
      ),
    );
  }
}

class _CreditosPendientesView extends StatefulWidget {
  final String cedula;
  final int numeroSolicitud;
  final double montoActa;
  final OnCreditosPendientesListos onContinuar;

  const _CreditosPendientesView({
    required this.cedula,
    required this.numeroSolicitud,
    required this.montoActa,
    required this.onContinuar,
  });

  @override
  State<_CreditosPendientesView> createState() =>
      _CreditosPendientesViewState();
}

class _CreditosPendientesViewState extends State<_CreditosPendientesView> {
  /// Evita llamar dos veces a onContinuar (p. ej. dos emisiones de `done`).
  bool _continuado = false;

  void _continuar(double total, int cantidad) {
    if (_continuado) return;
    _continuado = true;
    widget.onContinuar(context, total, cantidad);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ComiteCreditosPendientesCubit,
        ComiteCreditosPendientesState>(
      listenWhen: (previous, current) =>
          previous.status != current.status ||
          previous.statusGuardar != current.statusGuardar,
      listener: (context, state) {
        if (state.status == Status.done && state.creditos.isEmpty) {
          _continuar(0, 0);
          return;
        }
        if (state.statusGuardar == Status.done) {
          _continuar(state.totalSeleccionado, state.cantidadSeleccionados);
          return;
        }
        if (state.statusGuardar == Status.error) {
          CustomAlertDialog(
            context: context,
            title: state.errorMsg,
            onDone: () => context.pop(),
          ).showDialog(context, dialogType: DialogType.warning);
        }
      },
      builder: (context, state) {
        final mostrarLista =
            state.status == Status.done && state.creditos.isNotEmpty;
        return Scaffold(
          appBar: AppBar(title: const Text('Créditos pendientes')),
          bottomNavigationBar: mostrarLista
              ? _Pie(
                  state: state,
                  montoActa: widget.montoActa,
                  numeroSolicitud: widget.numeroSolicitud,
                )
              : null,
          body: switch (state.status) {
            Status.error => OnErrorWidget(
                errorMsg: state.errorMsg,
                onPressed: () => context
                    .read<ComiteCreditosPendientesCubit>()
                    .cargar(cedula: widget.cedula),
              ),
            // Sin créditos la pantalla se reemplaza por servicios: se deja el
            // skeleton mientras tanto.
            _ when !mostrarLista => const SkeletonCard(),
            _ => _Lista(state: state),
          },
        );
      },
    );
  }
}

class _Lista extends StatelessWidget {
  final ComiteCreditosPendientesState state;
  const _Lista({required this.state});

  @override
  Widget build(BuildContext context) {
    final bloqueado = state.statusGuardar == Status.inProgress;
    // Sin animaciones del sistema, las entradas aparecen sin transición.
    final sinAnimaciones = MediaQuery.of(context).disableAnimations;
    Duration duracion(int ms) =>
        sinAnimaciones ? Duration.zero : Duration(milliseconds: ms);
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 10),
      children: [
        FadeInDown(
          duration: duracion(400),
          from: 20,
          child: const _AvisoOpcional(),
        ),
        FadeIn(
          duration: duracion(400),
          delay: duracion(100),
          child: const Padding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(
              'Marca los créditos vigentes del cliente que se cancelan con '
              'este crédito. Su total se resta del monto aprobado.',
            ),
          ),
        ),
        for (final (i, credito) in state.creditos.indexed)
          FadeInUp(
            key: ValueKey(credito.numeroCredito),
            duration: duracion(400),
            // Escalonado, con tope para listas largas.
            delay: duracion(150 + 70 * (i < 6 ? i : 6)),
            from: 30,
            child: _CreditoItem(
              credito: credito,
              seleccionado: state.estaSeleccionado(credito.numeroCredito),
              onChanged: bloqueado
                  ? null
                  : () => context
                      .read<ComiteCreditosPendientesCubit>()
                      .alternar(credito.numeroCredito),
            ),
          ),
      ],
    );
  }
}

/// Aviso de que este paso es opcional: el aprobador puede seguir sin marcar
/// ningún crédito.
class _AvisoOpcional extends StatelessWidget {
  const _AvisoOpcional();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade100),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: Colors.blue.shade700),
          const Gap(10),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'Este paso es opcional. ',
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade900,
                    ),
                  ),
                  TextSpan(
                    text: 'Si el cliente no cancela ningún crédito, déjalos '
                        'sin marcar y continúa.',
                    style: textTheme.bodyMedium
                        ?.copyWith(color: Colors.blue.shade900),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CreditoItem extends StatelessWidget {
  final CreditoPendienteHn credito;
  final bool seleccionado;
  final VoidCallback? onChanged;

  const _CreditoItem({
    required this.credito,
    required this.seleccionado,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final duracion = MediaQuery.of(context).disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 250);
    // Al marcarlo, la tarjeta se tiñe de verde y el borde se resalta.
    return AnimatedContainer(
      duration: duracion,
      curve: Curves.easeOut,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: seleccionado ? Colors.green.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: seleccionado ? Colors.green.shade400 : Colors.transparent,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: seleccionado
                ? Colors.green.withValues(alpha: 0.18)
                : Colors.black12,
            blurRadius: 25,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onChanged,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 16, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: seleccionado,
                onChanged: onChanged == null ? null : (_) => onChanged!(),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Gap(10),
                    Text(
                      'Crédito ${credito.numeroCredito}',
                      style: textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Text(credito.sucursal, style: textTheme.bodySmall),
                    const Gap(8),
                    _Monto('Capital', credito.totalCapital),
                    _Monto('Intereses', credito.totalIntereses),
                    _Monto('Mora', credito.totalMora),
                    _Monto('Seguro', credito.totalSeguro),
                    const Divider(height: 12),
                    _Monto(
                      'Total a cancelar',
                      credito.totalCancelar,
                      destacado: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Monto extends StatelessWidget {
  final String etiqueta;
  final double monto;
  final bool destacado;

  const _Monto(this.etiqueta, this.monto, {this.destacado = false});

  @override
  Widget build(BuildContext context) {
    final style = destacado
        ? Theme.of(context)
            .textTheme
            .bodyMedium
            ?.copyWith(fontWeight: FontWeight.bold)
        : Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        children: [
          Expanded(child: Text(etiqueta, style: style)),
          Text(monto.toCurrencyString(), style: style),
        ],
      ),
    );
  }
}

class _Pie extends StatelessWidget {
  final ComiteCreditosPendientesState state;
  final double montoActa;
  final int numeroSolicitud;

  const _Pie({
    required this.state,
    required this.montoActa,
    required this.numeroSolicitud,
  });

  @override
  Widget build(BuildContext context) {
    final guardando = state.statusGuardar == Status.inProgress;
    final superaMonto = state.superaMonto(montoActa);
    final textTheme = Theme.of(context).textTheme;
    final sinAnimaciones = MediaQuery.of(context).disableAnimations;
    Duration duracion(int ms) =>
        sinAnimaciones ? Duration.zero : Duration(milliseconds: ms);
    final textoBoton = guardando
        ? 'Guardando...'
        : state.cantidadSeleccionados == 0
            ? 'Continuar sin cancelar créditos'
            : 'Guardar y continuar';
    return SafeArea(
      child: FadeInUp(
        duration: duracion(400),
        delay: duracion(200),
        from: 30,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Total de los créditos pendientes '
                      '(${state.cantidadSeleccionados})',
                      style: textTheme.bodyMedium,
                    ),
                  ),
                  // El total cuenta hasta el nuevo valor al marcar/desmarcar.
                  TweenAnimationBuilder<double>(
                    tween: Tween(end: state.totalSeleccionado),
                    duration: duracion(450),
                    curve: Curves.easeOutCubic,
                    builder: (context, valor, _) => Text(
                      valor.toCurrencyString(),
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: superaMonto ? Colors.red : null,
                      ),
                    ),
                  ),
                ],
              ),
              AnimatedSize(
                duration: duracion(250),
                curve: Curves.easeOut,
                alignment: Alignment.topCenter,
                child: superaMonto
                    ? FadeIn(
                        duration: duracion(250),
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'El total a cancelar no puede ser mayor o igual '
                            'que el monto aprobado.',
                            style: textTheme.bodySmall
                                ?.copyWith(color: Colors.red),
                          ),
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
              const Gap(12),
              AnimatedSwitcher(
                duration: duracion(250),
                child: SizedBox(
                  key: ValueKey(textoBoton),
                  width: double.infinity,
                  child: CustomElevatedButton(
                    color: Colors.green,
                    enabled: !guardando && !superaMonto,
                    icon: guardando
                        ? Container(
                            width: 15,
                            height: 15,
                            margin: const EdgeInsets.all(5),
                            child: const CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.arrow_forward, color: Colors.white),
                    text: textoBoton,
                    onPressed: () => context
                        .read<ComiteCreditosPendientesCubit>()
                        .guardar(numeroSolicitud: numeroSolicitud),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
