import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/rediseno_solicitud_ni.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';

// Piezas de la pantalla "Ingresar cliente" de Nicaragua (rediseño 2026,
// propuesta A): nueva menor, asalariado y represtamo.

/// Campo del número de documento: etiqueta arriba, caja rellena con un
/// contador `n/largo` a la derecha y una ayuda de formato debajo.
///
/// Con [largo] en `0` no muestra contador y acepta hasta 20 caracteres.
class CampoDocumentoClienteNi extends StatelessWidget {
  final TextEditingController controller;
  final String title;
  final String hintText;
  final String ayuda;
  final int largo;
  final FormFieldValidator<String>? validator;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onFieldSubmitted;

  const CampoDocumentoClienteNi({
    super.key,
    required this.controller,
    required this.title,
    required this.hintText,
    required this.ayuda,
    this.largo = 0,
    this.validator,
    this.inputFormatters,
    this.onFieldSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EtiquetaCampoSolicitudNi(title: title, isRequired: true),
        const Gap(8),
        TextFormField(
          controller: controller,
          validator: validator,
          inputFormatters: inputFormatters,
          onFieldSubmitted: onFieldSubmitted,
          maxLength: largo > 0 ? largo : 20,
          textCapitalization: TextCapitalization.characters,
          textInputAction: TextInputAction.search,
          autocorrect: false,
          enableSuggestions: false,
          style: estiloTextoCampoSolicitudNi.copyWith(letterSpacing: 0.5),
          decoration: decoracionCampoSolicitudNi(
            hintText: hintText,
            prefixIcon: const Icon(
              Icons.badge_outlined,
              size: 20,
              color: RedesignColors.inkMuted,
            ),
            suffixIcon: largo > 0
                ? _ContadorDocumento(controller: controller, largo: largo)
                : null,
          ),
        ),
        const Gap(6),
        Text(
          ayuda,
          style: const TextStyle(
            fontSize: 12,
            height: 1.35,
            color: RedesignColors.inkSubtle,
          ),
        ),
      ],
    );
  }
}

class _ContadorDocumento extends StatelessWidget {
  final TextEditingController controller;
  final int largo;

  const _ContadorDocumento({required this.controller, required this.largo});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final completo = value.text.length == largo;
        return Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Align(
            alignment: Alignment.centerRight,
            widthFactor: 1,
            child: Text(
              '${value.text.length}/$largo',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
                color:
                    completo ? RedesignColors.green : RedesignColors.inkSubtle,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Nota informativa teal bajo la tarjeta del documento.
class AvisoClienteNi extends StatelessWidget {
  final String texto;

  const AvisoClienteNi({super.key, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: RedesignColors.tealTint,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.info_outline_rounded,
              size: 18,
              color: RedesignColors.teal,
            ),
            const Gap(10),
            Expanded(
              child: Text(
                texto,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.45,
                  color: RedesignColors.teal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pie fijo con el botón verde "Buscar cliente". Mientras [cargando] muestra
/// un indicador y "Buscando cliente…" y no se puede tocar.
class BotonBuscarClienteNi extends StatelessWidget {
  final bool cargando;
  final VoidCallback onPressed;

  const BotonBuscarClienteNi({
    super.key,
    required this.cargando,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        color: RedesignColors.background,
        border: Border(top: BorderSide(color: RedesignColors.border)),
      ),
      child: SizedBox(
        height: 56,
        width: double.infinity,
        child: FilledButton(
          onPressed: cargando ? null : onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: RedesignColors.green,
            disabledBackgroundColor: RedesignColors.green,
            foregroundColor: Colors.white,
            disabledForegroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (cargando)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: Colors.white,
                  ),
                )
              else
                const Icon(Icons.search_rounded, size: 20),
              const Gap(10),
              Text(
                cargando ? 'Buscando cliente…' : 'Buscar cliente',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
