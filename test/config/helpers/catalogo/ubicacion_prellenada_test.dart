import 'package:core_financiero_app/src/config/helpers/catalogo/ubicacion_prellenada.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/catalogo/catalogo_valor_nacionalidad.dart';
import 'package:flutter_test/flutter_test.dart';

ItemNacionalidad _item(String valor, String nombre, String relacion) =>
    ItemNacionalidad(id: 0, valor: valor, nombre: nombre, relacion: relacion);

final _filas = {
  'PAIS': [_item('HN', 'HONDURAS', ''), _item('NI', 'NICARAGUA', '')],
  'DEP': [
    _item('08', 'FRANCISCO MORAZAN', 'HN'),
    _item('05', 'CORTES', 'HN'),
  ],
  'MUN': [
    _item('0801', 'DISTRITO CENTRAL', '08'),
    _item('0501', 'SAN PEDRO SULA', '05'),
  ],
  'ALD': [
    _item('080101', 'TEGUCIGALPA', '0801'),
  ],
};

/// Imita `getNacionalidadPaises`: filtra por `relacion` cuando hay `where`.
List<ItemNacionalidad> _catalogo(String codigo, String where) {
  final filas = _filas[codigo] ?? [];
  if (where.isEmpty) return filas;
  return filas.where((e) => e.relacion == where).toList();
}

void main() {
  group('resolverUbicacionPrellenada', () {
    test('resuelve la cascada completa con nombres del catálogo', () {
      final u = resolverUbicacionPrellenada(
        pais: 'HN',
        departamento: '08',
        municipio: '0801',
        aldea: '080101',
        catalogo: _catalogo,
      );

      expect(u.pais.valor, 'HN');
      expect(u.pais.nombre, 'HONDURAS');
      expect(u.departamento!.nombre, 'FRANCISCO MORAZAN');
      expect(u.municipio!.nombre, 'DISTRITO CENTRAL');
      expect(u.aldea!.valor, '080101');
      expect(u.aldea!.nombre, 'TEGUCIGALPA');
    });

    test('sin país usa HN', () {
      final u = resolverUbicacionPrellenada(
        pais: null,
        departamento: '05',
        municipio: null,
        aldea: null,
        catalogo: _catalogo,
      );

      expect(u.pais.valor, 'HN');
      expect(u.departamento!.nombre, 'CORTES');
      expect(u.municipio, isNull);
      expect(u.aldea, isNull);
    });

    test('país desconocido cae a HN', () {
      final u = resolverUbicacionPrellenada(
        pais: 'XX',
        departamento: '08',
        municipio: null,
        aldea: null,
        catalogo: _catalogo,
      );

      expect(u.pais.valor, 'HN');
      expect(u.departamento!.valor, '08');
    });

    test('departamento desconocido deja vacíos los niveles siguientes', () {
      final u = resolverUbicacionPrellenada(
        pais: 'HN',
        departamento: '99',
        municipio: '0801',
        aldea: '080101',
        catalogo: _catalogo,
      );

      expect(u.departamento, isNull);
      expect(u.municipio, isNull);
      expect(u.aldea, isNull);
    });

    test('municipio de otro departamento no se prellena', () {
      final u = resolverUbicacionPrellenada(
        pais: 'HN',
        departamento: '08',
        municipio: '0501',
        aldea: null,
        catalogo: _catalogo,
      );

      expect(u.departamento!.valor, '08');
      expect(u.municipio, isNull);
    });

    test('aldea desconocida queda null y el municipio se mantiene', () {
      final u = resolverUbicacionPrellenada(
        pais: 'HN',
        departamento: '08',
        municipio: '0801',
        aldea: '999999',
        catalogo: _catalogo,
      );

      expect(u.municipio!.valor, '0801');
      expect(u.aldea, isNull);
    });

    test('catálogo local vacío: HN / Honduras y nada más', () {
      final u = resolverUbicacionPrellenada(
        pais: 'HN',
        departamento: '08',
        municipio: '0801',
        aldea: '080101',
        catalogo: (_, __) => [],
      );

      expect(u.pais.valor, 'HN');
      expect(u.pais.nombre, 'Honduras');
      expect(u.departamento, isNull);
    });
  });
}
