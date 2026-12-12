import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/datasource/prospecciones/ni/prospecto.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/card_tag_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/module_icon_tile.dart';
import 'package:core_financiero_app/src/utils/extensions/date/date_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';

/// Tarjeta de un prospecto en `ProspeccionesNiScreen`.
class ProspectoCard extends StatelessWidget {
  final Prospecto prospecto;
  final VoidCallback? onTap;

  const ProspectoCard({
    super.key,
    required this.prospecto,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final contacto =
        prospecto.celular.isNotEmpty ? prospecto.celular : prospecto.telefono;
    final ubicacion = [prospecto.municipio, prospecto.sucursalNombre]
        .where((e) => e.trim().isNotEmpty)
        .join(' · ');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Material(
        color: RedesignColors.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  onTap!();
                },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: RedesignColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ModuleIconTile(
                  icon: Icons.person_search_outlined,
                  color: RedesignColors.teal,
                  background: RedesignColors.tealTint,
                ),
                const Gap(13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        prospecto.nombre.isEmpty ? '—' : prospecto.nombre,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.15,
                          color: RedesignColors.ink,
                        ),
                      ),
                      if (prospecto.cedula.trim().isNotEmpty) ...[
                        const Gap(2),
                        Text(
                          prospecto.cedula,
                          style: const TextStyle(
                            fontSize: 12,
                            color: RedesignColors.inkMuted,
                          ),
                        ),
                      ],
                      const Gap(6),
                      if (contacto.isNotEmpty)
                        _LineaDato(icon: Icons.phone_outlined, texto: contacto),
                      if (ubicacion.isNotEmpty)
                        _LineaDato(
                          icon: Icons.location_on_outlined,
                          texto: ubicacion,
                        ),
                      _LineaDato(
                        icon: Icons.calendar_today_outlined,
                        // Sin toLocal(): `Fecha` llega en UTC a medianoche y
                        // en Nicaragua (UTC−6) se vería un día antes.
                        texto: prospecto.fecha?.selectorFormat() ?? '—',
                      ),
                      if (prospecto.estado.isNotEmpty) ...[
                        const Gap(8),
                        CardTagWidget(
                          label: prospecto.estado,
                          color: RedesignColors.amber,
                          background: RedesignColors.amberTint,
                        ),
                      ],
                    ],
                  ),
                ),
                if (onTap != null) ...[
                  const Gap(10),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: RedesignColors.chevron,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LineaDato extends StatelessWidget {
  final IconData icon;
  final String texto;

  const _LineaDato({required this.icon, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        children: [
          Icon(icon, size: 14, color: RedesignColors.chevron),
          const Gap(5),
          Expanded(
            child: Text(
              texto,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                height: 1.3,
                color: RedesignColors.inkMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
