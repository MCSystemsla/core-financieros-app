import 'package:core_financiero_app/src/config/helpers/catalogo/trabajo_prellenado.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/hn/user_by_document/ahorro_cliente_hn.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/catalogo/catalogo_valor_nacionalidad.dart';
import 'package:flutter_test/flutter_test.dart';

ItemNacionalidad _item(String valor, String nombre, String relacion) =>
    ItemNacionalidad(id: 0, valor: valor, nombre: nombre, relacion: relacion);

final _filas = {
  'PAIS': [_item('HN', 'HONDURAS', '')],
  'DEP': [_item('05', 'CORTES', 'HN')],
  'MUN': [_item('0501', 'SAN PEDRO SULA', '05')],
  'ALD': [_item('050101', 'SAN PEDRO SULA', '0501')],
};

List<ItemNacionalidad> _catalogo(String codigo, String where) {
  final filas = _filas[codigo] ?? [];
  if (where.isEmpty) return filas;
  return filas.where((e) => e.relacion == where).toList();
}

/// `personaNaturalTrabajo` del JSON de ejemplo del backend.
const _trabajoEjemplo = {
  'ID': 33,
  'objClientePersonaNaturalID': 567,
  'Empresa': 'MAQUILA SAN JUAN',
  'Puesto': 'OPERARIO',
  'IngresoNeto': 12000,
  'AniosEstarTrabajo': 3,
  'ActividadEconomica1': '14100',
  'ActividadEconomicaDescripcion1': 'FABRICACION DE PRENDAS DE VESTIR',
  'ActividadEconomica2': null,
  'ActividadEconomicaDescripcion2': null,
  'ActividadEconomica3': null,
  'ActividadEconomicaDescripcion3': null,
  'direccionTrabajo': {
    'ID': 303,
    'TipoDireccion': 'TRABAJO',
    'TipoPropiedad': null,
    'TipoLocalidad': 'URBANA',
    'Pais': 'HN',
    'Departamento': '05',
    'Municipio': '0501',
    'Aldea': '050101',
    'Barrio': 'RIO BLANCO',
    'Caserio': null,
    'DireccionCasa': 'ZONA INDUSTRIAL, NAVE 4',
  },
  'Celular': [
    {'Numero': '96665555', 'ID': 14},
  ],
};

AhorroTrabajoHn _trabajo([Map<String, dynamic> cambios = const {}]) =>
    AhorroTrabajoHn.fromJson({..._trabajoEjemplo, ...cambios});

TrabajoPrellenado _resolver(AhorroTrabajoHn? trabajo) =>
    resolverTrabajoPrellenado(trabajo: trabajo, catalogo: _catalogo);

void main() {
  group('resolverTrabajoPrellenado', () {
    test('toma todo el trabajo del JSON de ejemplo', () {
      final t = _resolver(_trabajo());

      expect(t.empresa, 'MAQUILA SAN JUAN');
      expect(t.puesto, 'OPERARIO');
      expect(t.salarioNeto, 12000);
      expect(t.tiempoLaborar, 3);
      expect(t.telefono, '96665555');
      expect(t.ubicacion!.pais.valor, 'HN');
      expect(t.ubicacion!.departamento!.nombre, 'CORTES');
      expect(t.ubicacion!.municipio!.valor, '0501');
      expect(t.ubicacion!.aldea!.valor, '050101');
      expect(t.caserio, isNull);
      expect(t.direccion, 'ZONA INDUSTRIAL, NAVE 4');
      expect(t.barrio, 'RIO BLANCO');
    });

    test('sin trabajo no prellena nada', () {
      final t = _resolver(null);

      expect(t.empresa, isNull);
      expect(t.salarioNeto, isNull);
      expect(t.ubicacion, isNull);
    });

    test('personaNaturalTrabajo {} llega como null y no prellena nada', () {
      final persona = AhorroPersonaNaturalHn.fromJson({
        'id': 567,
        'personaNaturalTrabajo': <String, dynamic>{},
      });

      final t = _resolver(persona.personaNaturalTrabajo);

      expect(persona.personaNaturalTrabajo, isNull);
      expect(t.empresa, isNull);
    });

    test('Celular vacío deja el teléfono en null', () {
      final t = _resolver(_trabajo({'Celular': []}));

      expect(t.telefono, isNull);
      expect(t.empresa, 'MAQUILA SAN JUAN');
    });

    test('municipio fuera del catálogo deja municipio y aldea en null', () {
      final t = _resolver(_trabajo({
        'direccionTrabajo': {
          ..._trabajoEjemplo['direccionTrabajo']! as Map<String, dynamic>,
          'Municipio': '0599',
        },
      }));

      expect(t.ubicacion!.departamento!.valor, '05');
      expect(t.ubicacion!.municipio, isNull);
      expect(t.ubicacion!.aldea, isNull);
    });

    test('tiempo de laborar de más de 2 dígitos no se prellena', () {
      final t = _resolver(_trabajo({'AniosEstarTrabajo': 100}));

      expect(t.tiempoLaborar, isNull);
    });
  });
}
