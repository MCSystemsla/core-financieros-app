import 'package:core_financiero_app/src/config/helpers/catalogo/actividad_economica_prellenada.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/search/sheet_search_dropdown.dart';
import 'package:flutter_test/flutter_test.dart';

final _catalogo = [
  ActiivdadCNBS(
    nombre: 'VENTA AL POR MENOR EN PULPERIAS',
    valor: '47110',
    esAPNFD: false,
  ),
  ActiivdadCNBS(
    nombre: 'FABRICACION DE PRENDAS DE VESTIR',
    valor: '14100',
    esAPNFD: false,
  ),
  ActiivdadCNBS(
    nombre: 'COMPRAVENTA DE BIENES INMUEBLES',
    valor: '68100',
    esAPNFD: true,
  ),
];

void main() {
  group('resolverActividadesEconomicasPrellenadas', () {
    test('código existente trae el item del catálogo y su descripción', () {
      final a = resolverActividadesEconomicasPrellenadas(
        codigos: ['47110', null, null],
        descripciones: [' VENTA AL POR MENOR EN PULPERIA ', null, null],
        catalogo: _catalogo,
      );

      expect(a[0].actividad!.valor, '47110');
      expect(a[0].actividad!.nombre, 'VENTA AL POR MENOR EN PULPERIAS');
      expect(a[0].descripcion, 'VENTA AL POR MENOR EN PULPERIA');
      expect(a[1].actividad, isNull);
      expect(a[2].actividad, isNull);
    });

    test('código inexistente deja actividad y descripción en null', () {
      final a = resolverActividadesEconomicasPrellenadas(
        codigos: ['99999', '14100', null],
        descripciones: ['ALGO', 'PRENDAS', null],
        catalogo: _catalogo,
      );

      expect(a[0].actividad, isNull);
      expect(a[0].descripcion, isNull);
      expect(a[1].actividad!.valor, '14100');
      expect(a[1].descripcion, 'PRENDAS');
    });

    test('códigos null o vacíos no prellenan nada', () {
      final a = resolverActividadesEconomicasPrellenadas(
        codigos: [null, '  ', null],
        descripciones: ['DESC', 'DESC', 'DESC'],
        catalogo: _catalogo,
      );

      expect(a.every((e) => e.actividad == null), isTrue);
      expect(a.every((e) => e.descripcion == null), isTrue);
    });

    test('siempre devuelve 3 elementos', () {
      final a = resolverActividadesEconomicasPrellenadas(
        codigos: const [],
        descripciones: const [],
        catalogo: _catalogo,
      );

      expect(a, hasLength(3));
    });

    test('el item prellenado conserva esAPNFD del catálogo', () {
      final a = resolverActividadesEconomicasPrellenadas(
        codigos: [null, null, '68100'],
        descripciones: [null, null, null],
        catalogo: _catalogo,
      );

      expect(a[2].actividad!.esAPNFD, isTrue);
      expect(a[2].descripcion, isNull);
    });
  });
}
