// ignore_for_file: deprecated_member_use

import 'package:core_financiero_app/src/config/helpers/class_validator/class_validator.dart';
import 'package:core_financiero_app/src/config/helpers/uppercase_text/uppercase_text_formatter.dart';
import 'package:core_financiero_app/src/config/theme/app_colors.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_filas_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_ni_comun.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/shared/opciones_fila_actualizar_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/forms/outline_textfield_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custon_elevated_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/cards/analisis_credit/ni/analisis_card_ventas_day.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/no_data/empty_list_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_multi_formatter/formatters/currency_input_formatter.dart';
import 'package:flutter_multi_formatter/formatters/formatter_extension_methods.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

/// Tabla de inventario de los formularios de actualizar análisis NI, con los
/// mismos campos que las de creación (`TableInventarioMenorMilNi`,
/// `TableInventarioNiWidget`, `InventarioReprestamoNi`). Cada tipo la envuelve
/// con su cubit. Una fila editada conserva su `ID`; solo las nuevas se quitan.
class TablaInventarioActualizarNi extends StatelessWidget {
  final List<InventarioActualizarNi> filas;
  final ValueChanged<InventarioActualizarNi> onGuardar;
  final void Function(int index, InventarioActualizarNi fila) onEditar;
  final ValueChanged<int> onQuitar;

  const TablaInventarioActualizarNi({
    super.key,
    required this.filas,
    required this.onGuardar,
    required this.onEditar,
    required this.onQuitar,
  });

  void _abrirFormulario(BuildContext context, {int? index}) {
    showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      builder: (_) => _InventarioSheet(
        actual: index == null ? null : filas[index],
        onListo: (fila) =>
            index == null ? onGuardar(fila) : onEditar(index, fila),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(context),
        label: const Row(
          children: [
            Icon(Icons.add, color: Colors.white),
            Text('Agregar Inventario', style: TextStyle(color: Colors.white)),
          ],
        ),
        backgroundColor: Colors.black,
      ),
      appBar: AppBar(title: const Text('Inventario')),
      body: filas.isEmpty
          ? const EmptyListWidget(message: 'No hay inventario para mostrar')
          : SingleChildScrollView(
              child: Column(
                children: [
                  const Gap(20),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filas.length,
                    itemBuilder: (context, index) {
                      final e = filas[index];
                      return AnalisisCardVentasDay(
                        subtitle: e.articulo,
                        title:
                            'Costo de venta: ${e.costoVentaPorcentaje.toStringAsFixed(2)}',
                        description: e.precioVenta.toCurrencyString(),
                        onTap: () => mostrarOpcionesFilaActualizarNi(
                          context: context,
                          esNueva: esFilaNuevaNi(e.id),
                          onEdit: () => _abrirFormulario(context, index: index),
                          onDelete: () => onQuitar(index),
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

class _InventarioSheet extends StatefulWidget {
  final InventarioActualizarNi? actual;
  final ValueChanged<InventarioActualizarNi> onListo;

  const _InventarioSheet({required this.actual, required this.onListo});

  @override
  State<_InventarioSheet> createState() => _InventarioSheetState();
}

class _InventarioSheetState extends State<_InventarioSheet> {
  final formKey = GlobalKey<FormState>();
  int? cantidad;
  String? articulo;
  num? costoCompra;
  num? precioVenta;

  @override
  void initState() {
    super.initState();
    cantidad = widget.actual?.cantidad;
    articulo = widget.actual?.articulo;
    costoCompra = widget.actual?.costoCompra;
    precioVenta = widget.actual?.precioVenta;
  }

  @override
  Widget build(BuildContext context) {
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
                controller: scrollController,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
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
                    OutlineTextfieldWidget(
                      initialValue:
                          cantidad?.toCurrencyString(mantissaLength: 0),
                      title: 'Cantidad',
                      icon: const Icon(Icons.wallet),
                      textInputType: TextInputType.number,
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChange: (value) {
                        cantidad = int.tryParse(
                              value.replaceAll(RegExp(r'[^0-9]'), ''),
                            ) ??
                            0;
                      },
                    ),
                    const Gap(20),
                    OutlineTextfieldWidget(
                      initialValue: articulo,
                      title: 'Articulo',
                      icon: const Icon(Icons.wallet),
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      inputFormatters: [UpperCaseTextFormatter()],
                      onChange: (value) => articulo = value,
                    ),
                    const Gap(20),
                    OutlineTextfieldWidget(
                      textAlign: TextAlign.end,
                      initialValue:
                          costoCompra?.toCurrencyString(mantissaLength: 0),
                      title: 'Costo Compra',
                      icon: const Icon(Icons.wallet),
                      textInputType: TextInputType.number,
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9,\.]')),
                        CurrencyInputFormatter(mantissaLength: 0),
                      ],
                      onChange: (value) {
                        costoCompra = double.tryParse(
                              value.replaceAll(RegExp(r'[^0-9]'), ''),
                            ) ??
                            0;
                      },
                    ),
                    const Gap(20),
                    OutlineTextfieldWidget(
                      textAlign: TextAlign.end,
                      initialValue:
                          precioVenta?.toCurrencyString(mantissaLength: 0),
                      title: 'Precio venta',
                      icon: const Icon(Icons.wallet),
                      textInputType: TextInputType.number,
                      validator: (value) =>
                          ClassValidator.validateRequired(value),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9,\.]')),
                        CurrencyInputFormatter(mantissaLength: 0),
                      ],
                      onChange: (value) {
                        precioVenta = double.tryParse(
                              value.replaceAll(RegExp(r'[^0-9]'), ''),
                            ) ??
                            0;
                      },
                    ),
                    const Gap(20),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      width: double.infinity,
                      child: CustomElevatedButton(
                        enabled: true,
                        text: widget.actual == null ? 'Crear' : 'Guardar',
                        color: AppColors.greenLatern.withOpacity(0.4),
                        onPressed: () {
                          if (!formKey.currentState!.validate()) return;
                          widget.onListo(
                            InventarioActualizarNi(
                              id: widget.actual?.id ?? idFilaNuevaNi,
                              cantidad: cantidad ?? 0,
                              articulo: articulo ?? '',
                              costoCompra: costoCompra ?? 0,
                              precioVenta: precioVenta ?? 0,
                            ),
                          );
                          context.pop();
                        },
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
