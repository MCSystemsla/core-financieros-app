import 'package:core_financiero_app/src/config/helpers/class_validator/class_validator.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/user_cedula/user_by_cedula_solicitud.dart';
import 'package:core_financiero_app/src/domain/repository/solicitudes_credito/ni/solicitudes_credito_repository.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/solicitudes/represtamo_user_by_cedula/represta_user_by_cedula_cubit.dart';
import 'package:core_financiero_app/src/presentation/screens/solicitudes/ni/crear_solicitud_screen.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/screen_header_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/ingresar_cliente/ingresar_cliente_ni_widgets.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/ingresar_cliente/resultado_cliente_ni_screen.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/seccion_solicitud_ni.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

/// "Ingresar cliente" de un represtamo, rediseño 2026 (propuesta A), solo
/// Nicaragua.
///
/// Misma lógica que `ReprestamoAddUserCedulaScreen`, que la abre cuando
/// `usaRedisenoSolicitudNi()`: busca con [ReprestaUserByCedulaCubit] y, si
/// lo encuentra, abre el formulario con los datos del cliente. Los diálogos
/// se reemplazan por las pantallas completas de [mostrarResultadoClienteNi].
class ReprestamoIngresarClienteNiScreen extends StatelessWidget {
  final TypeForm typeForm;

  const ReprestamoIngresarClienteNiScreen({super.key, required this.typeForm});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ReprestaUserByCedulaCubit(SolicitudCreditoRepositoryImpl()),
      child: _ReprestamoIngresarClienteView(typeForm: typeForm),
    );
  }
}

class _ReprestamoIngresarClienteView extends StatefulWidget {
  final TypeForm typeForm;

  const _ReprestamoIngresarClienteView({required this.typeForm});

  @override
  State<_ReprestamoIngresarClienteView> createState() =>
      _ReprestamoIngresarClienteViewState();
}

class _ReprestamoIngresarClienteViewState
    extends State<_ReprestamoIngresarClienteView> {
  final _formKey = GlobalKey<FormState>();
  final _documentoController = TextEditingController();

  @override
  void dispose() {
    _documentoController.dispose();
    super.dispose();
  }

  void _buscar() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context
        .read<ReprestaUserByCedulaCubit>()
        .getUserReprestamoByCedula(cedula: _documentoController.text.trim());
  }

  void _irAlFormulario(ReprestaUserByCedulaState state) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CrearSolicitudScreenNi(
          typeForm: widget.typeForm,
          userByCedulaSolicitud: UserByCedulaSolicitud(
            cedula: state.cedula,
            primerNombre: state.nombreCompleto,
            segundoApellido: state.nombreCompleto,
            tipoDocumento: state.tipoDocumento,
            tipoPersona: state.tipoPersona,
            fechaEmision: DateTime.tryParse(state.fechaEmisionDocumento),
            fechaVencimiento:
                DateTime.tryParse(state.fechaVencimientoDocumento),
            paisEmisor: Item(
              name: state.paisEmisorDocumento,
              value: state.paisEmisorDocumento,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onState(
    BuildContext context,
    ReprestaUserByCedulaState state,
  ) async {
    if (state.status == Status.done) {
      final accion = await mostrarResultadoClienteNi(
        context,
        ClienteEncontradoNi(
          nombre: state.nombreCompleto.trim().isEmpty
              ? 'Cliente'
              : state.nombreCompleto.trim(),
          documento: DocumentoClienteNi(
            numero: state.cedula.isEmpty
                ? _documentoController.text.trim()
                : state.cedula,
          ),
        ),
      );
      if (!mounted) return;
      if (accion == AccionResultadoClienteNi.continuar) _irAlFormulario(state);
      return;
    }

    if (state.status == Status.error) {
      await mostrarResultadoClienteNi(
        context,
        ClienteNoEncontradoNi(
          mensaje: state.errorMsg,
          documento: DocumentoClienteNi(
            numero: _documentoController.text.trim(),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RedesignColors.background,
      body: BlocConsumer<ReprestaUserByCedulaCubit, ReprestaUserByCedulaState>(
        listener: _onState,
        builder: (context, state) {
          return SafeArea(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ScreenHeaderWidget(
                            title: 'Represtamo',
                            subtitle: 'Busca a un cliente que ya tuvo crédito '
                                'con nosotros.',
                            onBack: () => Navigator.maybePop(context),
                          ),
                          const Gap(20),
                          SeccionSolicitudNi(
                            titulo: 'Cliente recurrente',
                            icono: Icons.autorenew_rounded,
                            color: RedesignColors.indigo,
                            colorFondo: RedesignColors.indigoTint,
                            children: [
                              CampoDocumentoClienteNi(
                                controller: _documentoController,
                                title: 'Cédula, pasaporte o DNI',
                                hintText: 'Ingresa el documento',
                                ayuda: 'Sin guiones ni espacios · hasta 20 '
                                    'caracteres',
                                onFieldSubmitted: (_) => _buscar(),
                                validator: (value) =>
                                    ClassValidator.validateRequired(value),
                              ),
                            ],
                          ),
                          const AvisoClienteNi(
                            texto: 'Si no aparece, revisa que el cliente '
                                'tenga un crédito anterior.',
                          ),
                          const Gap(20),
                        ],
                      ),
                    ),
                  ),
                  BotonBuscarClienteNi(
                    cargando: state.status == Status.inProgress,
                    onPressed: _buscar,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
