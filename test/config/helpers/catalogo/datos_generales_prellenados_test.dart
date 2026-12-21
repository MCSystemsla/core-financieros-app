import 'package:core_financiero_app/src/config/helpers/catalogo/datos_generales_prellenados.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/hn/user_by_document/ahorro_cliente_hn.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/catalogo/catalogo_valor_nacionalidad.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:flutter_test/flutter_test.dart';

const _paises = [
  ItemNacionalidad(id: 1, valor: 'HN', nombre: 'HONDURAS', relacion: ''),
  ItemNacionalidad(id: 2, valor: 'US', nombre: 'ESTADOS UNIDOS', relacion: ''),
];

const _escolaridades = [
  Item(name: 'Secundaria', value: 'SECUNDARIA'),
];

AhorroClienteHn _ahorro({
  Map<String, dynamic> cliente = const {},
  Map<String, dynamic> persona = const {},
}) =>
    AhorroClienteHn.fromJson({
      'cliente': {'id': 1, ...cliente},
      'personaNatural': {'id': 2, ...persona},
    });

void main() {
  group('resolverDatosGeneralesPrellenados', () {
    test('toma correo, teléfonos, RTN, hijos y catálogos conocidos', () {
      final datos = resolverDatosGeneralesPrellenados(
        ahorro: _ahorro(
          cliente: {
            'CorreoElectronico': ' juan@example.com ',
            'RTN': '08011990123451',
            'PaisEmisorDocumento': 'HN',
          },
          persona: {
            'Celular': [
              {'Numero': '99998888', 'ID': 11},
              {'Numero': '91112222', 'ID': 15},
            ],
            'Telefono': [
              {'Numero': '22334455', 'ID': 10},
            ],
            'CantidadHijos': 2,
            'Escolaridad': 'SECUNDARIA',
            'PaisNacimiento': 'HN',
            'Nacionalidad1': 'HN',
            'Nacionalidad2': 'US',
          },
        ),
        paises: _paises,
        escolaridades: _escolaridades,
      );

      expect(datos.correo, 'juan@example.com');
      expect(datos.celular, '99998888');
      expect(datos.telefono, '22334455');
      expect(datos.rtn, '08011990123451');
      expect(datos.cantidadHijos, 2);
      expect(datos.escolaridad!.value, 'SECUNDARIA');
      expect(datos.escolaridad!.name, 'Secundaria');
      expect(datos.paisEmisor!.nombre, 'HONDURAS');
      expect(datos.paisNacimiento!.valor, 'HN');
      expect(datos.nacionalidad1!.valor, 'HN');
      expect(datos.nacionalidad2!.nombre, 'ESTADOS UNIDOS');
      expect(datos.nacionalidad3, isNull);
    });

    test('códigos que el catálogo no conoce no se prellenan', () {
      final datos = resolverDatosGeneralesPrellenados(
        ahorro: _ahorro(
          cliente: {'PaisEmisorDocumento': 'XX'},
          persona: {'Escolaridad': 'DOCTORADO', 'Nacionalidad1': 'ZZ'},
        ),
        paises: _paises,
        escolaridades: _escolaridades,
      );

      expect(datos.paisEmisor, isNull);
      expect(datos.escolaridad, isNull);
      expect(datos.nacionalidad1, isNull);
    });

    test('textos vacíos o null no se prellenan', () {
      final datos = resolverDatosGeneralesPrellenados(
        ahorro: _ahorro(
          cliente: {'CorreoElectronico': '  ', 'RTN': null},
        ),
        paises: _paises,
        escolaridades: _escolaridades,
      );

      expect(datos.correo, isNull);
      expect(datos.rtn, isNull);
      expect(datos.celular, isNull);
      expect(datos.telefono, isNull);
      expect(datos.cantidadHijos, isNull);
    });

    test('sin ahorro no prellena nada', () {
      final datos = resolverDatosGeneralesPrellenados(
        ahorro: null,
        paises: _paises,
        escolaridades: _escolaridades,
      );

      expect(datos.correo, isNull);
      expect(datos.escolaridad, isNull);
      expect(datos.paisNacimiento, isNull);
      expect(datos.nacionalidad1, isNull);
    });
  });
}
