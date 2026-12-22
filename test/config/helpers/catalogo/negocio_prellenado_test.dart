import 'package:core_financiero_app/src/config/helpers/catalogo/negocio_prellenado.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/hn/user_by_document/ahorro_cliente_hn.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/catalogo/catalogo_valor_nacionalidad.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:flutter_test/flutter_test.dart';

ItemNacionalidad _item(String valor, String nombre, String relacion) =>
    ItemNacionalidad(id: 0, valor: valor, nombre: nombre, relacion: relacion);

final _filas = {
  'PAIS': [_item('HN', 'HONDURAS', '')],
  'DEP': [_item('08', 'FRANCISCO MORAZAN', 'HN')],
  'MUN': [_item('0801', 'DISTRITO CENTRAL', '08')],
  'ALD': [_item('080101', 'TEGUCIGALPA', '0801')],
};

List<ItemNacionalidad> _catalogo(String codigo, String where) {
  final filas = _filas[codigo] ?? [];
  if (where.isEmpty) return filas;
  return filas.where((e) => e.relacion == where).toList();
}

const _tiposVivienda = [Item(name: 'Propia', value: 'PROPIA')];

/// `personaNaturalNegocio` del JSON de ejemplo del backend.
const _negocioEjemplo = {
  'id': 45,
  'objClientePersonaNaturalID': 567,
  'NombreNegocio': 'PULPERIA JUAN',
  'Puesto': 'DUEÑO',
  'IngresoNeto': 15000,
  'AniosEstarNegocio': 4,
  'AniosExperiencia': 6,
  'ActividadEconomica1': '47110',
  'ActividadEconomicaDescripcion1': 'VENTA AL POR MENOR EN PULPERIA',
  'ActividadEconomica2': null,
  'ActividadEconomicaDescripcion2': null,
  'ActividadEconomica3': null,
  'ActividadEconomicaDescripcion3': null,
  'direccionNegocio': {
    'ID': 302,
    'TipoDireccion': 'NEGOCIO',
    'TipoPropiedad': 'PROPIA',
    'TipoLocalidad': 'URBANA',
    'Pais': 'HN',
    'Departamento': '08',
    'Municipio': '0801',
    'Aldea': '080101',
    'Barrio': 'KENNEDY',
    'Caserio': 'EL CENTRO',
    'DireccionCasa': 'COL. KENNEDY, LOCAL 3',
    'AnosResidirCasa': null,
  },
  'TelefonoNegocio': [
    {'Numero': '22445566', 'ID': 13},
    {'Numero': '22445577', 'ID': 16},
  ],
};

AhorroNegocioHn _negocio([Map<String, dynamic> cambios = const {}]) =>
    AhorroNegocioHn.fromJson({..._negocioEjemplo, ...cambios});

NegocioPrellenado _resolver(AhorroNegocioHn? negocio) =>
    resolverNegocioPrellenado(
      negocio: negocio,
      tiposVivienda: _tiposVivienda,
      catalogo: _catalogo,
    );

void main() {
  group('resolverNegocioPrellenado', () {
    test('toma todo el negocio del JSON de ejemplo', () {
      final n = _resolver(_negocio());

      expect(n.nombre, 'PULPERIA JUAN');
      expect(n.puesto, 'DUEÑO');
      expect(n.aniosOperacion, 4);
      expect(n.telefono, '22445566');
      expect(n.condicion!.value, 'PROPIA');
      expect(n.condicion!.name, 'Propia');
      expect(n.ubicacion!.departamento!.nombre, 'FRANCISCO MORAZAN');
      expect(n.ubicacion!.municipio!.valor, '0801');
      expect(n.ubicacion!.aldea!.nombre, 'TEGUCIGALPA');
      expect(n.caserio, 'EL CENTRO');
      expect(n.direccion, 'COL. KENNEDY, LOCAL 3');
      expect(n.barrio, 'KENNEDY');
      expect(n.ingresosNetos, 15000);
      expect(n.aniosExperiencia, 6);
    });

    test('sin negocio no prellena nada', () {
      final n = _resolver(null);

      expect(n.nombre, isNull);
      expect(n.ubicacion, isNull);
      expect(n.condicion, isNull);
      expect(n.ingresosNetos, isNull);
    });

    test('TipoPropiedad fuera de TIPOVIVIENDA no se prellena', () {
      final n = _resolver(_negocio({
        'direccionNegocio': {
          ..._negocioEjemplo['direccionNegocio']! as Map<String, dynamic>,
          'TipoPropiedad': 'COMODATO',
        },
      }));

      expect(n.condicion, isNull);
      expect(n.barrio, 'KENNEDY');
    });

    test('años de operación de más de 2 dígitos no se prellenan', () {
      final n = _resolver(_negocio({'AniosEstarNegocio': 120}));

      expect(n.aniosOperacion, isNull);
    });

    test('IngresoNeto con decimales se redondea', () {
      final n = _resolver(_negocio({'IngresoNeto': 15000.6}));

      expect(n.ingresosNetos, 15001);
    });

    test('sin direccionNegocio no prellena ubicación ni dirección', () {
      final n = _resolver(_negocio({'direccionNegocio': {}}));

      expect(n.ubicacion, isNull);
      expect(n.condicion, isNull);
      expect(n.caserio, isNull);
      expect(n.direccion, isNull);
      expect(n.barrio, isNull);
      expect(n.nombre, 'PULPERIA JUAN');
    });

    test('sin TelefonoNegocio el teléfono queda null', () {
      final n = _resolver(_negocio({'TelefonoNegocio': null}));

      expect(n.telefono, isNull);
    });
  });
}
