import 'package:core_financiero_app/src/config/helpers/class_validator/class_validator.dart';
import 'package:core_financiero_app/src/config/helpers/prospecciones/validaciones_prospecto_ni.dart';
import 'package:core_financiero_app/src/config/helpers/uppercase_text/uppercase_text_formatter.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/datasource/flavor/flavor.dart';
// Temporal: solo lo usa el campo Estado, comentado.
// import 'package:core_financiero_app/src/datasource/prospecciones/ni/prospecciones_catalogos.dart';
import 'package:core_financiero_app/src/domain/repository/prospecciones/ni/prospecciones_repository_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/prospecciones/ni/crear/crear_prospecto_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/screens/prospecciones/ni/crear_prospecto_ni_envio_screen.dart';
import 'package:core_financiero_app/src/presentation/widgets/forms/outline_textfield_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/prospecciones/ni/crear/descartar_prospecto_dialog.dart';
import 'package:core_financiero_app/src/presentation/widgets/prospecciones/ni/crear/prospecto_opcion_field.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/catalogo/catalogo_valor_nacionalidad.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/error_state_view.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/loading/modern_loading_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/screen_header_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/section_block_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Formulario de crear prospecto (solo Nicaragua, SPEC 13). Devuelve `true`
/// con `pop` cuando el prospecto se creó y el listado debe recargarse.
class CrearProspectoNiScreen extends StatelessWidget {
  const CrearProspectoNiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CrearProspectoNiCubit(ProspeccionesRepositoryNiImpl())
        ..cargarCatalogos(),
      child: const Scaffold(
        backgroundColor: RedesignColors.background,
        body: SafeArea(child: _CrearProspectoView()),
      ),
    );
  }
}

class _CrearProspectoView extends StatefulWidget {
  const _CrearProspectoView();

  @override
  State<_CrearProspectoView> createState() => _CrearProspectoViewState();
}

class _CrearProspectoViewState extends State<_CrearProspectoView> {
  /// Evita abrir dos diálogos si el asesor toca "atrás" dos veces.
  bool _confirmando = false;

  /// Back del header y del sistema: con datos pide confirmación, vacío sale
  /// directo. `Navigator.pop` no pasa por el `PopScope`, así que el
  /// `pop(true)` del envío no pregunta.
  Future<void> _intentarSalir() async {
    if (_confirmando) return;
    if (!context.read<CrearProspectoNiCubit>().state.tieneDatos) {
      Navigator.of(context).pop();
      return;
    }

    _confirmando = true;
    final descartar = await confirmarDescartarProspecto(context);
    _confirmando = false;
    if (descartar == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _intentarSalir();
      },
      child: _contenido(),
    );
  }

  Widget _contenido() {
    return BlocBuilder<CrearProspectoNiCubit, CrearProspectoNiState>(
      buildWhen: (anterior, actual) =>
          anterior.catalogosStatus != actual.catalogosStatus,
      builder: (context, state) {
        final cubit = context.read<CrearProspectoNiCubit>();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ScreenHeaderWidget(
              title: 'Nuevo prospecto',
              subtitle: 'Registra los datos del cliente potencial.',
              onBack: _intentarSalir,
            ),
            Expanded(
              child: switch (state.catalogosStatus) {
                Status.done => const _CrearProspectoForm(),
                Status.error => ErrorStateView(
                    errorMsg: state.catalogosError,
                    btnTitle: 'Reintentar',
                    onPressed: cubit.cargarCatalogos,
                  ),
                _ => const ModernLoadingWidget(
                    message: 'Cargando catálogos...',
                  ),
              },
            ),
          ],
        );
      },
    );
  }
}

class _CrearProspectoForm extends StatefulWidget {
  const _CrearProspectoForm();

  @override
  State<_CrearProspectoForm> createState() => _CrearProspectoFormState();
}

class _CrearProspectoFormState extends State<_CrearProspectoForm> {
  final _formKey = GlobalKey<FormState>();

  /// Código de Nicaragua en el catálogo `PAIS` (filtra los departamentos).
  static final String _paisNicaragua =
      getCurrentFlavorString(flavor: Flavor.nicaragua);

  /// Evita abrir dos pantallas de envío con un doble toque en "Guardar".
  bool _abriendoEnvio = false;

  Future<void> _guardar() async {
    FocusScope.of(context).unfocus();
    if (_abriendoEnvio) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    _abriendoEnvio = true;
    final creado = await CrearProspectoNiEnvioScreen.open(
      context,
      context.read<CrearProspectoNiCubit>(),
    );
    _abriendoEnvio = false;
    // Creado: el form se cierra sin confirmar (`pop` no pasa por el
    // `PopScope`) y avisa al listado que recargue.
    if (creado == true && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CrearProspectoNiCubit>();

    return BlocBuilder<CrearProspectoNiCubit, CrearProspectoNiState>(
      builder: (context, state) {
        // Temporal: `ESTADOPROSPECCION` deshabilitado (ver el campo Estado).
        // final estados = state.estados
        //     .map((e) =>
        //         OpcionCatalogoProspeccion(valor: e.valor, nombre: e.nombre))
        //     .toList();

        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.only(top: 20, bottom: 8),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionBlockWidget(
                        label: 'DATOS PERSONALES',
                        children: [
                          _Texto(
                            title: 'Nombre',
                            isRequired: true,
                            initialValue: state.nombre,
                            icon: Icons.person_outline_rounded,
                            maxLength: 150,
                            inputFormatters: [
                              UpperCaseTextFormatter(),
                            ],
                            validator: ClassValidator.validateRequired,
                            onChanged: (v) => cubit.onFieldChanged(
                              () => cubit.state.copyWith(nombre: v),
                            ),
                          ),
                          _Texto(
                            title: 'Cédula',
                            hintText: '13 números y una letra, sin guiones',
                            isRequired: true,
                            initialValue: state.cedula,
                            icon: Icons.badge_outlined,
                            maxLength: ValidacionesProspectoNi.largoCedula,
                            validarAlEscribir: true,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp('[0-9A-Za-z]'),
                              ),
                              UpperCaseTextFormatter(),
                              CedulaNiInputFormatter(),
                            ],
                            validator: ValidacionesProspectoNi.cedula,
                            onChanged: (v) => cubit.onFieldChanged(
                              () => cubit.state.copyWith(cedula: v),
                            ),
                          ),
                        ],
                      ),
                      SectionBlockWidget(
                        label: 'CONTACTO',
                        children: [
                          _Texto(
                            title: 'Celular',
                            isRequired: true,
                            initialValue: state.celular,
                            icon: Icons.smartphone_rounded,
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            hintText: '8 dígitos',
                            maxLength: ValidacionesProspectoNi.largoTelefono,
                            validarAlEscribir: true,
                            validator: ValidacionesProspectoNi.celular,
                            onChanged: (v) => cubit.onFieldChanged(
                              () => cubit.state.copyWith(celular: v),
                            ),
                          ),
                          _Texto(
                            title: 'Teléfono',
                            initialValue: state.telefono,
                            icon: Icons.phone_outlined,
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            hintText: '8 dígitos',
                            maxLength: ValidacionesProspectoNi.largoTelefono,
                            validarAlEscribir: true,
                            validator: ValidacionesProspectoNi.telefono,
                            onChanged: (v) => cubit.onFieldChanged(
                              () => cubit.state.copyWith(telefono: v),
                            ),
                          ),
                        ],
                      ),
                      SectionBlockWidget(
                        label: 'UBICACIÓN',
                        children: [
                          CatalogoValorNacionalidad(
                            codigo: 'DEP',
                            where: _paisNicaragua,
                            title: 'Departamento *',
                            hintText: 'Selecciona una opción',
                            validator: (v) =>
                                ClassValidator.validateRequired(v?.valor),
                            onChanged: (v) => cubit.onFieldChanged(
                              () => cubit.state.copyWith(
                                departamentoCodigo: v?.valor ?? '',
                                municipioCodigo: '',
                              ),
                            ),
                          ),
                          if (state.departamentoCodigo.isNotEmpty)
                            CatalogoValorNacionalidad(
                              // La key recrea el selector (sin selección) al
                              // cambiar el departamento.
                              key: ValueKey('mun-${state.departamentoCodigo}'),
                              codigo: 'MUN',
                              where: state.departamentoCodigo,
                              title: 'Municipio *',
                              hintText: 'Selecciona una opción',
                              validator: (v) =>
                                  ClassValidator.validateRequired(v?.valor),
                              onChanged: (v) => cubit.onFieldChanged(
                                () => cubit.state.copyWith(
                                  municipioCodigo: v?.valor ?? '',
                                ),
                              ),
                            ),
                          _Texto(
                            title: 'Dirección',
                            initialValue: state.direccion,
                            icon: Icons.home_outlined,
                            maxLength: 300,
                            onChanged: (v) => cubit.onFieldChanged(
                              () => cubit.state.copyWith(direccion: v),
                            ),
                          ),
                          _Texto(
                            title: 'Barrio',
                            initialValue: state.barrio,
                            icon: Icons.location_city_outlined,
                            maxLength: 150,
                            onChanged: (v) => cubit.onFieldChanged(
                              () => cubit.state.copyWith(barrio: v),
                            ),
                          ),
                        ],
                      ),
                      SectionBlockWidget(
                        label: 'PROSPECCIÓN',
                        children: [
                          ProspectoOpcionField(
                            title: 'Origen',
                            opciones: state.origenes,
                            valor: state.origen,
                            onChanged: (o) => cubit.onFieldChanged(
                              () => cubit.state.copyWith(origen: o.valor),
                            ),
                          ),
                          // Temporal: `ESTADOPROSPECCION` deshabilitado; el
                          // body manda `CrearProspectoNiCubit.estadoPorDefecto`.
                          // ProspectoOpcionField(
                          //   title: 'Estado',
                          //   opciones: estados,
                          //   valor: state.estadoCodigo,
                          //   onChanged: (o) => cubit.onFieldChanged(
                          //     () => cubit.state.copyWith(estadoCodigo: o.valor),
                          //   ),
                          // ),
                          _Texto(
                            title: 'Observación',
                            initialValue: state.observacion,
                            icon: Icons.notes_rounded,
                            maxLength: 500,
                            onChanged: (v) => cubit.onFieldChanged(
                              () => cubit.state.copyWith(observacion: v),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            _BotonGuardar(onPressed: _guardar),
          ],
        );
      },
    );
  }
}

/// `OutlineTextfieldWidget` sin su padding propio, porque
/// `SectionBlockWidget` ya pone el margen lateral.
class _Texto extends StatelessWidget {
  final String title;
  final String? hintText;
  final bool isRequired;
  final String initialValue;
  final IconData icon;
  final int maxLength;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final ValueChanged<String> onChanged;
  final bool validarAlEscribir;

  const _Texto({
    required this.title,
    this.hintText,
    this.isRequired = false,
    required this.initialValue,
    required this.icon,
    this.maxLength = 500,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.validator,
    required this.onChanged,
    this.validarAlEscribir = false,
  });

  @override
  Widget build(BuildContext context) {
    return OutlineTextfieldWidget(
      title: isRequired ? '$title *' : title,
      hintText: hintText ?? 'Ingresa ${title.toLowerCase()}',
      initialValue: initialValue,
      icon: Icon(icon),
      maxLength: maxLength,
      textInputType: keyboardType,
      inputFormatters: inputFormatters,
      validator: (value) => validator?.call(value?.toString()),
      autovalidateMode:
          validarAlEscribir ? AutovalidateMode.onUserInteraction : null,
      onChange: (value) => onChanged(value?.toString() ?? ''),
      padding: EdgeInsets.zero,
      marginTop: 0,
    );
  }
}

class _BotonGuardar extends StatelessWidget {
  final VoidCallback onPressed;

  const _BotonGuardar({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: const BoxDecoration(
        color: RedesignColors.surface,
        border: Border(top: BorderSide(color: RedesignColors.border)),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: RedesignColors.teal,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: const Text(
            'Guardar',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
