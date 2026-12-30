import 'package:core_financiero_app/src/config/helpers/uppercase_text/uppercase_text_formatter.dart';
import 'package:core_financiero_app/src/config/helpers/supervisiones/supervision_ni_formulario.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/datasource/supervisiones/ni/supervision_data_ni.dart';
import 'package:core_financiero_app/src/presentation/screens/cartera/supervisiones/ni/supervision_ni_catalogos.dart';
import 'package:core_financiero_app/src/presentation/screens/solicitudes/ni/crear_solicitud_screen.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/campo_texto_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/catalogos_credito_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/seccion_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/supervisiones/ni/supervision_form_ni_scaffold.dart';
import 'package:core_financiero_app/src/presentation/widgets/supervisiones/ni/supervision_ni_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';

/// Supervisión de crédito (NI). Es la única que no exige análisis previo.
class SupervisionCreditoNiScreen extends StatefulWidget {
  final SupervisionDataNi data;
  final String nombreCoordinador;
  final int numeroSolicitud;

  /// Código ya normalizado (`NUEVAMENOR`, `ASAL`, `REPRESTAMO`).
  final String tipoSolicitud;

  const SupervisionCreditoNiScreen({
    super.key,
    required this.data,
    required this.nombreCoordinador,
    required this.numeroSolicitud,
    required this.tipoSolicitud,
  });

  @override
  State<SupervisionCreditoNiScreen> createState() =>
      _SupervisionCreditoNiScreenState();
}

class _SupervisionCreditoNiScreenState
    extends State<SupervisionCreditoNiScreen> {
  final _borrador = BorradorCreditoNi();
  late final _producto = productoInicialSupervisionNi(widget.data.producto);
  final _tasaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final data = widget.data;
    _borrador
      ..monto = data.monto
      ..plazo = data.plazoSolicitud
      ..productoCodigo = _producto?.value;
    // La tasa se propone con el interés del producto; se puede cambiar.
    _ponerTasa(_producto?.interes);
  }

  @override
  void dispose() {
    _tasaController.dispose();
    super.dispose();
  }

  void _ponerTasa(num? interes) {
    if (interes == null) return;
    _borrador.tasa = interes;
    _tasaController.text = interes.toString();
  }

  void _set(VoidCallback cambio) => setState(cambio);

  @override
  Widget build(BuildContext context) {
    return SupervisionFormNiScaffold(
      titulo: 'Supervisión de crédito',
      tipoEnvio: 'de crédito',
      data: widget.data,
      tieneDatos: () => _borrador.tieneDatos,
      steps: const [
        'Datos de la solicitud',
        'Antecedentes del cliente',
        'Información y análisis',
        'Propuesta',
      ],
      enviar: (cubit) => cubit.crearCredito(
        _borrador.toRequest(
          numeroSolicitud: widget.numeroSolicitud,
          tipoSolicitud: widget.tipoSolicitud,
        ),
      ),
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
          children: _antecedentes(),
        ),
        PasoSupervisionNi(
          onAtras: control.anterior,
          onSiguiente: (valido) {
            if (valido) control.siguiente();
          },
          children: _analisis(),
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
    );
  }

  Widget _siNo({
    required String titulo,
    required bool? valor,
    required ValueChanged<bool> onChanged,
  }) =>
      OpcionesSupervisionNi<bool>(
        titulo: titulo,
        opciones: const [true, false],
        etiqueta: nombreSiNoNi,
        valor: valor,
        onChanged: (v) => _set(() => onChanged(v)),
      );

  List<Widget> _antecedentes() {
    final b = _borrador;
    return [
      SeccionSolicitudNi(
        titulo: 'Antecedentes del cliente',
        icono: Icons.history_edu_outlined,
        children: [
          OpcionesSupervisionNi<CalificacionNi>(
            titulo: 'Referencias en la comunidad',
            opciones: const [CalificacionNi.bueno, CalificacionNi.malo],
            etiqueta: (c) => c == CalificacionNi.bueno ? 'Buenas' : 'Malas',
            valor: b.referenciaComunidad,
            onChanged: (v) => _set(() => b.referenciaComunidad = v),
          ),
          OpcionesSupervisionNi<CalificacionNi>(
            titulo: 'Buró crediticio',
            opciones: CalificacionNi.values,
            etiqueta: nombreCalificacionNi,
            valor: b.buroCredito,
            onChanged: (v) => _set(() => b.buroCredito = v),
          ),
        ],
      ),
    ];
  }

  List<Widget> _analisis() {
    final b = _borrador;
    return [
      SeccionSolicitudNi(
        titulo: 'Información general y análisis',
        icono: Icons.fact_check_outlined,
        color: RedesignColors.teal,
        colorFondo: RedesignColors.tealTint,
        children: [
          _siNo(
            titulo: 'Cumple razón cuota',
            valor: b.razonCuota,
            onChanged: (v) => b.razonCuota = v,
          ),
          _siNo(
            titulo: 'Cumple con razón de endeudamiento futuro',
            valor: b.endeudamientoFuturo,
            onChanged: (v) => b.endeudamientoFuturo = v,
          ),
          _siNo(
            titulo: 'Tiene matrículas, licencias o fierros vigentes',
            valor: b.documentos,
            onChanged: (v) => b.documentos = v,
          ),
          _siNo(
            titulo: 'Cuenta con ingresos fuera del negocio',
            valor: b.ingresosFueraNegocio,
            onChanged: (v) => b.ingresosFueraNegocio = v,
          ),
          _siNo(
            titulo: 'Garantía con dictamen legal',
            valor: b.garantiaDictamenLegal,
            onChanged: (v) => b.garantiaDictamenLegal = v,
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
        titulo: 'Plan de inversión',
        icono: Icons.shopping_bag_outlined,
        color: RedesignColors.purple,
        colorFondo: RedesignColors.purpleTint,
        children: [
          Text(
            data.planInversionMonto == null
                ? 'La solicitud no tiene plan de inversión registrado.'
                : 'Monto del plan: ${montoSupervisionNi(data.planInversionMonto)}',
            style: const TextStyle(
              fontSize: 13,
              color: RedesignColors.inkMuted,
            ),
          ),
          CampoTextoSolicitudNi(
            title: 'Observación del plan de inversión',
            hintText: 'Escribe la observación',
            isRequired: true,
            padding: EdgeInsets.zero,
            inputFormatters: [UpperCaseTextFormatter()],
            initialValue: b.planInversionObservacion,
            maxLength: LimitesSupervisionNi.planInversionObservacion,
            validator: (v) => (v ?? '').trim().isEmpty
                ? 'Escribe la observación del plan'
                : null,
            onChange: (v) => b.planInversionObservacion = v,
          ),
        ],
      ),
      SeccionSolicitudNi(
        titulo: 'Propuesta',
        icono: Icons.request_quote_outlined,
        children: [
          CampoTextoSolicitudNi(
            title: 'Monto del crédito',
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
            title: 'Producto del crédito',
            typeForm: TypeForm.nueva,
            selectedItem: _producto,
            validator: (_) =>
                b.productoCodigo == null ? 'Selecciona el producto' : null,
            onChanged: (item) {
              if (item == null) return;
              _set(() {
                b.productoCodigo = item.value;
                _ponerTasa(item.interes);
              });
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
          CampoTextoSolicitudNi(
            title: 'Tasa',
            hintText: 'Ingresa la tasa',
            isRequired: true,
            padding: EdgeInsets.zero,
            textEditingController: _tasaController,
            textInputType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
            ],
            validator: (v) {
              final tasa = num.tryParse((v ?? '').trim());
              if (tasa == null) return 'Ingresa la tasa';
              if (tasa < 0) return 'No puede ser negativa';
              return null;
            },
            onChange: (v) => b.tasa = num.tryParse(v.trim()),
          ),
        ],
      ),
    ];
  }
}
