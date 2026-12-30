import 'package:core_financiero_app/src/config/helpers/uppercase_text/uppercase_text_formatter.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/domain/repository/supervisiones/ni/supervisiones_repository_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/supervisiones/ni/supervision_data_ni/supervision_data_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/screens/cartera/supervisiones/ni/supervision_solicitud_ni_screen.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/screen_header_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/campo_texto_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/supervisiones/ni/supervision_ni_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

enum _BuscarPor { numero, cedula }

/// Entrada de Supervisiones en Nicaragua (Cartera, solo en línea): busca la
/// solicitud por número o por cédula y abre el selector de tipo.
class SupervisionesNiScreen extends StatelessWidget {
  const SupervisionesNiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SupervisionDataNiCubit(SupervisionesRepositoryNiImpl()),
      child: const Scaffold(
        backgroundColor: RedesignColors.background,
        body: SafeArea(bottom: false, child: _BuscarSolicitudNi()),
      ),
    );
  }
}

class _BuscarSolicitudNi extends StatefulWidget {
  const _BuscarSolicitudNi();

  @override
  State<_BuscarSolicitudNi> createState() => _BuscarSolicitudNiState();
}

class _BuscarSolicitudNiState extends State<_BuscarSolicitudNi> {
  final _formKey = GlobalKey<FormState>();
  final _valorController = TextEditingController();
  _BuscarPor _buscarPor = _BuscarPor.numero;

  @override
  void dispose() {
    _valorController.dispose();
    super.dispose();
  }

  void _cambiarBuscarPor(_BuscarPor valor) {
    if (valor == _buscarPor) return;
    setState(() => _buscarPor = valor);
    _valorController.clear();
    context.read<SupervisionDataNiCubit>().limpiar();
  }

  void _buscar() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final valor = _valorController.text.trim();
    final cubit = context.read<SupervisionDataNiCubit>();
    switch (_buscarPor) {
      case _BuscarPor.numero:
        cubit.buscar(numeroSolicitud: int.tryParse(valor));
      case _BuscarPor.cedula:
        cubit.buscar(cedulaIdentidad: valor.toUpperCase());
    }
  }

  @override
  Widget build(BuildContext context) {
    final esNumero = _buscarPor == _BuscarPor.numero;
    return BlocConsumer<SupervisionDataNiCubit, SupervisionDataNiState>(
      listenWhen: (a, b) => a.status != b.status && b.status == Status.done,
      listener: (context, state) async {
        final solicitud = state.solicitud;
        if (solicitud == null) return;
        final cubit = context.read<SupervisionDataNiCubit>();
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SupervisionSolicitudNiScreen(
              data: solicitud,
              nombreCoordinador: state.nombreCoordinador,
            ),
          ),
        );
        // Al volver, la búsqueda queda lista para otra solicitud.
        if (!cubit.isClosed) cubit.limpiar();
      },
      builder: (context, state) {
        final cargando = state.status == Status.inProgress;
        final sinResultados =
            state.status == Status.done && state.solicitud == null;
        return Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 28),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              ScreenHeaderWidget(
                title: 'Supervisiones',
                subtitle:
                    'Busca la solicitud por número o por cédula del cliente. Luego eliges el tipo de supervisión.',
                onBack: () => Navigator.pop(context),
              ),
              const Gap(24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _SelectorBuscarPor(
                  valor: _buscarPor,
                  onChanged: cargando ? null : _cambiarBuscarPor,
                ),
              ),
              const Gap(14),
              // En el rediseño NI el campo no aplica `padding` (vive dentro de
              // una tarjeta): el margen va aquí, igual que el selector.
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: CampoTextoSolicitudNi(
                  key: ValueKey(_buscarPor),
                  isRequired: true,
                  textEditingController: _valorController,
                  textInputType:
                      esNumero ? TextInputType.number : TextInputType.text,
                  maxLength: esNumero ? 10 : 20,
                  inputFormatters: [
                    if (esNumero)
                      FilteringTextInputFormatter.digitsOnly
                    else
                      FilteringTextInputFormatter.allow(RegExp('[0-9A-Za-z-]')),
                    UpperCaseTextFormatter(),
                  ],
                  validator: (v) => '${v ?? ''}'.trim().isEmpty
                      ? (esNumero
                          ? 'Ingresa el número de solicitud'
                          : 'Ingresa la cédula del cliente')
                      : null,
                  onFieldSubmitted: (_) => _buscar(),
                  title:
                      esNumero ? 'Número de solicitud' : 'Cédula del cliente',
                  hintText: esNumero
                      ? 'Ingresa el número de solicitud'
                      : 'Ingresa la cédula del cliente',
                ),
              ),
              if (state.status == Status.error || sinResultados) ...[
                const Gap(12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: AvisoSupervisionNi(
                    icono: Icons.search_off_rounded,
                    texto: sinResultados
                        ? 'No se encontró una solicitud para supervisar.'
                        : state.errorMsg,
                  ),
                ),
              ],
              const Gap(24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  height: 52,
                  child: FilledButton(
                    onPressed: cargando ? null : _buscar,
                    style: FilledButton.styleFrom(
                      backgroundColor: RedesignColors.ink,
                      disabledBackgroundColor: RedesignColors.ink,
                      foregroundColor: RedesignColors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: cargando
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: RedesignColors.surface,
                            ),
                          )
                        : const Text(
                            'Buscar',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ),
              const Gap(16),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Solo aparecen solicitudes autorizadas o cerradas que ya tienen análisis.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: RedesignColors.inkMuted,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SelectorBuscarPor extends StatelessWidget {
  final _BuscarPor valor;
  final ValueChanged<_BuscarPor>? onChanged;

  const _SelectorBuscarPor({required this.valor, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    Widget opcion(_BuscarPor v, String texto, IconData icono) {
      final seleccionado = valor == v;
      final color =
          seleccionado ? RedesignColors.surface : RedesignColors.inkMuted;
      return Expanded(
        child: Material(
          color: seleccionado ? RedesignColors.ink : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onChanged == null
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    onChanged!(v);
                  },
            child: SizedBox(
              height: 42,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icono, size: 17, color: color),
                  const Gap(6),
                  Text(
                    texto,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: RedesignColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: RedesignColors.border),
      ),
      child: Row(
        children: [
          opcion(_BuscarPor.numero, 'N. de solicitud', Icons.tag_rounded),
          const Gap(4),
          opcion(_BuscarPor.cedula, 'Cédula', Icons.badge_outlined),
        ],
      ),
    );
  }
}
