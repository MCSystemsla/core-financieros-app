/// Tipo de supervisión, tal como lo nombra `GET /cartera/supervisiones/estado`.
enum TipoSupervisionNi {
  coordinador('COORD'),
  regional('REGIONAL'),
  credito('CREDIT'),
  riesgo('RISK');

  const TipoSupervisionNi(this.codigo);
  final String codigo;

  static TipoSupervisionNi? fromCodigo(String? codigo) {
    for (final t in values) {
      if (t.codigo == codigo) return t;
    }
    return null;
  }
}

/// Respuesta `data` de `GET /cartera/supervisiones/estado` (NI).
class SupervisionEstadoNi {
  final bool esCallCenter;
  final bool tieneAnalisis;
  final List<NivelSupervisionNi> niveles;

  const SupervisionEstadoNi({
    required this.esCallCenter,
    required this.tieneAnalisis,
    required this.niveles,
  });

  /// Acepta la respuesta completa (`{ data: {...} }`) o solo `data`.
  factory SupervisionEstadoNi.fromJson(Map<String, dynamic> json) {
    final raw = json['data'];
    final data = raw is Map ? Map<String, dynamic>.from(raw) : json;
    final niveles = data['Niveles'];
    return SupervisionEstadoNi(
      esCallCenter: data['EsCallCenter'] == true,
      tieneAnalisis: data['TieneAnalisis'] == true,
      niveles: niveles is List
          ? niveles
              .whereType<Map>()
              .map((e) =>
                  NivelSupervisionNi.fromJson(Map<String, dynamic>.from(e)))
              .where((n) => n.tipo != null)
              .toList()
          : const [],
    );
  }

  /// El nivel de [tipo], o `null` si el backend no lo devolvió.
  NivelSupervisionNi? nivel(TipoSupervisionNi tipo) {
    for (final n in niveles) {
      if (n.tipo == tipo) return n;
    }
    return null;
  }

  /// Si ya existe una supervisión de [tipo] (el `POST` respondería `409`).
  bool existe(TipoSupervisionNi tipo) => nivel(tipo)?.existe ?? false;
}

class NivelSupervisionNi {
  /// `null` si el backend manda un `Tipo` desconocido (se descarta al parsear).
  final TipoSupervisionNi? tipo;
  final int nivel;
  final bool requerida;
  final bool existe;

  const NivelSupervisionNi({
    required this.tipo,
    required this.nivel,
    required this.requerida,
    required this.existe,
  });

  factory NivelSupervisionNi.fromJson(Map<String, dynamic> json) =>
      NivelSupervisionNi(
        tipo: TipoSupervisionNi.fromCodigo(json['Tipo']?.toString()),
        nivel: (json['Nivel'] as num?)?.toInt() ?? 0,
        requerida: json['Requerida'] == true,
        existe: json['Existe'] == true,
      );
}
