import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/search/sheet_search_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/search_dropdown_v2.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/catalogo_pais_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/rediseno_solicitud_ni.dart';
import 'package:flutter/material.dart';

/// Selector de una lista fija (sí/no, ubicación, actividad predominante…)
/// de los formularios de solicitud NI.
///
/// Misma API que [JLuxDropdown]. En Nicaragua se ve y se usa como
/// `SearchDropdownV2` (misma caja y misma hoja con buscador); en Costa Rica
/// devuelve el [JLuxDropdown] de siempre.
class ListaSolicitudNi<T> extends StatefulWidget {
  const ListaSolicitudNi({
    super.key,
    required this.title,
    required this.items,
    required this.onChanged,
    required this.toStringItem,
    required this.hintText,
    this.initialValue,
    this.validator,
    this.isEnabled = true,
    this.isLoading = false,
    this.isContainIcon = true,
    this.dropdownColor = Colors.transparent,
  });

  final String title;
  final String hintText;
  final T? initialValue;
  final ItemCallback<T> onChanged;
  final StringCallback<T> toStringItem;
  final ValidatorCallback<T> validator;
  final bool isEnabled;
  final bool isLoading;
  final bool isContainIcon;
  final List<T> items;
  final Color dropdownColor;

  @override
  State<ListaSolicitudNi<T>> createState() => _ListaSolicitudNiState<T>();
}

class _ListaSolicitudNiState<T> extends State<ListaSolicitudNi<T>> {
  final _fieldKey = GlobalKey<FormFieldState<T>>();
  T? _seleccionado;

  @override
  void initState() {
    super.initState();
    _seleccionado = widget.initialValue;
  }

  @override
  void didUpdateWidget(covariant ListaSolicitudNi<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialValue != oldWidget.initialValue) {
      _seleccionado = widget.initialValue;
    }
    // Si la lista cambia y la opción elegida ya no está, se limpia, como
    // hace el DropdownButton de JLuxDropdown.
    if (_seleccionado != null && !widget.items.contains(_seleccionado)) {
      _seleccionado = null;
    }
  }

  Future<void> _abrir() async {
    FocusScope.of(context).unfocus();
    final actual = _seleccionado;

    final resultado = await mostrarSearchDropdownSheet<T>(
      context: context,
      titulo: widget.title,
      items: widget.items,
      toStringItem: widget.toStringItem,
      esSeleccionado: actual == null ? null : (item) => item == actual,
    );

    if (resultado == null || !mounted) return;
    setState(() => _seleccionado = resultado.item);
    _fieldKey.currentState?.didChange(resultado.item);
    widget.onChanged(resultado.item);
  }

  @override
  Widget build(BuildContext context) {
    if (!usaRedisenoSolicitudNi()) {
      return JLuxDropdown<T>(
        title: widget.title,
        items: widget.items,
        onChanged: widget.onChanged,
        toStringItem: widget.toStringItem,
        hintText: widget.hintText,
        initialValue: widget.initialValue,
        validator: widget.validator,
        isEnabled: widget.isEnabled,
        isLoading: widget.isLoading,
        isContainIcon: widget.isContainIcon,
        dropdownColor: widget.dropdownColor,
      );
    }

    final seleccionado = _seleccionado;
    return FormField<T>(
      key: _fieldKey,
      initialValue: seleccionado,
      validator: (_) => widget.validator?.call(_seleccionado),
      builder: (field) => CajaSelectorSolicitudNi(
        title: widget.title,
        isRequired: widget.validator != null,
        valor: seleccionado == null ? null : widget.toStringItem(seleccionado),
        hintText: widget.isLoading ? 'Cargando…' : widget.hintText,
        enabled:
            widget.isEnabled && !widget.isLoading && widget.items.isNotEmpty,
        error: field.errorText,
        onTap: _abrir,
      ),
    );
  }
}

/// Selector de una lista de [Item] ya cargada (por ejemplo "Es PEPS").
///
/// Misma API que [SheetSearchDropdown]. En Nicaragua se ve y se usa como
/// `SearchDropdownV2`; en Costa Rica devuelve el [SheetSearchDropdown] de
/// siempre.
class ItemsSolicitudNi extends StatefulWidget {
  final String title;
  final bool isRequired;
  final ItemCallback<Item> onChanged;
  final ValidatorCallback<Item> validator;
  final String hintText;
  final bool enabled;
  final Item? selectedItem;
  final List<Item> items;
  final bool isLoading;

  const ItemsSolicitudNi({
    super.key,
    required this.title,
    required this.isRequired,
    required this.onChanged,
    this.validator,
    required this.hintText,
    required this.enabled,
    this.selectedItem,
    required this.items,
    this.isLoading = false,
  });

  @override
  State<ItemsSolicitudNi> createState() => _ItemsSolicitudNiState();
}

class _ItemsSolicitudNiState extends State<ItemsSolicitudNi> {
  final _fieldKey = GlobalKey<FormFieldState<Item>>();
  Item? _seleccionado;

  @override
  void initState() {
    super.initState();
    _seleccionado = widget.selectedItem;
  }

  Future<void> _abrir() async {
    FocusScope.of(context).unfocus();
    final actual = _seleccionado;

    final resultado = await mostrarSearchDropdownSheet<Item>(
      context: context,
      titulo: widget.title,
      items: widget.items,
      toStringItem: (item) => item.name,
      esSeleccionado:
          actual == null ? null : (item) => item.value == actual.value,
    );

    if (resultado == null || resultado.item == null || !mounted) return;
    setState(() => _seleccionado = resultado.item);
    _fieldKey.currentState?.didChange(resultado.item);
    widget.onChanged(resultado.item);
  }

  @override
  Widget build(BuildContext context) {
    if (!usaRedisenoSolicitudNi()) {
      return SheetSearchDropdown(
        title: widget.title,
        isRequired: widget.isRequired,
        onChanged: widget.onChanged,
        validator: widget.validator,
        hintText: widget.hintText,
        enabled: widget.enabled,
        selectedItem: widget.selectedItem,
        items: widget.items,
        isLoading: widget.isLoading,
      );
    }

    final nombre = _seleccionado?.name ?? '';
    return FormField<Item>(
      key: _fieldKey,
      initialValue: _seleccionado,
      validator: (_) => widget.validator?.call(_seleccionado),
      builder: (field) => CajaSelectorSolicitudNi(
        title: widget.title,
        isRequired: widget.isRequired || widget.validator != null,
        valor: nombre.isEmpty ? null : nombre,
        hintText: widget.isLoading ? 'Cargando…' : widget.hintText,
        enabled: widget.enabled && !widget.isLoading,
        error: field.errorText,
        onTap: _abrir,
      ),
    );
  }
}
