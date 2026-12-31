import 'package:core_financiero_app/src/config/helpers/monto/teclado_monto_logica.dart';
import 'package:core_financiero_app/src/datasource/flavor/flavor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TecladoMontoLogica entero([String? inicial, LimitesMonto? limites]) =>
      TecladoMontoLogica(inicial: inicial, limites: limites);
  TecladoMontoLogica decimal([String? inicial]) =>
      TecladoMontoLogica(inicial: inicial, decimales: true);

  test('initial value accepts formatted, raw and empty texts', () {
    expect(entero('1,000.00').texto, '1000');
    expect(entero('1500').texto, '1500');
    expect(decimal('15000.0').texto, '15000');
    expect(decimal('15,000.50').texto, '15000.5');
    expect(decimal('10.05').texto, '10.05');
    for (final vacio in [null, '', 'null', '0', '0.0', '-5']) {
      expect(entero(vacio).texto, '', reason: '$vacio');
      expect(entero(vacio).formateado, '');
    }
  });

  test('integer fields never produce decimals', () {
    final logica = entero().digitar('15').digitar('000').punto();
    expect(logica.formateado, '15,000');
  });

  test('decimal fields accept two decimals at most', () {
    final logica = decimal().digitar('1').punto().digitar('505').punto();
    expect(logica.visible, '1.50');
    expect(logica.formateado, '1.50');
    expect(decimal().punto().digitar('5').formateado, '0.50');
    expect(decimal('12').punto().formateado, '12.00');
  });

  test('leading zeros are replaced and the integer part is capped', () {
    expect(entero().digitar('000').digitar('7').texto, '7');
    expect(entero('123456789').digitar('1').texto, '123456789');
    expect(entero('1234567').digitar('000').texto, '123456700');
  });

  test('shortcuts keep the decimals and respect the cap', () {
    expect(decimal('100.25').sumar(500).texto, '600.25');
    expect(entero().sumar(1000).texto, '1000');
    expect(entero('999999999').sumar(500).texto, '999999999');
  });

  test('delete and clear', () {
    expect(entero('12').borrar().texto, '1');
    expect(entero().borrar().texto, '');
    expect(entero('12').limpiar().puedeAplicar, isFalse);
  });

  test('product limits are inclusive and block out of range amounts', () {
    const limites = (minimo: 5000, maximo: 50000.0);
    expect(entero('5000', limites).puedeAplicar, isTrue);
    expect(entero('50000', limites).puedeAplicar, isTrue);
    expect(entero('4999', limites).mensaje('L'),
        'El mínimo del producto es L 5,000');
    expect(entero('50001', limites).puedeAplicar, isFalse);
    expect(entero(null, limites).mensaje(''), 'Entre 5,000 y 50,000');
  });

  test('null or zero limits do not block', () {
    final logica = entero('9000', (minimo: null, maximo: 0));
    expect(logica.puedeAplicar, isTrue);
    expect(logica.mensaje('L'), isNull);
  });

  test('currency symbol only when the code is known', () {
    String simbolo(String? codigo, Flavor flavor) =>
        TecladoMontoLogica.simboloDeMoneda(codigo, flavor: flavor);
    expect(simbolo('CORDOBA', Flavor.honduras), 'L');
    expect(simbolo('CORDOBA', Flavor.nicaragua), r'C$');
    expect(simbolo('DOLAR', Flavor.nicaragua), r'US$');
    expect(simbolo('', Flavor.honduras), '');
    expect(simbolo(null, Flavor.honduras), '');
  });
}
