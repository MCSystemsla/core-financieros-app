import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

/// Dato de un chip de [ComiteGrupalIntegranteChips].
class ComiteGrupalIntegranteChip {
  final int numeroSolicitud;
  final String nombre;
  final bool verificado;

  const ComiteGrupalIntegranteChip({
    required this.numeroSolicitud,
    required this.nombre,
    required this.verificado,
  });
}

/// Fila horizontal de chips compactos con los integrantes del comité grupal
/// HN (SPEC 17): nombre corto y punto verde (verificado) o ámbar
/// (pendiente). El seleccionado se resalta y se desplaza a la vista.
class ComiteGrupalIntegranteChips extends StatefulWidget {
  final List<ComiteGrupalIntegranteChip> integrantes;
  final int? seleccionado;

  /// `false` deshabilita todos los chips (p. ej. durante un cálculo).
  final bool enabled;
  final ValueChanged<ComiteGrupalIntegranteChip> onSelected;

  const ComiteGrupalIntegranteChips({
    super.key,
    required this.integrantes,
    required this.seleccionado,
    required this.onSelected,
    this.enabled = true,
  });

  @override
  State<ComiteGrupalIntegranteChips> createState() =>
      _ComiteGrupalIntegranteChipsState();
}

class _ComiteGrupalIntegranteChipsState
    extends State<ComiteGrupalIntegranteChips> {
  final Map<int, GlobalKey> _keys = {};

  GlobalKey _keyDe(int numeroSolicitud) =>
      _keys.putIfAbsent(numeroSolicitud, GlobalKey.new);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _mostrarSeleccionado());
  }

  @override
  void didUpdateWidget(covariant ComiteGrupalIntegranteChips oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.seleccionado != widget.seleccionado) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _mostrarSeleccionado());
    }
  }

  void _mostrarSeleccionado() {
    final seleccionado = widget.seleccionado;
    if (!mounted || seleccionado == null) return;
    final chipContext = _keys[seleccionado]?.currentContext;
    if (chipContext == null) return;
    Scrollable.ensureVisible(
      chipContext,
      alignment: 0.5,
      duration: const Duration(milliseconds: 400),
      curve: Curves.fastOutSlowIn,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            for (int i = 0; i < widget.integrantes.length; i++) ...[
              if (i > 0) const Gap(8),
              _Chip(
                key: _keyDe(widget.integrantes[i].numeroSolicitud),
                integrante: widget.integrantes[i],
                seleccionado: widget.integrantes[i].numeroSolicitud ==
                    widget.seleccionado,
                enabled: widget.enabled,
                onTap: () => widget.onSelected(widget.integrantes[i]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final ComiteGrupalIntegranteChip integrante;
  final bool seleccionado;
  final bool enabled;
  final VoidCallback onTap;

  const _Chip({
    super.key,
    required this.integrante,
    required this.seleccionado,
    required this.enabled,
    required this.onTap,
  });

  /// Primeras dos palabras del nombre.
  String get _nombreCorto {
    final partes = integrante.nombre
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (partes.isEmpty) return '${integrante.numeroSolicitud}';
    return partes.take(2).join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final fondo = seleccionado ? RedesignColors.ink : RedesignColors.surface;
    final texto = seleccionado ? RedesignColors.surface : RedesignColors.ink;

    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Material(
        color: fondo,
        borderRadius: BorderRadius.circular(99),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(99),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(99),
              border: Border.all(
                color:
                    seleccionado ? RedesignColors.ink : RedesignColors.border,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 8,
                  width: 8,
                  decoration: BoxDecoration(
                    color: integrante.verificado
                        ? RedesignColors.onlineDot
                        : RedesignColors.amber,
                    shape: BoxShape.circle,
                  ),
                ),
                const Gap(8),
                Text(
                  _nombreCorto,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight:
                        seleccionado ? FontWeight.w600 : FontWeight.w500,
                    color: texto,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
