import 'package:core_financiero_app/src/datasource/solicitudes/hn/user_by_document/user_by_document.dart';
import 'package:flutter_test/flutter_test.dart';

/// Respuesta de ejemplo del backend para una cédula encontrada en ahorros.
Map<String, dynamic> _respuestaAhorros() => {
      'data': {
        'Cedula': '0801199012345',
        'PrimerNombre': 'JUAN',
        'SegundoNombre': 'CARLOS',
        'PrimerApellido': 'PEREZ',
        'SegundoApellido': 'LOPEZ',
        'FechaNacimiento': '1990-05-10T00:00:00.000Z',
        'Sexo': 'M',
        'Pais': 'HN',
        'Departamento': '08',
        'Municipio': '0801',
        'Aldea': '080101',
        'Direccion': 'COL. KENNEDY, BLOQUE 5, CASA 12',
        'FechaEmision': '2020-01-15T00:00:00.000Z',
        'FechaExpira': '2030-01-15T00:00:00.000Z',
        'TipoDocumento': 'CEDULAIDENTIDAD',
        'ahorro': {
          'cliente': {
            'id': 1234,
            'Codigo': 'TG-0001234',
            'Sucursal': 'TG',
            'Estatus': 'NORMAL',
            'TipoPersona': 'PERSONANATURAL',
            'TipoDocumento': 'CEDULAIDENTIDAD',
            'Documento': '0801199012345',
            'FechaEmisionDocumento': '2020-01-15T00:00:00.000Z',
            'FechaVenceDocumento': '2030-01-15T00:00:00.000Z',
            'PaisEmisorDocumento': 'HN',
            'RTN': null,
            'CargoPublicoUltimos4Anos': false,
            'EsAPNFD': false,
            'EjerceAPNFD': false,
            'TipoCliente': 'IND',
            'TipoPersonaCNBS': 'PN',
            'MedidasConocimiento': null,
            'VinculoUSA': false,
            'CedulaUSA': null,
            'CausaDesercion': null,
            'Comentario': null,
            'EsEmpleado': false,
            'NivelAproximadoIngresos': '2',
            'CorreoElectronico': 'juan.perez@example.com',
            'FechaCreacion': '2024-03-01T15:20:00.000Z',
            'NombreEmpresaRepresentanteLegal': null,
            'EditarInformacionPeps': false,
            'IngresarInformacionPeps': false,
          },
          'personaNatural': {
            'Telefono': [
              {'Numero': '22334455', 'ID': 10},
            ],
            'Celular': [
              {'Numero': '99998888', 'ID': 11},
            ],
            'id': 567,
            'objClienteID': 1234,
            'Nombre1': 'JUAN',
            'Nombre2': 'CARLOS',
            'NombresExtras': null,
            'Apellido1': 'PEREZ',
            'Apellido2': 'LOPEZ',
            'ApellidosExtras': null,
            'Sexo': 'M',
            'FechaNacimiento': '1990-05-10T00:00:00.000Z',
            'LugarNacimiento': 'TEGUCIGALPA',
            'PaisNacimiento': 'HN',
            'DepartamentoNacimiento': 'FRANCISCO MORAZAN',
            'DepartamentoNacimientoCodigo': '08',
            'MunicipioNacimiento': 'DISTRITO CENTRAL',
            'MunicipioNacimientoCodigo': '0801',
            'Nacionalidad1': 'HN',
            'Nacionalidad2': null,
            'Nacionalidad3': null,
            'Profesion': 'COMERCIANTE',
            'Ocupacion': 'COMERCIANTE',
            'EstadoCivil': 'CAS',
            'Escolaridad': 'SECUNDARIA',
            'CantidadDependientes': 2,
            'CantidadHijos': 2,
            'SabeLeerEscribir': true,
            'TieneTrabajo': false,
            'TieneNegocio': true,
            'TieneFamiliarPeps': false,
            'objConyugueID': 89,
            'OtrosIngresos': null,
            'TipoOtrosIngresos': null,
            'ActividadEconomica': null,
            'ActividadEconomicaDescripcion': null,
            'TutorLegalNombre': null,
            'TutorLegalTipoDocumento': null,
            'TutorLegalDocumento': null,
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
              'ActividadDescripcion': null,
            },
            'direccionCasa': {
              'ID': 301,
              'objClienteID': 1234,
              'TipoDireccion': 'DOMICILIO',
              'TipoPropiedad': 'PROPIA',
              'TipoLocalidad': 'URBANA',
              'Pais': 'HN',
              'PaisValor': 'HONDURAS',
              'Departamento': '08',
              'DepartamentoValor': 'FRANCISCO MORAZAN',
              'Municipio': '0801',
              'MunicipioValor': 'DISTRITO CENTRAL',
              'Aldea': '080101',
              'AldeaValor': 'TEGUCIGALPA',
              'Barrio': 'KENNEDY',
              'Caserio': null,
              'DireccionCasa': 'COL. KENNEDY, BLOQUE 5, CASA 12',
              'AnosResidirCasa': 5,
              'Latitud': 14.0723,
              'Longitud': -87.1921,
            },
            'personaNaturalTrabajo': {},
            'personaNaturalNegocio': {
              'id': 45,
              'objClientePersonaNaturalID': 567,
              'NombreNegocio': 'PULPERIA JUAN',
              'Puesto': 'DUEÑO',
              'IngresoNeto': 15000,
              'AniosEstarNegocio': 4,
              'AniosExperiencia': 6,
              'ActividadEconomica1': '47110',
              'ActividadEconomicaDescripcion1':
                  'VENTA AL POR MENOR EN PULPERIA',
              'ActividadEconomica2': null,
              'ActividadEconomicaDescripcion2': null,
              'ActividadEconomica3': null,
              'ActividadEconomicaDescripcion3': null,
              'direccionNegocio': {
                'Departamento': '08',
                'Municipio': '0801',
                'Barrio': 'CENTRO',
              },
              'TelefonoNegocio': [
                {'Numero': '22445566', 'ID': 13},
              ],
            },
            'personaNaturalReferenciaPersonal': [
              {
                'id': 70,
                'objClientePersonaNaturalID': 567,
                'Nombre': 'PEDRO MARTINEZ',
                'Parentesco': 'AMIGO',
                'Celular': '97776666',
                'Direccion': 'COL. KENNEDY',
              },
            ],
          },
        },
      },
    };

void main() {
  group('UserByDocumentHn.fromJson (autocompletado V2)', () {
    test('parsea los campos V1 de primer nivel, incluida la aldea', () {
      final data = UserByDocumentHn.fromJson(_respuestaAhorros()).data;

      expect(data.cedula, '0801199012345');
      expect(data.primerNombre, 'JUAN');
      expect(data.segundoApellido, 'LOPEZ');
      expect(data.fechaNacimiento, DateTime.utc(1990, 5, 10));
      expect(data.pais, 'HN');
      expect(data.departamento, '08');
      expect(data.municipio, '0801');
      expect(data.aldea, '080101');
      expect(data.direccion, 'COL. KENNEDY, BLOQUE 5, CASA 12');
      expect(data.tipoDocumento, 'CEDULAIDENTIDAD');
      expect(data.esRecurrente, isNull);
    });

    test('parsea ahorro.cliente', () {
      final cliente =
          UserByDocumentHn.fromJson(_respuestaAhorros()).data.ahorro!.cliente!;

      expect(cliente.id, 1234);
      expect(cliente.codigo, 'TG-0001234');
      expect(cliente.correoElectronico, 'juan.perez@example.com');
      expect(cliente.paisEmisorDocumento, 'HN');
      expect(cliente.rtn, isNull);
      expect(cliente.nivelAproximadoIngresos, '2');
      expect(cliente.fechaVenceDocumento, DateTime.utc(2030, 1, 15));
    });

    test('parsea ahorro.personaNatural usado en form1 y form2', () {
      final persona = UserByDocumentHn.fromJson(_respuestaAhorros())
          .data
          .ahorro!
          .personaNatural!;

      expect(persona.primerCelular, '99998888');
      expect(persona.primerTelefono, '22334455');
      expect(persona.escolaridad, 'SECUNDARIA');
      expect(persona.cantidadHijos, 2);
      expect(persona.cantidadDependientes, 2);
      expect(persona.paisNacimiento, 'HN');
      expect(persona.nacionalidad1, 'HN');
      expect(persona.nacionalidad2, isNull);
      expect(persona.profesion, 'COMERCIANTE');
      expect(persona.estadoCivil, 'CAS');

      final casa = persona.direccionCasa!;
      expect(casa.tipoPropiedad, 'PROPIA');
      expect(casa.barrio, 'KENNEDY');
      expect(casa.caserio, isNull);
      expect(casa.direccion, 'COL. KENNEDY, BLOQUE 5, CASA 12');
      expect(casa.anosResidir, 5);
      expect(casa.latitud, 14.0723);
    });

    test('parsea cónyuge, negocio y referencias', () {
      final persona = UserByDocumentHn.fromJson(_respuestaAhorros())
          .data
          .ahorro!
          .personaNatural!;

      expect(persona.conyugue!.nombre1, 'MARIA');
      expect(persona.conyugue!.nacionalidadCodigo, 'HN');
      expect(persona.conyugue!.telConyugue.single.numero, '98887777');

      final negocio = persona.personaNaturalNegocio!;
      expect(negocio.nombreNegocio, 'PULPERIA JUAN');
      expect(negocio.ingresoNeto, 15000);
      expect(negocio.direccionNegocio!.barrio, 'CENTRO');
      expect(negocio.telefonoNegocio.single.numero, '22445566');

      expect(persona.referenciasPersonales.single.parentesco, 'AMIGO');
    });

    test('personaNaturalTrabajo vacío queda null', () {
      final persona = UserByDocumentHn.fromJson(_respuestaAhorros())
          .data
          .ahorro!
          .personaNatural!;

      expect(persona.personaNaturalTrabajo, isNull);
    });

    test('personaNaturalTrabajo con datos se parsea', () {
      final json = _respuestaAhorros();
      json['data']['ahorro']['personaNatural']['personaNaturalTrabajo'] = {
        'ID': 33,
        'Empresa': 'MAQUILA SAN JUAN',
        'Puesto': 'OPERARIO',
        'IngresoNeto': 12000,
        'AniosEstarTrabajo': 3,
        'ActividadEconomica1': '14100',
        'direccionTrabajo': {'Municipio': '0501'},
        'Celular': [
          {'Numero': '96665555', 'ID': 14},
        ],
      };

      final trabajo = UserByDocumentHn.fromJson(json)
          .data
          .ahorro!
          .personaNatural!
          .personaNaturalTrabajo!;

      expect(trabajo.empresa, 'MAQUILA SAN JUAN');
      expect(trabajo.ingresoNeto, 12000);
      expect(trabajo.aniosEstarTrabajo, 3);
      expect(trabajo.direccionTrabajo!.municipio, '0501');
      expect(trabajo.celular.single.numero, '96665555');
    });

    test('sin ahorro: ahorro null y campos V1 llenos', () {
      final json = _respuestaAhorros();
      (json['data'] as Map).remove('ahorro');
      json['data']['EsRecurrente'] = true;

      final data = UserByDocumentHn.fromJson(json).data;

      expect(data.ahorro, isNull);
      expect(data.primerNombre, 'JUAN');
      expect(data.aldea, '080101');
      expect(data.esRecurrente, isTrue);
    });

    test('ahorro null o vacío queda null', () {
      Map<String, dynamic> conAhorro(dynamic ahorro) => {
            'data': <String, dynamic>{
              ...(_respuestaAhorros()['data'] as Map<String, dynamic>),
              'ahorro': ahorro,
            },
          };

      expect(UserByDocumentHn.fromJson(conAhorro(null)).data.ahorro, isNull);
      expect(
        UserByDocumentHn.fromJson(conAhorro(<String, dynamic>{})).data.ahorro,
        isNull,
      );
    });

    test('listas ausentes quedan vacías', () {
      final json = _respuestaAhorros();
      final persona = json['data']['ahorro']['personaNatural'] as Map;
      persona
        ..remove('Telefono')
        ..remove('Celular')
        ..remove('personaNaturalReferenciaPersonal');

      final parsed =
          UserByDocumentHn.fromJson(json).data.ahorro!.personaNatural!;

      expect(parsed.telefono, isEmpty);
      expect(parsed.celular, isEmpty);
      expect(parsed.primerCelular, isNull);
      expect(parsed.primerTelefono, isNull);
      expect(parsed.referenciasPersonales, isEmpty);
    });
  });
}
