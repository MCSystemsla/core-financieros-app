import 'package:core_financiero_app/src/config/helpers/monto/teclado_monto_logica.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/teclado_monto_sheet.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/campo_texto_solicitud_ni.dart';
import 'package:flutter/material.dart';

export 'package:core_financiero_app/src/config/helpers/monto/teclado_monto_logica.dart'
    show LimitesMonto;

/// Campo de monto que se llena con [showTecladoMontoSheet] en vez del teclado
/// del sistema.
///
/// Se dibuja con [CampoTextoSolicitudNi]: rediseño en Nicaragua y el campo de
/// siempre en Honduras y Costa Rica. [onChange] recibe el texto con formato
/// (`15,000`), igual que con `CurrencyInputFormatter`.
///
/// [decimales] debe ser `true` solo si el modelo guarda el monto con
/// decimales. [monedaCodigo] y [limites] se leen al abrir el teclado, porque
/// la moneda y el producto pueden cambiar sin reconstruir el campo.
class CampoMontoWidget extends StatefulWidget {
  final String title;
  final String? initialValue;
  final String? hintText;
  final bool isRequired;
  final bool decimales;
  final Icon? icon;
  final ValidatorCallback validator;
  final AutovalidateMode? autovalidateMode;
  final ValueChanged<String> onChange;
  final String? Function()? monedaCodigo;
  final LimitesMonto Function()? limites;

  const CampoMontoWidget({
    super.key,
    required this.title,
    required this.onChange,
    this.initialValue,
    this.hintText = 'Ingresa Monto',
    this.isRequired = false,
    this.decimales = false,
    this.icon,
    this.validator,
    this.autovalidateMode,
    this.monedaCodigo,
    this.limites,
  });

  @override
  State<CampoMontoWidget> createState() => _CampoMontoWidgetState();
}

class _CampoMontoWidgetState extends State<CampoMontoWidget> {
  late final _controller = TextEditingController(
    text: TecladoMontoLogica(
      inicial: widget.initialValue,
      decimales: widget.decimales,
    ).formateado,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _abrir() async {
    final monto = await showTecladoMontoSheet(
      context: context,
      titulo: widget.title,
      simbolo: TecladoMontoLogica.simboloDeMoneda(widget.monedaCodigo?.call()),
      logica: TecladoMontoLogica(
        inicial: _controller.text,
        decimales: widget.decimales,
        limites: widget.limites?.call(),
      ),
    );
    if (monto == null || !mounted) return;
    // Antes que el controller: hay validadores que leen el valor que guarda
    // el formulario y no el texto del campo.
    widget.onChange(monto);
    _controller.text = monto;
  }

  @override
  Widget build(BuildContext context) {
    return CampoTextoSolicitudNi(
      textEditingController: _controller,
      title: widget.title,
      hintText: widget.hintText,
      isRequired: widget.isRequired,
      icon: widget.icon,
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      readOnly: true,
      onTap: _abrir,
      suffixIcon: const Icon(Icons.dialpad_rounded, size: 20),
    );
  }
}
