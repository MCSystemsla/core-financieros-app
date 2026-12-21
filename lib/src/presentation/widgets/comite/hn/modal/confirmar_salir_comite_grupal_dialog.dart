import 'package:flutter/material.dart';

/// Pregunta si se sale del comité grupal perdiendo las verificaciones que
/// todavía no se aprobaron. Devuelve `true` solo si el asesor elige "Salir".
Future<bool?> confirmarSalirComiteGrupal(
  BuildContext context, {
  required int verificados,
}) {
  final texto = verificados == 1
      ? 'Perderás 1 verificación sin aprobar.'
      : 'Perderás $verificados verificaciones sin aprobar.';
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('¿Salir del comité?'),
      content: Text(texto),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Quedarme'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Salir'),
        ),
      ],
    ),
  );
}
