import 'package:core_financiero_app/src/datasource/prospecciones/ni/prospecciones_response.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _respuestaEjemplo({
  int paginaActual = 1,
  int paginasTotales = 42012,
}) =>
    {
      'data': [
        {
          'ID': '409248',
          'Fecha': '2026-11-24T00:00:00.000Z',
          'Nombre': 'DALILA OPORTA ',
          'Cedula': '',
          'Telefono': '86943610',
          'Celular': '86943610',
          'Direccion': 'TEUSTEPE ',
          'Barrio': 'N',
          'Municipio': 'TEUSTEPE',
          'Sucursal': 'TE',
          'SucursalNombre': 'TEUSTEPE',
          'EstadoCodigo': 'REG',
          'Estado': 'REGISTRADO',
          'Origen': 'PROSPECCION',
          'Observacion': '',
          'DireccionCorreo': null,
          'UsuarioCreacion': 'DMEMBRENO',
          'FechaCreacion': '2026-11-24T20:10:46.863Z',
        },
      ],
      'metaData': {
        'PaginaActual': paginaActual,
        'PaginasTotales': paginasTotales,
        'RegistrosTotales': 210058,
      },
    };

void main() {
  group('ProspeccionesResponse.fromJson', () {
    test('parsea la respuesta de ejemplo', () {
      final resp = ProspeccionesResponse.fromJson(_respuestaEjemplo());

      expect(resp.data, hasLength(1));
      expect(resp.paginaActual, 1);
      expect(resp.paginasTotales, 42012);
      expect(resp.registrosTotales, 210058);

      final p = resp.data.first;
      expect(p.id, '409248');
      expect(p.nombre, 'DALILA OPORTA');
      expect(p.direccion, 'TEUSTEPE');
      expect(p.cedula, '');
      expect(p.direccionCorreo, '');
      expect(p.estado, 'REGISTRADO');
      expect(p.sucursalNombre, 'TEUSTEPE');
      expect(p.usuarioCreacion, 'DMEMBRENO');
      expect(p.fechaCreacion, isNotNull);
    });

    test('Fecha conserva el día 24 en UTC', () {
      final p = ProspeccionesResponse.fromJson(_respuestaEjemplo()).data.first;

      expect(p.fecha, isNotNull);
      expect(p.fecha!.isUtc, isTrue);
      expect(p.fecha!.year, 2026);
      expect(p.fecha!.month, 11);
      expect(p.fecha!.day, 24);
    });

    test('hasMore es true si quedan páginas', () {
      final resp = ProspeccionesResponse.fromJson(_respuestaEjemplo());
      expect(resp.hasMore, isTrue);
    });

    test('hasMore es false en la última página', () {
      final resp = ProspeccionesResponse.fromJson(
        _respuestaEjemplo(paginaActual: 3, paginasTotales: 3),
      );
      expect(resp.hasMore, isFalse);
    });

    test('acepta ID numérico, metaData como texto y fecha inválida', () {
      final resp = ProspeccionesResponse.fromJson({
        'data': [
          {'ID': 12, 'Fecha': 'no-es-fecha', 'Nombre': null},
        ],
        'metaData': {
          'PaginaActual': '2',
          'PaginasTotales': '5',
          'RegistrosTotales': '100',
        },
      });

      final p = resp.data.first;
      expect(p.id, '12');
      expect(p.fecha, isNull);
      expect(p.nombre, '');
      expect(resp.paginaActual, 2);
      expect(resp.paginasTotales, 5);
      expect(resp.registrosTotales, 100);
    });

    test('data vacío devuelve lista vacía', () {
      final resp = ProspeccionesResponse.fromJson({
        'data': [],
        'metaData': {
          'PaginaActual': 1,
          'PaginasTotales': 0,
          'RegistrosTotales': 0,
        },
      });

      expect(resp.data, isEmpty);
      expect(resp.hasMore, isFalse);
    });
  });
}
