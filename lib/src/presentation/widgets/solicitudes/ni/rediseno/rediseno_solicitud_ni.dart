import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/datasource/flavor/flavor.dart';
import 'package:core_financiero_app/src/presentation/bloc/flavor/flavor_cubit.dart';
import 'package:flutter/material.dart';

/// Si los formularios de solicitud NI usan el rediseño 2026 (propuesta A).
///
/// Solo Nicaragua. Costa Rica comparte estos formularios y mantiene el
/// diseño anterior: cada widget de esta carpeta delega en el widget viejo
/// cuando esto es `false`.
bool usaRedisenoSolicitudNi() =>
    global<FlavorCubit>().state.flavor == Flavor.nicaragua;

/// Etiqueta de un campo: título arriba, con ` *` rojo si es obligatorio.
/// Igual que la de `SearchDropdownV2`.
class EtiquetaCampoSolicitudNi extends StatelessWidget {
  final String title;
  final bool isRequired;
  final bool enabled;

  const EtiquetaCampoSolicitudNi({
    super.key,
    required this.title,
    this.isRequired = false,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: title,
        children: [
          if (isRequired)
            TextSpan(
              text: ' *',
              style: TextStyle(
                color: enabled ? RedesignColors.red : RedesignColors.inkSubtle,
              ),
            ),
        ],
      ),
      style: TextStyle(
        fontSize: 14,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: enabled ? RedesignColors.ink : RedesignColors.inkSubtle,
      ),
    );
  }
}

/// Decoración de la caja de un campo de texto, con las mismas medidas y
/// colores que la caja de `SearchDropdownV2`: relleno [RedesignColors.background],
/// borde fino, radio 12, borde teal al enfocar y rojo con error.
InputDecoration decoracionCampoSolicitudNi({
  String? hintText,
  Widget? prefixIcon,
  Widget? suffixIcon,
  bool bloqueado = false,
}) {
  OutlineInputBorder borde(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );

  return InputDecoration(
    isDense: true,
    filled: true,
    fillColor:
        bloqueado ? RedesignColors.tagBackground : RedesignColors.background,
    hintText: hintText,
    hintStyle: const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: RedesignColors.inkSubtle,
    ),
    hintMaxLines: 2,
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    suffixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 44),
    counter: const Offstage(),
    contentPadding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
    border: borde(RedesignColors.border),
    enabledBorder: borde(RedesignColors.border),
    disabledBorder: borde(RedesignColors.border),
    focusedBorder: borde(RedesignColors.teal, 1.5),
    errorBorder: borde(RedesignColors.red, 1.5),
    focusedErrorBorder: borde(RedesignColors.red, 1.5),
    errorMaxLines: 3,
    errorStyle: const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: RedesignColors.red,
    ),
  );
}

const estiloTextoCampoSolicitudNi = TextStyle(
  fontSize: 15,
  fontWeight: FontWeight.w500,
  color: RedesignColors.ink,
);
