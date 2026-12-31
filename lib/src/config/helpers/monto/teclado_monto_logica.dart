import 'package:core_financiero_app/src/config/helpers/currency/currency_helper.dart';
import 'package:core_financiero_app/src/datasource/flavor/flavor.dart';

/// Límites del producto. Un lado `null` (o en cero) no tiene límite.
typedef LimitesMonto = ({num? minimo, num? maximo});

/// Estado inmutable del teclado de montos (`showTecladoMontoSheet`).
///
/// [texto] es lo digitado, sin separador de miles (`15000.5`); vacío si no
/// hay nada. Con [decimales] en `false` solo hay enteros.
class TecladoMontoLogica {
  static const maxEnteros = 9;
  static const maxDecimales = 2;

  final String texto;
  final bool decimales;
  final num? minimo;
  final num? maximo;

  const TecladoMontoLogica._({
    required this.texto,
    required this.decimales,
    this.minimo,
    this.maximo,
  });

  /// [inicial] puede venir con formato (`1,000.00`) o sin él (`1000.0`). Los
  /// decimales en cero se quitan para poder seguir digitando.
  factory TecladoMontoLogica({
    String? inicial,
    bool decimales = false,
    LimitesMonto? limites,
  }) {
    num? limite(num? valor) => valor == null || valor <= 0 ? null : valor;
    return TecladoMontoLogica._(
      texto: _normalizar(inicial, decimales),
      decimales: decimales,
      minimo: limite(limites?.minimo),
      maximo: limite(limites?.maximo),
    );
  }

  static String _normalizar(String? valor, bool decimales) {
    final numero = double.tryParse((valor ?? '').replaceAll(',', '').trim());
    if (numero == null || !numero.isFinite || numero <= 0) return '';
    if (!decimales) return numero.truncate().toString();
    final fijo = numero.toStringAsFixed(maxDecimales);
    return fijo.replaceFirst(RegExp(r'\.?0*$'), '', fijo.indexOf('.'));
  }

  num get valor => num.tryParse(texto) ?? 0;

  bool get bajoMinimo => minimo != null && valor > 0 && valor < minimo!;
  bool get sobreMaximo => maximo != null && valor > maximo!;
  bool get fueraDeLimites => bajoMinimo || sobreMaximo;
  bool get puedeAplicar => valor > 0 && !fueraDeLimites;

  TecladoMontoLogica _con(String nuevo) => TecladoMontoLogica._(
        texto: nuevo,
        decimales: decimales,
        minimo: minimo,
        maximo: maximo,
      );

  /// Agrega uno o varios dígitos (`'5'`, `'000'`), hasta donde quepan.
  TecladoMontoLogica digitar(String digitos) {
    var actual = texto;
    for (final digito in digitos.split('')) {
      final punto = actual.indexOf('.');
      final lleno = punto < 0
          ? actual.length >= maxEnteros
          : actual.length - punto - 1 >= maxDecimales;
      if (lleno) break;
      actual = actual == '0' ? digito : actual + digito;
    }
    return _con(actual);
  }

  TecladoMontoLogica punto() {
    if (!decimales || texto.contains('.')) return this;
    return _con('${texto.isEmpty ? '0' : texto}.');
  }

  TecladoMontoLogica borrar() =>
      texto.isEmpty ? this : _con(texto.substring(0, texto.length - 1));

  TecladoMontoLogica limpiar() => _con('');

  /// Suma a la parte entera y conserva los decimales ya digitados.
  TecladoMontoLogica sumar(int cantidad) {
    final partes = texto.split('.');
    final entero = (int.tryParse(partes.first) ?? 0) + cantidad;
    if (entero.toString().length > maxEnteros) return this;
    return _con(partes.length > 1 ? '$entero.${partes[1]}' : '$entero');
  }

  /// Lo que se ve mientras se digita: `15,000.5`.
  String get visible => texto.isEmpty ? '0' : _conMiles(texto);

  /// El texto final del campo: `15,000` o, con decimales, `15,000.50`.
  String get formateado => texto.isEmpty ? '' : formatear(valor, decimales);

  static String formatear(num valor, bool decimales) => _conMiles(
        decimales
            ? valor.toStringAsFixed(maxDecimales)
            : valor.truncate().toString(),
      );

  static String _conMiles(String valor) {
    final partes = valor.split('.');
    partes[0] = partes[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+$)'),
      (_) => ',',
    );
    return partes.join('.');
  }

  /// Límites del producto en texto; `null` si no hay ninguno.
  String? mensaje(String simbolo) {
    String monto(num v) => '$simbolo ${formatear(v, v != v.truncate())}'.trim();
    if (sobreMaximo) return 'El máximo del producto es ${monto(maximo!)}';
    if (bajoMinimo) return 'El mínimo del producto es ${monto(minimo!)}';
    if (minimo != null && maximo != null) {
      return 'Entre ${monto(minimo!)} y ${monto(maximo!)}';
    }
    if (minimo != null) return 'Desde ${monto(minimo!)}';
    if (maximo != null) return 'Hasta ${monto(maximo!)}';
    return null;
  }

  /// Símbolo de una moneda del catálogo `MONEDA`; vacío si no se reconoce.
  ///
  /// `CORDOBA` es el código de la moneda local en todos los países: en
  /// Honduras el catálogo lo muestra como "Lempira".
  static String simboloDeMoneda(String? codigo, {Flavor? flavor}) {
    return switch (codigo?.trim().toUpperCase()) {
      'CORDOBA' => CurrencyHelper.currencySymbol(flavor: flavor),
      'DOLAR' => r'US$',
      _ => '',
    };
  }
}
