import 'package:flutter/services.dart';

/// Reglas de los campos del prospecto de Nicaragua (SPEC 13). Son puras y
/// tienen mensajes fijos en español, como el resto del formulario.
abstract final class ValidacionesProspectoNi {
  /// Largo de un número de Nicaragua (sin código de país).
  static const largoTelefono = 8;

  /// Largo de la cédula sin guiones: 13 números y una letra.
  static const largoCedula = 14;

  static final _cedula = RegExp(r'^\d{13}[A-Z]$');
  static final _cedulaParcial = RegExp(r'^(\d{0,13}|\d{13}[A-Z])$');
  static final _telefono = RegExp(r'^\d{8}$');

  static String? cedula(String? value) {
    final v = value?.trim().toUpperCase() ?? '';
    if (v.isEmpty) return 'Este campo es requerido';
    if (_cedula.hasMatch(v)) return null;
    if (v.length < largoCedula) {
      return 'Faltan ${largoCedula - v.length} caracteres '
          '(13 números y una letra)';
    }
    return 'La cédula debe tener 13 números y una letra al final';
  }

  /// Requerido, 8 dígitos.
  static String? celular(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Este campo es requerido';
    if (!_telefono.hasMatch(v)) {
      return 'El celular debe tener $largoTelefono dígitos';
    }
    return null;
  }

  /// Opcional: vacío es válido; si se escribe, son 8 dígitos.
  static String? telefono(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null;
    if (!_telefono.hasMatch(v)) {
      return 'El teléfono debe tener $largoTelefono dígitos';
    }
    return null;
  }

  /// `true` si [value] puede ser el inicio de una cédula válida: hasta 13
  /// números y, solo después del número 13, una letra.
  static bool esCedulaParcial(String value) =>
      _cedulaParcial.hasMatch(value.toUpperCase());
}

/// Rechaza lo que no pueda formar una cédula de Nicaragua: letras antes del
/// dígito 13 o cualquier cosa después de la letra final. Va después de los
/// formatters que quitan guiones y pasan a mayúsculas.
class CedulaNiInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return ValidacionesProspectoNi.esCedulaParcial(newValue.text)
        ? newValue
        : oldValue;
  }
}
