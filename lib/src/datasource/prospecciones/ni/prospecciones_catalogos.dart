/// Una opción de `GET /prospecciones/catalogos` (`valor` se manda, `nombre`
/// se muestra).
class OpcionCatalogoProspeccion {
  final String valor;
  final String nombre;

  const OpcionCatalogoProspeccion({required this.valor, required this.nombre});

  factory OpcionCatalogoProspeccion.fromJson(Map<String, dynamic> json) {
    return OpcionCatalogoProspeccion(
      valor: json['valor']?.toString() ?? '',
      nombre: json['nombre']?.toString() ?? '',
    );
  }
}

/// Respuesta de `GET /prospecciones/catalogos` (Nicaragua, SPEC 13).
class ProspeccionesCatalogos {
  final List<OpcionCatalogoProspeccion> origenes;

  const ProspeccionesCatalogos({required this.origenes});

  factory ProspeccionesCatalogos.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final rawOrigenes = data is Map<String, dynamic> ? data['origenes'] : null;

    return ProspeccionesCatalogos(
      origenes: rawOrigenes is List
          ? rawOrigenes
              .whereType<Map<String, dynamic>>()
              .map(OpcionCatalogoProspeccion.fromJson)
              .toList()
          : const [],
    );
  }
}
