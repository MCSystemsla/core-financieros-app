import 'package:core_financiero_app/src/config/helpers/catalogo/nombre_catalogo.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/catalogo/catalogo_valor_nacionalidad.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('nombreDeCodigo', () {
    final items = [
      const Item(name: 'PRIMARIA', value: 'PRIMARIA'),
      const Item(name: 'Secundaria completa', value: 'SECUNDARIA'),
    ];

    test('devuelve el nombre de un código existente', () {
      expect(nombreDeCodigo(items, 'SECUNDARIA'), 'Secundaria completa');
    });

    test('ignora espacios alrededor del código', () {
      expect(nombreDeCodigo(items, ' SECUNDARIA '), 'Secundaria completa');
    });

    test('código inexistente devuelve null', () {
      expect(nombreDeCodigo(items, 'UNIVERSITARIA'), isNull);
    });

    test('código null o vacío devuelve null', () {
      expect(nombreDeCodigo(items, null), isNull);
      expect(nombreDeCodigo(items, ''), isNull);
      expect(nombreDeCodigo(items, '   '), isNull);
    });

    test('catálogo vacío devuelve null', () {
      expect(nombreDeCodigo([], 'SECUNDARIA'), isNull);
    });
  });

  group('nombreDeCodigoNacionalidad', () {
    final items = [
      const ItemNacionalidad(
        id: 1,
        valor: '08',
        nombre: 'FRANCISCO MORAZAN',
        relacion: 'HN',
      ),
      const ItemNacionalidad(
        id: 2,
        valor: '05',
        nombre: 'CORTES',
        relacion: 'HN',
      ),
    ];

    test('devuelve el nombre de un código existente', () {
      expect(nombreDeCodigoNacionalidad(items, '08'), 'FRANCISCO MORAZAN');
    });

    test('código inexistente devuelve null', () {
      expect(nombreDeCodigoNacionalidad(items, '99'), isNull);
    });

    test('código null o vacío devuelve null', () {
      expect(nombreDeCodigoNacionalidad(items, null), isNull);
      expect(nombreDeCodigoNacionalidad(items, ''), isNull);
    });
  });
}
