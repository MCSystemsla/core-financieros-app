import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:core_financiero_app/src/config/theme/app_colors.dart';
import 'package:core_financiero_app/src/presentation/widgets/pop_up/ods_dialog.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custon_elevated_button.dart';
import 'package:core_financiero_app/src/utils/extensions/lang/lang_extension.dart';
import 'package:flutter/material.dart';

class CustomAlertDialog extends OdsDialog {
  @override
  // ignore: overridden_fields
  final String title;
  @override
  // ignore: overridden_fields
  final String subtitle;
  const CustomAlertDialog({
    super.key,
    this.onDone,
    required this.context,
    required this.title,
    this.subtitle = '',
    this.descripcion,
    this.accionSecundaria,
  }) : super(
          title: title,
          subtitle: subtitle,
        );

  final VoidCallback? onDone;
  final BuildContext context;

  /// Contenido extra bajo el título (p. ej. un recordatorio).
  final Widget? descripcion;

  /// Botón extra, a la izquierda de "Ok".
  final AccionDialog? accionSecundaria;

  @override
  Widget? description(BuildContext context) => descripcion;

  @override
  List<CustomElevatedButton>? actions(BuildContext context) {
    final secundaria = accionSecundaria;
    return [
      if (secundaria != null)
        CustomElevatedButton(
          text: secundaria.texto,
          color: secundaria.color,
          onPressed: secundaria.onPressed,
        ),
      CustomElevatedButton(
        text: 'Ok'.tr(),
        color: AppColors.getPrimaryColor(),
        onPressed: onDone,
      ),
    ];
  }

  @override
  Future showDialog(
    BuildContext context, {
    AnimType animType = AnimType.scale,
    DialogType dialogType = DialogType.warning,
    Widget? customHeader,
    bool dismissOnBackKeyPress = true,
  }) {
    return super.showDialog(
      context,
      animType: animType,
      dialogType: dialogType,
    );
  }
}

/// Botón extra de [CustomAlertDialog].
class AccionDialog {
  const AccionDialog({
    required this.texto,
    required this.color,
    required this.onPressed,
  });

  final String texto;
  final Color color;
  final VoidCallback onPressed;
}
