import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/presentation/widgets/forms/outline_textfield_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/rediseno_solicitud_ni.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';

/// Campo de texto de los formularios de solicitud NI.
///
/// Misma API que [OutlineTextfieldWidget]: para migrar un campo basta con
/// cambiar el nombre de la clase. En Nicaragua usa el rediseño (etiqueta
/// arriba, caja rellena como `SearchDropdownV2`, error en rojo bajo la caja);
/// en Costa Rica devuelve el [OutlineTextfieldWidget] de siempre.
///
/// En el rediseño se ignoran [icon], [isValid], [padding] y [marginTop]:
/// el espaciado lo pone `SeccionSolicitudNi`. Un campo de solo lectura con
/// [onTap] (fechas) muestra un calendario; sin [onTap], un candado.
class CampoTextoSolicitudNi extends StatelessWidget {
  final void Function(String)? onFieldSubmitted;
  final void Function(PointerDownEvent)? onTapOutside;
  final int maxLength;
  final bool haveCounter;
  final String? hintText;
  final TextEditingController? textEditingController;
  final String title;
  final ValidatorCallback validator;
  final OnChangeCallback? onChange;
  final String? initialValue;
  final double? marginTop;
  final TextInputType? textInputType;
  final TextCapitalization textCapitalization;
  final bool readOnly;
  final bool? isValid;
  final Icon? icon;
  final bool isRequired;
  final VoidCallback? onTap;
  final List<TextInputFormatter>? inputFormatters;
  final EdgeInsetsGeometry padding;
  final Widget? suffixIcon;
  final TextAlign textAlign;
  final AutovalidateMode? autovalidateMode;

  const CampoTextoSolicitudNi({
    super.key,
    this.hintText = 'Ingresa tu texto',
    this.onFieldSubmitted,
    this.onTapOutside,
    required this.title,
    this.textEditingController,
    this.validator,
    this.initialValue,
    this.onChange,
    this.marginTop = 10,
    this.textInputType = TextInputType.text,
    this.textCapitalization = TextCapitalization.characters,
    this.readOnly = false,
    this.isValid,
    this.icon,
    this.isRequired = false,
    this.onTap,
    this.maxLength = 500,
    this.inputFormatters,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
    this.suffixIcon,
    this.textAlign = TextAlign.left,
    this.autovalidateMode,
  }) : haveCounter = false;

  const CampoTextoSolicitudNi.withCounter({
    super.key,
    this.hintText = 'Ingresa tu texto',
    this.onFieldSubmitted,
    this.onTapOutside,
    required this.title,
    this.textEditingController,
    this.validator,
    this.initialValue,
    this.onChange,
    this.marginTop = 10,
    this.textInputType = TextInputType.text,
    this.textCapitalization = TextCapitalization.characters,
    this.readOnly = false,
    this.isValid,
    this.icon,
    this.isRequired = false,
    this.maxLength = 500,
    this.onTap,
    this.inputFormatters,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
    this.suffixIcon,
    this.textAlign = TextAlign.left,
    this.autovalidateMode,
  }) : haveCounter = true;

  @override
  Widget build(BuildContext context) {
    if (!usaRedisenoSolicitudNi()) return _legacy();

    final esSelector = readOnly && onTap != null;
    final bloqueado = readOnly && onTap == null;

    final sufijo = suffixIcon ??
        (esSelector
            ? const Icon(
                Icons.calendar_today_outlined,
                size: 19,
                color: RedesignColors.inkMuted,
              )
            : bloqueado
                ? const Icon(
                    Icons.lock_outline_rounded,
                    size: 18,
                    color: RedesignColors.inkSubtle,
                  )
                : null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EtiquetaCampoSolicitudNi(title: title, isRequired: isRequired),
        const Gap(8),
        TextFormField(
          textAlign: textAlign,
          inputFormatters: inputFormatters,
          contextMenuBuilder: (context, editableTextState) => const SizedBox(),
          onFieldSubmitted: onFieldSubmitted,
          onTapOutside: onTapOutside,
          onTap: onTap,
          keyboardType: textInputType,
          controller: textEditingController,
          validator: validator,
          autovalidateMode: autovalidateMode,
          initialValue: initialValue,
          maxLength: maxLength,
          maxLines: null,
          onChanged: onChange,
          textCapitalization: textCapitalization,
          readOnly: readOnly,
          style: bloqueado
              ? estiloTextoCampoSolicitudNi.copyWith(
                  color: RedesignColors.inkMuted,
                )
              : estiloTextoCampoSolicitudNi,
          decoration: decoracionCampoSolicitudNi(
            hintText: hintText,
            suffixIcon: sufijo,
            bloqueado: bloqueado,
          ),
        ),
      ],
    );
  }

  Widget _legacy() {
    if (haveCounter) {
      return OutlineTextfieldWidget.withCounter(
        hintText: hintText,
        onFieldSubmitted: onFieldSubmitted,
        onTapOutside: onTapOutside,
        title: title,
        textEditingController: textEditingController,
        validator: validator,
        initialValue: initialValue,
        onChange: onChange,
        marginTop: marginTop,
        textInputType: textInputType,
        textCapitalization: textCapitalization,
        readOnly: readOnly,
        isValid: isValid,
        icon: icon,
        isRequired: isRequired,
        maxLength: maxLength,
        onTap: onTap,
        inputFormatters: inputFormatters,
        padding: padding,
        suffixIcon: suffixIcon,
        textAlign: textAlign,
        autovalidateMode: autovalidateMode,
      );
    }
    return OutlineTextfieldWidget(
      hintText: hintText,
      onFieldSubmitted: onFieldSubmitted,
      onTapOutside: onTapOutside,
      title: title,
      textEditingController: textEditingController,
      validator: validator,
      initialValue: initialValue,
      onChange: onChange,
      marginTop: marginTop,
      textInputType: textInputType,
      textCapitalization: textCapitalization,
      readOnly: readOnly,
      isValid: isValid,
      icon: icon,
      isRequired: isRequired,
      onTap: onTap,
      maxLength: maxLength,
      inputFormatters: inputFormatters,
      padding: padding,
      suffixIcon: suffixIcon,
      textAlign: textAlign,
      autovalidateMode: autovalidateMode,
    );
  }
}
