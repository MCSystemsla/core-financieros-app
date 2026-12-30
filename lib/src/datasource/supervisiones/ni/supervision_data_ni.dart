/// Respuesta de `GET /cartera/supervisiones/obtener-data-solicitud` (NI).
///
/// El backend devuelve a lo sumo una fila (`TOP 1`) y responde `404` cuando no
/// encuentra la solicitud, así que [data] normalmente trae un solo elemento.
class SupervisionDataNiResponse {
  final List<SupervisionDataNi> data;
  final String nombreCoordinador;

  const SupervisionDataNiResponse({
    required this.data,
    required this.nombreCoordinador,
  });

  factory SupervisionDataNiResponse.fromJson(Map<String, dynamic> json) {
    final rows = json['data'];
    return SupervisionDataNiResponse(
      data: rows is List
          ? rows
              .whereType<Map>()
              .map((e) =>
                  SupervisionDataNi.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
      nombreCoordinador: (json['NombreCoordinador'] ?? '').toString(),
    );
  }
}

/// Una solicitud lista para supervisar (estado `AUT` o `CERRADA`, con análisis).
///
/// Casi todos los campos son nullable en el contrato. [cuota] y
/// [razonEndeudamiento] llegan siempre `null` por ahora: el backend aún no
/// define su cálculo para Nicaragua.
class SupervisionDataNi {
  final String? tipoSolicitud;
  final String? sucursalSiglas;

  /// Llega como string; usar [numero] para el entero que piden los `POST`.
  final String numeroSolicitud;
  final DateTime? fecha;
  final String? nombrePromotor;
  final String nombreCliente;
  final String? cedulaCliente;
  final String? direccionCasa;
  final String? direccionNegocio;
  final String destino;
  final String? sectorComercialCodigo;
  final String? sectorComercialNombre;
  final String codEstadoSol;
  final num? monto;
  final num? cuota;
  final num? razonEndeudamiento;
  final int? plazoSolicitud;
  final String? producto;
  final String? frecuenciaCodigo;
  final String? frecuenciaValor;
  final String? tipoGarantiaNombre;
  final num? planInversionMonto;
  final String? tiempoActividad;
  final String? tipoVivienda;

  const SupervisionDataNi({
    this.tipoSolicitud,
    this.sucursalSiglas,
    required this.numeroSolicitud,
    this.fecha,
    this.nombrePromotor,
    required this.nombreCliente,
    this.cedulaCliente,
    this.direccionCasa,
    this.direccionNegocio,
    required this.destino,
    this.sectorComercialCodigo,
    this.sectorComercialNombre,
    required this.codEstadoSol,
    this.monto,
    this.cuota,
    this.razonEndeudamiento,
    this.plazoSolicitud,
    this.producto,
    this.frecuenciaCodigo,
    this.frecuenciaValor,
    this.tipoGarantiaNombre,
    this.planInversionMonto,
    this.tiempoActividad,
    this.tipoVivienda,
  });

  /// Número de solicitud como entero (`null` si no es numérico).
  int? get numero => int.tryParse(numeroSolicitud.trim());

  /// `TipoSolicitud` normalizado al código que aceptan los `POST`
  /// (`NUEVAMENOR`, `ASAL`, `REPRESTAMO`), o `null` si no se reconoce.
  String? get tipoSolicitudCodigo => tipoSolicitudSupervisionNi(tipoSolicitud);

  factory SupervisionDataNi.fromJson(Map<String, dynamic> json) =>
      SupervisionDataNi(
        tipoSolicitud: _str(json['TipoSolicitud']),
        sucursalSiglas: _str(json['SucursalSiglas']),
        numeroSolicitud: (json['NumeroSolicitud'] ?? '').toString(),
        fecha: json['Fecha'] == null
            ? null
            : DateTime.tryParse(json['Fecha'].toString()),
        nombrePromotor: _str(json['NombrePromotor']),
        nombreCliente: (json['NombreCliente'] ?? '').toString(),
        cedulaCliente: _str(json['CedulaCliente']),
        direccionCasa: _str(json['DireccionCasa']),
        direccionNegocio: _str(json['DireccionNegocio']),
        destino: (json['Destino'] ?? '').toString(),
        sectorComercialCodigo: _str(json['SectorComercialCodigo']),
        sectorComercialNombre: _str(json['SectorComercialNombre']),
        codEstadoSol: (json['CodEstadoSol'] ?? '').toString(),
        monto: _num(json['Monto']),
        cuota: _num(json['Cuota']),
        razonEndeudamiento: _num(json['RazonEndeudamiento']),
        plazoSolicitud: _num(json['PlazoSolicitud'])?.toInt(),
        producto: _str(json['Producto']),
        frecuenciaCodigo: _str(json['FrecuenciaCodigo']),
        frecuenciaValor: _str(json['FrecuenciaValor']),
        tipoGarantiaNombre: _str(json['TipoGarantiaNombre']),
        planInversionMonto: _num(json['PlanInversionMonto']),
        tiempoActividad: _str(json['TiempoActividad']),
        tipoVivienda: _str(json['TipoVivienda']),
      );
}

/// Normaliza un tipo de solicitud al código de los `POST` de supervisiones NI.
///
/// Solo `GET estado` acepta `ASALARIADO` (lo convierte a `ASAL`); los `POST`
/// rechazan cualquier valor fuera de `NUEVAMENOR`, `ASAL` y `REPRESTAMO`.
String? tipoSolicitudSupervisionNi(String? tipo) {
  final t = (tipo ?? '').trim().toUpperCase().replaceAll(' ', '');
  return switch (t) {
    'NUEVAMENOR' => 'NUEVAMENOR',
    'ASAL' || 'ASALARIADO' => 'ASAL',
    'REPRESTAMO' => 'REPRESTAMO',
    _ => null,
  };
}

String? _str(dynamic v) => v?.toString();

num? _num(dynamic v) {
  if (v == null) return null;
  if (v is num) return v;
  return num.tryParse(v.toString());
}
