import 'package:core_financiero_app/src/api/endpoint.dart';
import 'package:core_financiero_app/src/config/local_storage/local_storage.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_filas_ni.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_ni_request.dart';
import 'package:core_financiero_app/src/domain/repository/analisis/ni/endpoint/analisis_forms_endpoint_ni.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _ciclo = CicloActualizarNi(
  tipo: TipoCicloNi.ventaMensual,
  total: 1,
  idMontos: 1,
  idValorizacion: 2,
  periodos: [],
);

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({'database': 'MC_TG'});
    await LocalStorage.configurePrefs();
  });

  test('GET data-by-number manda database, número y tipo', () {
    final endpoint = GetAnalisisDataNiEndpoint(
      numeroSolicitud: 4521,
      tipoSolicitud: 'ASALARIADO',
    );

    expect(endpoint.method, Method.get);
    expect(
      endpoint.path,
      '/cartera/solicitudes/general/analisis/data-by-number',
    );
    expect(endpoint.queryParameters, {
      'database': 'MC_TG',
      'NumeroSolicitud': '4521',
      'TipoSolicitud': 'ASALARIADO',
    });
    expect(endpoint.headers.containsKey('Authorization'), isTrue);
  });

  test('cada PATCH va a su ruta, con método patch y el body del request', () {
    const menorNueva = ActualizarAnalisisMenorMilNiRequest(
      database: 'MC_TG',
      numeroSolicitud: 1,
      esReprestamo: false,
      campos: {'Caja': 1},
    );
    const menorReprestamo = ActualizarAnalisisMenorMilNiRequest(
      database: 'MC_TG',
      numeroSolicitud: 2,
      esReprestamo: true,
      campos: {'Caja': 2},
    );
    const nuevaMayor = ActualizarAnalisisNuevaMayorMilNiRequest(
      database: 'MC_TG',
      numeroSolicitud: 3,
      campos: {'Caja': 3},
      cicloVentaMensual: _ciclo,
      cicloVentaDiaria: _ciclo,
      cicloDeComprasSemanales: _ciclo,
    );
    const represtamoMayor = ActualizarAnalisisReprestamoMayorMilNiRequest(
      database: 'MC_TG',
      numeroSolicitud: 4,
      campos: {'Caja': 4},
      cicloVentaMensual: _ciclo,
      cicloVentaDiaria: _ciclo,
      cicloDeComprasSemanales: _ciclo,
    );
    const asalariado = ActualizarAnalisisAsalariadoNiRequest(
      database: 'MC_TG',
      numeroSolicitud: 5,
      campos: {'Disponible': 5},
    );

    final casos = <Endpoint, (String, int)>{
      ActualizarAnalisisMenorMilNuevaNiEndpoint(request: menorNueva):
          ('/cartera/analisis/nueva-menor/menor-mil', 1),
      ActualizarAnalisisMenorMilReprestamoNiEndpoint(request: menorReprestamo):
          ('/cartera/analisis/represtamo/menor-mil', 2),
      ActualizarAnalisisNuevaMayorMilNiEndpoint(request: nuevaMayor):
          ('/cartera/analisis/nueva-menor/mayor-mil', 3),
      ActualizarAnalisisReprestamoNiEndpoint(request: represtamoMayor):
          ('/cartera/analisis/represtamo/mayor-mil', 4),
      ActualizarAnalisisAsalariadoNiEndpoint(request: asalariado):
          ('/cartera/analisis/asalariado', 5),
    };

    casos.forEach((endpoint, esperado) {
      final (ruta, numero) = esperado;
      expect(endpoint.method, Method.patch, reason: ruta);
      expect(endpoint.path, ruta);
      expect(endpoint.body['NumeroSolicitud'], numero, reason: ruta);
      expect(endpoint.body['database'], 'MC_TG', reason: ruta);
      expect(endpoint.headers.containsKey('Authorization'), isTrue);
      for (final clave in [
        'UsuarioModificacion',
        'MaquinaModificacion',
        'Salud',
        'NombreReferencia3',
      ]) {
        expect(endpoint.body.containsKey(clave), isFalse, reason: clave);
      }
    });
  });
}
