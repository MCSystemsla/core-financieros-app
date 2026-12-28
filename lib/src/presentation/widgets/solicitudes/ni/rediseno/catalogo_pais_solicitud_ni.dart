import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/solicitudes_db_service.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/catalogo/catalogo_valor_nacionalidad.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/search_dropdown_v2.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/rediseno_solicitud_ni.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

/// Selector de país/nacionalidad de los formularios de solicitud NI.
///
/// Misma API que [CatalogoValorNacionalidad]. En Nicaragua se ve y se usa
/// como `SearchDropdownV2` (misma caja, misma hoja con buscador); en Costa
/// Rica devuelve el [CatalogoValorNacionalidad] de siempre.
class CatalogoPaisSolicitudNi extends StatefulWidget {
  final String hintText;
  final String title;
  final ItemCallback<ItemNacionalidad> onChanged;
  final String codigo;
  final String? where;
  final ItemNacionalidad? selectedItem;
  final ValidatorCallback<ItemNacionalidad> validator;
  final bool enabled;
  final bool isRequired;

  const CatalogoPaisSolicitudNi({
    super.key,
    required this.hintText,
    required this.title,
    required this.onChanged,
    required this.codigo,
    this.where,
    this.selectedItem,
    this.validator,
    this.enabled = true,
    this.isRequired = false,
  });

  @override
  State<CatalogoPaisSolicitudNi> createState() =>
      _CatalogoPaisSolicitudNiState();
}

class _CatalogoPaisSolicitudNiState extends State<CatalogoPaisSolicitudNi> {
  final _fieldKey = GlobalKey<FormFieldState<ItemNacionalidad>>();
  ItemNacionalidad? _seleccionado;

  @override
  void initState() {
    super.initState();
    _seleccionado = widget.selectedItem;
  }

  @override
  void didUpdateWidget(covariant CatalogoPaisSolicitudNi oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedItem != oldWidget.selectedItem) {
      _seleccionado = widget.selectedItem;
    }
  }

  bool get _tieneValor => _seleccionado?.nombre.isNotEmpty ?? false;

  Future<void> _abrir() async {
    FocusScope.of(context).unfocus();
    final items = global<ObjectBoxService>()
        .getNacionalidadPaises(
          codigo: widget.codigo,
          whereClause: widget.where ?? '',
        )
        .map(
          (e) => ItemNacionalidad(
            id: e.id,
            valor: e.valor,
            nombre: e.nombre,
            relacion: e.relacion,
          ),
        )
        .toList();
    final actual = _tieneValor ? _seleccionado : null;

    final resultado = await mostrarSearchDropdownSheet<ItemNacionalidad>(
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
      return CatalogoValorNacionalidad(
        hintText: widget.hintText,
        title: widget.title,
        onChanged: widget.onChanged,
        codigo: widget.codigo,
        where: widget.where,
        selectedItem: widget.selectedItem,
        validator: widget.validator,
        enabled: widget.enabled,
      );
    }

    return FormField<ItemNacionalidad>(
      key: _fieldKey,
      initialValue: _seleccionado,
      validator: (_) => widget.validator?.call(_seleccionado),
      builder: (field) => CajaSelectorSolicitudNi(
        title: widget.title,
        isRequired: widget.isRequired || widget.validator != null,
        valor: _tieneValor ? _seleccionado!.nombre : null,
        hintText: widget.hintText,
        enabled: widget.enabled,
        error: field.errorText,
        onTap: _abrir,
      ),
    );
  }
}

/// Caja de un selector con la misma apariencia que `SearchDropdownV2`:
/// etiqueta arriba, valor en caja rellena, lupa, candado si está
/// deshabilitado, y borde rojo con mensaje cuando hay [error].
class CajaSelectorSolicitudNi extends StatelessWidget {
  final String title;
  final bool isRequired;
  final String? valor;
  final String hintText;
  final bool enabled;
  final String? error;
  final VoidCallback onTap;

  const CajaSelectorSolicitudNi({
    super.key,
    required this.title,
    required this.isRequired,
    required this.valor,
    required this.hintText,
    required this.enabled,
    required this.error,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final conError = error != null;
    final tieneValor = valor != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EtiquetaCampoSolicitudNi(
          title: title,
          isRequired: isRequired,
          enabled: enabled,
        ),
        const Gap(8),
        Semantics(
          button: true,
          enabled: enabled,
          label: title,
          child: Material(
            color: !enabled
                ? RedesignColors.tagBackground
                : conError
                    ? RedesignColors.surface
                    : RedesignColors.background,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: conError ? RedesignColors.red : RedesignColors.border,
                width: conError ? 1.5 : 1,
              ),
            ),
            child: InkWell(
              onTap: enabled ? onTap : null,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          valor ?? hintText,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: tieneValor
                              ? TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: enabled
                                      ? RedesignColors.ink
                                      : RedesignColors.inkMuted,
                                )
                              : const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                  color: RedesignColors.inkSubtle,
                                ),
                        ),
                      ),
                      const Gap(10),
                      Icon(
                        enabled
                            ? Icons.search_rounded
                            : Icons.lock_outline_rounded,
                        size: enabled ? 20 : 18,
                        color: enabled
                            ? RedesignColors.inkMuted
                            : RedesignColors.inkSubtle,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (conError) ...[
          const Gap(6),
          Row(
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 14,
                color: RedesignColors.red,
              ),
              const Gap(6),
              Expanded(
                child: Text(
                  error!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: RedesignColors.red,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
