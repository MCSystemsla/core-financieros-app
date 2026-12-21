import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/datasource/image_asset/image_asset.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/prospecciones/ni/crear/crear_prospecto_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custom_outline_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custon_elevated_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/sending_progress_view.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/sending_status_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Envío de `POST /prospecciones` (Nicaragua, SPEC 13). Usa el
/// `CrearProspectoNiCubit` del formulario (`BlocProvider.value`).
///
/// Hace `pop(true)` cuando el prospecto se creó ("Volver al listado") y
/// `pop(false)` para volver al formulario con los datos intactos.
class CrearProspectoNiEnvioScreen extends StatefulWidget {
  const CrearProspectoNiEnvioScreen({super.key});

  /// Abre la pantalla de envío con el cubit del formulario. Devuelve `true`
  /// si el prospecto se creó.
  static Future<bool?> open(
    BuildContext context,
    CrearProspectoNiCubit cubit,
  ) {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: const CrearProspectoNiEnvioScreen(),
        ),
      ),
    );
  }

  @override
  State<CrearProspectoNiEnvioScreen> createState() =>
      _CrearProspectoNiEnvioScreenState();
}

class _CrearProspectoNiEnvioScreenState
    extends State<CrearProspectoNiEnvioScreen> {
  @override
  void initState() {
    super.initState();
    context.read<CrearProspectoNiCubit>().enviar();
  }

  void _volverAlListado() => Navigator.of(context).pop(true);

  void _volverAlFormulario() => Navigator.of(context).pop(false);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CrearProspectoNiCubit, CrearProspectoNiState>(
      buildWhen: (anterior, actual) =>
          anterior.envioStatus != actual.envioStatus,
      builder: (context, state) {
        return PopScope(
          // Mientras envía no se sale. Con éxito, "atrás" vuelve al listado;
          // con error, al formulario.
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            switch (state.envioStatus) {
              case Status.done:
                _volverAlListado();
              case Status.error:
                _volverAlFormulario();
              default:
                break;
            }
          },
          child: Scaffold(
            backgroundColor: RedesignColors.background,
            body: SafeArea(child: _contenido(state)),
          ),
        );
      },
    );
  }

  Widget _contenido(CrearProspectoNiState state) {
    final cubit = context.read<CrearProspectoNiCubit>();

    return switch (state.envioStatus) {
      Status.done => SendingStatusView(
          artTint: RedesignColors.greenTint,
          art: const SendingStatusLottie(
            asset: ImageAsset.nuevaMenorSuccess,
            repeat: false,
          ),
          title: 'Prospecto creado',
          message: 'Los datos del prospecto quedaron registrados.',
          steps: const [
            SendingStep(
              label: 'Prospecto creado en el servidor',
              state: SendingStepState.done,
            ),
          ],
          label: 'ID del prospecto',
          value: state.idCreado,
          actions: [
            CustomElevatedButton(
              text: 'Volver al listado',
              color: RedesignColors.green,
              onPressed: _volverAlListado,
            ),
          ],
        ),
      Status.error => SendingStatusView(
          artTint: RedesignColors.indigoTint,
          art: const Icon(
            Icons.warning_amber_rounded,
            size: 58,
            color: RedesignColors.indigo,
          ),
          title: 'El prospecto no se pudo crear',
          message: 'Los datos siguen en el formulario. Puedes reintentar o '
              'volver para corregirlos.',
          errorDetail: state.envioError,
          actions: [
            CustomElevatedButton(
              text: 'Reintentar',
              color: RedesignColors.green,
              onPressed: cubit.enviar,
            ),
            CustomOutLineButton(
              text: 'Volver al formulario',
              color: RedesignColors.border,
              textColor: RedesignColors.ink,
              borderRadius: 12,
              onPressed: _volverAlFormulario,
            ),
          ],
        ),
      _ => const SendingProgressView(
          lottieAsset: ImageAsset.nuevaMenorUploading,
          title: 'Creando prospecto…',
          tint: RedesignColors.tealTint,
          accent: RedesignColors.teal,
        ),
    };
  }
}
