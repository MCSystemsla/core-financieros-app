import 'package:core_financiero_app/src/config/helpers/cuota/estimacion_cuota.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/utils/extensions/double/double_extension.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

/// Tarjeta "Cuota estimada" del paso Crédito solicitado (rediseño NI).
///
/// Reemplaza el popup que salía al tocar "Siguiente": se recalcula sola
/// mientras el asesor llena el formulario. Con [estimacion] en `null` pide
/// los datos que faltan.
class CuotaEstimadaSolicitudNi extends StatelessWidget {
  final EstimacionCuota? estimacion;

  /// Nombre de la frecuencia de pago, por ejemplo "Mensual".
  final String? frecuencia;

  const CuotaEstimadaSolicitudNi({
    super.key,
    required this.estimacion,
    this.frecuencia,
  });

  @override
  Widget build(BuildContext context) {
    final e = estimacion;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 250),
        child: e == null
            ? const _Pendiente(key: ValueKey('pendiente'))
            : _Calculada(
                key: const ValueKey('calculada'),
                estimacion: e,
                frecuencia: frecuencia,
              ),
      ),
    );
  }
}

class _Pendiente extends StatelessWidget {
  const _Pendiente({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: RedesignColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: RedesignColors.border),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.calculate_outlined,
            color: RedesignColors.inkMuted,
          ),
          Gap(12),
          Expanded(
            child: Text(
              'Completa monto, producto, frecuencia, plazo y primer pago '
              'para ver la cuota estimada.',
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: RedesignColors.inkMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Calculada extends StatelessWidget {
  final EstimacionCuota estimacion;
  final String? frecuencia;

  const _Calculada({
    super.key,
    required this.estimacion,
    required this.frecuencia,
  });

  @override
  Widget build(BuildContext context) {
    final cuotas = estimacion.cantidadCuotas;
    final detalle = [
      cuotas == 1 ? '1 cuota' : '$cuotas cuotas',
      if (frecuencia != null && frecuencia!.isNotEmpty)
        frecuencia!.toLowerCase(),
    ].join(' · ');

    return Semantics(
      liveRegion: true,
      label: 'Cuota estimada '
          '${estimacion.montoPrimeraCuota.toCurrencyFormat} dólares, $detalle',
      child: ExcludeSemantics(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: RedesignColors.green,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Cuota estimada',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFD3E8CC),
                ),
              ),
              const Gap(4),
              Text.rich(
                TextSpan(
                  text: estimacion.montoPrimeraCuota.toCurrencyFormat,
                  children: const [
                    TextSpan(
                      text: ' USD',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFD3E8CC),
                      ),
                    ),
                  ],
                ),
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: Colors.white,
                ),
              ),
              const Gap(6),
              Text(
                '$detalle · primera cuota, sujeta a análisis',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFFD3E8CC),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
