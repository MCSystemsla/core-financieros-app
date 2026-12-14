import 'package:core_financiero_app/src/datasource/prospecciones/ni/prospecto.dart';

/// Respuesta paginada de `GET /prospecciones` (Nicaragua).
///
/// El backend no manda `hasMore`: se calcula con la página actual y el total.
class ProspeccionesResponse {
  final List<Prospecto> data;
  final int paginaActual;
  final int paginasTotales;
  final int registrosTotales;

  const ProspeccionesResponse({
    required this.data,
    required this.paginaActual,
    required this.paginasTotales,
    required this.registrosTotales,
  });

  bool get hasMore => paginaActual < paginasTotales;

  factory ProspeccionesResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    final rawMeta = json['metaData'];
    final meta =
        rawMeta is Map<String, dynamic> ? rawMeta : const <String, dynamic>{};

    return ProspeccionesResponse(
      data: rawData is List
          ? rawData
              .whereType<Map<String, dynamic>>()
              .map(Prospecto.fromJson)
              .toList()
          : const [],
      paginaActual: _entero(meta['PaginaActual'], porDefecto: 1),
      paginasTotales: _entero(meta['PaginasTotales']),
      registrosTotales: _entero(meta['RegistrosTotales']),
    );
  }

  static int _entero(dynamic value, {int porDefecto = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? porDefecto;
  }
}
