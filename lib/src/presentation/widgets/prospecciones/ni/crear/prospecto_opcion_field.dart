import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/datasource/prospecciones/ni/prospecciones_catalogos.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/search_dropdown_v2.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

/// Selector del form de crear prospecto para catálogos que llegan en línea
/// (orígenes y `ESTADOPROSPECCION`), con el mismo aspecto que
/// `SearchDropdownV2`. `SearchDropdownV2` no sirve aquí porque lee un
/// catálogo local por código.
///
/// [valor] es el `valor` elegido (`''` = sin selección). Es obligatorio: el
/// validador marca el campo si queda vacío.
class ProspectoOpcionField extends StatelessWidget {
  final String title;
  final List<OpcionCatalogoProspeccion> opciones;
  final String valor;
  final ValueChanged<OpcionCatalogoProspeccion> onChanged;

  const ProspectoOpcionField({
    super.key,
    required this.title,
    required this.opciones,
    required this.valor,
    required this.onChanged,
  });

  OpcionCatalogoProspeccion? get _seleccionada {
    if (valor.isEmpty) return null;
    for (final opcion in opciones) {
      if (opcion.valor == valor) return opcion;
    }
    return null;
  }

  Future<void> _abrir(
    BuildContext context,
    FormFieldState<String> field,
  ) async {
    FocusScope.of(context).unfocus();
    final resultado =
        await mostrarSearchDropdownSheet<OpcionCatalogoProspeccion>(
      context: context,
      titulo: title,
      items: opciones,
      toStringItem: (opcion) => opcion.nombre,
      esSeleccionado: valor.isEmpty ? null : (opcion) => opcion.valor == valor,
      textoSinOpciones: 'No hay opciones disponibles.',
    );
    final opcion = resultado?.item;
    if (opcion == null) return;
    field.didChange(opcion.valor);
    onChanged(opcion);
  }

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      // La key recrea el campo si el valor cambia desde fuera.
      key: ValueKey('$title-$valor'),
      initialValue: valor,
      validator: (value) =>
          (value ?? '').trim().isEmpty ? 'Selecciona una opción' : null,
      builder: (field) => _campo(context, field),
    );
  }

  Widget _campo(BuildContext context, FormFieldState<String> field) {
    final seleccionada = _seleccionada;
    final error = field.errorText;
    final conError = error != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text.rich(
          TextSpan(
            text: title,
            children: const [
              TextSpan(
                text: ' *',
                style: TextStyle(color: RedesignColors.red),
              ),
            ],
          ),
          style: const TextStyle(
            fontSize: 14,
            height: 1.3,
            fontWeight: FontWeight.w600,
            color: RedesignColors.ink,
          ),
        ),
        const Gap(8),
        Semantics(
          button: true,
          label: title,
          child: Material(
            color:
                conError ? RedesignColors.surface : RedesignColors.background,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: conError ? RedesignColors.red : RedesignColors.border,
                width: conError ? 1.5 : 1,
              ),
            ),
            child: InkWell(
              onTap: () => _abrir(context, field),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          seleccionada?.nombre ?? 'Selecciona una opción',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: seleccionada != null
                              ? const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: RedesignColors.ink,
                                )
                              : const TextStyle(
                                  fontSize: 14,
                                  color: RedesignColors.inkSubtle,
                                ),
                        ),
                      ),
                      const Gap(10),
                      const Icon(
                        Icons.search_rounded,
                        size: 20,
                        color: RedesignColors.inkMuted,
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
                  error,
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
