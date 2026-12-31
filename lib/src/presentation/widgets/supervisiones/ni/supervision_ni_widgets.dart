import 'package:core_financiero_app/src/config/helpers/supervisiones/supervision_ni_formulario.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/datasource/supervisiones/ni/supervision_data_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/card_tag_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/info_row_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/section_block_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/navegacion_solicitud_ni.dart';
import 'package:core_financiero_app/src/utils/extensions/date/date_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:gap/gap.dart';

// Piezas visuales de los formularios de supervisión NI (solo Nicaragua).

String nombreCalificacionNi(CalificacionNi c) => switch (c) {
      CalificacionNi.bueno => 'Bueno',
      CalificacionNi.regular => 'Regular',
      CalificacionNi.malo => 'Malo',
    };

String nombreNivelNi(CalificacionNi c) => switch (c) {
      CalificacionNi.bueno => 'Alto',
      CalificacionNi.regular => 'Medio',
      CalificacionNi.malo => 'Bajo',
    };

String nombreSiNoNaNi(SiNoNaNi v) => switch (v) {
      SiNoNaNi.si => 'Sí',
      SiNoNaNi.no => 'No',
      SiNoNaNi.na => 'No aplica',
    };

String nombreViviendaNi(ViviendaNi v) => switch (v) {
      ViviendaNi.alquilada => 'Alquilada',
      ViviendaNi.propia => 'Propia',
      ViviendaNi.familiar => 'Familiar',
    };

String nombreSiNoNi(bool v) => v ? 'Sí' : 'No';

/// Monto con separador de miles y dos decimales, o `—` si no hay.
String montoSupervisionNi(num? monto) =>
    monto == null ? '—' : toCurrencyString(monto.toString());

/// Pregunta de opción única con botones (2 a 4 opciones cortas).
/// Es un `FormField`: con [requerido] marca error si no se eligió nada.
class OpcionesSupervisionNi<T> extends StatelessWidget {
  final String titulo;

  /// Texto pequeño bajo el título (p. ej. el monto del análisis).
  final String? detalle;
  final List<T> opciones;
  final String Function(T) etiqueta;
  final T? valor;
  final ValueChanged<T> onChanged;
  final bool requerido;

  const OpcionesSupervisionNi({
    super.key,
    required this.titulo,
    this.detalle,
    required this.opciones,
    required this.etiqueta,
    required this.valor,
    required this.onChanged,
    this.requerido = true,
  });

  @override
  Widget build(BuildContext context) {
    return FormField<T>(
      initialValue: valor,
      validator: (_) =>
          requerido && valor == null ? 'Selecciona una opción' : null,
      builder: (field) {
        final error = field.errorText;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  text: titulo,
                  children: [
                    if (requerido)
                      const TextSpan(
                        text: ' *',
                        style: TextStyle(color: RedesignColors.red),
                      ),
                  ],
                ),
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: RedesignColors.ink,
                ),
              ),
              if (detalle != null) ...[
                const Gap(2),
                Text(
                  detalle!,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: RedesignColors.inkMuted,
                  ),
                ),
              ],
              const Gap(8),
              Row(
                children: [
                  for (var i = 0; i < opciones.length; i++) ...[
                    if (i > 0) const Gap(8),
                    Expanded(
                      child: _BotonOpcion(
                        texto: etiqueta(opciones[i]),
                        seleccionado: valor == opciones[i],
                        conError: error != null,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          field.didChange(opciones[i]);
                          onChanged(opciones[i]);
                        },
                      ),
                    ),
                  ],
                ],
              ),
              if (error != null) ...[
                const Gap(6),
                Text(
                  error,
                  style: const TextStyle(
                    fontSize: 12,
                    color: RedesignColors.red,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _BotonOpcion extends StatelessWidget {
  final String texto;
  final bool seleccionado;
  final bool conError;
  final VoidCallback onTap;

  const _BotonOpcion({
    required this.texto,
    required this.seleccionado,
    required this.conError,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: seleccionado ? RedesignColors.greenTint : RedesignColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          width: seleccionado ? 1.6 : 1,
          color: seleccionado
              ? RedesignColors.green
              : conError
                  ? RedesignColors.red
                  : RedesignColors.border,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 44,
          child: Center(
            child: Text(
              texto,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: seleccionado ? FontWeight.w700 : FontWeight.w500,
                color: seleccionado ? RedesignColors.green : RedesignColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Un paso del formulario: contenido desplazable con su `Form` y la
/// navegación NI abajo. Mantiene su estado al cambiar de página.
class PasoSupervisionNi extends StatefulWidget {
  final List<Widget> children;

  /// `null` en el primer paso (no hay paso anterior).
  final VoidCallback? onAtras;

  /// Recibe si el formulario del paso es válido.
  final void Function(bool valido) onSiguiente;
  final String textoSiguiente;

  const PasoSupervisionNi({
    super.key,
    required this.children,
    required this.onSiguiente,
    this.onAtras,
    this.textoSiguiente = 'Siguiente',
  });

  @override
  State<PasoSupervisionNi> createState() => _PasoSupervisionNiState();
}

class _PasoSupervisionNiState extends State<PasoSupervisionNi>
    with AutomaticKeepAliveClientMixin {
  final _formKey = GlobalKey<FormState>();

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Form(
      key: _formKey,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(top: 12, bottom: 8),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: widget.children,
              ),
            ),
          ),
          NavegacionSolicitudNi(
            textoSiguiente: widget.textoSiguiente,
            onAtras: widget.onAtras,
            onSiguiente: () {
              FocusScope.of(context).unfocus();
              widget.onSiguiente(_formKey.currentState?.validate() ?? false);
            },
          ),
        ],
      ),
    );
  }
}

/// Aviso en una caja de color (ámbar por defecto).
class AvisoSupervisionNi extends StatelessWidget {
  final String texto;
  final IconData icono;
  final Color color;
  final Color fondo;

  const AvisoSupervisionNi({
    super.key,
    required this.texto,
    this.icono = Icons.info_outline_rounded,
    this.color = RedesignColors.amber,
    this.fondo = RedesignColors.amberTint,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 20, color: color),
          const Gap(10),
          Expanded(
            child: Text(
              texto,
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                color: RedesignColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tarjeta con iniciales, nombre, cédula y etiquetas de la solicitud.
class ClienteSupervisionNiHeader extends StatelessWidget {
  final SupervisionDataNi data;

  const ClienteSupervisionNiHeader({super.key, required this.data});

  String get _iniciales {
    final partes = data.nombreCliente
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (partes.isEmpty) return '?';
    final ultima = partes.length > 1 ? partes.last[0] : '';
    return '${partes.first[0]}$ultima'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final fecha = data.fecha;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: RedesignColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: RedesignColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 50,
                width: 50,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: RedesignColors.greenTint,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  _iniciales,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: RedesignColors.green,
                  ),
                ),
              ),
              const Gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.nombreCliente.isEmpty ? '—' : data.nombreCliente,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: RedesignColors.ink,
                      ),
                    ),
                    const Gap(2),
                    Text(
                      data.cedulaCliente ?? 'Sin cédula',
                      style: const TextStyle(
                        fontSize: 13,
                        color: RedesignColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Gap(12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              CardTagWidget(
                label: '#${data.numeroSolicitud}',
                color: RedesignColors.ink,
                background: RedesignColors.background,
              ),
              if (data.codEstadoSol.isNotEmpty)
                CardTagWidget(
                  label: data.codEstadoSol,
                  color: RedesignColors.green,
                  background: RedesignColors.greenTint,
                ),
              if ((data.tipoSolicitud ?? '').isNotEmpty)
                CardTagWidget(
                  label: data.tipoSolicitud!,
                  color: RedesignColors.indigo,
                  background: RedesignColors.indigoTint,
                ),
              if (fecha != null)
                CardTagWidget(
                  // La fecha llega como medianoche UTC: sin toLocal().
                  label: fecha.selectorFormat(),
                  color: RedesignColors.teal,
                  background: RedesignColors.tealTint,
                ),
              if ((data.sucursalSiglas ?? '').isNotEmpty)
                CardTagWidget(
                  label: data.sucursalSiglas!,
                  color: RedesignColors.purple,
                  background: RedesignColors.purpleTint,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Datos de solo lectura de la solicitud (primer paso de cada formulario).
class DatosSolicitudSupervisionNi extends StatelessWidget {
  final SupervisionDataNi data;
  final String nombreCoordinador;

  const DatosSolicitudSupervisionNi({
    super.key,
    required this.data,
    required this.nombreCoordinador,
  });

  @override
  Widget build(BuildContext context) {
    String t(String? v) => (v ?? '').trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClienteSupervisionNiHeader(data: data),
        const Gap(16),
        SectionBlockWidget(
          label: 'EQUIPO',
          children: [
            InfoRowWidget(
              icon: Icons.supervisor_account_outlined,
              color: RedesignColors.indigo,
              background: RedesignColors.indigoTint,
              label: 'Coordinador',
              value: nombreCoordinador,
            ),
            InfoRowWidget(
              icon: Icons.badge_outlined,
              color: RedesignColors.indigo,
              background: RedesignColors.indigoTint,
              label: 'Asesor del cliente',
              value: t(data.nombrePromotor),
            ),
          ],
        ),
        SectionBlockWidget(
          label: 'UBICACIÓN',
          children: [
            InfoRowWidget(
              icon: Icons.home_outlined,
              color: RedesignColors.teal,
              background: RedesignColors.tealTint,
              label: 'Dirección del domicilio',
              value: t(data.direccionCasa),
            ),
            InfoRowWidget(
              icon: Icons.storefront_outlined,
              color: RedesignColors.teal,
              background: RedesignColors.tealTint,
              label: 'Dirección del negocio',
              value: t(data.direccionNegocio),
            ),
            InfoRowWidget(
              icon: Icons.house_outlined,
              color: RedesignColors.teal,
              background: RedesignColors.tealTint,
              label: 'Tipo de vivienda',
              value: t(data.tipoVivienda),
            ),
          ],
        ),
        SectionBlockWidget(
          label: 'CRÉDITO',
          children: [
            InfoRowWidget(
              icon: Icons.payments_outlined,
              color: RedesignColors.purple,
              background: RedesignColors.purpleTint,
              label: 'Monto solicitado',
              value: data.monto == null ? '' : montoSupervisionNi(data.monto),
            ),
            InfoRowWidget(
              icon: Icons.schedule_outlined,
              color: RedesignColors.purple,
              background: RedesignColors.purpleTint,
              label: 'Plazo · frecuencia',
              value: [
                if (data.plazoSolicitud != null) '${data.plazoSolicitud} meses',
                if (t(data.frecuenciaValor).isNotEmpty) t(data.frecuenciaValor),
              ].join(' · '),
            ),
            InfoRowWidget(
              icon: Icons.inventory_2_outlined,
              color: RedesignColors.purple,
              background: RedesignColors.purpleTint,
              label: 'Producto',
              value: t(data.producto),
            ),
            InfoRowWidget(
              icon: Icons.flag_outlined,
              color: RedesignColors.purple,
              background: RedesignColors.purpleTint,
              label: 'Destino del crédito',
              value: t(data.destino),
            ),
            InfoRowWidget(
              icon: Icons.work_outline,
              color: RedesignColors.purple,
              background: RedesignColors.purpleTint,
              label: 'Actividad / sector económico',
              value: t(data.sectorComercialNombre),
            ),
            InfoRowWidget(
              icon: Icons.timelapse_outlined,
              color: RedesignColors.purple,
              background: RedesignColors.purpleTint,
              label: 'Tiempo en la actividad',
              value: t(data.tiempoActividad),
            ),
            InfoRowWidget(
              icon: Icons.verified_outlined,
              color: RedesignColors.purple,
              background: RedesignColors.purpleTint,
              label: 'Garantía',
              value: t(data.tipoGarantiaNombre),
            ),
            InfoRowWidget(
              icon: Icons.shopping_bag_outlined,
              color: RedesignColors.purple,
              background: RedesignColors.purpleTint,
              label: 'Plan de inversión',
              value: data.planInversionMonto == null
                  ? ''
                  : montoSupervisionNi(data.planInversionMonto),
            ),
          ],
        ),
      ],
    );
  }
}

/// Pregunta si se sale del formulario perdiendo lo llenado.
/// Devuelve `true` solo si el supervisor elige "Descartar".
Future<bool?> confirmarSalirSupervisionNi(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: RedesignColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 56,
              width: 56,
              decoration: BoxDecoration(
                color: RedesignColors.amberTint,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.warning_amber_rounded,
                color: RedesignColors.amber,
                size: 28,
              ),
            ),
            const Gap(16),
            const Text(
              '¿Salir de la supervisión?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: RedesignColors.ink,
              ),
            ),
            const Gap(8),
            const Text(
              'Lo que llenaste no se envió y se perderá.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.45,
                color: RedesignColors.inkMuted,
              ),
            ),
            const Gap(22),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  backgroundColor: RedesignColors.teal,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Seguir llenando'),
              ),
            ),
            const Gap(6),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                  foregroundColor: RedesignColors.red,
                ),
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Descartar'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
