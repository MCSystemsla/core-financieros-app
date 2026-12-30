import 'package:core_financiero_app/src/config/helpers/uppercase_text/uppercase_text_formatter.dart';
import 'package:core_financiero_app/src/config/helpers/supervisiones/supervision_ni_formulario.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/datasource/supervisiones/ni/supervision_data_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/campo_texto_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/seccion_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/supervisiones/ni/supervision_form_ni_scaffold.dart';
import 'package:core_financiero_app/src/presentation/widgets/supervisiones/ni/supervision_ni_widgets.dart';
import 'package:flutter/material.dart';

/// Supervisión de riesgo (NI).
class SupervisionRiesgoNiScreen extends StatefulWidget {
  final SupervisionDataNi data;
  final String nombreCoordinador;
  final int numeroSolicitud;

  /// Código ya normalizado (`NUEVAMENOR`, `ASAL`, `REPRESTAMO`).
  final String tipoSolicitud;

  const SupervisionRiesgoNiScreen({
    super.key,
    required this.data,
    required this.nombreCoordinador,
    required this.numeroSolicitud,
    required this.tipoSolicitud,
  });

  @override
  State<SupervisionRiesgoNiScreen> createState() =>
      _SupervisionRiesgoNiScreenState();
}

class _SupervisionRiesgoNiScreenState extends State<SupervisionRiesgoNiScreen> {
  final _borrador = BorradorRiesgoNi();

  void _set(VoidCallback cambio) => setState(cambio);

  @override
  Widget build(BuildContext context) {
    return SupervisionFormNiScaffold(
      titulo: 'Supervisión de riesgo',
      tipoEnvio: 'de riesgo',
      data: widget.data,
      tieneDatos: () => _borrador.tieneDatos,
      steps: const [
        'Datos de la solicitud',
        'Controles de riesgo',
        'Conclusiones',
      ],
      enviar: (cubit) => cubit.crearRiesgo(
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
          children: _controles(),
        ),
        PasoSupervisionNi(
          onAtras: control.anterior,
          textoSiguiente: 'Enviar supervisión',
          onSiguiente: (valido) {
            if (valido) control.enviar();
          },
          children: _conclusiones(),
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

  List<Widget> _controles() {
    final b = _borrador;
    return [
      SeccionSolicitudNi(
        titulo: 'Controles de riesgo',
        icono: Icons.shield_outlined,
        color: RedesignColors.red,
        colorFondo: RedesignColors.redTint,
        children: [
          _siNo(
            titulo:
                'El cliente proporcionó toda la documentación para aplicar a DDC',
            valor: b.todaDocumentacionDdc,
            onChanged: (v) => b.todaDocumentacionDdc = v,
          ),
          _siNo(
            titulo: 'Evaluación de garantía cumple política vigente',
            valor: b.garantiaPoliticaVigente,
            onChanged: (v) => b.garantiaPoliticaVigente = v,
          ),
          _siNo(
            titulo: 'Evaluación financiera y razones financieras',
            valor: b.evaluacionFinanciera,
            onChanged: (v) => b.evaluacionFinanciera = v,
          ),
          _siNo(
            titulo: 'Filtración en listas de riesgo',
            valor: b.filtracionListasRiesgo,
            onChanged: (v) => b.filtracionListasRiesgo = v,
          ),
          _siNo(
            titulo: 'PIC',
            valor: b.pic,
            onChanged: (v) => b.pic = v,
          ),
          _siNo(
            titulo: 'Centrales de riesgo',
            valor: b.centralesRiesgo,
            onChanged: (v) => b.centralesRiesgo = v,
          ),
          _siNo(
            titulo: 'Documentación legible',
            valor: b.documentosLegibles,
            onChanged: (v) => b.documentosLegibles = v,
          ),
          _siNo(
            titulo:
                'Informe de supervisión de gerencia de crédito y coordinador',
            valor: b.informeSupervisionCreditoCoordinador,
            onChanged: (v) => b.informeSupervisionCreditoCoordinador = v,
          ),
        ],
      ),
    ];
  }

  List<Widget> _conclusiones() {
    final b = _borrador;
    String? requerido(dynamic v) =>
        '${v ?? ''}'.trim().isEmpty ? 'Este campo es obligatorio' : null;
    return [
      SeccionSolicitudNi(
        titulo: 'Conclusiones',
        icono: Icons.notes_outlined,
        color: RedesignColors.teal,
        colorFondo: RedesignColors.tealTint,
        children: [
          CampoTextoSolicitudNi(
            title: 'Conclusiones',
            hintText: 'Escribe las conclusiones',
            isRequired: true,
            padding: EdgeInsets.zero,
            inputFormatters: [UpperCaseTextFormatter()],
            initialValue: b.conclusiones,
            maxLength: 1000,
            validator: requerido,
            onChange: (v) => b.conclusiones = v,
          ),
          CampoTextoSolicitudNi(
            title: 'Observaciones',
            hintText: 'Escribe las observaciones',
            isRequired: true,
            padding: EdgeInsets.zero,
            inputFormatters: [UpperCaseTextFormatter()],
            initialValue: b.observaciones,
            maxLength: 1000,
            validator: requerido,
            onChange: (v) => b.observaciones = v,
          ),
        ],
      ),
    ];
  }
}
