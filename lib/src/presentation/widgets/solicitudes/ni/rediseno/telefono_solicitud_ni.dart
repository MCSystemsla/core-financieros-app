import 'package:core_financiero_app/src/presentation/widgets/forms/commentary_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/inputs/country_input.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/rediseno_solicitud_ni.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';

/// Teléfono con código de país de los formularios de solicitud NI.
///
/// Misma API que [CountryInput]. En Nicaragua usa la caja del rediseño con
/// el selector de código a la izquierda; en Costa Rica, el [CountryInput] de
/// siempre. En el rediseño se ignoran [icon] e [isValid].
class TelefonoSolicitudNi extends StatelessWidget {
  final void Function(String)? onFieldSubmitted;
  final void Function(PointerDownEvent)? onTapOutside;
  final int maxLength;
  final bool? haveCounter;
  final String? hintText;
  final TextEditingController? textEditingController;
  final String title;
  final ValidatorCallback validator;
  final OnChangeCallback? onChange;
  final OnChangeCallback<CountryCode>? onCountryCodeChange;
  final String? initialValue;
  final double? marginTop;
  final TextInputType? textInputType;
  final TextCapitalization? textCapitalization;
  final bool? readOnly;
  final bool? isValid;
  final Icon? icon;
  final bool isRequired;
  final VoidCallback? onTap;
  final List<TextInputFormatter>? inputFormatters;
  final CountryCodeInput countryCodeInput;

  const TelefonoSolicitudNi({
    super.key,
    this.onFieldSubmitted,
    this.onCountryCodeChange,
    this.onTapOutside,
    required this.maxLength,
    this.haveCounter,
    this.hintText,
    this.textEditingController,
    required this.title,
    this.validator,
    this.onChange,
    this.initialValue,
    this.marginTop,
    this.textInputType,
    this.textCapitalization,
    this.readOnly,
    this.isValid,
    this.icon,
    required this.isRequired,
    this.onTap,
    this.inputFormatters,
    this.countryCodeInput = CountryCodeInput.ni,
  });

  @override
  Widget build(BuildContext context) {
    if (!usaRedisenoSolicitudNi()) {
      return CountryInput(
        onFieldSubmitted: onFieldSubmitted,
        onCountryCodeChange: onCountryCodeChange,
        onTapOutside: onTapOutside,
        maxLength: maxLength,
        haveCounter: haveCounter,
        hintText: hintText,
        textEditingController: textEditingController,
        title: title,
        validator: validator,
        onChange: onChange,
        initialValue: initialValue,
        marginTop: marginTop,
        textInputType: textInputType,
        textCapitalization: textCapitalization,
        readOnly: readOnly,
        isValid: isValid,
        icon: icon,
        isRequired: isRequired,
        onTap: onTap,
        inputFormatters: inputFormatters,
        countryCodeInput: countryCodeInput,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EtiquetaCampoSolicitudNi(title: title, isRequired: isRequired),
        const Gap(8),
        TextFormField(
          inputFormatters: inputFormatters,
          contextMenuBuilder: (context, editableTextState) => const SizedBox(),
          onFieldSubmitted: onFieldSubmitted,
          onTapOutside: onTapOutside,
          onTap: onTap,
          keyboardType: textInputType,
          controller: textEditingController,
          validator: validator,
          initialValue: initialValue,
          maxLength: maxLength,
          onChanged: onChange,
          textCapitalization: textCapitalization ?? TextCapitalization.none,
          readOnly: readOnly ?? false,
          style: estiloTextoCampoSolicitudNi,
          decoration: decoracionCampoSolicitudNi(
            hintText: hintText,
            prefixIcon: CountryCodePicker(
              hideSearch: true,
              dialogSize: const Size.fromHeight(520),
              headerText: 'Seleccionar Pais',
              padding: const EdgeInsets.only(left: 4),
              onChanged: onCountryCodeChange,
              initialSelection: countryCodeInput.name.toUpperCase(),
              countryFilter: const ['HN', 'NI', 'PA', 'CR'],
              showCountryOnly: false,
              showDropDownButton: true,
              showOnlyCountryWhenClosed: false,
              alignLeft: false,
              textStyle: estiloTextoCampoSolicitudNi,
            ),
          ),
        ),
      ],
    );
  }
}
