import 'package:core_financiero_app/src/datasource/flavor/flavor.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/search_dropdown_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/search_dropdown_v2.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/rediseno_solicitud_ni.dart';
import 'package:flutter/material.dart';

/// Selector de catálogo de los formularios de solicitud NI.
///
/// Misma API que [SearchDropdownWidget]. En Nicaragua usa [SearchDropdownV2]
/// tal cual; en Costa Rica, el [SearchDropdownWidget] de siempre.
///
/// [SearchDropdownWidget] marca todos los campos con `*`; [SearchDropdownV2]
/// solo los obligatorios, así que aquí cuenta como obligatorio el que tiene
/// [isRequired] o un [validator].
class DropdownSolicitudNi extends StatelessWidget {
  final String codigo;
  final String title;
  final bool isRequired;
  final ItemCallback<Item> onChanged;
  final ValidatorCallback<Item> validator;
  final String hintText;
  final bool enabled;
  final Item? selectedItem;
  final Flavor flavor;

  const DropdownSolicitudNi({
    super.key,
    required this.codigo,
    required this.title,
    this.isRequired = false,
    required this.onChanged,
    this.validator,
    this.hintText = 'Selecciona una opción',
    this.enabled = true,
    this.selectedItem,
    this.flavor = Flavor.nicaragua,
  });

  @override
  Widget build(BuildContext context) {
    if (!usaRedisenoSolicitudNi()) {
      return SearchDropdownWidget(
        codigo: codigo,
        title: title,
        isRequired: isRequired,
        onChanged: onChanged,
        validator: validator,
        hintText: hintText,
        enabled: enabled,
        selectedItem: selectedItem,
        flavor: flavor,
      );
    }
    return SearchDropdownV2(
      codigo: codigo,
      title: title,
      isRequired: isRequired || validator != null,
      onChanged: onChanged,
      validator: validator,
      hintText: hintText,
      enabled: enabled,
      selectedItem: selectedItem,
      flavor: flavor,
    );
  }
}
