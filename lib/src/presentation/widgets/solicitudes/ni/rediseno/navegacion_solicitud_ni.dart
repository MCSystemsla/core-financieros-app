// ignore_for_file: deprecated_member_use

import 'package:core_financiero_app/src/config/theme/app_colors.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custom_outline_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custon_elevated_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/rediseno_solicitud_ni.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

/// Botones al pie de un paso de solicitud NI.
///
/// En Nicaragua (propuesta A) es una fila: un botón cuadrado a la izquierda
/// para volver ([onAtras], con flecha) o salir del formulario ([onSalir],
/// con una X) y un botón verde grande con [textoSiguiente] y una flecha.
///
/// En Costa Rica dibuja los dos botones de siempre, uno debajo del otro:
/// `CustomElevatedButton` con [textoSiguiente] y `CustomOutLineButton` con
/// [textoSecundarioLegacy] en [colorSecundarioLegacy].
class NavegacionSolicitudNi extends StatelessWidget {
  final VoidCallback? onSiguiente;
  final String textoSiguiente;

  /// Vuelve al paso anterior. Usa este o [onSalir], no los dos.
  final VoidCallback? onAtras;

  /// Sale del formulario (primer paso con datos).
  final VoidCallback? onSalir;

  final String textoSecundarioLegacy;
  final Color? colorSecundarioLegacy;
  final Color? colorSiguienteLegacy;

  /// Espacio entre los dos botones en Costa Rica.
  final double espacioEntreBotonesLegacy;

  const NavegacionSolicitudNi({
    super.key,
    required this.onSiguiente,
    this.textoSiguiente = 'Siguiente',
    this.onAtras,
    this.onSalir,
    this.textoSecundarioLegacy = 'Atrás',
    this.colorSecundarioLegacy,
    this.colorSiguienteLegacy,
    this.espacioEntreBotonesLegacy = 20,
  }) : assert(onAtras == null || onSalir == null);

  VoidCallback? get _secundario => onAtras ?? onSalir;

  @override
  Widget build(BuildContext context) {
    if (!usaRedisenoSolicitudNi()) return _legacy();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Row(
        children: [
          if (_secundario != null) ...[
            SizedBox(
              width: 56,
              height: 56,
              child: OutlinedButton(
                onPressed: _secundario,
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  backgroundColor: RedesignColors.surface,
                  side: const BorderSide(color: RedesignColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Icon(
                  onAtras != null
                      ? Icons.arrow_back_rounded
                      : Icons.close_rounded,
                  size: 22,
                  color: RedesignColors.ink,
                  semanticLabel: onAtras != null ? 'Paso anterior' : 'Salir',
                ),
              ),
            ),
            const Gap(10),
          ],
          Expanded(
            child: SizedBox(
              height: 56,
              child: FilledButton(
                onPressed: onSiguiente,
                style: FilledButton.styleFrom(
                  backgroundColor: RedesignColors.green,
                  disabledBackgroundColor: RedesignColors.border,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        textoSiguiente,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Gap(8),
                    const Icon(Icons.arrow_forward_rounded, size: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _legacy() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          width: double.infinity,
          child: CustomElevatedButton(
            text: textoSiguiente,
            color:
                colorSiguienteLegacy ?? AppColors.greenLatern.withOpacity(0.4),
            onPressed: onSiguiente,
          ),
        ),
        Gap(espacioEntreBotonesLegacy),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: CustomOutLineButton(
            onPressed: _secundario,
            text: textoSecundarioLegacy,
            textColor: colorSecundarioLegacy ?? AppColors.red,
            color: colorSecundarioLegacy ?? AppColors.red,
          ),
        ),
        const Gap(20),
      ],
    );
  }
}
