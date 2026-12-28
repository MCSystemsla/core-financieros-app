import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/rediseno_solicitud_ni.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

/// Grupo de campos de un paso de solicitud NI (propuesta A).
///
/// En Nicaragua es una tarjeta blanca con sombra suave, un icono de color y
/// un título; los campos van separados 14 px. En Costa Rica devuelve los
/// [children] tal cual en una columna, con [espacioFinalLegacy] al final, que
/// es el espaciado que el formulario ya tenía entre campos.
///
/// Los `Gap` dentro de [children] son para Costa Rica: en el rediseño se
/// ignoran y la tarjeta pone su propio espaciado.
class SeccionSolicitudNi extends StatelessWidget {
  final String titulo;
  final IconData icono;
  final Color color;
  final Color colorFondo;
  final List<Widget> children;

  /// Espacio después de los campos en Costa Rica (el diseño anterior).
  final double espacioFinalLegacy;

  const SeccionSolicitudNi({
    super.key,
    required this.titulo,
    required this.icono,
    this.color = RedesignColors.green,
    this.colorFondo = RedesignColors.greenTint,
    required this.children,
    this.espacioFinalLegacy = 30,
  });

  @override
  Widget build(BuildContext context) {
    if (!usaRedisenoSolicitudNi()) {
      return Column(children: [...children, Gap(espacioFinalLegacy)]);
    }

    final campos = children.where((w) => w is! Gap).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: RedesignColors.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F131714),
              blurRadius: 2,
              offset: Offset(0, 1),
            ),
            BoxShadow(
              color: Color(0x14131714),
              blurRadius: 20,
              spreadRadius: -12,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: colorFondo,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(icono, size: 18, color: color),
                  ),
                  const Gap(10),
                  Expanded(
                    child: Text(
                      titulo,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: RedesignColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
              for (final campo in campos) ...[
                const Gap(14),
                campo,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
