/// Lectura tolerante de la respuesta de
/// `GET /cartera/solicitudes/general/analisis/data-by-number` (Nicaragua).
///
/// El backend devuelve columnas `decimal` como número o como string (a veces
/// con comas de miles), y cualquier campo puede venir `null`.
library;

num? numeroNi(dynamic value) {
  if (value == null) return null;
  if (value is num) return value;
  final texto = value.toString().replaceAll(',', '').trim();
  if (texto.isEmpty) return null;
  return num.tryParse(texto);
}

int? enteroNi(dynamic value) {
  final numero = numeroNi(value);
  if (numero == null) return null;
  return numero is int ? numero : numero.toInt();
}

String? textoNi(dynamic value) => value?.toString();

DateTime? fechaNi(dynamic value) {
  if (value == null) return null;
  return DateTime.tryParse(value.toString());
}

bool? booleanoNi(dynamic value) {
  if (value == null) return null;
  if (value is bool) return value;
  final texto = value.toString().toLowerCase();
  if (texto == 'true' || texto == '1') return true;
  if (texto == 'false' || texto == '0') return false;
  return null;
}

/// Lista de filas hijas. Un valor ausente, `null` o que no sea lista es `[]`.
List<T> filasNi<T>(
  dynamic value,
  T Function(Map<String, dynamic> json) fromJson,
) {
  if (value is! List) return [];
  return value
      .whereType<Map>()
      .map((fila) => fromJson(Map<String, dynamic>.from(fila)))
      .toList();
}

/// Objeto hijo. Un valor ausente o que no sea mapa es `null`.
Map<String, dynamic>? objetoNi(dynamic value) {
  if (value is! Map) return null;
  return Map<String, dynamic>.from(value);
}

/// Forma de `data` que devolvió el backend. El backend decide menor o mayor a
/// mil por el monto actual de la solicitud, así que la app la detecta para no
/// mezclar formularios si el monto cruzó 1000 después de crear el análisis.
enum FormaAnalisisDataNi {
  menorMil,
  nuevaMayorMil,
  represtamoMayorMil,
  asalariado,
  desconocida,
}

FormaAnalisisDataNi detectarFormaAnalisisNi(Map<String, dynamic>? data) {
  if (data == null) return FormaAnalisisDataNi.desconocida;
  if (data.containsKey('InventarioTB')) return FormaAnalisisDataNi.menorMil;
  if (data.containsKey('IngresoNetoSalario')) {
    return FormaAnalisisDataNi.asalariado;
  }
  if (data.containsKey('CicloVentaMensual')) {
    return data.containsKey('CostoDePersonal')
        ? FormaAnalisisDataNi.nuevaMayorMil
        : FormaAnalisisDataNi.represtamoMayorMil;
  }
  return FormaAnalisisDataNi.desconocida;
}
