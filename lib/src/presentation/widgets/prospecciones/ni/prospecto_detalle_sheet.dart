import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/datasource/prospecciones/ni/prospecto.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/card_tag_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/info_row_widget.dart';
import 'package:core_financiero_app/src/utils/extensions/date/date_extension.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

/// Detalle de solo lectura de un prospecto. Usa los datos de la fila del
/// listado: no hace llamadas HTTP.
class ProspectoDetalleSheet extends StatelessWidget {
  final Prospecto prospecto;

  const ProspectoDetalleSheet({super.key, required this.prospecto});

  static Future<void> show(BuildContext context, Prospecto prospecto) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: RedesignColors.surface,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => ProspectoDetalleSheet(prospecto: prospecto),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = prospecto;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scrollController) => ListView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Text(
            _valor(p.nombre),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
              color: RedesignColors.ink,
            ),
          ),
          if (p.estado.isNotEmpty) ...[
            const Gap(8),
            Align(
              alignment: Alignment.centerLeft,
              child: CardTagWidget(
                label: p.estado,
                color: RedesignColors.amber,
                background: RedesignColors.amberTint,
              ),
            ),
          ],
          const Gap(16),
          ..._filas(p),
        ],
      ),
    );
  }

  List<Widget> _filas(Prospecto p) {
    final filas = <(IconData, Color, Color, String, String)>[
      (
        Icons.tag_rounded,
        RedesignColors.indigo,
        RedesignColors.indigoTint,
        'ID',
        p.id,
      ),
      (
        Icons.calendar_today_outlined,
        RedesignColors.indigo,
        RedesignColors.indigoTint,
        'Fecha',
        // Sin toLocal(): `Fecha` llega en UTC a medianoche.
        p.fecha?.selectorFormat() ?? '',
      ),
      (
        Icons.person_outline,
        RedesignColors.green,
        RedesignColors.greenTint,
        'Nombre',
        p.nombre,
      ),
      (
        Icons.badge_outlined,
        RedesignColors.green,
        RedesignColors.greenTint,
        'Cédula',
        p.cedula,
      ),
      (
        Icons.phone_outlined,
        RedesignColors.teal,
        RedesignColors.tealTint,
        'Teléfono',
        p.telefono,
      ),
      (
        Icons.smartphone_outlined,
        RedesignColors.teal,
        RedesignColors.tealTint,
        'Celular',
        p.celular,
      ),
      (
        Icons.mail_outline,
        RedesignColors.teal,
        RedesignColors.tealTint,
        'Correo',
        p.direccionCorreo,
      ),
      (
        Icons.home_outlined,
        RedesignColors.purple,
        RedesignColors.purpleTint,
        'Dirección',
        p.direccion,
      ),
      (
        Icons.holiday_village_outlined,
        RedesignColors.purple,
        RedesignColors.purpleTint,
        'Barrio',
        p.barrio,
      ),
      (
        Icons.location_city_outlined,
        RedesignColors.purple,
        RedesignColors.purpleTint,
        'Municipio',
        p.municipio,
      ),
      (
        Icons.store_outlined,
        RedesignColors.purple,
        RedesignColors.purpleTint,
        'Sucursal',
        p.sucursalNombre,
      ),
      (
        Icons.flag_outlined,
        RedesignColors.amber,
        RedesignColors.amberTint,
        'Estado',
        p.estado,
      ),
      (
        Icons.call_split_rounded,
        RedesignColors.amber,
        RedesignColors.amberTint,
        'Origen',
        p.origen,
      ),
      (
        Icons.notes_rounded,
        RedesignColors.amber,
        RedesignColors.amberTint,
        'Observación',
        p.observacion,
      ),
      (
        Icons.person_pin_outlined,
        RedesignColors.indigo,
        RedesignColors.indigoTint,
        'Usuario de creación',
        p.usuarioCreacion,
      ),
      (
        Icons.schedule_rounded,
        RedesignColors.indigo,
        RedesignColors.indigoTint,
        'Fecha de creación',
        p.fechaCreacion?.toLocal().formatDate() ?? '',
      ),
    ];

    return [
      for (final (icon, color, background, label, value) in filas) ...[
        InfoRowWidget(
          icon: icon,
          color: color,
          background: background,
          label: label,
          value: _valor(value),
        ),
        const Gap(8),
      ],
    ];
  }

  /// Un campo vacío se muestra como `—` (SPEC 12).
  static String _valor(String value) => value.trim().isEmpty ? '—' : value;
}
