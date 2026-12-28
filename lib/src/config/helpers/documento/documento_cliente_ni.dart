// Reglas del documento de identidad que se pide antes de crear una
// solicitud NI (nueva menor y asalariado).

/// Largo exacto del documento según su tipo y país emisor. `0` si la
/// combinación no tiene un largo conocido.
int longitudDocumento({String? tipoDocumento, String? paisEmisor}) {
  return switch ((tipoDocumento, paisEmisor)) {
    ('CEDULAIDENTIDAD', 'NIC') => 14,
    ('CEDULARESIDENCIA', 'NIC') => 14,
    ('PASAPORTE', 'NIC') => 9,
    ('PASAPORTE', 'HN') => 7,
    ('RTN', 'HN') => 14,
    ('CEDULAIDENTIDAD', 'HN') => 13,
    ('CARNETRESIDENCIA', 'HN') => 8,
    ('CEDULARESIDENCIA', 'CR') => 12,
    ('PASAPORTE', 'CR') => 9,
    ('CEDULAIDENTIDAD', 'CR') => 9,
    ('RUC', 'CR') => 10,
    _ => 0
  };
}

/// Si el documento es una cédula de identidad nicaragüense, que debe
/// terminar con una letra.
bool esCedulaNicaragua({String? tipoDocumento, String? paisEmisor}) =>
    tipoDocumento == 'CEDULAIDENTIDAD' && paisEmisor == 'NIC';

/// Texto de ayuda bajo el campo del número de documento.
String ayudaFormatoDocumento({String? tipoDocumento, String? paisEmisor}) {
  if (esCedulaNicaragua(tipoDocumento: tipoDocumento, paisEmisor: paisEmisor)) {
    return '13 dígitos y una letra al final, sin guiones';
  }
  final largo =
      longitudDocumento(tipoDocumento: tipoDocumento, paisEmisor: paisEmisor);
  if (largo > 0) return '$largo caracteres, sin guiones ni espacios';
  return 'Sin guiones ni espacios';
}

/// Iniciales (hasta dos) de un nombre, para el avatar del cliente.
String inicialesNombre(String nombre) {
  final partes =
      nombre.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (partes.isEmpty) return '';
  final primera = partes.first[0];
  final segunda = partes.length > 1 ? partes.last[0] : '';
  return '$primera$segunda'.toUpperCase();
}
