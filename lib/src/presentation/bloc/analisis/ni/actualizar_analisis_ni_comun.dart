import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_filas_ni.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_mayor_mil_filas_ni.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/solicitudes_db_service.dart';

/// Piezas comunes de los cubits que actualizan un análisis NI ya enviado.

/// Lee un parámetro del sistema como número (`0` si no existe o no es número).
/// Los cubits lo reciben inyectado para poder probarlos sin ObjectBox.
typedef ParametroNumeroNi = double Function(String nombre);

double parametroNumeroNi(String nombre) {
  final parametro = global<ObjectBoxService>().getParametroByName(
    nombre: nombre,
  );
  return double.tryParse(parametro?.valor ?? '') ?? 0;
}

/// `ID` del empleado que verificó una referencia, como lo guardan los
/// formularios (texto, vacío si no hay).
String idTextoNi(int? id) => (id == null || id == 0) ? '' : id.toString();

/// Agrega una fila nueva (`ID: 0`) al final.
List<T> agregarFilaNi<T>(List<T> filas, T fila) => [...filas, fila];

/// Reemplaza la fila [index]. Quien llama conserva el `ID` de la fila original.
List<T> reemplazarFilaNi<T>(List<T> filas, int index, T fila) {
  if (index < 0 || index >= filas.length) return filas;
  return [...filas]..[index] = fila;
}

/// Quita la fila [index] solo si es nueva ([idDe] devuelve `0`). El `PATCH` no
/// borra filas del backend, así que las que ya existen no se pueden quitar.
List<T> quitarFilaNuevaNi<T>(
  List<T> filas,
  int index,
  int Function(T fila) idDe,
) {
  if (index < 0 || index >= filas.length) return filas;
  if (idDe(filas[index]) != idFilaNuevaNi) return filas;
  return [...filas]..removeAt(index);
}

/// `true` si la fila se puede quitar (todavía no existe en el backend).
bool esFilaNuevaNi(int id) => id == idFilaNuevaNi;

/// Columnas del nombre en las filas `NombreMontoActualizarNi`.
const claveActivosNi = 'NombreActivo';
const clavePasivosNi = 'NombreProveedores';
const claveOtrosCreditosNi = 'NombreOtrosCreditos';
const claveClienteNi = 'Cliente';

/// Mensaje cuando falta un ciclo o sus `IDs`: el `PATCH` de mayor a mil los
/// exige y el `GET` responde sin ciclo si sus filas no están completas.
const cicloIncompletoNiMsg =
    'El análisis guardado no trae completos los ciclos de ventas y compras. '
    'No se puede modificar; avisa a soporte.';

/// Ciclo leído del `GET`, o uno vacío (sin `IDs`) si no vino.
CicloActualizarNi cicloDesdeNi(CicloAnalisisDataNi? data, TipoCicloNi tipo) =>
    data == null
        ? CicloActualizarNi(
            tipo: tipo,
            total: 0,
            idMontos: 0,
            idValorizacion: 0,
            periodos: const [],
          )
        : CicloActualizarNi.desde(data, tipo);

/// `true` si los 3 ciclos traen los `IDs` de sus dos filas.
bool ciclosCompletosNi(List<CicloActualizarNi> ciclos) =>
    ciclos.every((c) => c.idMontos > 0 && c.idValorizacion > 0);

/// Cambia el monto y la valorización de [periodo] y recalcula el total.
CicloActualizarNi actualizarPeriodoNi(
  CicloActualizarNi ciclo, {
  required String periodo,
  required num monto,
  required String valorizacion,
}) {
  final periodos = ciclo.periodos
      .map(
        (p) => p.periodo == periodo
            ? PeriodoActualizarNi(
                periodo: periodo,
                monto: monto,
                valorizacion: valorizacion,
              )
            : p,
      )
      .toList();
  return CicloActualizarNi(
    tipo: ciclo.tipo,
    total: periodos.fold<num>(0, (suma, p) => suma + p.monto),
    idMontos: ciclo.idMontos,
    idValorizacion: ciclo.idValorizacion,
    periodos: periodos,
  );
}

/// Montos del periodo bueno (el más alto), normal (el más alto marcado `N`)
/// y malo (el más bajo), con la misma regla que los cubits NI de creación
/// (`getCicloVentasDiarios`, `getcomprasSemanasMensuales`).
({num bueno, num normal, num malo}) buenoNormalMaloNi(
  CicloActualizarNi ciclo,
) {
  if (ciclo.periodos.isEmpty) return (bueno: 0, normal: 0, malo: 0);
  final montos = ciclo.periodos.map((p) => p.monto).toList();
  final normales = ciclo.periodos
      .where((p) => p.valorizacion == 'N')
      .map((p) => p.monto)
      .toList();
  return (
    bueno: montos.reduce((a, b) => a > b ? a : b),
    normal: normales.isEmpty ? 0 : normales.reduce((a, b) => a > b ? a : b),
    malo: montos.reduce((a, b) => a < b ? a : b),
  );
}

/// Promedio de `CostoVentaPorcentaje` del inventario a 2 decimales, como lo
/// calculan los cubits de creación (`toSafeString(2)`).
double costoVentaPromedioNi(List<InventarioActualizarNi> inventario) {
  if (inventario.isEmpty) return 0;
  final suma = inventario.fold<double>(
    0,
    (total, f) => total + f.costoVentaPorcentaje,
  );
  return double.parse((suma / inventario.length).toStringAsFixed(2));
}
