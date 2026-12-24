/// Respuesta de `GET /credito/obtener-pendientes?cedula=...`: créditos
/// vigentes del cliente en todas las sucursales, que el comité puede cancelar
/// con el nuevo crédito (retanqueo).
class ComiteCreditosPendientesResponse {
  final List<CreditoPendienteHn> data;

  const ComiteCreditosPendientesResponse({required this.data});

  /// `data` null o ausente se toma como lista vacía.
  factory ComiteCreditosPendientesResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    return ComiteCreditosPendientesResponse(
      data: data is List
          ? data
              .whereType<Map<String, dynamic>>()
              .map(CreditoPendienteHn.fromJson)
              .toList()
          : const [],
    );
  }
}

class CreditoPendienteHn {
  final String sucursal;
  final String sucursalSiglas;
  final String nombreBaseDatos;
  final String numeroCredito;
  final double totalCapital;
  final double totalIntereses;
  final double totalMora;
  final double totalSeguro;
  final double totalCancelar;
  final bool seleccionadoParaCancelar;

  const CreditoPendienteHn({
    required this.sucursal,
    required this.sucursalSiglas,
    required this.nombreBaseDatos,
    required this.numeroCredito,
    required this.totalCapital,
    required this.totalIntereses,
    required this.totalMora,
    required this.totalSeguro,
    required this.totalCancelar,
    required this.seleccionadoParaCancelar,
  });

  factory CreditoPendienteHn.fromJson(Map<String, dynamic> json) {
    return CreditoPendienteHn(
      sucursal: _texto(json['Sucursal']),
      sucursalSiglas: _texto(json['SucursalSiglas']),
      nombreBaseDatos: _texto(json['NombreBaseDatos']),
      numeroCredito: _texto(json['NumeroCredito']),
      totalCapital: _monto(json['TotalCapital']),
      totalIntereses: _monto(json['TotalIntereses']),
      totalMora: _monto(json['TotalMora']),
      totalSeguro: _monto(json['TotalSeguro']),
      totalCancelar: _monto(json['TotalCancelar']),
      seleccionadoParaCancelar: json['SeleccionadoParaCancelar'] == true,
    );
  }

  static String _texto(dynamic value) => value?.toString() ?? '';

  /// Los montos llegan como string (`"15230.50"`); también se acepta un número.
  static double _monto(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.trim()) ?? 0;
    return 0;
  }
}
