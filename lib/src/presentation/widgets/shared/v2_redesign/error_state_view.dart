import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custom_outline_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custon_elevated_button.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

/// Estado de error del rediseño. Reemplaza a `OnErrorWidget` en las pantallas
/// ya migradas, con la misma API (migrar es cambiar el nombre de la clase),
/// más [sinConexion] y [titulo]. Las pantallas sin migrar siguen con
/// `OnErrorWidget`.
///
/// Como `OnErrorWidget`, no se expande: es un scroll que toma la altura que
/// le den. Dentro de una `Column`, envolverlo en `Expanded`.
class ErrorStateView extends StatelessWidget {
  final VoidCallback onPressed;
  final String errorMsg;
  final List<String> errors;
  final List<String> solicitudesSent;
  final bool needToGoBack;
  final String btnTitle;
  final bool areUnsentCedulas;
  final List<String> unsentCedulas;
  final bool areUnsentKivaForms;
  final List<String> unsentKivaForms;

  /// Acción o contenido extra bajo el botón principal (p. ej.
  /// `BotonIrAnalisisOffline` cuando el error fue por conexión).
  final Widget? extra;

  /// El error fue por falta de internet: ícono de nube tachada en ámbar y
  /// título "Sin conexión a internet".
  final bool sinConexion;

  /// Título propio. Por defecto depende de [sinConexion].
  final String? titulo;

  const ErrorStateView({
    super.key,
    required this.onPressed,
    this.errorMsg = '',
    this.needToGoBack = false,
    this.btnTitle = 'Volver a intentarlo',
    this.errors = const [],
    this.solicitudesSent = const [],
    this.areUnsentCedulas = false,
    this.unsentCedulas = const [],
    this.areUnsentKivaForms = false,
    this.unsentKivaForms = const [],
    this.extra,
    this.sinConexion = false,
    this.titulo,
  });

  @override
  Widget build(BuildContext context) {
    final tinte = sinConexion ? RedesignColors.amberTint : RedesignColors.redTint;
    final color = sinConexion ? RedesignColors.amber : RedesignColors.red;
    final mensaje = sinConexion
        ? 'Revisa tu conexión e inténtalo de nuevo.'
        : 'Ocurrió un problema. Puedes intentarlo de nuevo.';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              height: 112,
              width: 112,
              decoration: BoxDecoration(color: tinte, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: Icon(
                sinConexion
                    ? Icons.cloud_off_rounded
                    : Icons.error_outline_rounded,
                size: 52,
                color: color,
              ),
            ),
          ),
          const Gap(20),
          Text(
            titulo ??
                (sinConexion
                    ? 'Sin conexión a internet'
                    : 'No se pudo completar'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 21,
              height: 1.15,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
              color: RedesignColors.ink,
            ),
          ),
          const Gap(8),
          Text(
            mensaje,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.45,
              color: RedesignColors.inkMuted,
            ),
          ),
          if (errorMsg.trim().isNotEmpty) ...[
            const Gap(18),
            _CajaLista(
              tinte: tinte,
              color: color,
              items: [errorMsg.trim()],
              icono: null,
            ),
          ],
          if (errors.isNotEmpty) ...[
            const Gap(14),
            _CajaLista(
              tinte: RedesignColors.redTint,
              color: RedesignColors.red,
              items: errors,
              icono: Icons.error_rounded,
            ),
          ],
          if (areUnsentCedulas) ...[
            const Gap(14),
            _CajaLista(
              titulo: 'Errores al enviar las cédulas al expediente digital',
              tinte: RedesignColors.redTint,
              color: RedesignColors.red,
              items: unsentCedulas,
              icono: Icons.error_rounded,
            ),
          ],
          if (areUnsentKivaForms) ...[
            const Gap(14),
            _CajaLista(
              titulo: 'Errores al enviar historias Kiva',
              tinte: RedesignColors.redTint,
              color: RedesignColors.red,
              items: unsentKivaForms,
              icono: Icons.error_rounded,
            ),
          ],
          if (solicitudesSent.isNotEmpty) ...[
            const Gap(14),
            _CajaLista(
              titulo: 'Solicitudes enviadas exitosamente',
              tinte: RedesignColors.greenTint,
              color: RedesignColors.green,
              items: solicitudesSent,
              icono: Icons.check_circle_rounded,
            ),
          ],
          const Gap(24),
          CustomElevatedButton(
            text: btnTitle,
            color: RedesignColors.green,
            onPressed: onPressed,
          ),
          if (extra != null) ...[
            const Gap(10),
            extra!,
          ],
          if (needToGoBack) ...[
            const Gap(10),
            CustomOutLineButton(
              text: 'Regresar',
              color: RedesignColors.border,
              textColor: RedesignColors.ink,
              borderRadius: 12,
              onPressed: () => context.pop(),
            ),
          ],
        ],
      ),
    );
  }
}

/// Caja con tinte para el detalle del error y las listas (errores, cédulas,
/// Kiva, enviadas). Sin [icono] muestra el texto solo.
class _CajaLista extends StatelessWidget {
  final String? titulo;
  final Color tinte;
  final Color color;
  final List<String> items;
  final IconData? icono;

  const _CajaLista({
    this.titulo,
    required this.tinte,
    required this.color,
    required this.items,
    required this.icono,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: tinte,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (titulo != null) ...[
            Text(
              titulo!,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const Gap(8),
          ],
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0) const Gap(8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (icono != null) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Icon(icono, size: 16, color: color),
                  ),
                  const Gap(8),
                ],
                Expanded(
                  child: Text(
                    items[i],
                    style: TextStyle(fontSize: 12.5, height: 1.45, color: color),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
