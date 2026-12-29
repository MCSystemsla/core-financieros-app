import 'package:core_financiero_app/src/config/theme/app_colors.dart';
import 'package:core_financiero_app/src/datasource/image_asset/image_asset.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custon_elevated_button.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

class OnErrorWidget extends StatelessWidget {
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

  /// Acción opcional debajo de "Volver a intentarlo" (p. ej. "Ir a análisis"
  /// cuando el error fue por conexión).
  final Widget? extra;
  const OnErrorWidget({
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
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(15),
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Lottie.asset(
              ImageAsset.error,
              width: 280,
              delegates: LottieDelegates(
                values: [
                  ValueDelegate.color(
                    const ['circle', '**', 'Fill 1'],
                    value: const Color(0xFFFFC107), // amarillo warning
                  ),
                  ValueDelegate.color(
                    const ['stroke circle', '**', 'Stroke 1'],
                    value: const Color(0xFFFFC107),
                  ),
                  ValueDelegate.color(
                    const ['stroke circle 2', '**', 'Stroke 1'],
                    value: const Color(0xFFFFC107),
                  ),
                  ValueDelegate.color(
                    const ['exclamation', '**', 'Fill 1'],
                    value: Colors.white,
                  ),
                ],
              ),
            ),
            const Gap(5),
            Text(
              '',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Gap(5),
            Text(
              errorMsg,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 16,
                  ),
            ),
            const Gap(5),
            ...errors.map(
              (error) => ListTile(
                title: Text(
                  error,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                leading: const Icon(
                  Icons.error,
                  color: Colors.red,
                  size: 20,
                ),
              ),
            ),
            const Gap(5),
            if (areUnsentCedulas) ...[
              const Gap(5),
              Text(
                'Errores al enviar las cédulas al expediente digital:',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 16,
                    ),
              ),
              ...unsentCedulas.map(
                (error) => ListTile(
                  title: Text(
                    error,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  leading: const Icon(
                    Icons.error,
                    color: Colors.red,
                    size: 20,
                  ),
                ),
              ),
            ],
            if (areUnsentKivaForms) ...[
              Text(
                'Errores al enviar historias Kiva:',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 16,
                    ),
              ),
              ...unsentKivaForms.map(
                (error) => ListTile(
                  title: Text(
                    error,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  leading: const Icon(
                    Icons.error,
                    color: Colors.red,
                    size: 20,
                  ),
                ),
              ),
            ],
            if (solicitudesSent.isNotEmpty) ...[
              const Gap(10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Solicitudes Enviadas Exitosamente:',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.getSecondaryColor(),
                        ),
                  ),
                  const Gap(5),
                  ...solicitudesSent.map(
                    (solicitud) => ListTile(
                      title: Text(
                        solicitud,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      leading: const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const Gap(10),
            Padding(
              padding: const EdgeInsets.all(20),
              child: CustomElevatedButton(
                onPressed: onPressed,
                text: btnTitle,
                color: AppColors.getPrimaryColor(),
              ),
            ),
            if (extra != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: extra,
              ),
            if (needToGoBack) ...[
              const Gap(10),
              Padding(
                padding: const EdgeInsets.all(20),
                child: CustomElevatedButton(
                  onPressed: () => context.pop(),
                  text: 'Regresar',
                  color: AppColors.getSecondaryColor(),
                ),
              )
            ],
          ],
        ),
      ),
    );
  }
}
