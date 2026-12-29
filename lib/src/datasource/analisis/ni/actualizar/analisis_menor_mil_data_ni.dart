import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_data_ni_comun.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_data_ni_parse.dart';

/// `data` del `GET data-by-number` para nueva menor y represtamo menor a mil
/// (`ScrAnalisisSolicitudNueva` / `ScrAnalisisSolicitudReprestamo`; las dos
/// consultas devuelven las mismas columnas). El inventario llega en
/// `InventarioTB`, con el `ID` de cada fila.
class AnalisisMenorMilDataNi {
  final int? id;

  // Balance general.
  final num? caja;
  final num? banco;
  final num? cuentasXCobrar;
  final num? inventario;
  final num? otrosActivos;
  final num? totalAc;
  final num? activoFijo;
  final num? totalActivo;
  final num? proveedores;
  final num? cuentasXPagar;
  final num? otrasDeudas;
  final num? totalPasivo;
  final num? capital;
  final num? pasivoCapital;

  // Estado de resultado.
  final num? ventasContado;
  final num? recuperaciones;
  final num? otrosIngresos;
  final num? gastosUnidadFamiliar;
  final num? totalIngresos;
  final num? costoVentaPorcentaje;
  final num? costoVenta;
  final num? gastosOperativos;
  final num? margenBrutoNegocio;
  final num? disponidadFamiliar;
  final num? dppPorcentaje;
  final num? dpp;

  // Constancias, licencias y permisos.
  final String? numeroRuc;
  final String? nombreInstitucionRuc;
  final DateTime? fechaEmisionRuc;
  final DateTime? fechaVencimientoRuc;
  final String? numeroMatricula;
  final String? nombreInstitucionMatricula;
  final DateTime? fechaEmisionMatricula;
  final DateTime? fechaVencimientoMatricula;
  final String? numeroLicencia;
  final String? nombreInstitucionLicencia;
  final DateTime? fechaEmisionLicencia;
  final DateTime? fechaVencimientoLicencia;
  final num? ingresoAnual;
  final List<String?> clientes;
  final List<String?> proveedoresPrincipales;

  final List<ReferenciaAnalisisDataNi> referencias;
  final List<InventarioAnalisisDataNi> inventarioTb;

  const AnalisisMenorMilDataNi({
    this.id,
    this.caja,
    this.banco,
    this.cuentasXCobrar,
    this.inventario,
    this.otrosActivos,
    this.totalAc,
    this.activoFijo,
    this.totalActivo,
    this.proveedores,
    this.cuentasXPagar,
    this.otrasDeudas,
    this.totalPasivo,
    this.capital,
    this.pasivoCapital,
    this.ventasContado,
    this.recuperaciones,
    this.otrosIngresos,
    this.gastosUnidadFamiliar,
    this.totalIngresos,
    this.costoVentaPorcentaje,
    this.costoVenta,
    this.gastosOperativos,
    this.margenBrutoNegocio,
    this.disponidadFamiliar,
    this.dppPorcentaje,
    this.dpp,
    this.numeroRuc,
    this.nombreInstitucionRuc,
    this.fechaEmisionRuc,
    this.fechaVencimientoRuc,
    this.numeroMatricula,
    this.nombreInstitucionMatricula,
    this.fechaEmisionMatricula,
    this.fechaVencimientoMatricula,
    this.numeroLicencia,
    this.nombreInstitucionLicencia,
    this.fechaEmisionLicencia,
    this.fechaVencimientoLicencia,
    this.ingresoAnual,
    this.clientes = const [],
    this.proveedoresPrincipales = const [],
    this.referencias = const [],
    this.inventarioTb = const [],
  });

  factory AnalisisMenorMilDataNi.fromJson(Map<String, dynamic> json) =>
      AnalisisMenorMilDataNi(
        id: enteroNi(json['ID']),
        caja: numeroNi(json['Caja']),
        banco: numeroNi(json['Banco']),
        cuentasXCobrar: numeroNi(json['CuentasXCobrar']),
        inventario: numeroNi(json['Inventario']),
        otrosActivos: numeroNi(json['OtrosActivos']),
        totalAc: numeroNi(json['TotalAC']),
        activoFijo: numeroNi(json['ActivoFijo']),
        totalActivo: numeroNi(json['TotalActivo']),
        proveedores: numeroNi(json['Proveedores']),
        cuentasXPagar: numeroNi(json['CuentasXPagar']),
        otrasDeudas: numeroNi(json['OtrasDeudas']),
        totalPasivo: numeroNi(json['TotalPasivo']),
        capital: numeroNi(json['Capital']),
        pasivoCapital: numeroNi(json['PasivoCapital']),
        ventasContado: numeroNi(json['VentasContado']),
        recuperaciones: numeroNi(json['Recuperaciones']),
        otrosIngresos: numeroNi(json['OtrosIngresos']),
        gastosUnidadFamiliar: numeroNi(json['GastosUnidadFamiliar']),
        totalIngresos: numeroNi(json['TotalIngresos']),
        costoVentaPorcentaje: numeroNi(json['CostoVentaPorcentaje']),
        costoVenta: numeroNi(json['CostoVenta']),
        gastosOperativos: numeroNi(json['GastosOperativos']),
        margenBrutoNegocio: numeroNi(json['MargenBrutoNegocio']),
        disponidadFamiliar: numeroNi(json['DisponidadFamiliar']),
        dppPorcentaje: numeroNi(json['DPPPorcentaje']),
        dpp: numeroNi(json['DPP']),
        numeroRuc: textoNi(json['NumeroRUC']),
        nombreInstitucionRuc: textoNi(json['NombreInstitucionRUC']),
        fechaEmisionRuc: fechaNi(json['FechaEmisionRUC']),
        fechaVencimientoRuc: fechaNi(json['FechaVencimientoRUC']),
        numeroMatricula: textoNi(json['NumeroMatricula']),
        nombreInstitucionMatricula:
            textoNi(json['NombreInstitucionMatricula']),
        fechaEmisionMatricula: fechaNi(json['FechaEmisionMatricula']),
        fechaVencimientoMatricula: fechaNi(json['FechaVencimientoMatricula']),
        numeroLicencia: textoNi(json['NumeroLicencia']),
        nombreInstitucionLicencia: textoNi(json['NombreInstitucionLicencia']),
        fechaEmisionLicencia: fechaNi(json['FechaEmisionLicencia']),
        fechaVencimientoLicencia: fechaNi(json['FechaVencimientoLicencia']),
        ingresoAnual: numeroNi(json['IngresoAnual']),
        clientes: clientesAnalisisNi(json),
        proveedoresPrincipales: proveedoresAnalisisNi(json),
        referencias: referenciasAnalisisNi(json),
        inventarioTb:
            filasNi(json['InventarioTB'], InventarioAnalisisDataNi.fromJson),
      );
}
