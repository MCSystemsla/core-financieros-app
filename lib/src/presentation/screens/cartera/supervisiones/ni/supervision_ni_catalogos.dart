import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/config/helpers/supervisiones/supervision_ni_formulario.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/catalogo_frecuencia_pago/catalogo_frecuencia_pago.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/solicitudes_db_service.dart';
import 'package:core_financiero_app/src/presentation/screens/solicitudes/ni/crear_solicitud_screen.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';

// Valores iniciales de la propuesta tomados de la solicitud y del catálogo
// local NI (el mismo que usan `ProductoSolicitudNi` y
// `FrecuenciaPagoSolicitudNi`).

/// Producto del catálogo local que corresponde a la solicitud, o `null`.
/// Todos los tipos de solicitud NI leen el mismo catálogo `PRODUCTO`.
Item? productoInicialSupervisionNi(String? producto) {
  final catalogo =
      global<ObjectBoxService>().getCatalogoProductos(tipo: TypeForm.nueva);
  final local = productoDeSolicitudNi(
    producto,
    catalogo,
    valor: (e) => e.valor,
    nombre: (e) => e.nombre,
  );
  if (local == null) return null;
  return Item(
    value: local.valor,
    name: local.nombre,
    interes: local.interes ?? 0,
    montoMaximo: local.montoMaximo ?? 0,
    montoMinimo: local.montoMinimo ?? 0,
  );
}

/// Frecuencia del catálogo local con ese código, o `null`.
CatalogoFrecuenciaItem? frecuenciaInicialSupervisionNi(String? codigo) {
  final buscado = (codigo ?? '').trim();
  if (buscado.isEmpty) return null;
  for (final e in global<ObjectBoxService>().getCatalogoFrecuenciaPago()) {
    if (e.valor == buscado) {
      return CatalogoFrecuenciaItem(
        valor: e.valor,
        nombre: e.nombre,
        meses: e.meses,
      );
    }
  }
  return null;
}

/// Texto inicial de un campo de monto (`1,500.50`), vacío si no hay monto.
String textoMontoSupervisionNi(num? monto) =>
    monto == null ? '' : toCurrencyString(monto.toString());

/// Lee un monto digitado con `CurrencyInputFormatter` (acepta decimales).
num? leerMontoSupervisionNi(String? texto) {
  final limpio = toNumericString(texto ?? '', allowPeriod: true);
  if (limpio.isEmpty) return null;
  return num.tryParse(limpio);
}

String? validarMontoSupervisionNi(String? texto, {bool permitirCero = false}) {
  final monto = leerMontoSupervisionNi(texto);
  if (monto == null) return 'Ingresa un monto';
  if (monto < 0 || (!permitirCero && monto == 0)) {
    return permitirCero ? 'No puede ser negativo' : 'Debe ser mayor a 0';
  }
  if (monto > LimitesSupervisionNi.montoMaximo) return 'Monto demasiado alto';
  return null;
}

String? validarPlazoSupervisionNi(String? texto) {
  final plazo = int.tryParse((texto ?? '').trim());
  if (plazo == null || plazo <= 0) return 'Ingresa el plazo en meses';
  return null;
}
