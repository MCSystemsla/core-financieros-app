import 'package:core_financiero_app/src/config/helpers/prospecciones/validaciones_prospecto_ni.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('cedula', () {
    test('acepta 13 números y una letra', () {
      expect(ValidacionesProspectoNi.cedula('0011801810101H'), isNull);
      expect(ValidacionesProspectoNi.cedula('1652505800002y'), isNull);
    });

    test('rechaza vacío, letras en medio y sin letra final', () {
      expect(ValidacionesProspectoNi.cedula(''), isNotNull);
      expect(ValidacionesProspectoNi.cedula('00118018101P1H'), isNotNull);
      expect(ValidacionesProspectoNi.cedula('00118018101011'), isNotNull);
    });

    test('dice cuántos caracteres faltan', () {
      expect(ValidacionesProspectoNi.cedula('001'), contains('Faltan 11'));
    });
  });

  group('celular', () {
    test('8 dígitos, con cualquier primer dígito', () {
      expect(ValidacionesProspectoNi.celular('78563336'), isNull);
      expect(ValidacionesProspectoNi.celular('33481294'), isNull);
    });

    test('rechaza vacío y largo distinto', () {
      expect(ValidacionesProspectoNi.celular(''), isNotNull);
      expect(ValidacionesProspectoNi.celular('7856333'), isNotNull);
      expect(ValidacionesProspectoNi.celular('78787878788787887'), isNotNull);
    });
  });

  group('telefono', () {
    test('opcional; si se escribe, 8 dígitos', () {
      expect(ValidacionesProspectoNi.telefono(''), isNull);
      expect(ValidacionesProspectoNi.telefono('22563336'), isNull);
      expect(ValidacionesProspectoNi.telefono('2256333'), isNotNull);
      expect(ValidacionesProspectoNi.telefono('222222222222222'), isNotNull);
    });
  });

  group('CedulaNiInputFormatter', () {
    final formatter = CedulaNiInputFormatter();

    String escribir(String antes, String despues) => formatter
        .formatEditUpdate(
          TextEditingValue(text: antes),
          TextEditingValue(text: despues),
        )
        .text;

    test('deja escribir números y la letra final', () {
      expect(escribir('001180181010', '0011801810101'), '0011801810101');
      expect(escribir('0011801810101', '0011801810101H'), '0011801810101H');
    });

    test('bloquea una letra antes del dígito 13', () {
      expect(escribir('00118018101', '00118018101P'), '00118018101');
    });
  });
}
