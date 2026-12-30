import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/api/api_repository.dart';
import 'package:core_financiero_app/src/api/endpoint.dart';
import 'package:core_financiero_app/src/config/local_storage/local_storage.dart';
import 'package:core_financiero_app/src/datasource/supervisiones/ni/create_supervision_ni_requests.dart';
import 'package:core_financiero_app/src/datasource/supervisiones/ni/supervision_estado_ni.dart';
import 'package:core_financiero_app/src/domain/exceptions/app_exception.dart';
import 'package:core_financiero_app/src/domain/repository/supervisiones/ni/supervisiones_repository_ni.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ApiFalsa implements APIRepository {
  Map<String, dynamic> respuesta = {'statusCode': 200};
  final llamadas = <Endpoint>[];

  @override
  Future<Map<String, dynamic>> request({
    required Endpoint endpoint,
    bool needToValidateToken = true,
  }) async {
    llamadas.add(endpoint);
    return respuesta;
  }
}

const _coordinador = CreateSupervisionCoordinadorNi(
  numeroSolicitud: 4521,
  tipoSolicitud: 'ASAL',
  monto: 1500.5,
  plazo: 12,
  productoCodigo: 'P01',
  frecuenciaCodigo: 'MEN',
  infoFinanciera: '  buena  ',
  recomendacionFinal: '',
  tiempoNegocio: '   ',
  buroCreditoBueno: true,
  nivelVentasAcordeSi: true,
  razonCuotaMonto: 250.75,
);

void main() {
  late _ApiFalsa api;
  late SupervisionesRepositoryNiImpl repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'database': 'MC_TG'});
    await LocalStorage.configurePrefs();
    global = GetIt.I;
    await global.reset();
    api = _ApiFalsa();
    global.registerSingleton<APIRepository>(api);
    repo = SupervisionesRepositoryNiImpl();
  });

  tearDown(() => global.reset());

  group('getDataSolicitud', () {
    test('parsea la fila con nulls y NumeroSolicitud string', () async {
      api.respuesta = {
        'statusCode': 200,
        'NombreCoordinador': 'Ana',
        'data': [
          {
            'TipoSolicitud': 'ASALARIADO',
            'SucursalSiglas': null,
            'NumeroSolicitud': '4521',
            'Fecha': '2026-12-01T00:00:00.000Z',
            'NombreCliente': 'Juan',
            'Destino': 'Capital',
            'CodEstadoSol': 'AUT',
            'Monto': 1500.5,
            'Cuota': null,
            'RazonEndeudamiento': null,
            'PlazoSolicitud': 12,
            'PlanInversionMonto': null,
            'TiempoActividad': '3 años',
          },
        ],
      };

      final resp = await repo.getDataSolicitud(numeroSolicitud: 4521);
      final fila = resp.data.single;

      expect(resp.nombreCoordinador, 'Ana');
      expect(fila.numero, 4521);
      expect(fila.tipoSolicitudCodigo, 'ASAL');
      expect(fila.cuota, isNull);
      expect(fila.razonEndeudamiento, isNull);
      expect(fila.monto, 1500.5);
      expect(fila.plazoSolicitud, 12);
      expect(fila.fecha, DateTime.utc(2026, 12, 1));
      final ep = api.llamadas.single;
      expect(ep.method, Method.get);
      expect(ep.path, '/cartera/supervisiones/obtener-data-solicitud');
      expect(ep.queryParameters, {
        'database': 'MC_TG',
        'NumeroSolicitud': '4521',
      });
    });

    test('busca por cédula sin mandar NumeroSolicitud', () async {
      api.respuesta = {'statusCode': 200, 'data': [], 'NombreCoordinador': ''};

      await repo.getDataSolicitud(cedulaIdentidad: ' 0012 ');

      expect(api.llamadas.single.queryParameters, {
        'database': 'MC_TG',
        'CedulaIdentidad': '0012',
      });
    });

    test('sin número ni cédula no llama al backend', () async {
      await expectLater(
        repo.getDataSolicitud(cedulaIdentidad: '  '),
        throwsA(isA<AppException>()),
      );
      expect(api.llamadas, isEmpty);
    });

    test('un 404 lanza AppException con el mensaje del backend', () async {
      api.respuesta = {
        'statusCode': 404,
        'message': 'No se encontró ninguna solicitud con el numero: 9.',
      };

      await expectLater(
        repo.getDataSolicitud(numeroSolicitud: 9),
        throwsA(
          isA<AppException>().having(
            (e) => e.optionalMsg,
            'optionalMsg',
            contains('No se encontró'),
          ),
        ),
      );
    });
  });

  test('getEstado parsea niveles y manda TipoSolicitud', () async {
    api.respuesta = {
      'statusCode': 200,
      'data': {
        'EsCallCenter': false,
        'TieneAnalisis': true,
        'Niveles': [
          {'Tipo': 'COORD', 'Nivel': 1, 'Requerida': true, 'Existe': true},
          {'Tipo': 'RISK', 'Nivel': 4, 'Requerida': false, 'Existe': false},
          {'Tipo': 'OTRO', 'Nivel': 9, 'Requerida': true, 'Existe': false},
        ],
      },
    };

    final estado = await repo.getEstado(
      numeroSolicitud: 4521,
      tipoSolicitud: 'ASALARIADO',
    );

    expect(estado.tieneAnalisis, isTrue);
    expect(estado.niveles, hasLength(2));
    expect(estado.existe(TipoSupervisionNi.coordinador), isTrue);
    expect(estado.nivel(TipoSupervisionNi.riesgo)?.nivel, 4);
    expect(estado.nivel(TipoSupervisionNi.regional), isNull);
    final ep = api.llamadas.single;
    expect(ep.path, '/cartera/supervisiones/estado');
    expect(ep.queryParameters, {
      'database': 'MC_TG',
      'NumeroSolicitud': '4521',
      'TipoSolicitud': 'ASALARIADO',
    });
  });

  test('getMontosAnalisis parsea los tres montos', () async {
    api.respuesta = {
      'statusCode': 200,
      'data': {
        'NivelVentas': 1000,
        'CostoVenta': 400.5,
        'DisponibleCliente': 0
      },
    };

    final m = await repo.getMontosAnalisis(numeroSolicitud: 7);

    expect(m.nivelVentas, 1000);
    expect(m.costoVenta, 400.5);
    expect(m.disponibleCliente, 0);
    expect(
      api.llamadas.single.path,
      '/cartera/supervisiones/obtener-montos-analisis',
    );
  });

  group('POST', () {
    test('coordinador omite textos vacíos y recorta los demás', () async {
      api.respuesta = {'statusCode': 201, 'ok': true, 'message': 'creada'};

      final msg = await repo.createSupervisionCoordinador(_coordinador);
      final ep = api.llamadas.single;
      final body = ep.body;

      expect(msg, 'creada');
      expect(ep.method, Method.post);
      expect(ep.path, '/cartera/supervisiones/create-supervision-coordinador');
      expect(body['database'], 'MC_TG');
      expect(body['NumeroSolicitud'], 4521);
      expect(body['TipoSolicitud'], 'ASAL');
      expect(body['Monto'], 1500.5);
      expect(body['RazonCuotaMonto'], 250.75);
      expect(body['InfoFinanciera'], 'buena');
      expect(body.containsKey('RecomendacionFinal'), isFalse);
      expect(body.containsKey('TiempoNegocio'), isFalse);
      expect(body.containsKey('InfoSocioEconomica'), isFalse);
      expect(body.containsKey('UsuarioCreacion'), isFalse);
      expect(body['NivelVentasAcordeSi'], isTrue);
      expect(body['NivelVentasAcordeNO'], isFalse);
      expect(body['CostoVentaAdecuadoSI'], isFalse);
    });

    test('regional usa el mismo body en su propia ruta', () async {
      api.respuesta = {'statusCode': 201, 'ok': true, 'message': 'ok'};

      await repo.createSupervisionRegional(_coordinador);

      final ep = api.llamadas.single;
      expect(ep.path, '/cartera/supervisiones/create-supervision-regional');
      expect(ep.body, _coordinador.toJson());
    });

    test('crédito y riesgo van a sus rutas', () async {
      api.respuesta = {'statusCode': 201, 'ok': true, 'message': 'ok'};

      await repo.createSupervisionCredito(
        const CreateSupervisionCreditoNi(
          numeroSolicitud: 1,
          tipoSolicitud: 'NUEVAMENOR',
          monto: 800,
          plazo: 6,
          tasa: 2.5,
          productoCodigo: 'P01',
          planInversionObservacion: ' compra ',
        ),
      );
      await repo.createSupervisionRiesgo(
        const CreateSupervisionRiesgoNi(
          numeroSolicitud: 1,
          tipoSolicitud: 'REPRESTAMO',
          pic: true,
          conclusiones: 'c',
          observaciones: 'o',
        ),
      );

      final credito = api.llamadas[0];
      final riesgo = api.llamadas[1];
      expect(credito.path, '/cartera/supervisiones/create-supervision-credito');
      expect(credito.body['Tasa'], 2.5);
      expect(credito.body['PlanInversionObservacion'], 'compra');
      expect(riesgo.path, '/cartera/supervisiones/create-supervision-riesgo');
      expect(riesgo.body['PIC'], isTrue);
      expect(riesgo.body['TodaDocumentacionDDC'], isFalse);
    });

    test('un 409 lanza AppException con el mensaje del backend', () async {
      api.respuesta = {
        'statusCode': 409,
        'message': 'Ya existe una supervision de este tipo.',
      };

      await expectLater(
        repo.createSupervisionCoordinador(_coordinador),
        throwsA(
          isA<AppException>().having(
            (e) => e.optionalMsg,
            'optionalMsg',
            contains('Ya existe'),
          ),
        ),
      );
    });

    test('201 con ok false también es error', () async {
      api.respuesta = {'statusCode': 201, 'ok': false, 'message': 'no'};

      await expectLater(
        repo.createSupervisionRiesgo(
          const CreateSupervisionRiesgoNi(
            numeroSolicitud: 1,
            tipoSolicitud: 'ASAL',
            conclusiones: 'c',
            observaciones: 'o',
          ),
        ),
        throwsA(isA<AppException>()),
      );
    });
  });
}
