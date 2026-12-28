import 'package:core_financiero_app/src/config/helpers/documento/documento_cliente_ni.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('longitudDocumento', () {
    test('documentos de Nicaragua', () {
      expect(
        longitudDocumento(tipoDocumento: 'CEDULAIDENTIDAD', paisEmisor: 'NIC'),
        14,
      );
      expect(
        longitudDocumento(tipoDocumento: 'CEDULARESIDENCIA', paisEmisor: 'NIC'),
        14,
      );
      expect(
        longitudDocumento(tipoDocumento: 'PASAPORTE', paisEmisor: 'NIC'),
        9,
      );
    });

    test('combinación desconocida o incompleta da 0', () {
      expect(longitudDocumento(tipoDocumento: 'RTN', paisEmisor: 'NIC'), 0);
      expect(longitudDocumento(), 0);
    });
  });

  group('ayudaFormatoDocumento', () {
    test('cédula nicaragüense pide la letra final', () {
      expect(
        ayudaFormatoDocumento(
          tipoDocumento: 'CEDULAIDENTIDAD',
          paisEmisor: 'NIC',
        ),
        '13 dígitos y una letra al final, sin guiones',
      );
    });

    test('otro documento con largo conocido', () {
      expect(
        ayudaFormatoDocumento(tipoDocumento: 'PASAPORTE', paisEmisor: 'NIC'),
        '9 caracteres, sin guiones ni espacios',
      );
    });

    test('sin largo conocido', () {
      expect(ayudaFormatoDocumento(), 'Sin guiones ni espacios');
    });
  });

  group('inicialesNombre', () {
    test('primera letra del primer y último nombre', () {
      expect(inicialesNombre('maría josé lópez'), 'ML');
    });

    test('un solo nombre', () {
      expect(inicialesNombre('  Ana '), 'A');
    });

    test('vacío', () {
      expect(inicialesNombre('   '), '');
    });
  });
}
