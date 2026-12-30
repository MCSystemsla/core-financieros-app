/// Respuesta `data` de `GET /cartera/supervisiones/obtener-montos-analisis` (NI).
class SupervisionMontosNi {
  final num nivelVentas;
  final num costoVenta;
  final num disponibleCliente;

  const SupervisionMontosNi({
    required this.nivelVentas,
    required this.costoVenta,
    required this.disponibleCliente,
  });

  /// Acepta la respuesta completa (`{ data: {...} }`) o solo `data`.
  factory SupervisionMontosNi.fromJson(Map<String, dynamic> json) {
    final raw = json['data'];
    final data = raw is Map ? Map<String, dynamic>.from(raw) : json;
    return SupervisionMontosNi(
      nivelVentas: _num(data['NivelVentas']),
      costoVenta: _num(data['CostoVenta']),
      disponibleCliente: _num(data['DisponibleCliente']),
    );
  }
}

num _num(dynamic v) {
  if (v is num) return v;
  return num.tryParse('${v ?? ''}') ?? 0;
}
