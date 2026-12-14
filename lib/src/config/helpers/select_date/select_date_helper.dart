import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/rueda_fecha_sheet.dart';
import 'package:flutter/material.dart';

export 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/rueda_fecha_sheet.dart'
    show TipoFecha;

Future<DateTime?> pickDate(
  BuildContext context, {
  DateTime? initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
  Locale? locale,
  TipoFecha? tipo,
  String? titulo,
  DateTime? fechaReferencia,
}) {
  final now = DateTime.now();

  return showRuedaFechaSheet(
    context: context,
    initialDate: initialDate ?? now,
    firstDate: firstDate ?? DateTime(2000),
    lastDate: lastDate ?? DateTime(2101),
    tipo: tipo,
    titulo: titulo,
    fechaReferencia: fechaReferencia,
  );
}
