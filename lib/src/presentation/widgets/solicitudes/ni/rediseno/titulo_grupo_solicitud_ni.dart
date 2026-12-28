import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/rediseno_solicitud_ni.dart';
import 'package:flutter/material.dart';

/// Título de un grupo de campos dentro de una tarjeta, por ejemplo
/// "Datos de Cónyuge" cuando aparece según otra respuesta.
///
/// En Nicaragua es una etiqueta pequeña del rediseño; en Costa Rica, el
/// título de siempre (`titleMedium` con margen horizontal de 18).
class TituloGrupoSolicitudNi extends StatelessWidget {
  final String texto;

  const TituloGrupoSolicitudNi(this.texto, {super.key});

  @override
  Widget build(BuildContext context) {
    if (!usaRedisenoSolicitudNi()) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Text(
          texto,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        texto,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
          color: RedesignColors.inkMuted,
        ),
      ),
    );
  }
}
