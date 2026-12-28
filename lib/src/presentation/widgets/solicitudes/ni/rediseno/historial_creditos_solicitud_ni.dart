// ignore_for_file: deprecated_member_use

import 'package:core_financiero_app/src/config/theme/app_colors.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custon_elevated_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/navegacion_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/rediseno_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/seccion_solicitud_ni.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

/// Un crédito anterior en la lista del paso "Historial crediticio".
class CreditoHistorialNi {
  final String monto;
  final String entidad;
  final String saldo;
  final VoidCallback onTap;

  const CreditoHistorialNi({
    required this.monto,
    required this.entidad,
    required this.saldo,
    required this.onTap,
  });
}

/// Paso "Historial crediticio" de las solicitudes NI en el rediseño
/// (solo Nicaragua; ver [usaRedisenoSolicitudNi]): una tarjeta con los
/// créditos anteriores, un botón punteado para añadir otro y los botones
/// del pie.
class HistorialCreditosSolicitudNi extends StatelessWidget {
  final List<CreditoHistorialNi> creditos;
  final VoidCallback onAgregar;
  final VoidCallback onSiguiente;
  final VoidCallback onAtras;

  const HistorialCreditosSolicitudNi({
    super.key,
    required this.creditos,
    required this.onAgregar,
    required this.onSiguiente,
    required this.onAtras,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Gap(16),
          SeccionSolicitudNi(
            titulo: 'Créditos anteriores',
            icono: Icons.history_rounded,
            color: RedesignColors.indigo,
            colorFondo: RedesignColors.indigoTint,
            children: [
              if (creditos.isEmpty)
                const Text(
                  'Agrega los créditos que el cliente tiene o tuvo en otras '
                  'instituciones. Si no tiene, continúa.',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: RedesignColors.inkMuted,
                  ),
                ),
              for (final credito in creditos) _CreditoTile(credito: credito),
              _BotonAgregar(onPressed: onAgregar),
            ],
          ),
          NavegacionSolicitudNi(
            onSiguiente: onSiguiente,
            onAtras: onAtras,
          ),
        ],
      ),
    );
  }
}

class _CreditoTile extends StatelessWidget {
  final CreditoHistorialNi credito;
  const _CreditoTile({required this.credito});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: RedesignColors.background,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: credito.onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      credito.entidad,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: RedesignColors.ink,
                      ),
                    ),
                    const Gap(2),
                    Text(
                      'Monto ${credito.monto} · Saldo ${credito.saldo}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: RedesignColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.more_vert_rounded,
                color: RedesignColors.inkMuted,
                semanticLabel: 'Opciones del crédito',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BotonAgregar extends StatelessWidget {
  final VoidCallback onPressed;
  const _BotonAgregar({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.add_rounded, size: 20),
        label: const Text(
          'Añadir crédito',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: RedesignColors.indigo,
          side: const BorderSide(color: RedesignColors.indigo),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}

/// Botón principal dentro de una hoja (por ejemplo "Crear Credito").
///
/// En Nicaragua es el botón verde del rediseño; en Costa Rica, el
/// `CustomElevatedButton` de siempre.
class BotonPrincipalSolicitudNi extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;

  const BotonPrincipalSolicitudNi({
    super.key,
    required this.text,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    if (!usaRedisenoSolicitudNi()) {
      return CustomElevatedButton(
        enabled: true,
        text: text,
        color: AppColors.greenLatern.withOpacity(0.4),
        onPressed: onPressed,
      );
    }
    return SizedBox(
      height: 56,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: RedesignColors.green,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
