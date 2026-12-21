import 'package:core_financiero_app/src/config/helpers/class_validator/class_validator.dart';
import 'package:core_financiero_app/src/config/helpers/select_date/select_date_helper.dart';
import 'package:core_financiero_app/src/config/helpers/snackbar/custom_snackbar.dart';
import 'package:core_financiero_app/src/config/helpers/uppercase_text/uppercase_text_formatter.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/datasource/comite/comite__approved_grupal_schema.dart';
import 'package:core_financiero_app/src/datasource/comite/comite_solicitud_response.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/catalogo_frecuencia_pago/catalogo_frecuencia_pago.dart';
import 'package:core_financiero_app/src/domain/repository/comite/hn/comite_repository_hn.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:core_financiero_app/src/presentation/screens/cartera/comite/hn/v2_servicios_comite_grupal_screen.dart';
import 'package:core_financiero_app/src/presentation/widgets/forms/outline_textfield_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custon_elevated_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/catalogo_frecuencia_pago_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/fuentes_financiamientos_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/search_dropdown_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/tipos_credito_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/search/sheet_search_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/switch/custom_switch.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/section_block_widget.dart';
import 'package:core_financiero_app/src/utils/extensions/catalogo_type/catalogo_type.dart';
import 'package:core_financiero_app/src/utils/extensions/date/date_extension.dart';
import 'package:core_financiero_app/src/utils/extensions/string/string_extension.dart';
import 'package:dismissible_page/dismissible_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';

import '../../../bloc/comite/comite_create_servicios/comite_create_servicios_cubit.dart';
import '../../../bloc/comite/comite_servicios/comite_servicios_cubit.dart';
import '../../../bloc/comite/v2_comite_calculo_datos_grupal/v2_comite_calculo_datos_grupal_cubit.dart';
import '../../../bloc/comite/v2_comite_configuration_grupal/v2_comite_configuration_grupal_cubit.dart';
import '../../../bloc/comite/v2_comite_solicitudes_grupales/v2_comite_solicitudes_grupales_cubit.dart';

class IntegranteDataForm extends StatefulWidget {
  final ComiteSolicitudResponse data;
  final String tipoSolicitud;
  final int numeroSolicitud;
  final int actaId;

  const IntegranteDataForm({
    super.key,
    required this.data,
    required this.tipoSolicitud,
    required this.numeroSolicitud,
    required this.actaId,
  });

  @override
  State<IntegranteDataForm> createState() => _IntegranteDataFormState();
}

class _IntegranteDataFormState extends State<IntegranteDataForm> {
  final formKey = GlobalKey<FormState>();
  num? monto;
  Item? sector;
  ActiivdadCNBS? actividad;
  bool esReestructuracion = false;
  bool alVencimiento = false;
  bool cuotaNivelada = false;
  bool mantienesTasa = false;
  bool financiaComisionYSeguros = false;
  int plazoMeses = 0;
  Item? producto;
  bool usaConfiguracionCompartida = true;
  int? periodoGracia;
  Item? fuenteFinanciamiento;
  DateTime? fechaPrimerPago;
  Item? monedaDesembolso;
  Item? tipoDesembolso;
  CatalogoFrecuenciaItem? formaPago;
  CatalogoFrecuenciaItem? periodicidadPrincipal;
  CatalogoFrecuenciaItem? periodicidadInteres;
  Item? tipoCredito;
  Item? tipoPrograma;
  String? observacion;
  @override
  void initState() {
    super.initState();
    monto = widget.data.data.monto?.toDouble();
    esReestructuracion = widget.data.data.esReestructuracion ?? false;
    alVencimiento = widget.data.data.alVencimiento ?? false;
    financiaComisionYSeguros = widget.data.data.comisionFinanciada ?? false;
    cuotaNivelada = true;
    sector = Item(
      name: widget.data.data.sectorNombre ?? '',
      value: widget.data.data.sectorCodigo,
    );
    actividad = ActiivdadCNBS(
      valor: widget.data.data.actividadCodigo ?? '',
      nombre: widget.data.data.actividadNombre ?? '',
      esAPNFD: false,
    );
    plazoMeses = widget.data.data.plazoSolicitud ?? 0;
    producto = Item(
      name: widget.data.data.nombreProducto ?? '',
      value: widget.data.data.codigoProducto ?? '',
    );
    usaConfiguracionCompartida =
        widget.data.data.usaConfiguracionCompartida ?? true;
    periodoGracia = widget.data.data.periodoGracia ?? 0;
    plazoMeses = widget.data.data.plazoSolicitud ?? 0;
    fuenteFinanciamiento = Item(
      name: widget.data.data.fuenteFinanciamientoNombre ?? '',
      value: widget.data.data.fuenteFinanciamientoCodigo ?? '',
    );
    fechaPrimerPago = widget.data.data.fechaPrimerPago;
    monedaDesembolso = Item(
      name: widget.data.data.monedaNombre ?? '',
      value: widget.data.data.monedaCodigo ?? '',
    );
    tipoDesembolso = Item(
      name: widget.data.data.tipoDesembolsoNombre ??
          'TRANSFERENCIA BANCARIA A MICREDITO',
      value: widget.data.data.tipoDesembolsoCodigo ?? 'TRANSFERENCIAMICREDITO',
    );
    formaPago = CatalogoFrecuenciaItem(
      valor: widget.data.data.formaDePagoCodigo ?? 'MEN',
      nombre: widget.data.data.formaDePagoNombre ?? 'MENSUAL',
      meses: '',
    );
    periodicidadPrincipal = CatalogoFrecuenciaItem(
      valor: widget.data.data.periodicidadPrincipalCodigo ?? '',
      nombre: widget.data.data.periodicidadPrincipalNombre ?? '',
      meses: '',
    );
    periodicidadInteres = CatalogoFrecuenciaItem(
      valor: widget.data.data.periodicidadInteresCodigo ?? '',
      nombre: widget.data.data.periodicidadInteresNombre ?? '',
      meses: '',
    );
    tipoCredito = Item(
      name: widget.data.data.tipoCreditoNombre ?? '',
      value: widget.data.data.tipoCreditoNombre ?? '',
    );
    tipoPrograma = Item(
      name: widget.data.data.tipoProgramaNombre ?? '',
      value: widget.data.data.tipoProgramaCodigo ?? '',
    );
    observacion = widget.data.data.observacion;
  }

  @override
  Widget build(BuildContext context) {
    final configCubit = context.watch<V2ComiteConfigurationGrupalCubit>();
    final calculoCubit = context.read<V2ComiteCalculoDatosGrupalCubit>();

    return BlocConsumer<V2ComiteCalculoDatosGrupalCubit,
        V2ComiteCalculoDatosGrupalState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.numeroSolicitud == widget.numeroSolicitud,
      listener: (context, state) {
        if (state.status == Status.done) {
          _handleSubmission(
            context,
            configCubit,
            state.data?.data.interes.tasaInteresCorriente.toDouble() ?? 0,
            state.data?.data.interes.tasaInteresMoratorio.toDouble() ?? 0,
            state.data?.data.comision.tasa ?? 0,
            state.data?.data.comision.monto ?? 0,
            state.data?.data.seguros.vida ?? 0,
          );
        }
        if (state.status == Status.error) {
          showV2CustomSnackbar(
            context,
            title: state.errorMsg,
            type: SnackbarType.error,
          );
        }
      },
      builder: (context, state) {
        // El botón "Verificar integrante" queda fijo abajo, fuera del
        // scroll. Con el teclado abierto, el Scaffold encoge el cuerpo y el
        // botón sube con él, así que no tapa el último campo.
        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 8),
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionBlockWidget(
                        label: 'CONFIGURACIÓN',
                        children: [
                          _SwitchCard(
                            child: CustomSwitch(
                              enabled: false,
                              value: usaConfiguracionCompartida,
                              onChanged: (value) {
                                setState(
                                  () => usaConfiguracionCompartida = value,
                                );
                              },
                              title:
                                  'El cliente usa la configuración compartida?',
                              subtitle:
                                  'La configuración compartida es la configuración que se aplica a todos los integrantes del grupo',
                            ),
                          ),
                        ],
                      ),
                      // Solo con configuración individual.
                      if (!usaConfiguracionCompartida) ...[
                        SectionBlockWidget(
                          label: 'DATOS DEL CRÉDITO',
                          children: _buildDatosCredito(context),
                        ),
                        SectionBlockWidget(
                          label: 'PARÁMETROS DE PAGO',
                          children: _buildParametrosPago(),
                        ),
                      ],
                      SectionBlockWidget(
                        label: 'MONTO Y ACTIVIDAD',
                        children: _buildMainInputs(
                          context,
                          calculoCubit,
                          calculoCubit.state,
                        ),
                      ),
                      SectionBlockWidget(
                        label: 'OPCIONES',
                        children: _buildOpciones(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            _buildSubmitButton(context, state, configCubit),
          ],
        );
      },
    );
  }

  /// Datos del crédito de la configuración individual.
  List<Widget> _buildDatosCredito(BuildContext context) {
    return [
      SearchDropdownWidget(
        key: const Key('productoDropdown'),
        selectedItem: producto,
        validator: (value) => ClassValidator.validateRequired(
          value?.value.toString(),
        ),
        codigo: 'PRODUCTO',
        onChanged: (item) {
          if (item == null) return;
          producto = item;
        },
        title: 'Producto',
      ),
      OutlineTextfieldWidget(
        initialValue: plazoMeses.toString(),
        key: const Key('plazoDropdown'),
        title: 'Plazo en meses',
        padding: _paddingCampo,
        validator: (value) => ClassValidator.validateRequired(value),
        icon: const Icon(
          Icons.schedule_outlined,
          color: RedesignColors.teal,
        ),
        textInputType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
        ],
        onChange: (value) {
          final newValue = toNumericString(value);
          plazoMeses = int.tryParse(newValue) ?? 0;
        },
      ),
      OutlineTextfieldWidget(
        initialValue: periodoGracia?.toString().toNullIfEmptyOrZero(),
        key: const Key('periodoGraciaDropdown'),
        title: 'Periodo de gracia',
        padding: _paddingCampo,
        readOnly: true,
        textInputType: TextInputType.number,
        icon: const Icon(
          Icons.schedule_outlined,
          color: RedesignColors.teal,
        ),
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
        ],
        onChange: (value) {
          final newValue = toNumericString(value);
          periodoGracia = int.tryParse(newValue) ?? 0;
        },
      ),
      FuentesFinanciamientosDropdown(
        selectedItem: fuenteFinanciamiento,
        key: const Key('fuenteFinanciamientoDropdown'),
        isRequired: true,
        onChanged: (item) {
          if (item == null) return;
          fuenteFinanciamiento = item;
        },
        validator: (value) => ClassValidator.validateRequired(value?.value),
      ),
      OutlineTextfieldWidget(
        hintText: fechaPrimerPago?.selectorFormat(),
        key: const Key('fechaPrimerPagoDropdown'),
        title: 'Fecha de primer pago',
        padding: _paddingCampo,
        onTap: () async {
          final date = await pickDate(context, tipo: TipoFecha.primerPago);
          if (date == null) return;
          setState(() => fechaPrimerPago = date);
        },
        validator: (value) =>
            ClassValidator.validateRequired(fechaPrimerPago?.selectorFormat()),
        readOnly: true,
        icon: const Icon(
          Icons.calendar_today_outlined,
          color: RedesignColors.teal,
        ),
        inputFormatters: [
          UpperCaseTextFormatter(),
        ],
        onChange: (value) {},
      ),
    ];
  }

  /// Parámetros de pago de la configuración individual.
  List<Widget> _buildParametrosPago() {
    return [
      SearchDropdownWidget(
        key: const Key('monedaDropdown'),
        selectedItem: monedaDesembolso,
        isRequired: true,
        codigo: 'MONEDA',
        enabled: true,
        title: 'Moneda de desembolso',
        validator: (value) => ClassValidator.validateRequired(value?.value),
        onChanged: (item) {
          if (item == null) return;
          monedaDesembolso = item;
        },
      ),
      SearchDropdownWidget(
        key: const Key('tipoDesembolsoDropdown'),
        selectedItem: tipoDesembolso,
        isRequired: true,
        codigo: CatalogoType.tipoDesembolsos.codigo,
        validator: (value) => ClassValidator.validateRequired(value?.value),
        enabled: true,
        title: 'Tipo Desembolso',
        onChanged: (item) {
          if (item == null) return;
          tipoDesembolso = item;
        },
      ),
      CatalogoFrecuenciaPagoDropdown(
        key: const Key('formaDePagoDropdown'),
        selectedItem: formaPago,
        isRequired: true,
        title: 'Forma de pago',
        validator: (value) => ClassValidator.validateRequired(value?.valor),
        onChanged: (value) {
          if (value == null) return;
          formaPago = value;
        },
      ),
      CatalogoFrecuenciaPagoDropdown(
        key: const Key('periodicidadPrincipalDropdown'),
        selectedItem: periodicidadPrincipal,
        isRequired: true,
        title: 'Periodicidad principal',
        validator: (value) => ClassValidator.validateRequired(value?.valor),
        onChanged: (value) {
          if (value == null) return;
          periodicidadPrincipal = value;
        },
      ),
      CatalogoFrecuenciaPagoDropdown(
        key: const Key('periodicidadInteresDropdown'),
        selectedItem: periodicidadInteres,
        isRequired: true,
        onChanged: (item) {
          if (item == null) return;
          periodicidadInteres = item;
        },
        title: 'Periodicidad interes',
        validator: (value) => ClassValidator.validateRequired(value?.valor),
      ),
      TiposCreditoDropdown(
        key: const Key('tipoCreditoDropdown'),
        selectedItem: tipoCredito,
        // selectedItem: tipoCredito,
        isRequired: true,
        validator: (value) => ClassValidator.validateRequired(value?.name),
        onChanged: (item) {
          if (item == null) return;
          tipoCredito = Item(
            name: item.name,
            value: item.value.toString(),
          );
        },
      ),
      SearchDropdownWidget(
        key: const Key('tipoProgramaDropdown'),
        selectedItem: tipoPrograma,
        isRequired: true,
        // selectedItem: programa,
        codigo: CatalogoType.programa.codigo,
        validator: (value) => ClassValidator.validateRequired(
          value?.value.toString(),
        ),
        title: 'Programa',
        onChanged: (item) {
          if (item == null) return;
          tipoPrograma = item;
        },
      ),
      OutlineTextfieldWidget(
        initialValue: observacion,
        key: const Key('observacionesDropdown'),
        title: 'Observaciones',
        padding: _paddingCampo,
        icon: const Icon(
          Icons.comment,
          color: RedesignColors.teal,
        ),
        inputFormatters: [
          UpperCaseTextFormatter(),
        ],
        onChange: (value) {
          observacion = value;
        },
      ),
    ];
  }

  /// Monto, sector y actividad.
  List<Widget> _buildMainInputs(
    BuildContext context,
    V2ComiteCalculoDatosGrupalCubit cubit,
    V2ComiteCalculoDatosGrupalState state,
  ) {
    return [
      OutlineTextfieldWidget(
        key: const Key('montoDropdown'),
        initialValue: monto?.toCurrencyString(),
        title: 'Monto solicitado',
        hintText: 'Ingrese el monto solicitado',
        padding: _paddingCampo,
        textInputType: TextInputType.number,
        inputFormatters: [
          CurrencyInputFormatter(),
        ],
        isRequired: true,
        icon: const Icon(Icons.wallet, color: RedesignColors.green),
        onChange: (value) {
          final newValue = toNumericString(value, allowPeriod: true);

          setState(() {
            monto = num.tryParse(newValue);
          });

          cubit.onFieldChanged(
            () => state.copyWith(monto: num.tryParse(newValue)),
          );
        },
      ),
      SearchDropdownWidget(
        key: const Key('sectorDropdown'),
        isRequired: true,
        title: 'Sector',
        codigo: CatalogoType.sectorEconomico.codigo,
        validator: (v) => ClassValidator.validateRequired(v?.value),
        selectedItem: sector,
        onChanged: (item) {
          if (item == null) return;
          sector = item;
        },
      ),
      CatalogoActividadesCNBSDropdown(
        key: const Key('actividadDropdown'),
        selectedItem: actividad,
        enabled: true,
        hintText: 'Selecciona una actividad',
        isRequired: true,
        title: 'Actividad',
        onChanged: (item) {
          if (item == null) return;
          actividad = item;
        },
      ),
    ];
  }

  /// Al vencimiento y cuota nivelada.
  List<Widget> _buildOpciones() {
    return [
      // CustomSwitch(
      //   value: esReestructuracion,
      //   subtitle: 'Si es un acta de reestructuración?',
      //   title: 'Es Reestructuración',
      //   onChanged: (v) {
      //     // setState(() {
      //     //   esReestructuracion = v;
      //     // });
      //   },
      // ),
      _SwitchCard(
        child: CustomSwitch(
          value: alVencimiento,
          subtitle: 'Si es un acta de al vencimiento?',
          title: 'Al vencimiento',
          onChanged: (v) {
            setState(() {
              alVencimiento = v;
            });
          },
        ),
      ),
      // const Divider(),
      // CustomSwitch(
      //   title: 'Mantener tasa interés anterior',
      //   value: mantienesTasa,
      //   onChanged: (v) {
      //     setState(() {
      //       mantienesTasa = v;
      //     });
      //   },
      //   subtitle: 'Si se mantiene la tasa de interés?',
      // ),
      // const Divider(),
      // CustomSwitch(
      //   title: 'Financiar comision y seguros',
      //   subtitle: 'Si se financia la comisión y los seguros?',
      //   value: financiaComisionYSeguros,
      //   onChanged: (v) {
      //     setState(() {
      //       financiaComisionYSeguros = v;
      //     });
      //   },
      // ),
      _SwitchCard(
        child: CustomSwitch(
          title: 'Cuota nivelada',
          subtitle: 'Cuota nivelada',
          value: cuotaNivelada,
          onChanged: (v) {
            setState(() {
              cuotaNivelada = v;
            });
          },
        ),
      ),
    ];
  }

  /// Plazo con el que se aprueba el acta: el de la configuración compartida
  /// o el individual del integrante. Se usa en el cálculo, al cargar los
  /// servicios y al crearlos, para que coincidan.
  int _plazoEfectivo(V2ComiteConfigurationGrupalState config) =>
      usaConfiguracionCompartida ? config.plazo : plazoMeses;

  Widget _buildSubmitButton(
    BuildContext context,
    V2ComiteCalculoDatosGrupalState state,
    V2ComiteConfigurationGrupalCubit configCubit,
  ) {
    final isLoading = state.status == Status.inProgress;

    // Barra fija abajo. SafeArea respeta el padding del sistema y lo suelta
    // cuando el teclado está abierto.
    return Container(
      decoration: const BoxDecoration(
        color: RedesignColors.surface,
        border: Border(top: BorderSide(color: RedesignColors.border)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: SafeArea(
        top: false,
        child: CustomElevatedButton(
          enabled: !isLoading,
          icon: isLoading
              ? const SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(
                    strokeWidth: 4,
                    color: RedesignColors.surface,
                  ),
                )
              : const Icon(Icons.check_circle, color: RedesignColors.surface),
          color: RedesignColors.green,
          text: isLoading ? 'Verificando...' : 'Verificar integrante',
          onPressed: () {
            if (!formKey.currentState!.validate()) return;
            if (!configCubit.state.dataAreLoaded) {
              showV2CustomSnackbar(
                context,
                title: 'Verificación incompleta',
                type: SnackbarType.warning,
                message:
                    'Es necesario crear la configuración compartida para continuar.',
              );

              return;
            }
            if (configCubit.state.hayCambiosSinGuardar) {
              showV2CustomSnackbar(
                context,
                title: 'Configuración sin guardar',
                type: SnackbarType.warning,
                message:
                    'Guarda la configuración compartida antes de verificar.',
              );
              return;
            }
            final config = configCubit.state;
            final compartida = usaConfiguracionCompartida;
            context.read<V2ComiteCalculoDatosGrupalCubit>().calcularDatos(
                  esMantieneTasa: mantienesTasa,
                  esReestructuracion: esReestructuracion,
                  financiaComisionYSeguros: financiaComisionYSeguros,
                  monto: monto ?? 0,
                  actaID: widget.data.data.id ?? 0,
                  numeroSolicitud: widget.numeroSolicitud,
                  comisionSegurosFinanciado: 0,
                  fechaPrimerPago: compartida
                      ? config.fechaPrimerPago
                      : (fechaPrimerPago?.toIso8601String() ??
                          config.fechaPrimerPago),
                  formaPagoCodigo: compartida
                      ? config.formaDePagoCodigo
                      : (formaPago?.valor ?? config.formaDePagoCodigo),
                  monedaCodigo: compartida
                      ? config.monedaCodigo
                      : (monedaDesembolso?.value ?? config.monedaCodigo),
                  plazoMeses: _plazoEfectivo(config),
                  productoCodigo: compartida
                      ? config.productoCodigo
                      : (producto?.value ?? config.productoCodigo),
                  paisCodigo: 'HN',
                  tipoCobroSaldoDeudorCodigo:
                      widget.data.data.formaCobroSaldoDeudorCodigo ?? '',
                );
          },
        ),
      ),
    );
  }

  Future<void> _handleSubmission(
    BuildContext context,
    V2ComiteConfigurationGrupalCubit config,
    double interesCorriente,
    double interesMoratorio,
    double porcentajeComision,
    double comisionSegurosFinanciado,
    double seguroMemorialMensual,
  ) async {
    final data = widget.data.data;
    final state = config.state;
    final plazo = _plazoEfectivo(state);

    final member = ComiteGroupMember(
      numeroSolicitud: widget.numeroSolicitud,
      tipoSolicitudCodigo: widget.tipoSolicitud,
      observacion:
          usaConfiguracionCompartida ? state.observacion : (observacion ?? ''),
      formaPagoCodigo: usaConfiguracionCompartida
          ? state.formaDePagoCodigo
          : formaPago!.valor,
      productoCodigo:
          usaConfiguracionCompartida ? state.productoCodigo : producto?.value,
      modificaActa: GrupalModificaActa(
        usaConfiguracionCompartida: usaConfiguracionCompartida,
        tipoCreditoNombre: usaConfiguracionCompartida
            ? state.tipoCreditoNombre
            : (tipoCredito?.name ?? ''),
        tipoProgramaCodigo: usaConfiguracionCompartida
            ? state.tipoProgramaCodigo
            : tipoPrograma?.value ?? '',
        monto: monto ?? 0,
        montoSeguro: data.montoSeguroVida ?? 0,
        plazo: plazo,
        sectorCodigo: sector?.value ?? '',
        actividadCodigo: actividad?.valor ?? '',
        fuenteFinanciamientoCodigo: usaConfiguracionCompartida
            ? state.fuenteFinanciamientoCodigo
            : fuenteFinanciamiento!.value,
        monedaDesembolsoCodigo: usaConfiguracionCompartida
            ? state.monedaCodigo
            : monedaDesembolso!.value,
        tipoDesembolsoCodigo: usaConfiguracionCompartida
            ? state.tipoDesembolsoCodigo
            : tipoDesembolso?.value,
        promotorId: data.oficialCreditoID ?? 0,
        esReestructurado: esReestructuracion,
        cuotaNivelada: cuotaNivelada,
        montoSinComision: monto ?? 0,
        periodoGracia: usaConfiguracionCompartida
            ? state.periodoGracia
            : (periodoGracia ?? 0),
        porcentajeComision: porcentajeComision,
        tasaInteresCorriente: interesCorriente,
        tasaInteresMoratorio: interesMoratorio,
        comisionFinanciada: false,
        esRetencion: false,
        seguroMemorialMensual: seguroMemorialMensual,
      ),
      insertaAprobacion: GrupalInsertaAprobacion(
        periodicidadPrinicipalCodigo: usaConfiguracionCompartida
            ? state.periodicidadPrincipalCodigo
            : periodicidadPrincipal!.valor,
        periodicidadInteresCodigo: usaConfiguracionCompartida
            ? state.periodicidadInteresCodigo
            : periodicidadInteres!.valor,
        alVencimiento: data.alVencimiento ?? false,
        fechaAprobacion: DateTime.now(),
        aprobacionDigital: false,
        esRecalculado: false,
      ),
    );

    final isServicesCreated = await context.pushTransparentRoute(
          MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) => ComiteServiciosCubit(
                  ComiteRepositoryHNImpl(),
                )..getComiteServicios(
                    comiteId: data.id ?? 0,
                    numeroSolicitud: widget.numeroSolicitud,
                    plazoCredito: plazo,
                    montoCredito: monto?.toDouble() ?? 0,
                    capitalAdeudado: 0,
                    primaSegurosDanios: 0,
                    tipoSolicitud: widget.tipoSolicitud,
                  ),
              ),
              BlocProvider(
                create: (_) =>
                    ComiteCreateServiciosCubit(ComiteRepositoryHNImpl()),
              ),
            ],
            child: V2ServiciosComiteGrupalScreen(
              comiteId: data.id ?? 0,
              monto: monto?.toDouble() ?? 0,
              plazoCredito: plazo,
            ),
          ),
          backgroundColor: const Color(0xffF1F1F1),
        ) ??
        false;

    if (!context.mounted) return;

    if (!isServicesCreated) {
      showV2CustomSnackbar(
        context,
        title: 'Acta no verificada',
        type: SnackbarType.error,
        message: 'Debes crear los servicios para poder verificar el acta',
      );
      return;
    }

    final reemplazo =
        context.read<V2ComiteSolicitudesGrupalesCubit>().upsertMember(member);

    showV2CustomSnackbar(
      context,
      title: reemplazo ? 'Acta actualizada' : 'Acta verificada',
      type: SnackbarType.success,
      message: reemplazo
          ? 'Se reemplazó la verificación anterior del integrante'
          : 'Acta verificada con éxito',
    );
  }
}

/// Padding horizontal de los `OutlineTextfieldWidget` dentro de un
/// `SectionBlockWidget` (que ya pone 20 px): 5 px, igual que los dropdowns.
const _paddingCampo = EdgeInsets.symmetric(horizontal: 5, vertical: 5);

/// Contenedor v2 de un `CustomSwitch` (superficie blanca con borde).
class _SwitchCard extends StatelessWidget {
  final Widget child;
  const _SwitchCard({required this.child});

  @override
  Widget build(BuildContext context) {
    // Material propio para que el tile y el ripple del SwitchListTile se
    // pinten dentro de la tarjeta.
    return Material(
      color: RedesignColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: RedesignColors.border),
      ),
      child: child,
    );
  }
}
