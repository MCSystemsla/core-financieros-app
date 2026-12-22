import 'package:core_financiero_app/src/config/helpers/catalogo/ocupacion_familia_prellenada.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/hn/user_by_document/ahorro_cliente_hn.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/catalogo/catalogo_valor_nacionalidad.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:flutter_test/flutter_test.dart';

const _profesiones = [Item(name: 'Comerciante', value: 'COMERCIANTE')];
const _ocupaciones = [Item(name: 'Comerciante', value: 'COMERCIANTE')];
const _estadosCiviles = [
  Item(name: 'Casado', value: 'CAS'),
  Item(name: 'Unión libre', value: 'UNI'),
  Item(name: 'Soltero', value: 'SOL'),
];
const _tiposDocumento = [
  Item(name: 'Cédula de identidad', value: 'CEDULAIDENTIDAD'),
];
const _paises = [
  ItemNacionalidad(id: 1, valor: 'HN', nombre: 'HONDURAS', relacion: ''),
];

/// Parte de `personaNatural` del JSON de ejemplo del backend.
const _personaEjemplo = {
  'id': 567,
  'Profesion': 'COMERCIANTE',
  'Ocupacion': 'COMERCIANTE',
  'EstadoCivil': 'CAS',
  'CantidadDependientes': 2,
  'conyugue': {
    'TelConyugue': [
      {'Numero': '98887777', 'ID': 12},
    ],
    'id': 89,
    'nombre1': 'MARIA',
    'nombre2': null,
    'nombresExtra': null,
    'apellido1': 'GOMEZ',
    'apellido2': null,
    'apellidosExtra': null,
    'TipoDocumento': 'CEDULAIDENTIDAD',
    'documento': '0801199154321',
    'nacionalidadConyugue': 'HONDURAS',
    'nacionalidadConyugueCodigo': 'HN',
    'lugarTrabajoConyugue': 'AMA DE CASA',
    'ActividadDescripcion': 'VENTA DE TORTILLAS',
  },
};

AhorroPersonaNaturalHn _persona([Map<String, dynamic> cambios = const {}]) =>
    AhorroPersonaNaturalHn.fromJson({..._personaEjemplo, ...cambios});

OcupacionFamiliaPrellenada _resolver(AhorroPersonaNaturalHn? persona) =>
    resolverOcupacionFamiliaPrellenada(
      persona: persona,
      profesiones: _profesiones,
      ocupaciones: _ocupaciones,
      estadosCiviles: _estadosCiviles,
      tiposDocumento: _tiposDocumento,
      paises: _paises,
    );

void main() {
  group('resolverOcupacionFamiliaPrellenada', () {
    test('CAS con cónyuge prellena todo', () {
      final o = _resolver(_persona());

      expect(o.profesion!.value, 'COMERCIANTE');
      expect(o.profesion!.name, 'Comerciante');
      expect(o.ocupacion!.value, 'COMERCIANTE');
      expect(o.estadoCivil!.value, 'CAS');
      expect(o.estadoCivil!.name, 'Casado');
      expect(o.personasACargo, 2);

      final c = o.conyuge!;
      expect(c.nombres, 'MARIA');
      expect(c.apellidos, 'GOMEZ');
      expect(c.nombreCompleto, 'MARIA GOMEZ');
      expect(c.tipoDocumento!.value, 'CEDULAIDENTIDAD');
      expect(c.documento, '0801199154321');
      expect(c.nacionalidad!.valor, 'HN');
      expect(c.nacionalidad!.nombre, 'HONDURAS');
      expect(c.telefono, '98887777');
      expect(c.actividadDescripcion, 'VENTA DE TORTILLAS');
    });

    test('UNI también prellena el cónyuge', () {
      final o = _resolver(_persona({'EstadoCivil': 'UNI'}));

      expect(o.conyuge, isNotNull);
    });

    test('SOL no prellena el cónyuge aunque venga', () {
      final o = _resolver(_persona({'EstadoCivil': 'SOL'}));

      expect(o.estadoCivil!.value, 'SOL');
      expect(o.conyuge, isNull);
    });

    test('CAS fuera del catálogo deja estado civil y cónyuge en null', () {
      final o = resolverOcupacionFamiliaPrellenada(
        persona: _persona(),
        profesiones: _profesiones,
        ocupaciones: _ocupaciones,
        estadosCiviles: const [Item(name: 'Soltero', value: 'SOL')],
        tiposDocumento: _tiposDocumento,
        paises: _paises,
      );

      expect(o.estadoCivil, isNull);
      expect(o.conyuge, isNull);
    });

    test('nombres con partes null no dejan espacios sobrantes', () {
      final o = _resolver(_persona({
        'conyugue': {
          ..._personaEjemplo['conyugue']! as Map<String, dynamic>,
          'nombre1': ' MARIA ',
          'nombre2': 'JOSE',
          'apellido1': null,
          'apellido2': 'GOMEZ',
        },
      }));

      expect(o.conyuge!.nombres, 'MARIA JOSE');
      expect(o.conyuge!.apellidos, 'GOMEZ');
      expect(o.conyuge!.nombreCompleto, 'MARIA JOSE GOMEZ');
    });

    test('profesión desconocida queda null', () {
      final o = _resolver(_persona({'Profesion': 'ASTRONAUTA'}));

      expect(o.profesion, isNull);
      expect(o.ocupacion, isNotNull);
    });

    test('CantidadDependientes de más de 2 dígitos queda null', () {
      final o = _resolver(_persona({'CantidadDependientes': 150}));

      expect(o.personasACargo, isNull);
    });

    test('tipo de documento y nacionalidad desconocidos quedan null', () {
      final o = _resolver(_persona({
        'conyugue': {
          ..._personaEjemplo['conyugue']! as Map<String, dynamic>,
          'TipoDocumento': 'PASAPORTE',
          'nacionalidadConyugueCodigo': 'ZZ',
          'TelConyugue': [],
        },
      }));

      expect(o.conyuge!.tipoDocumento, isNull);
      expect(o.conyuge!.nacionalidad, isNull);
      expect(o.conyuge!.telefono, isNull);
      expect(o.conyuge!.documento, '0801199154321');
    });

    test('sin persona no prellena nada', () {
      final o = _resolver(null);

      expect(o.profesion, isNull);
      expect(o.estadoCivil, isNull);
      expect(o.conyuge, isNull);
    });
  });
}
