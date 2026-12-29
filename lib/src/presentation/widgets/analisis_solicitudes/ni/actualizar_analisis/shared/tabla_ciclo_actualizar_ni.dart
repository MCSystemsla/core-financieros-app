// ignore_for_file: deprecated_member_use

import 'package:core_financiero_app/src/config/helpers/class_validator/class_validator.dart';
import 'package:core_financiero_app/src/config/theme/app_colors.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_filas_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/forms/outline_textfield_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custon_elevated_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/cards/analisis_credit/ni/analisis_card_ventas_day.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/search/sheet_search_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_multi_formatter/formatters/currency_input_formatter.dart';
import 'package:flutter_multi_formatter/formatters/formatter_extension_methods.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

const _valorizaciones = [
  Item(name: 'Buena', value: 'B'),
  Item(name: 'Normal', value: 'N'),
  Item(name: 'Mala', value: 'M'),
];

/// Periodos de un ciclo (meses, días o semanas) del formulario de actualizar
/// análisis NI. Igual que en creación, los periodos son fijos: solo se cambia
/// su monto y su valorización.
class TablaCicloActualizarNi extends StatelessWidget {
  final String titulo;

  /// Etiqueta del monto en la hoja: `Venta` o `Valor de compra`.
  final String tituloMonto;
  final CicloActualizarNi ciclo;
  final void Function({
    required String periodo,
    required num monto,
    required String valorizacion,
  }) onActualizar;

  const TablaCicloActualizarNi({
    super.key,
    required this.titulo,
    required this.tituloMonto,
    required this.ciclo,
    required this.onActualizar,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titulo)),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const Gap(20),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: ciclo.periodos.length,
              itemBuilder: (context, index) {
                final e = ciclo.periodos[index];
                return AnalisisCardVentasDay(
                  subtitle: e.periodo,
                  title: e.valorizacion,
                  description: e.monto.toCurrencyString(),
                  onTap: () => showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => _PeriodoSheet(
                      periodo: e,
                      tituloMonto: tituloMonto,
                      onListo: (monto, valorizacion) => onActualizar(
                        periodo: e.periodo,
                        monto: monto,
                        valorizacion: valorizacion,
                      ),
                    ),
                  ),
                );
              },
            ),
            const Gap(20),
          ],
        ),
      ),
    );
  }
}

class _PeriodoSheet extends StatefulWidget {
  final PeriodoActualizarNi periodo;
  final String tituloMonto;
  final void Function(num monto, String valorizacion) onListo;

  const _PeriodoSheet({
    required this.periodo,
    required this.tituloMonto,
    required this.onListo,
  });

  @override
  State<_PeriodoSheet> createState() => _PeriodoSheetState();
}

class _PeriodoSheetState extends State<_PeriodoSheet> {
  final formKey = GlobalKey<FormState>();
  late num? monto = widget.periodo.monto;
  late String? valorizacion =
      widget.periodo.valorizacion.isEmpty ? null : widget.periodo.valorizacion;

  @override
  Widget build(BuildContext context) {
    final seleccionada =
        _valorizaciones.where((i) => i.value == valorizacion).firstOrNull;
    return AnimatedPadding(
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.44,
        maxChildSize: 0.7,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
            ),
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                controller: scrollController,
                child: Column(
                  children: [
                    const Gap(15),
                    Center(
                      child: Container(
                        width: 40,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const Gap(20),
                    SheetSearchDropdown(
                      enabled: true,
                      selectedItem: seleccionada,
                      items: _valorizaciones,
                      hintText: 'Selecciona una opcion',
                      isRequired: true,
                      title: 'Valorización',
                      validator: (value) =>
                          ClassValidator.validateRequired(value?.value),
                      onChanged: (value) {
                        if (value == null || !mounted) return;
                        valorizacion = value.value;
                      },
                    ),
                    const Gap(20),
                    OutlineTextfieldWidget(
                      textAlign: TextAlign.end,
                      initialValue: (monto == null || monto == 0)
                          ? null
                          : monto!.toCurrencyString(mantissaLength: 0),
                      title: widget.tituloMonto,
                      icon: const Icon(Icons.wallet),
                      textInputType: TextInputType.number,
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9,\.]')),
                        CurrencyInputFormatter(mantissaLength: 0),
                      ],
                      onChange: (value) {
                        monto = int.tryParse(
                              value.replaceAll(RegExp(r'[^0-9]'), ''),
                            ) ??
                            0;
                      },
                    ),
                    const Gap(20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: SizedBox(
                        width: double.infinity,
                        child: CustomElevatedButton(
                          enabled: true,
                          text: 'Guardar',
                          color: AppColors.greenLatern.withOpacity(0.4),
                          onPressed: () {
                            if (!formKey.currentState!.validate()) return;
                            widget.onListo(monto ?? 0, valorizacion!);
                            context.pop();
                          },
                        ),
                      ),
                    ),
                    const Gap(20),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
