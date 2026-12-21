import 'package:core_financiero_app/src/datasource/prospecciones/ni/prospecciones_catalogos.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ProspeccionesCatalogos.fromJson', () {
    test('parsea los orígenes de la respuesta de ejemplo', () {
      final catalogos = ProspeccionesCatalogos.fromJson({
        'data': {
          'origenes': [
            {'valor': 'AGRICOLA', 'nombre': 'AGRICOLA'},
            {'valor': 'PROSPECCION', 'nombre': 'PROSPECCION'},
            {'valor': 'WEB.', 'nombre': 'WEB.'},
          ],
        },
      });

      expect(catalogos.origenes, hasLength(3));
      expect(catalogos.origenes[1].valor, 'PROSPECCION');
      expect(catalogos.origenes[1].nombre, 'PROSPECCION');
      expect(catalogos.origenes[2].valor, 'WEB.');
    });

    test('valor o nombre null quedan vacíos', () {
      final catalogos = ProspeccionesCatalogos.fromJson({
        'data': {
          'origenes': [
            {'valor': null, 'nombre': null},
          ],
        },
      });

      expect(catalogos.origenes.single.valor, '');
      expect(catalogos.origenes.single.nombre, '');
    });

    test('sin data u origenes devuelve lista vacía', () {
      expect(ProspeccionesCatalogos.fromJson({}).origenes, isEmpty);
      expect(
        ProspeccionesCatalogos.fromJson({'data': {}}).origenes,
        isEmpty,
      );
    });
  });
}
