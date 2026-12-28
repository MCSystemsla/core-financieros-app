import 'package:core_financiero_app/src/config/helpers/class_validator/class_validator.dart';
import 'package:core_financiero_app/src/config/helpers/documento/documento_cliente_ni.dart';
import 'package:core_financiero_app/src/config/helpers/uppercase_text/uppercase_text_formatter.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/user_cedula/user_by_cedula_solicitud.dart';
import 'package:core_financiero_app/src/presentation/bloc/solicitudes/user_by_cedula/user_by_cedula_cubit.dart';
import 'package:core_financiero_app/src/presentation/screens/solicitudes/ni/crear_solicitud_screen.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/screen_header_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/ingresar_cliente/ingresar_cliente_ni_widgets.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/ingresar_cliente/resultado_cliente_ni_screen.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/catalogo_pais_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/dropdown_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/seccion_solicitud_ni.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

/// "Ingresar cliente" antes de una solicitud nueva menor o asalariado,
/// rediseño 2026 (propuesta A), solo Nicaragua.
///
/// Misma lógica que la pantalla anterior (`AddUserCedulaScreen`, que la abre
/// cuando `usaRedisenoSolicitudNi()`): busca con [UserByCedulaCubit]; un
/// cliente nuevo pasa directo al formulario. Los diálogos se reemplazan por
/// las pantallas completas de [mostrarResultadoClienteNi].
class IngresarClienteNiScreen extends StatefulWidget {
  final TypeForm typeForm;

  const IngresarClienteNiScreen({super.key, required this.typeForm});

  @override
  State<IngresarClienteNiScreen> createState() =>
      _IngresarClienteNiScreenState();
}

class _IngresarClienteNiScreenState extends State<IngresarClienteNiScreen> {
  final _formKey = GlobalKey<FormState>();
  final _documentoController = TextEditingController();
  Item? _tipoDocumento;
  Item? _paisEmisor;

  @override
  void dispose() {
    _documentoController.dispose();
    super.dispose();
  }

  String get _subtitulo => switch (widget.typeForm) {
        TypeForm.asalariado => 'Solicitud asalariado. Ingresa el documento '
            'del cliente para buscarlo.',
        _ => 'Solicitud nueva. Ingresa el documento del cliente para '
            'buscarlo.',
      };

  DocumentoClienteNi get _documento => DocumentoClienteNi(
        numero: _documentoController.text.trim(),
        tipo: _tipoDocumento?.name,
        pais: _paisEmisor?.value,
      );

  void _buscar() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    _consultar();
  }

  void _consultar() {
    context.read<UserByCedulaCubit>().getUserByCedula(
          typeForm: widget.typeForm,
          cedula: _documentoController.text.trim(),
          tipoDocumento: _tipoDocumento!,
          paisEmisor: _paisEmisor!,
        );
  }

  void _irAlFormulario(UserByCedulaSolicitud userByCedula) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => CrearSolicitudScreenNi(
          typeForm: widget.typeForm,
          userByCedulaSolicitud: userByCedula,
        ),
      ),
    );
  }

  Future<void> _onState(BuildContext context, UserByCedulaState state) async {
    if (state is OnUserByCedulaSuccess) {
      if (state.isNewUserCedula) {
        _irAlFormulario(state.userByCedula);
        return;
      }
      final usuario = state.userByCedula;
      final nombre = [
        usuario.primerNombre,
        usuario.segundoNombre,
        usuario.primerApellido,
        usuario.segundoApellido,
      ].where((p) => (p ?? '').trim().isNotEmpty).join(' ');

      final accion = await mostrarResultadoClienteNi(
        context,
        ClienteEncontradoNi(
          nombre: nombre.isEmpty ? 'Cliente' : nombre,
          documento: _documento,
        ),
      );
      if (!mounted) return;
      if (accion == AccionResultadoClienteNi.continuar) {
        _irAlFormulario(usuario);
      }
      return;
    }

    if (state is OnUserByCedulaError) {
      final sinConexion = state.errorMsg.contains('Sin conexión a internet');
      final accion = await mostrarResultadoClienteNi(
        context,
        sinConexion
            ? SinConexionClienteNi(documento: _documento)
            : ClienteNoEncontradoNi(
                mensaje: state.errorMsg,
                documento: _documento,
              ),
      );
      if (!mounted) return;
      switch (accion) {
        case AccionResultadoClienteNi.continuar:
          if (sinConexion) _irAlFormulario(state.userByCedula);
        case AccionResultadoClienteNi.reintentar:
          _consultar();
        case AccionResultadoClienteNi.cerrar:
          break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tipo = _tipoDocumento?.value;
    final pais = _paisEmisor?.value;
    final largo = longitudDocumento(tipoDocumento: tipo, paisEmisor: pais);

    return Scaffold(
      backgroundColor: RedesignColors.background,
      body: BlocConsumer<UserByCedulaCubit, UserByCedulaState>(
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
                            title: 'Ingresar cliente',
                            subtitle: _subtitulo,
                            onBack: () => Navigator.maybePop(context),
                          ),
                          const Gap(20),
                          SeccionSolicitudNi(
                            titulo: 'Documento de identidad',
                            icono: Icons.badge_outlined,
                            children: [
                              CatalogoPaisSolicitudNi(
                                hintText: 'Selecciona el país',
                                title: 'País emisor',
                                codigo: 'PAIS',
                                validator: (value) =>
                                    ClassValidator.validateRequired(
                                  value?.valor,
                                ),
                                onChanged: (item) {
                                  if (item == null) return;
                                  setState(() {
                                    _paisEmisor = Item(
                                      name: item.nombre,
                                      value: item.valor,
                                    );
                                  });
                                },
                              ),
                              DropdownSolicitudNi(
                                codigo: 'TIPODOCUMENTOPERSONA',
                                title: 'Tipo de documento',
                                hintText: 'Selecciona el tipo',
                                validator: (value) =>
                                    ClassValidator.validateRequired(
                                  value?.value,
                                ),
                                onChanged: (item) =>
                                    setState(() => _tipoDocumento = item),
                              ),
                              if (_tipoDocumento != null && _paisEmisor != null)
                                CampoDocumentoClienteNi(
                                  controller: _documentoController,
                                  title: 'Número de documento',
                                  hintText: 'Ingresa el documento',
                                  largo: largo,
                                  ayuda: ayudaFormatoDocumento(
                                    tipoDocumento: tipo,
                                    paisEmisor: pais,
                                  ),
                                  inputFormatters: [UpperCaseTextFormatter()],
                                  onFieldSubmitted: (_) => _buscar(),
                                  validator: (value) => ClassValidator
                                      .validateMaxIntValueAndMinValue(
                                    value,
                                    largo,
                                    isNicaraguaCedula: esCedulaNicaragua(
                                      tipoDocumento: tipo,
                                      paisEmisor: pais,
                                    ),
                                  ),
                                )
                              else
                                const Text(
                                  'Elige el país y el tipo para escribir el '
                                  'número.',
                                  style: TextStyle(
                                    fontSize: 13,
                                    height: 1.4,
                                    color: RedesignColors.inkSubtle,
                                  ),
                                ),
                            ],
                          ),
                          const AvisoClienteNi(
                            texto: 'Si el cliente ya existe, cargaremos sus '
                                'datos. Si no, empezarás una solicitud nueva.',
                          ),
                          const Gap(20),
                        ],
                      ),
                    ),
                  ),
                  BotonBuscarClienteNi(
                    cargando: state is OnUserByCedulaLoading,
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
