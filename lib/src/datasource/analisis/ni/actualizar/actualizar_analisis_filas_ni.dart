import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_ni_body.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_data_ni_comun.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_mayor_mil_filas_ni.dart';

/// `ID` de una fila que todavía no existe en el backend: el `upsert` de cada
/// tabla hija inserta cuando recibe `ID: 0` y actualiza en otro caso. Las filas
/// que no se envían no se borran.
const idFilaNuevaNi = 0;

/// Fila de inventario (`InventarioTB` en menor a mil, `Inventario` en mayor).
///
/// `Total` y `CostoVentaPorcentaje` se calculan aquí con la misma regla que
/// valida el backend (`UpdateInventoryAnalysisSchema`): `Total = CostoCompra ×
/// Cantidad` y `CostoVentaPorcentaje = CostoCompra ÷ PrecioVenta` a 2 decimales.
class InventarioActualizarNi {
  final int id;
  final int cantidad;
  final String articulo;
  final num costoCompra;
  final num precioVenta;

  const InventarioActualizarNi({
    this.id = idFilaNuevaNi,
    required this.cantidad,
    required this.articulo,
    required this.costoCompra,
    required this.precioVenta,
  });

  factory InventarioActualizarNi.desde(InventarioAnalisisDataNi data) =>
      InventarioActualizarNi(
        id: data.id ?? idFilaNuevaNi,
        cantidad: data.cantidad?.toInt() ?? 0,
        articulo: data.articulo ?? '',
        costoCompra: data.costoCompra ?? 0,
        precioVenta: data.precioVenta ?? 0,
      );

  double get total => centavosNi(costoCompra) * cantidad / 100;

  /// 0 si el precio de venta es 0 (el backend rechazará la fila).
  double get costoVentaPorcentaje {
    final costo = centavosNi(costoCompra);
    final precio = centavosNi(precioVenta);
    if (precio == 0) return 0;
    final redondeado = (2 * costo * 100 + precio) ~/ (2 * precio);
    return redondeado / 100;
  }

  Map<String, dynamic> toJson() => {
        'ID': id,
        'Cantidad': cantidad,
        'Articulo': articulo,
        'CostoCompra': redondearNi(costoCompra),
        'PrecioVenta': redondearNi(precioVenta),
        'CostoVentaPorcentaje': costoVentaPorcentaje,
        'Total': total,
      };
}

enum TipoCicloNi { ventaMensual, ventaDiaria, compraSemanal }

/// Un periodo de un ciclo. `valorizacion` es `B`, `N` o `M`.
class PeriodoActualizarNi {
  final String periodo;
  final num monto;
  final String valorizacion;

  const PeriodoActualizarNi({
    required this.periodo,
    required this.monto,
    required this.valorizacion,
  });
}

/// Ciclo de ventas o compras de mayor a mil, con los `IDs` de sus dos filas
/// (montos y valorización), que el `PATCH` exige.
class CicloActualizarNi {
  final TipoCicloNi tipo;
  final num total;
  final int idMontos;
  final int idValorizacion;
  final List<PeriodoActualizarNi> periodos;

  const CicloActualizarNi({
    required this.tipo,
    required this.total,
    required this.idMontos,
    required this.idValorizacion,
    required this.periodos,
  });

  factory CicloActualizarNi.desde(
    CicloAnalisisDataNi data,
    TipoCicloNi tipo,
  ) =>
      CicloActualizarNi(
        tipo: tipo,
        total: data.total ?? 0,
        idMontos: data.idMontos ?? 0,
        idValorizacion: data.idValorizacion ?? 0,
        periodos: data.periodos
            .map(
              (p) => PeriodoActualizarNi(
                periodo: p.periodo ?? '',
                monto: p.monto ?? 0,
                valorizacion: p.valorizacion ?? '',
              ),
            )
            .toList(),
      );

  Map<String, dynamic> toJson() => switch (tipo) {
        TipoCicloNi.ventaMensual => {
            'TotalVentasDiaria': total,
            'cicloVentas': [
              for (final p in periodos)
                {
                  'Mes': p.periodo,
                  'Venta': p.monto,
                  'Valorizacion': p.valorizacion,
                },
            ],
            'IDs': {'ventaID': idMontos, 'valorizacionID': idValorizacion},
          },
        TipoCicloNi.ventaDiaria => {
            'TotalVentasDiaria': total,
            'cicloVentas': [
              for (final p in periodos)
                {
                  'Dia': p.periodo,
                  'Venta': p.monto,
                  'Valorizacion': p.valorizacion,
                },
            ],
            'IDs': {'ventaID': idMontos, 'valorizacionID': idValorizacion},
          },
        TipoCicloNi.compraSemanal => {
            'TotalComprasMensualSemanal': total,
            'cicloCompra': [
              for (final p in periodos)
                {
                  'SemanaDelMes': p.periodo,
                  'CantidadCompra': p.monto,
                  'Valorizacion': p.valorizacion,
                },
            ],
            'IDs': {'compraID': idMontos, 'valorizacionID': idValorizacion},
          },
      };
}

/// Fila de `NivelProduccion`. El backend valida
/// `TotalMensualProduccion === CantidadProduccion × PrecioVentaUnidad` con los
/// dos factores ya redondeados a 2 decimales.
class NivelProduccionActualizarNi {
  final int id;
  final String articuloProduccion;
  final String frecuenciaProduccionCodigo;
  final num cantidadProduccion;
  final num precioVentaUnidad;

  const NivelProduccionActualizarNi({
    this.id = idFilaNuevaNi,
    required this.articuloProduccion,
    required this.frecuenciaProduccionCodigo,
    required this.cantidadProduccion,
    required this.precioVentaUnidad,
  });

  factory NivelProduccionActualizarNi.desde(NivelProduccionDataNi data) =>
      NivelProduccionActualizarNi(
        id: data.id ?? idFilaNuevaNi,
        articuloProduccion: data.articuloProduccion ?? '',
        frecuenciaProduccionCodigo: data.frecuenciaProduccionCodigo ?? '',
        cantidadProduccion: data.cantidadProduccion ?? 0,
        precioVentaUnidad: data.precioVentaUnidad ?? 0,
      );

  double get totalMensualProduccion =>
      redondearNi(cantidadProduccion) * redondearNi(precioVentaUnidad);

  Map<String, dynamic> toJson() => {
        'ID': id,
        'ArticuloProduccion': articuloProduccion,
        'FrecuenciaProduccionCodigo': frecuenciaProduccionCodigo,
        'CantidadProduccion': redondearNi(cantidadProduccion),
        'PrecioVentaUnidad': redondearNi(precioVentaUnidad),
        'TotalMensualProduccion': totalMensualProduccion,
      };
}

/// Fila de `CuentasPorCobrar` de nueva mayor a mil (clientes a crédito). El
/// backend valida `TotalMensualCredito === MontoCredito − AbonoCredito`.
class ClienteCreditoActualizarNi {
  final int id;
  final String nombre;
  final num montoCredito;
  final num abonoCredito;
  final String frecuenciaAbonoCodigo;

  const ClienteCreditoActualizarNi({
    this.id = idFilaNuevaNi,
    required this.nombre,
    required this.montoCredito,
    required this.abonoCredito,
    required this.frecuenciaAbonoCodigo,
  });

  factory ClienteCreditoActualizarNi.desde(ClienteCreditoDataNi data) =>
      ClienteCreditoActualizarNi(
        id: data.id ?? idFilaNuevaNi,
        nombre: data.nombre ?? '',
        montoCredito: data.montoCredito ?? 0,
        abonoCredito: data.abonoCredito ?? 0,
        frecuenciaAbonoCodigo: data.frecuenciaAbonoCodigo ?? '',
      );

  double get totalMensualCredito =>
      redondearNi(montoCredito) - redondearNi(abonoCredito);

  Map<String, dynamic> toJson() => {
        'ID': id,
        'Nombre': nombre,
        'MontoCredito': redondearNi(montoCredito),
        'AbonoCredito': redondearNi(abonoCredito),
        'FrecuenciaAbonoCodigo': frecuenciaAbonoCodigo,
        'TotalMensualCredito': totalMensualCredito,
      };
}

/// Fila de `ComprasProveedorArticulo`. El backend valida
/// `TotalCompraMensual === MontoCompraContado + MontoCompraCredito`.
class CompraProveedorActualizarNi {
  final int id;
  final String proveedorArticulo;
  final String frecuenciaCompraContadoCodigo;
  final num montoCompraContado;
  final String frecuenciaCompraCreditoCodigo;
  final num montoCompraCredito;

  const CompraProveedorActualizarNi({
    this.id = idFilaNuevaNi,
    required this.proveedorArticulo,
    required this.frecuenciaCompraContadoCodigo,
    required this.montoCompraContado,
    required this.frecuenciaCompraCreditoCodigo,
    required this.montoCompraCredito,
  });

  factory CompraProveedorActualizarNi.desde(
    CompraProveedorArticuloDataNi data,
  ) =>
      CompraProveedorActualizarNi(
        id: data.id ?? idFilaNuevaNi,
        proveedorArticulo: data.proveedorArticulo ?? '',
        frecuenciaCompraContadoCodigo: data.frecuenciaCompraContadoCodigo ?? '',
        montoCompraContado: data.montoCompraContado ?? 0,
        frecuenciaCompraCreditoCodigo: data.frecuenciaCompraCreditoCodigo ?? '',
        montoCompraCredito: data.montoCompraCredito ?? 0,
      );

  double get totalCompraMensual =>
      redondearNi(montoCompraContado) + redondearNi(montoCompraCredito);

  Map<String, dynamic> toJson() => {
        'ID': id,
        'ProveedorArticulo': proveedorArticulo,
        'FrecuenciaCompraContadoCodigo': frecuenciaCompraContadoCodigo,
        'MontoCompraContado': redondearNi(montoCompraContado),
        'FrecuenciaCompraCreditoCodigo': frecuenciaCompraCreditoCodigo,
        'MontoCompraCredito': redondearNi(montoCompraCredito),
        'TotalCompraMensual': totalCompraMensual,
      };
}

/// Fila de `CostoDePersonal`. Ojo: el `PATCH` usa `NumeroEmpleado` y
/// `FormaDePago`, aunque el `GET` devuelve `NumEmpleado` y `FormaPago`.
class CostoPersonalActualizarNi {
  final int id;
  final String numeroEmpleado;
  final String lugarProceso;
  final bool permanente;
  final bool temporal;
  final String formaDePago;
  final num salarioMensual;

  const CostoPersonalActualizarNi({
    this.id = idFilaNuevaNi,
    required this.numeroEmpleado,
    required this.lugarProceso,
    required this.permanente,
    required this.temporal,
    required this.formaDePago,
    required this.salarioMensual,
  });

  factory CostoPersonalActualizarNi.desde(CostoPersonalDataNi data) =>
      CostoPersonalActualizarNi(
        id: data.id ?? idFilaNuevaNi,
        numeroEmpleado: data.numEmpleado ?? '',
        lugarProceso: data.lugarProceso ?? '',
        permanente: data.permanente ?? false,
        temporal: data.temporal ?? false,
        formaDePago: data.formaPago ?? '',
        salarioMensual: data.salarioMensual ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'ID': id,
        'NumeroEmpleado': numeroEmpleado,
        'LugarProceso': lugarProceso,
        'Permanente': permanente,
        'Temporal': temporal,
        'FormaDePago': formaDePago,
        'SalarioMensual': salarioMensual,
      };
}

/// Fila de `IngresosFamilaresFueraNegocio` (con la errata del backend).
class IngresoFamiliarActualizarNi {
  final int id;
  final String fuente;
  final num monto;

  const IngresoFamiliarActualizarNi({
    this.id = idFilaNuevaNi,
    required this.fuente,
    required this.monto,
  });

  factory IngresoFamiliarActualizarNi.desde(IngresoFamiliarDataNi data) =>
      IngresoFamiliarActualizarNi(
        id: data.id ?? idFilaNuevaNi,
        fuente: data.fuente ?? '',
        monto: data.monto ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'ID': id,
        'FuenteOtrosIngresosFamiliar': fuente,
        'IngresosFamiliaresFueraNegocio': monto,
      };
}

/// Fila con nombre y monto. [claveNombre] es la columna del backend:
/// `NombreActivo` (activos), `NombreProveedores` (pasivos),
/// `NombreOtrosCreditos` (otros créditos) o `Cliente` (cuentas por cobrar de
/// represtamo).
class NombreMontoActualizarNi {
  final int id;
  final String claveNombre;
  final String nombre;
  final num monto;

  const NombreMontoActualizarNi({
    this.id = idFilaNuevaNi,
    required this.claveNombre,
    required this.nombre,
    required this.monto,
  });

  factory NombreMontoActualizarNi.desde(
    NombreMontoDataNi data, {
    required String claveNombre,
  }) =>
      NombreMontoActualizarNi(
        id: data.id ?? idFilaNuevaNi,
        claveNombre: claveNombre,
        nombre: data.nombre ?? '',
        monto: data.monto ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'ID': id,
        claveNombre: nombre,
        'Monto': monto,
      };
}
