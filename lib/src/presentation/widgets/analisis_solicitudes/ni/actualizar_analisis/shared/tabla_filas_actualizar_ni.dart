// ignore_for_file: deprecated_member_use

import 'package:core_financiero_app/src/config/helpers/class_validator/class_validator.dart';
import 'package:core_financiero_app/src/config/helpers/uppercase_text/uppercase_text_formatter.dart';
import 'package:core_financiero_app/src/config/theme/app_colors.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/catalogo_frecuencia_pago/catalogo_frecuencia_pago.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_ni_comun.dart';
import 'package:core_financiero_app/src/presentation/widgets/analisis_solicitudes/ni/actualizar_analisis/shared/opciones_fila_actualizar_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/forms/outline_textfield_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/pop_up/custom_alert_dialog.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custon_elevated_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/cards/analisis_credit/ni/analisis_card_ventas_day.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/catalogo_frecuencia_pago_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/no_data/empty_list_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/switch/custom_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

/// Tipo de un campo del formulario de una fila.
enum TipoCampoFilaNi {
  /// Texto en mayúsculas.
  texto,

  /// Texto libre (sin mayúsculas forzadas).
  textoLibre,

  /// Solo dígitos, guardado como texto (p. ej. número de empleado).
  digitos,

  /// Monto con separador de miles, sin decimales (como en creación).
  monto,

  /// Frecuencia del catálogo (`CatalogoFrecuenciaPagoDropdown`).
  frecuencia,

  /// Interruptor (`CustomSwitch`).
  interruptor,
}

/// Un campo del formulario de una fila, con la misma etiqueta que en el
/// formulario NI de creación.
class CampoFilaNi {
  final String clave;
  final String titulo;
  final TipoCampoFilaNi tipo;
  final String? subtitulo;

  /// Interruptores que se apagan al encender este (permanente/temporal).
  final List<String> excluye;

  const CampoFilaNi(
    this.clave,
    this.titulo,
    this.tipo, {
    this.subtitulo,
    this.excluye = const [],
  });
}

/// Datos de la tarjeta de una fila (como `AnalisisCardVentasDay`).
typedef TarjetaFilaNi = ({String title, String subtitle, String description});

/// Lista de filas de un formulario de actualizar análisis NI, con su hoja de
/// alta/edición. Reemplaza a las tablas de creación, que guardaban en la base
/// local: aquí todo vive en el cubit de actualización. Una fila editada
/// conserva su `ID`; solo las filas nuevas se pueden quitar.
class TablaFilasActualizarNi<T> extends StatelessWidget {
  final String titulo;
  final String textoAgregar;
  final String mensajeVacio;
  final List<T> filas;
  final List<CampoFilaNi> campos;
  final int Function(T fila) idDe;
  final TarjetaFilaNi Function(T fila) tarjeta;
  final Map<String, dynamic> Function(T fila) valoresDe;
  final T Function(Map<String, dynamic> valores, int id) construir;

  /// Validación de la fila completa; devuelve el mensaje de error o `null`.
  final String? Function(Map<String, dynamic> valores)? validarFila;
  final ValueChanged<T> onGuardar;
  final void Function(int index, T fila) onEditar;
  final ValueChanged<int> onQuitar;

  const TablaFilasActualizarNi({
    super.key,
    required this.titulo,
    required this.textoAgregar,
    required this.mensajeVacio,
    required this.filas,
    required this.campos,
    required this.idDe,
    required this.tarjeta,
    required this.valoresDe,
    required this.construir,
    required this.onGuardar,
    required this.onEditar,
    required this.onQuitar,
    this.validarFila,
  });

  void _abrir(BuildContext context, {int? index}) {
    final actual = index == null ? null : filas[index];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _FilaSheet(
        campos: campos,
        valores: actual == null ? {} : valoresDe(actual),
        esNueva: actual == null,
        validarFila: validarFila,
        onListo: (valores) {
          final id = actual == null ? 0 : idDe(actual);
          final fila = construir(valores, id);
          index == null ? onGuardar(fila) : onEditar(index, fila);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrir(context),
        label: Row(
          children: [
            const Icon(Icons.add, color: Colors.white),
            const Gap(8),
            Text(textoAgregar, style: const TextStyle(color: Colors.white)),
          ],
        ),
        backgroundColor: Colors.black,
      ),
      appBar: AppBar(title: Text(titulo)),
      body: filas.isEmpty
          ? EmptyListWidget(message: mensajeVacio)
          : SingleChildScrollView(
              child: Column(
                children: [
                  const Gap(20),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filas.length,
                    itemBuilder: (context, index) {
                      final fila = filas[index];
                      final datos = tarjeta(fila);
                      return AnalisisCardVentasDay(
                        title: datos.title,
                        subtitle: datos.subtitle,
                        description: datos.description,
                        onTap: () => mostrarOpcionesFilaActualizarNi(
                          context: context,
                          esNueva: esFilaNuevaNi(idDe(fila)),
                          onEdit: () => _abrir(context, index: index),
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

class _FilaSheet extends StatefulWidget {
  final List<CampoFilaNi> campos;
  final Map<String, dynamic> valores;
  final bool esNueva;
  final String? Function(Map<String, dynamic> valores)? validarFila;
  final ValueChanged<Map<String, dynamic>> onListo;

  const _FilaSheet({
    required this.campos,
    required this.valores,
    required this.esNueva,
    required this.validarFila,
    required this.onListo,
  });

  @override
  State<_FilaSheet> createState() => _FilaSheetState();
}

class _FilaSheetState extends State<_FilaSheet> {
  final formKey = GlobalKey<FormState>();
  late final Map<String, dynamic> valores = {
    for (final c in widget.campos)
      if (c.tipo == TipoCampoFilaNi.interruptor) c.clave: false,
    ...widget.valores,
  };

  Widget _campo(CampoFilaNi c) {
    switch (c.tipo) {
      case TipoCampoFilaNi.texto:
      case TipoCampoFilaNi.textoLibre:
      case TipoCampoFilaNi.digitos:
        final texto = valores[c.clave] as String?;
        return OutlineTextfieldWidget(
          initialValue: (texto == null || texto.isEmpty) ? null : texto,
          title: c.titulo,
          icon: const Icon(Icons.comment_bank_sharp),
          textInputType:
              c.tipo == TipoCampoFilaNi.digitos ? TextInputType.number : null,
          validator: (value) => ClassValidator.validateRequired(value),
          inputFormatters: [
            if (c.tipo == TipoCampoFilaNi.texto) UpperCaseTextFormatter(),
            if (c.tipo == TipoCampoFilaNi.digitos)
              FilteringTextInputFormatter.digitsOnly,
          ],
          onChange: (value) => valores[c.clave] = value,
        );
      case TipoCampoFilaNi.monto:
        final monto = valores[c.clave] as num?;
        return OutlineTextfieldWidget(
          textAlign: TextAlign.end,
          initialValue: (monto == null || monto == 0)
              ? null
              : monto.toCurrencyString(mantissaLength: 0),
          title: c.titulo,
          icon: const Icon(Icons.wallet),
          textInputType: TextInputType.number,
          validator: (value) => ClassValidator.validateRequired(value),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9,\.]')),
            CurrencyInputFormatter(mantissaLength: 0),
          ],
          onChange: (value) =>
              valores[c.clave] = int.tryParse(toNumericString(value)) ?? 0,
        );
      case TipoCampoFilaNi.frecuencia:
        final codigo = valores[c.clave] as String?;
        return CatalogoFrecuenciaPagoDropdown(
          selectedItem: CatalogoFrecuenciaItem(
            valor: codigo ?? '',
            nombre: codigo ?? '',
            meses: '0',
          ),
          enabled: true,
          hintText: 'Selecciona una opcion',
          isRequired: true,
          title: c.titulo,
          validator: (value) => ClassValidator.validateRequired(value?.valor),
          onChanged: (value) {
            if (value == null || !mounted) return;
            valores[c.clave] = value.valor;
          },
        );
      case TipoCampoFilaNi.interruptor:
        return CustomSwitch(
          value: valores[c.clave] as bool? ?? false,
          onChanged: (value) => setState(() {
            valores[c.clave] = value;
            if (value) {
              for (final otro in c.excluye) {
                valores[otro] = false;
              }
            }
          }),
          title: c.titulo,
          subtitle: c.subtitulo ?? '',
        );
    }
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
        initialChildSize: 0.55,
        maxChildSize: 0.9,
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
                    for (final c in widget.campos) ...[
                      _campo(c),
                      const Gap(20),
                    ],
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      width: double.infinity,
                      child: CustomElevatedButton(
                        enabled: true,
                        text: widget.esNueva ? 'Crear' : 'Guardar',
                        color: AppColors.greenLatern.withOpacity(0.4),
                        onPressed: () {
                          if (!formKey.currentState!.validate()) return;
                          final error = widget.validarFila?.call(valores);
                          if (error != null) {
                            CustomAlertDialog(
                              context: context,
                              title: error,
                              onDone: () => context.pop(),
                            ).showDialog(context);
                            return;
                          }
                          widget.onListo(valores);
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
