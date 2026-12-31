import 'package:core_financiero_app/src/config/helpers/monto/teclado_monto_logica.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Teclado de montos en un bottom sheet, como el de las apps de bancos.
///
/// Devuelve el monto con formato (`15,000` o, con decimales, `15,000.50`), o
/// `null` si se cancela. Con [LimitesMonto] en [logica] muestra el rango del
/// producto y no deja aplicar un monto fuera de él. [simbolo] vacío no se
/// muestra. No llamarlo directo desde un formulario: usar `CampoMontoWidget`.
Future<String?> showTecladoMontoSheet({
  required BuildContext context,
  required TecladoMontoLogica logica,
  required String titulo,
  String simbolo = '',
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: RedesignColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => TecladoMontoSheet(
      inicial: logica,
      titulo: titulo,
      simbolo: simbolo,
    ),
  );
}

class TecladoMontoSheet extends StatefulWidget {
  final TecladoMontoLogica inicial;
  final String titulo;
  final String simbolo;

  const TecladoMontoSheet({
    super.key,
    required this.inicial,
    required this.titulo,
    this.simbolo = '',
  });

  @override
  State<TecladoMontoSheet> createState() => _TecladoMontoSheetState();
}

class _TecladoMontoSheetState extends State<TecladoMontoSheet> {
  static const _atajos = [500, 1000, 5000];

  late TecladoMontoLogica _logica = widget.inicial;

  void _cambiar(TecladoMontoLogica nueva) {
    HapticFeedback.selectionClick();
    setState(() => _logica = nueva);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: RedesignColors.border,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.titulo,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: RedesignColors.ink,
                  ),
                ),
              ),
              TextButton(
                onPressed: _logica.texto.isEmpty
                    ? null
                    : () => _cambiar(_logica.limpiar()),
                style: TextButton.styleFrom(
                  foregroundColor: RedesignColors.teal,
                  disabledForegroundColor: RedesignColors.inkSubtle,
                ),
                child: const Text('Limpiar'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _Monto(logica: _logica, simbolo: widget.simbolo),
          const SizedBox(height: 14),
          _fila([
            for (final atajo in _atajos)
              OutlinedButton(
                onPressed: () => _cambiar(_logica.sumar(atajo)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: RedesignColors.ink,
                  side: const BorderSide(color: RedesignColors.border),
                  shape: const StadiumBorder(),
                  minimumSize: const Size(0, 44),
                  padding: EdgeInsets.zero,
                ),
                child: Text('+${TecladoMontoLogica.formatear(atajo, false)}'),
              ),
          ]),
          const SizedBox(height: 14),
          for (final digitos in const ['123', '456', '789']) ...[
            _fila([for (final d in digitos.split('')) _digito(d)]),
            const SizedBox(height: 8),
          ],
          _fila([
            if (_logica.decimales)
              _Tecla(
                etiqueta: 'Punto decimal',
                onTap: () => _cambiar(_logica.punto()),
                child: const Text('.'),
              )
            else
              _digito('000'),
            _digito('0'),
            _Tecla(
              etiqueta: 'Borrar',
              onTap: () => _cambiar(_logica.borrar()),
              onLongPress: () => _cambiar(_logica.limpiar()),
              child: const Icon(Icons.backspace_outlined, size: 24),
            ),
          ]),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: RedesignColors.ink,
                    side: const BorderSide(color: RedesignColors.border),
                    minimumSize: const Size(0, 52),
                    shape: _formaBoton,
                  ),
                  child: const Text('Cancelar'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: _logica.puedeAplicar
                      ? () => Navigator.of(context).pop(_logica.formateado)
                      : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: RedesignColors.green,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: RedesignColors.border,
                    disabledForegroundColor: RedesignColors.inkMuted,
                    minimumSize: const Size(0, 52),
                    shape: _formaBoton,
                  ),
                  child: const Text('Usar monto'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static final _formaBoton = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(14),
  );

  Widget _digito(String digitos) => _Tecla(
        etiqueta: digitos,
        onTap: () => _cambiar(_logica.digitar(digitos)),
        child: Text(digitos),
      );

  Widget _fila(List<Widget> hijos) => Row(
        children: [
          for (final (i, hijo) in hijos.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(child: hijo),
          ],
        ],
      );
}

class _Monto extends StatelessWidget {
  final TecladoMontoLogica logica;
  final String simbolo;

  const _Monto({required this.logica, required this.simbolo});

  @override
  Widget build(BuildContext context) {
    final (fondo, color) = logica.fueraDeLimites
        ? (RedesignColors.redTint, RedesignColors.red)
        : logica.valor == 0
            ? (RedesignColors.tagBackground, RedesignColors.inkMuted)
            : (RedesignColors.greenTint, RedesignColors.green);
    final mensaje = logica.mensaje(simbolo);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 60,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text.rich(
                TextSpan(
                  children: [
                    if (simbolo.isNotEmpty)
                      TextSpan(
                        text: '$simbolo ',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    TextSpan(text: logica.visible),
                  ],
                ),
                maxLines: 1,
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w600,
                  color: color,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          if (mensaje != null)
            Text(
              mensaje,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
        ],
      ),
    );
  }
}

class _Tecla extends StatelessWidget {
  final String etiqueta;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final Widget child;

  const _Tecla({
    required this.etiqueta,
    required this.onTap,
    required this.child,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: etiqueta,
      button: true,
      excludeSemantics: true,
      onTap: onTap,
      child: TextButton(
        onPressed: onTap,
        onLongPress: onLongPress,
        style: TextButton.styleFrom(
          backgroundColor: RedesignColors.background,
          foregroundColor: RedesignColors.ink,
          minimumSize: const Size(0, 56),
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w500,
          ),
        ),
        child: child,
      ),
    );
  }
}
