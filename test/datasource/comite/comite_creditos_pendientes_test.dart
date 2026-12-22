import 'package:core_financiero_app/src/config/local_storage/local_storage.dart';
import 'package:core_financiero_app/src/datasource/comite/comite_credito_cancelar_request.dart';
import 'package:core_financiero_app/src/datasource/comite/comite_creditos_pendientes_response.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ComiteCreditosPendientesResponse.fromJson', () {
    test('parsea los montos que llegan como string', () {
      final response = ComiteCreditosPendientesResponse.fromJson({
        'data': [
          {
            'Sucursal': 'CATACAMAS',
            'SucursalSiglas': 'CT',
            'NombreBaseDatos': 'MC_CT',
            'NumeroCredito': '8-12345',
            'TotalCapital': '15230.50',
            'TotalIntereses': '412.30',
            'TotalMora': '0.00',
            'TotalSeguro': '85.00',
            'TotalCancelar': '15727.80',
            'SeleccionadoParaCancelar': false,
          },
        ],
      });

      final credito = response.data.single;
      expect(credito.sucursal, 'CATACAMAS');
      expect(credito.sucursalSiglas, 'CT');
      expect(credito.nombreBaseDatos, 'MC_CT');
      expect(credito.numeroCredito, '8-12345');
      expect(credito.totalCapital, 15230.50);
      expect(credito.totalIntereses, 412.30);
      expect(credito.totalMora, 0);
      expect(credito.totalSeguro, 85);
      expect(credito.totalCancelar, 15727.80);
      expect(credito.seleccionadoParaCancelar, isFalse);
    });

    test('acepta montos numéricos y SeleccionadoParaCancelar true', () {
      final credito = ComiteCreditosPendientesResponse.fromJson({
        'data': [
          {
            'NumeroCredito': 'CY00282',
            'TotalCapital': 125000,
            'TotalIntereses': 500.5,
            'TotalCancelar': 125500.5,
            'SeleccionadoParaCancelar': true,
          },
        ],
      }).data.single;

      expect(credito.totalCapital, 125000);
      expect(credito.totalIntereses, 500.5);
      expect(credito.totalCancelar, 125500.5);
      expect(credito.seleccionadoParaCancelar, isTrue);
    });

    test('montos ausentes o no numéricos quedan en 0', () {
      final credito = ComiteCreditosPendientesResponse.fromJson({
        'data': [
          {'NumeroCredito': '1', 'TotalMora': null, 'TotalSeguro': 'abc'},
        ],
      }).data.single;

      expect(credito.totalMora, 0);
      expect(credito.totalSeguro, 0);
      expect(credito.totalCancelar, 0);
      expect(credito.seleccionadoParaCancelar, isFalse);
    });

    test('data null o ausente es una lista vacía', () {
      expect(
        ComiteCreditosPendientesResponse.fromJson({'data': null}).data,
        isEmpty,
      );
      expect(ComiteCreditosPendientesResponse.fromJson({}).data, isEmpty);
    });
  });

  group('CreditoCancelarRequest.toJson', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({'database': 'MC_TG'});
      await LocalStorage.configurePrefs();
    });

    CreditoCancelarRequest request({required bool activo}) =>
        CreditoCancelarRequest(
          numeroSolicitud: 391,
          numeroCredito: '8-12345',
          sucursalSiglas: 'CT',
          nombreBaseDatos: 'MC_CT',
          activo: activo,
        );

    test('manda Activo, auditoría vacía y la database de la sesión', () {
      expect(request(activo: true).toJson(), {
        'NumeroSolicitud': 391,
        'NumeroCredito': '8-12345',
        'SucursalSiglas': 'CT',
        'NombreBaseDatos': 'MC_CT',
        'Activo': true,
        'UsuarioCreacion': '',
        'MaquinaCreacion': '',
        'UsuarioModificacion': '',
        'MaquinaModificacion': '',
        'database': 'MC_TG',
      });
    });

    test('un crédito desmarcado manda Activo false', () {
      expect(request(activo: false).toJson()['Activo'], isFalse);
    });
  });
}
