import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/api/api_repository.dart';
import 'package:core_financiero_app/src/api/endpoint.dart';
import 'package:core_financiero_app/src/config/local_storage/local_storage.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_ni_request.dart';
import 'package:core_financiero_app/src/domain/exceptions/app_exception.dart';
import 'package:core_financiero_app/src/domain/repository/analisis/ni/analisis_forms_repository_ni.dart';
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

const _asalariado = ActualizarAnalisisAsalariadoNiRequest(
  database: 'MC_TG',
  numeroSolicitud: 5,
  campos: {'Disponible': 5},
);

void main() {
  late _ApiFalsa api;
  late AnalisisFormsRepositoryNiImpl repositorio;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'database': 'MC_TG'});
    await LocalStorage.configurePrefs();
    // En la app lo asigna setUpGlobalLocator; aquí solo hace falta la API.
    global = GetIt.I;
    await global.reset();
    api = _ApiFalsa();
    global.registerSingleton<APIRepository>(api);
    repositorio = AnalisisFormsRepositoryNiImpl();
  });

  tearDown(() => global.reset());

  group('getAnalisisData', () {
    test('devuelve data cuando el backend responde 200', () async {
      api.respuesta = {
        'statusCode': 200,
        'data': {'ID': 1, 'InventarioTB': []},
      };

      final data = await repositorio.getAnalisisData(
        numeroSolicitud: 4521,
        tipoSolicitud: 'NUEVAMENOR',
      );

      expect(data, {'ID': 1, 'InventarioTB': []});
      expect(
        api.llamadas.single.queryParameters['TipoSolicitud'],
        'NUEVAMENOR',
      );
    });

    test('data null lanza AppException', () async {
      api.respuesta = {'statusCode': 200, 'data': null};

      expect(
        () => repositorio.getAnalisisData(
          numeroSolicitud: 1,
          tipoSolicitud: 'ASALARIADO',
        ),
        throwsA(isA<AppException>()),
      );
    });

    test('un 404 del backend lanza AppException con su mensaje', () async {
      api.respuesta = {
        'statusCode': 404,
        'message': 'Analisis para la solicitud 1 no ha sido encontrado.',
      };

      await expectLater(
        () => repositorio.getAnalisisData(
          numeroSolicitud: 1,
          tipoSolicitud: 'NUEVAMENOR',
        ),
        throwsA(
          isA<AppException>().having(
            (e) => e.optionalMsg,
            'optionalMsg',
            contains('no ha sido encontrado'),
          ),
        ),
      );
    });
  });

  group('actualizar', () {
    test('200 y 201 son éxito', () async {
      api.respuesta = {'statusCode': 200};
      await repositorio.actualizarAnalisisAsalariado(request: _asalariado);
      api.respuesta = {'statusCode': 201};
      await repositorio.actualizarAnalisisAsalariado(request: _asalariado);

      expect(api.llamadas, hasLength(2));
      expect(api.llamadas.first.method, Method.patch);
      expect(api.llamadas.first.path, '/cartera/analisis/asalariado');
    });

    test('otro status lanza AppException con el mensaje del backend', () async {
      api.respuesta = {
        'statusCode': 400,
        'message': 'Total inconsistente.',
      };

      await expectLater(
        () => repositorio.actualizarAnalisisAsalariado(request: _asalariado),
        throwsA(
          isA<AppException>().having(
            (e) => e.optionalMsg,
            'optionalMsg',
            contains('Total inconsistente'),
          ),
        ),
      );
    });

    test('cada método usa su ruta', () async {
      const menorNueva = ActualizarAnalisisMenorMilNiRequest(
        database: 'MC_TG',
        numeroSolicitud: 1,
        esReprestamo: false,
        campos: {},
      );
      const menorReprestamo = ActualizarAnalisisMenorMilNiRequest(
        database: 'MC_TG',
        numeroSolicitud: 2,
        esReprestamo: true,
        campos: {},
      );

      await repositorio.actualizarAnalisisNuevaMenorMil(request: menorNueva);
      await repositorio.actualizarAnalisisReprestamoMenorMil(
        request: menorReprestamo,
      );

      expect(api.llamadas.map((e) => e.path), [
        '/cartera/analisis/nueva-menor/menor-mil',
        '/cartera/analisis/represtamo/menor-mil',
      ]);
    });
  });
}
