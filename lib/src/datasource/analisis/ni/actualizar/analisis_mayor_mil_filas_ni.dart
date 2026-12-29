import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_data_ni_parse.dart';

/// Un periodo de un ciclo (mes, día o semana) con su monto y su valorización.
class PeriodoCicloDataNi {
  /// `Mes` (`Enero`…), `Dia` (`Lunes`…) o `Semana` (`Primera Semana`…).
  final String? periodo;

  /// `Venta` en los ciclos de venta, `Compra` en el de compras.
  final num? monto;

  /// Valor guardado en la fila de valorización para ese periodo.
  final String? valorizacion;

  const PeriodoCicloDataNi({this.periodo, this.monto, this.valorizacion});
}

/// Ciclo de ventas o de compras de mayor a mil. El backend guarda cada ciclo en
/// dos filas (montos y valorización) y devuelve sus `ID` en `IDs`; el `PATCH`
/// los exige de vuelta.
class CicloAnalisisDataNi {
  /// `TotalVentasDiaria` (ventas) o `TotalComprasMensualSemanal` (compras).
  final num? total;

  /// `IDs.ventaID` (ventas) o `IDs.compraID` (compras).
  final int? idMontos;

  /// `IDs.valorizacionID`.
  final int? idValorizacion;

  final List<PeriodoCicloDataNi> periodos;

  const CicloAnalisisDataNi({
    this.total,
    this.idMontos,
    this.idValorizacion,
    this.periodos = const [],
  });

  static CicloAnalisisDataNi? _desde(
    dynamic value, {
    required String claveTotal,
    required String claveLista,
    required String claveIdMontos,
    required String clavePeriodo,
    required String claveMonto,
  }) {
    final json = objetoNi(value);
    if (json == null) return null;
    final ids = objetoNi(json['IDs']) ?? const {};
    return CicloAnalisisDataNi(
      total: numeroNi(json[claveTotal]),
      idMontos: enteroNi(ids[claveIdMontos]),
      idValorizacion: enteroNi(ids['valorizacionID']),
      periodos: filasNi(
        json[claveLista],
        (fila) => PeriodoCicloDataNi(
          periodo: textoNi(fila[clavePeriodo]),
          monto: numeroNi(fila[claveMonto]),
          valorizacion: textoNi(fila['Valorizacion']),
        ),
      ),
    );
  }

  /// `CicloVentaMensual`: 12 meses.
  static CicloAnalisisDataNi? ventaMensual(dynamic value) => _desde(
        value,
        claveTotal: 'TotalVentasDiaria',
        claveLista: 'cicloVentas',
        claveIdMontos: 'ventaID',
        clavePeriodo: 'Mes',
        claveMonto: 'Venta',
      );

  /// `CicloVentaDiaria`: 7 días.
  static CicloAnalisisDataNi? ventaDiaria(dynamic value) => _desde(
        value,
        claveTotal: 'TotalVentasDiaria',
        claveLista: 'cicloVentas',
        claveIdMontos: 'ventaID',
        clavePeriodo: 'Dia',
        claveMonto: 'Venta',
      );

  /// `CicloDeComprasSemanales`: 4 semanas.
  static CicloAnalisisDataNi? compraSemanal(dynamic value) => _desde(
        value,
        claveTotal: 'TotalComprasMensualSemanal',
        claveLista: 'cicloCompra',
        claveIdMontos: 'compraID',
        clavePeriodo: 'Semana',
        claveMonto: 'Compra',
      );
}

/// Fila de `NivelProduccion`.
class NivelProduccionDataNi {
  final int? id;
  final String? articuloProduccion;
  final num? cantidadProduccion;
  final num? precioVentaUnidad;
  final num? totalMensualProduccion;
  final int? frecuenciaProduccionId;
  final String? frecuenciaProduccionCodigo;
  final String? frecuenciaProduccionNombre;

  const NivelProduccionDataNi({
    this.id,
    this.articuloProduccion,
    this.cantidadProduccion,
    this.precioVentaUnidad,
    this.totalMensualProduccion,
    this.frecuenciaProduccionId,
    this.frecuenciaProduccionCodigo,
    this.frecuenciaProduccionNombre,
  });

  factory NivelProduccionDataNi.fromJson(Map<String, dynamic> json) =>
      NivelProduccionDataNi(
        id: enteroNi(json['ID']),
        articuloProduccion: textoNi(json['ArticuloProduccion']),
        cantidadProduccion: numeroNi(json['CantidadProduccion']),
        precioVentaUnidad: numeroNi(json['PrecioVentaUnidad']),
        totalMensualProduccion: numeroNi(json['TotalMensualProduccion']),
        frecuenciaProduccionId: enteroNi(json['objFrecuenciaProduccionID']),
        frecuenciaProduccionCodigo:
            textoNi(json['FrecuenciaProduccionCodigo']),
        frecuenciaProduccionNombre:
            textoNi(json['FrecuenciaProduccionNombre']),
      );
}

/// Fila de `ComprasProveedorArticulo`.
class CompraProveedorArticuloDataNi {
  final int? id;
  final String? proveedorArticulo;
  final String? frecuenciaCompraContadoCodigo;
  final String? frecuenciaCompraContadoNombre;
  final num? montoCompraContado;
  final String? frecuenciaCompraCreditoCodigo;
  final String? frecuenciaCompraCreditoNombre;
  final num? montoCompraCredito;
  final num? totalCompraMensual;

  const CompraProveedorArticuloDataNi({
    this.id,
    this.proveedorArticulo,
    this.frecuenciaCompraContadoCodigo,
    this.frecuenciaCompraContadoNombre,
    this.montoCompraContado,
    this.frecuenciaCompraCreditoCodigo,
    this.frecuenciaCompraCreditoNombre,
    this.montoCompraCredito,
    this.totalCompraMensual,
  });

  factory CompraProveedorArticuloDataNi.fromJson(Map<String, dynamic> json) =>
      CompraProveedorArticuloDataNi(
        id: enteroNi(json['ID']),
        proveedorArticulo: textoNi(json['ProveedorArticulo']),
        frecuenciaCompraContadoCodigo:
            textoNi(json['FrecuenciaCompraContadoCodigo']),
        frecuenciaCompraContadoNombre:
            textoNi(json['FrecuenciaCompraContadoNombre']),
        montoCompraContado: numeroNi(json['MontoCompraContado']),
        frecuenciaCompraCreditoCodigo:
            textoNi(json['FrecuenciaCompraCreditoCodigo']),
        frecuenciaCompraCreditoNombre:
            textoNi(json['FrecuenciaCompraCreditoNombre']),
        montoCompraCredito: numeroNi(json['MontoCompraCredito']),
        totalCompraMensual: numeroNi(json['TotalCompraMensual']),
      );
}

/// Fila de `CuentasPorCobrar` de nueva mayor a mil
/// (`ScrAnalisisSolicitudNuevaNumeroClientes`).
class ClienteCreditoDataNi {
  final int? id;
  final String? nombre;
  final num? montoCredito;
  final num? abonoCredito;
  final num? totalMensualCredito;
  final String? frecuenciaAbonoCodigo;
  final String? frecuenciaAbonoNombre;

  const ClienteCreditoDataNi({
    this.id,
    this.nombre,
    this.montoCredito,
    this.abonoCredito,
    this.totalMensualCredito,
    this.frecuenciaAbonoCodigo,
    this.frecuenciaAbonoNombre,
  });

  factory ClienteCreditoDataNi.fromJson(Map<String, dynamic> json) =>
      ClienteCreditoDataNi(
        id: enteroNi(json['ID']),
        nombre: textoNi(json['Nombre']),
        montoCredito: numeroNi(json['MontoCredito']),
        abonoCredito: numeroNi(json['AbonoCredito']),
        totalMensualCredito: numeroNi(json['TotalMensualCredito']),
        frecuenciaAbonoCodigo: textoNi(json['FrecuenciaAbonoCodigo']),
        frecuenciaAbonoNombre: textoNi(json['FrecuenciaAbonoNombre']),
      );
}

/// Fila de `CostoDePersonal`.
class CostoPersonalDataNi {
  final int? id;
  final String? numEmpleado;
  final String? lugarProceso;
  final bool? permanente;
  final bool? temporal;
  final String? formaPago;
  final num? salarioMensual;

  const CostoPersonalDataNi({
    this.id,
    this.numEmpleado,
    this.lugarProceso,
    this.permanente,
    this.temporal,
    this.formaPago,
    this.salarioMensual,
  });

  factory CostoPersonalDataNi.fromJson(Map<String, dynamic> json) =>
      CostoPersonalDataNi(
        id: enteroNi(json['ID']),
        numEmpleado: textoNi(json['NumEmpleado']),
        lugarProceso: textoNi(json['LugarProceso']),
        permanente: booleanoNi(json['Permanente']),
        temporal: booleanoNi(json['Temporal']),
        formaPago: textoNi(json['FormaPago']),
        salarioMensual: numeroNi(json['SalarioMensual']),
      );
}

/// Fila de `IngresosFamilaresFueraNegocio` (así, con la errata del backend).
class IngresoFamiliarDataNi {
  final int? id;
  final String? fuente;
  final num? monto;

  const IngresoFamiliarDataNi({this.id, this.fuente, this.monto});

  factory IngresoFamiliarDataNi.fromJson(Map<String, dynamic> json) =>
      IngresoFamiliarDataNi(
        id: enteroNi(json['ID']),
        fuente: textoNi(json['FuenteOtrosIngresosFamiliar']),
        monto: numeroNi(json['IngresosFamiliaresFueraNegocio']),
      );
}
