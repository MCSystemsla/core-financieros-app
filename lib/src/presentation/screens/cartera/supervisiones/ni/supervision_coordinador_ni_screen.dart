import 'package:core_financiero_app/src/config/helpers/uppercase_text/uppercase_text_formatter.dart';
import 'package:core_financiero_app/src/config/helpers/supervisiones/supervision_ni_formulario.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/datasource/supervisiones/ni/supervision_data_ni.dart';
import 'package:core_financiero_app/src/domain/repository/supervisiones/ni/supervisiones_repository_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/supervisiones/ni/supervision_montos_ni/supervision_montos_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/screens/cartera/supervisiones/ni/supervision_ni_catalogos.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/campo_texto_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/catalogos_credito_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/seccion_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/supervisiones/ni/supervision_form_ni_scaffold.dart';
import 'package:core_financiero_app/src/presentation/widgets/supervisiones/ni/supervision_ni_widgets.dart';
import 'package:core_financiero_app/src/presentation/screens/solicitudes/ni/crear_solicitud_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';

/// Supervisión de coordinador o regional (NI). Ambas usan el mismo body; solo
/// cambia el endpoint y los textos.
class SupervisionCoordinadorNiScreen extends StatefulWidget {
  final SupervisionDataNi data;
  final String nombreCoordinador;
  final int numeroSolicitud;

  /// Código ya normalizado (`NUEVAMENOR`, `ASAL`, `REPRESTAMO`).
  final String tipoSolicitud;
  final bool esRegional;

  const SupervisionCoordinadorNiScreen({
    super.key,
    required this.data,
    required this.nombreCoordinador,
    required this.numeroSolicitud,
    required this.tipoSolicitud,
    this.esRegional = false,
  });

  @override
  State<SupervisionCoordinadorNiScreen> createState() =>
      _SupervisionCoordinadorNiScreenState();
}

class _SupervisionCoordinadorNiScreenState
    extends State<SupervisionCoordinadorNiScreen> {
  final _borrador = BorradorCoordinadorNi();
  late final _montosCubit =
      SupervisionMontosNiCubit(SupervisionesRepositoryNiImpl())
        ..cargar(numeroSolicitud: widget.numeroSolicitud);
  late final _producto = productoInicialSupervisionNi(widget.data.producto);
  late final _frecuencia =
      frecuenciaInicialSupervisionNi(widget.data.frecuenciaCodigo);

  @override
  void initState() {
    super.initState();
    final data = widget.data;
    _borrador
      ..tiempoNegocio = (data.tiempoActividad ?? '').trim()
      ..monto = data.monto
      ..plazo = data.plazoSolicitud
      ..productoCodigo = _producto?.value
      ..frecuenciaCodigo = _frecuencia?.valor;
  }

  @override
  void dispose() {
    _montosCubit.close();
    super.dispose();
  }

  void _set(VoidCallback cambio) => setState(cambio);

  @override
  Widget build(BuildContext context) {
    final tipo = widget.esRegional ? 'regional' : 'de coordinador';
    return BlocProvider.value(
      value: _montosCubit,
      child: SupervisionFormNiScaffold(
        titulo: 'Supervisión $tipo',
        tipoEnvio: tipo,
        data: widget.data,
        tieneDatos: () => _borrador.tieneDatos,
        steps: const [
          'Datos de la solicitud',
          'Aspectos cualitativos',
          'Aspectos cuantitativos',
          'Propuesta',
        ],
        enviar: (cubit) {
          final request = _borrador.toRequest(
            numeroSolicitud: widget.numeroSolicitud,
            tipoSolicitud: widget.tipoSolicitud,
          );
          return widget.esRegional
              ? cubit.crearRegional(request)
              : cubit.crearCoordinador(request);
        },
        paginas: (control) => [
          PasoSupervisionNi(
            onSiguiente: (_) => control.siguiente(),
            children: [
              DatosSolicitudSupervisionNi(
                data: widget.data,
                nombreCoordinador: widget.nombreCoordinador,
              ),
            ],
          ),
          PasoSupervisionNi(
            onAtras: control.anterior,
            onSiguiente: (valido) {
              if (valido) control.siguiente();
            },
            children: _cualitativos(),
          ),
          PasoSupervisionNi(
            onAtras: control.anterior,
            onSiguiente: (valido) {
              if (valido) control.siguiente();
            },
            children: _cuantitativos(),
          ),
          PasoSupervisionNi(
            onAtras: control.anterior,
            textoSiguiente: 'Enviar supervisión',
            onSiguiente: (valido) {
              if (valido) control.enviar();
            },
            children: _propuesta(),
          ),
        ],
      ),
    );
  }

  Widget _calificacion({
    required String titulo,
    required CalificacionNi? valor,
    required ValueChanged<CalificacionNi> onChanged,
    String Function(CalificacionNi) etiqueta = nombreCalificacionNi,
  }) =>
      OpcionesSupervisionNi<CalificacionNi>(
        titulo: titulo,
        opciones: CalificacionNi.values,
        etiqueta: etiqueta,
        valor: valor,
        onChanged: (v) => _set(() => onChanged(v)),
      );

  Widget _siNoNa({
    required String titulo,
    String? detalle,
    required SiNoNaNi? valor,
    required ValueChanged<SiNoNaNi> onChanged,
  }) =>
      OpcionesSupervisionNi<SiNoNaNi>(
        titulo: titulo,
        detalle: detalle,
        opciones: SiNoNaNi.values,
        etiqueta: nombreSiNoNaNi,
        valor: valor,
        onChanged: (v) => _set(() => onChanged(v)),
      );

  Widget _texto({
    required String titulo,
    required String inicial,
    required int maximo,
    required ValueChanged<String> onChanged,
    String? hint,
    bool requerido = false,
  }) =>
      CampoTextoSolicitudNi(
        title: titulo,
        hintText: hint ??
            (requerido ? 'Ingresa ${titulo.toLowerCase()}' : 'Opcional'),
        isRequired: requerido,
        validator: requerido
            ? (v) =>
                '${v ?? ''}'.trim().isEmpty ? 'Este campo es obligatorio' : null
            : null,
        initialValue: inicial,
        maxLength: maximo,
        padding: EdgeInsets.zero,
        inputFormatters: [UpperCaseTextFormatter()],
        // Sin setState: el borrador se lee al validar y al enviar.
        onChange: (v) => onChanged('${v ?? ''}'),
      );

  List<Widget> _cualitativos() {
    final b = _borrador;
    return [
      SeccionSolicitudNi(
        titulo: 'Buró de crédito',
        icono: Icons.account_balance_outlined,
        children: [
          _calificacion(
            titulo: 'Referencias en el buró de crédito',
            valor: b.buroCredito,
            onChanged: (v) => b.buroCredito = v,
          ),
        ],
      ),
      for (final n in [1, 2])
        SeccionSolicitudNi(
          titulo: 'Referencia en la comunidad $n',
          icono: Icons.groups_outlined,
          color: RedesignColors.teal,
          colorFondo: RedesignColors.tealTint,
          children: [
            _texto(
              titulo: 'Nombre',
              inicial: n == 1 ? b.nombreRefComunidad1 : b.nombreRefComunidad2,
              maximo: LimitesSupervisionNi.nombreReferencia,
              requerido: true,
              onChanged: (v) => n == 1
                  ? b.nombreRefComunidad1 = v
                  : b.nombreRefComunidad2 = v,
            ),
            _texto(
              titulo: 'Dirección',
              inicial:
                  n == 1 ? b.direccionRefComunidad1 : b.direccionRefComunidad2,
              maximo: LimitesSupervisionNi.direccionReferencia,
              requerido: true,
              onChanged: (v) => n == 1
                  ? b.direccionRefComunidad1 = v
                  : b.direccionRefComunidad2 = v,
            ),
            _calificacion(
              titulo: 'La referencia es',
              valor: n == 1 ? b.referenciaComunidad1 : b.referenciaComunidad2,
              onChanged: (v) => n == 1
                  ? b.referenciaComunidad1 = v
                  : b.referenciaComunidad2 = v,
            ),
          ],
        ),
      SeccionSolicitudNi(
        titulo: 'Vivienda y negocio',
        icono: Icons.storefront_outlined,
        color: RedesignColors.purple,
        colorFondo: RedesignColors.purpleTint,
        children: [
          OpcionesSupervisionNi<ViviendaNi>(
            titulo: 'Tipo de vivienda',
            detalle: (widget.data.tipoVivienda ?? '').trim().isEmpty
                ? null
                : 'En la solicitud: ${widget.data.tipoVivienda}',
            opciones: ViviendaNi.values,
            etiqueta: nombreViviendaNi,
            valor: b.vivienda,
            onChanged: (v) => _set(() => b.vivienda = v),
          ),
          _texto(
            titulo: 'Tiempo en el negocio',
            hint: 'Ej. 3 años',
            inicial: b.tiempoNegocio,
            maximo: LimitesSupervisionNi.tiempoNegocio,
            onChanged: (v) => b.tiempoNegocio = v,
          ),
          _calificacion(
            titulo: 'Conocimiento del negocio',
            etiqueta: nombreNivelNi,
            valor: b.conocimientoNegocio,
            onChanged: (v) => b.conocimientoNegocio = v,
          ),
        ],
      ),
    ];
  }

  List<Widget> _cuantitativos() {
    final b = _borrador;
    final data = widget.data;
    return [
      BlocBuilder<SupervisionMontosNiCubit, SupervisionMontosNiState>(
        builder: (context, state) {
          final m = state.montos;
          String? detalle(num? Function() monto) => switch (state.status) {
                Status.done => 'Análisis: ${montoSupervisionNi(monto())}',
                Status.error => 'Análisis: no se pudo cargar el monto',
                _ => 'Análisis: cargando…',
              };
          return SeccionSolicitudNi(
            titulo: 'Análisis del asesor',
            icono: Icons.query_stats_outlined,
            children: [
              if (state.status == Status.error)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'No se pudieron cargar los montos del análisis.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: RedesignColors.inkMuted,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => context
                            .read<SupervisionMontosNiCubit>()
                            .cargar(numeroSolicitud: widget.numeroSolicitud),
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                ),
              _siNoNa(
                titulo: 'Nivel de ventas acorde con el análisis del asesor',
                detalle: detalle(() => m?.nivelVentas),
                valor: b.nivelVentasAcorde,
                onChanged: (v) => b.nivelVentasAcorde = v,
              ),
              _siNoNa(
                titulo: 'Costo de venta adecuado',
                detalle: detalle(() => m?.costoVenta),
                valor: b.costoVentaAdecuado,
                onChanged: (v) => b.costoVentaAdecuado = v,
              ),
              _siNoNa(
                titulo: 'Disponible acorde a la realidad del cliente',
                detalle: detalle(() => m?.disponibleCliente),
                valor: b.realidadCliente,
                onChanged: (v) => b.realidadCliente = v,
              ),
            ],
          );
        },
      ),
      SeccionSolicitudNi(
        titulo: 'Política de crédito',
        icono: Icons.rule_outlined,
        color: RedesignColors.teal,
        colorFondo: RedesignColors.tealTint,
        children: [
          _siNoNa(
            titulo: 'Razón cuota aplica según política de crédito',
            detalle: data.cuota == null
                ? 'Cuota: sin calcular para Nicaragua'
                : 'Cuota: ${montoSupervisionNi(data.cuota)}',
            valor: b.razonCuota,
            onChanged: (v) => b.razonCuota = v,
          ),
          CampoTextoSolicitudNi(
            title: 'Monto de la razón cuota',
            hintText: 'Ingresa el monto',
            isRequired: true,
            padding: EdgeInsets.zero,
            initialValue: textoMontoSupervisionNi(b.razonCuotaMonto),
            textInputType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [CurrencyInputFormatter()],
            validator: (v) =>
                validarMontoSupervisionNi(v?.toString(), permitirCero: true),
            onChange: (v) => b.razonCuotaMonto = leerMontoSupervisionNi(v),
          ),
          _siNoNa(
            titulo: 'Razón de endeudamiento aplica según política',
            detalle: data.razonEndeudamiento == null
                ? 'Razón: sin calcular para Nicaragua'
                : 'Razón: ${data.razonEndeudamiento}',
            valor: b.razonEndeudamiento,
            onChanged: (v) => b.razonEndeudamiento = v,
          ),
          _siNoNa(
            titulo: 'Garantía revisada',
            valor: b.garantiaRevisada,
            onChanged: (v) => b.garantiaRevisada = v,
          ),
          _siNoNa(
            titulo: 'Fiador revisado',
            valor: b.fiadorRevisado,
            onChanged: (v) => b.fiadorRevisado = v,
          ),
        ],
      ),
    ];
  }

  List<Widget> _propuesta() {
    final b = _borrador;
    final data = widget.data;
    return [
      SeccionSolicitudNi(
        titulo: 'Propuesta',
        icono: Icons.request_quote_outlined,
        children: [
          CampoTextoSolicitudNi(
            title: 'Monto',
            hintText: 'Ingresa el monto',
            isRequired: true,
            padding: EdgeInsets.zero,
            initialValue: textoMontoSupervisionNi(b.monto),
            textInputType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [CurrencyInputFormatter()],
            validator: (v) => validarMontoSupervisionNi(v?.toString()),
            onChange: (v) => b.monto = leerMontoSupervisionNi(v),
          ),
          CampoTextoSolicitudNi(
            title: 'Plazo en meses',
            hintText: 'Ingresa el plazo',
            isRequired: true,
            padding: EdgeInsets.zero,
            initialValue: b.plazo?.toString() ?? '',
            textInputType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(3),
            ],
            validator: (v) => validarPlazoSupervisionNi(v?.toString()),
            onChange: (v) => b.plazo = int.tryParse(v.trim()),
          ),
          ProductoSolicitudNi(
            title: 'Producto',
            typeForm: TypeForm.nueva,
            selectedItem: _producto,
            validator: (item) =>
                b.productoCodigo == null ? 'Selecciona el producto' : null,
            onChanged: (item) {
              if (item == null) return;
              _set(() => b.productoCodigo = item.value);
            },
          ),
          if (_producto == null && (data.producto ?? '').trim().isNotEmpty)
            Text(
              'En la solicitud: ${data.producto}',
              style: const TextStyle(
                fontSize: 12.5,
                color: RedesignColors.inkMuted,
              ),
            ),
          FrecuenciaPagoSolicitudNi(
            title: 'Frecuencia de pago',
            selectedItem: _frecuencia,
            validator: (item) => b.frecuenciaCodigo == null
                ? 'Selecciona la frecuencia de pago'
                : null,
            onChanged: (item) {
              if (item == null) return;
              _set(() => b.frecuenciaCodigo = item.valor);
            },
          ),
        ],
      ),
      SeccionSolicitudNi(
        titulo: 'Observaciones',
        icono: Icons.notes_outlined,
        color: RedesignColors.teal,
        colorFondo: RedesignColors.tealTint,
        children: [
          _texto(
            titulo: 'Información socioeconómica',
            inicial: b.infoSocioEconomica,
            maximo: 1000,
            onChanged: (v) => b.infoSocioEconomica = v,
          ),
          _texto(
            titulo: 'Información financiera',
            inicial: b.infoFinanciera,
            maximo: 1000,
            onChanged: (v) => b.infoFinanciera = v,
          ),
          _texto(
            titulo: 'Recomendación final',
            inicial: b.recomendacionFinal,
            maximo: 1000,
            onChanged: (v) => b.recomendacionFinal = v,
          ),
        ],
      ),
    ];
  }
}
