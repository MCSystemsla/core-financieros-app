import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/card_tag_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:gap/gap.dart';

/// Tarjeta de un integrante en la pantalla del comité grupal HN (SPEC 17):
/// nombre, número de solicitud, monto y tag "Verificado" o "Pendiente".
class ComiteGrupalIntegranteCard extends StatelessWidget {
  final String nombre;
  final String numeroSolicitud;
  final num monto;
  final bool verificado;
  final VoidCallback onTap;

  const ComiteGrupalIntegranteCard({
    super.key,
    required this.nombre,
    required this.numeroSolicitud,
    required this.monto,
    required this.verificado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: RedesignColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: RedesignColors.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nombre,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.25,
                        fontWeight: FontWeight.w600,
                        color: RedesignColors.ink,
                      ),
                    ),
                    const Gap(4),
                    Text(
                      'Solicitud $numeroSolicitud',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: RedesignColors.inkMuted,
                      ),
                    ),
                    const Gap(10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        CardTagWidget(
                          label: 'L ${monto.toCurrencyString()}',
                          color: RedesignColors.ink,
                          background: RedesignColors.tagBackground,
                        ),
                        CardTagWidget(
                          label: verificado ? 'Verificado' : 'Pendiente',
                          color: verificado
                              ? RedesignColors.green
                              : RedesignColors.amber,
                          background: verificado
                              ? RedesignColors.greenTint
                              : RedesignColors.amberTint,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Gap(8),
              const Icon(
                Icons.chevron_right_rounded,
                color: RedesignColors.chevron,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
