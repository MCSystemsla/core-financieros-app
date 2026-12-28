import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/catalogo_frecuencia_pago/catalogo_frecuencia_pago.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/solicitudes_db_service.dart';
import 'package:core_financiero_app/src/presentation/screens/solicitudes/ni/crear_solicitud_screen.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/catalogo_frecuencia_pago_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/catalogo_producto_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/search_dropdown_v2.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/catalogo_pais_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/rediseno_solicitud_ni.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

/// Producto de crédito en los formularios de solicitud NI.
///
/// Misma API que [CatalogoProductoDropdown]. En Nicaragua se ve y se usa
/// como `SearchDropdownV2`; en Costa Rica devuelve el
/// [CatalogoProductoDropdown] de siempre. Las opciones son las mismas.
class ProductoSolicitudNi extends StatefulWidget {
  final String title;
  final bool isRequired;
  final ItemCallback<Item> onChanged;
  final ValidatorCallback<Item> validator;
  final String hintText;
  final bool enabled;
  final Item? selectedItem;
  final TypeForm typeForm;

  const ProductoSolicitudNi({
    super.key,
    required this.title,
    this.isRequired = false,
    required this.onChanged,
    this.validator,
    this.hintText = 'Selecciona una opción',
    this.enabled = true,
    this.selectedItem,
    required this.typeForm,
  });

  @override
  State<ProductoSolicitudNi> createState() => _ProductoSolicitudNiState();
}

class _ProductoSolicitudNiState extends State<ProductoSolicitudNi> {
  final _fieldKey = GlobalKey<FormFieldState<Item>>();
  Item? _seleccionado;

  @override
  void initState() {
    super.initState();
    _seleccionado = widget.selectedItem;
  }

  Future<void> _abrir() async {
    FocusScope.of(context).unfocus();
    final uuid = const Uuid().v4();
    final items = global<ObjectBoxService>()
        .getCatalogoProductos(tipo: widget.typeForm)
        .map(
          (e) => Item(
            id: uuid,
            value: e.valor,
            name: e.nombre,
            interes: e.interes ?? 0,
            montoMaximo: e.montoMaximo ?? 0,
            montoMinimo: e.montoMinimo ?? 0,
          ),
        )
        .toList();
    final actual = _seleccionado;

    final resultado = await mostrarSearchDropdownSheet<Item>(
      context: context,
      titulo: widget.title,
      items: items,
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
      return CatalogoProductoDropdown(
        title: widget.title,
        isRequired: widget.isRequired,
        onChanged: widget.onChanged,
        validator: widget.validator,
        hintText: widget.hintText,
        enabled: widget.enabled,
        selectedItem: widget.selectedItem,
        typeForm: widget.typeForm,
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
        hintText: widget.hintText,
        enabled: widget.enabled,
        error: field.errorText,
        onTap: _abrir,
      ),
    );
  }
}

/// Frecuencia de pago en los formularios de solicitud NI.
///
/// Misma API que [CatalogoFrecuenciaPagoDropdown]. En Nicaragua se ve y se
/// usa como `SearchDropdownV2`; en Costa Rica devuelve el
/// [CatalogoFrecuenciaPagoDropdown] de siempre.
class FrecuenciaPagoSolicitudNi extends StatefulWidget {
  final String title;
  final bool isRequired;
  final ItemCallback<CatalogoFrecuenciaItem> onChanged;
  final ValidatorCallback<CatalogoFrecuenciaItem> validator;
  final String hintText;
  final bool enabled;
  final CatalogoFrecuenciaItem? selectedItem;

  const FrecuenciaPagoSolicitudNi({
    super.key,
    required this.title,
    this.isRequired = false,
    required this.onChanged,
    this.validator,
    this.hintText = 'Selecciona una opción',
    this.enabled = true,
    this.selectedItem,
  });

  @override
  State<FrecuenciaPagoSolicitudNi> createState() =>
      _FrecuenciaPagoSolicitudNiState();
}

class _FrecuenciaPagoSolicitudNiState extends State<FrecuenciaPagoSolicitudNi> {
  final _fieldKey = GlobalKey<FormFieldState<CatalogoFrecuenciaItem>>();
  CatalogoFrecuenciaItem? _seleccionado;

  @override
  void initState() {
    super.initState();
    _seleccionado = widget.selectedItem;
  }

  Future<void> _abrir() async {
    FocusScope.of(context).unfocus();
    final items = global<ObjectBoxService>()
        .getCatalogoFrecuenciaPago()
        .map(
          (e) => CatalogoFrecuenciaItem(
            valor: e.valor,
            nombre: e.nombre,
            meses: e.meses,
          ),
        )
        .toList();
    final actual = _seleccionado;

    final resultado = await mostrarSearchDropdownSheet<CatalogoFrecuenciaItem>(
      context: context,
      titulo: widget.title,
      items: items,
      toStringItem: (item) => item.nombre,
      esSeleccionado:
          actual == null ? null : (item) => item.valor == actual.valor,
    );

    if (resultado == null || resultado.item == null || !mounted) return;
    setState(() => _seleccionado = resultado.item);
    _fieldKey.currentState?.didChange(resultado.item);
    widget.onChanged(resultado.item);
  }

  @override
  Widget build(BuildContext context) {
    if (!usaRedisenoSolicitudNi()) {
      return CatalogoFrecuenciaPagoDropdown(
        title: widget.title,
        isRequired: widget.isRequired,
        onChanged: widget.onChanged,
        validator: widget.validator,
        hintText: widget.hintText,
        enabled: widget.enabled,
        selectedItem: widget.selectedItem,
      );
    }

    final nombre = _seleccionado?.nombre ?? '';
    return FormField<CatalogoFrecuenciaItem>(
      key: _fieldKey,
      initialValue: _seleccionado,
      validator: (_) => widget.validator?.call(_seleccionado),
      builder: (field) => CajaSelectorSolicitudNi(
        title: widget.title,
        isRequired: widget.isRequired || widget.validator != null,
        valor: nombre.isEmpty ? null : nombre,
        hintText: widget.hintText,
        enabled: widget.enabled,
        error: field.errorText,
        onTap: _abrir,
      ),
    );
  }
}
