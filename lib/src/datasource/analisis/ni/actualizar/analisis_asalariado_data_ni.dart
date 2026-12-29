import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_data_ni_comun.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_data_ni_parse.dart';

/// `data` del `GET data-by-number` para asalariado (`ScrAnalisisAsalariado`).
/// Es la misma forma para menor y mayor a mil, y no tiene filas hijas.
class AnalisisAsalariadoDataNi {
  final int? id;
  final int? numeroSolicitud;

  // Activos.
  final num? activo;
  final num? cuentasXCobrar;
  final num? valoresAcciones;
  final num? menajeHogar;
  final num? vehiculo;
  final num? maquinaria;
  final num? bienesInmuebles;
  final num? totalActivo;

  // Pasivos.
  final num? cuentasXPagar;
  final num? prestamoBancoCp;
  final num? prestamoBancoLp;
  final num? otrasCuentasXPagar;
  final num? totalPasivo;
  final num? patrimonio;
  final num? pasivoPatrimonio;

  // Estado de resultado.
  final num? ingresoNetoSalario;
  final num? otrosIngresos;
  final num? totalIngresos;
  final num? alimentacion;
  final num? educacion;
  final num? serviciosBasicos;
  final num? aseoLimpieza;
  final num? vestimentaCalzado;
  final num? transporteCombustibleMtto;
  final num? imprevistos;
  final num? amortizacionesDeudas;
  final num? otrosEgresos;
  final num? totalEgresos;
  final num? disponible;

  final List<ReferenciaAnalisisDataNi> referencias;

  const AnalisisAsalariadoDataNi({
    this.id,
    this.numeroSolicitud,
    this.activo,
    this.cuentasXCobrar,
    this.valoresAcciones,
    this.menajeHogar,
    this.vehiculo,
    this.maquinaria,
    this.bienesInmuebles,
    this.totalActivo,
    this.cuentasXPagar,
    this.prestamoBancoCp,
    this.prestamoBancoLp,
    this.otrasCuentasXPagar,
    this.totalPasivo,
    this.patrimonio,
    this.pasivoPatrimonio,
    this.ingresoNetoSalario,
    this.otrosIngresos,
    this.totalIngresos,
    this.alimentacion,
    this.educacion,
    this.serviciosBasicos,
    this.aseoLimpieza,
    this.vestimentaCalzado,
    this.transporteCombustibleMtto,
    this.imprevistos,
    this.amortizacionesDeudas,
    this.otrosEgresos,
    this.totalEgresos,
    this.disponible,
    this.referencias = const [],
  });

  factory AnalisisAsalariadoDataNi.fromJson(Map<String, dynamic> json) =>
      AnalisisAsalariadoDataNi(
        id: enteroNi(json['ID']),
        numeroSolicitud: enteroNi(json['NumeroSolicitud']),
        activo: numeroNi(json['Activo']),
        cuentasXCobrar: numeroNi(json['CuentasXCobrar']),
        valoresAcciones: numeroNi(json['ValoresAcciones']),
        menajeHogar: numeroNi(json['MenajeHogar']),
        vehiculo: numeroNi(json['Vehiculo']),
        maquinaria: numeroNi(json['Maquinaria']),
        bienesInmuebles: numeroNi(json['BienesInmuebles']),
        totalActivo: numeroNi(json['TotalActivo']),
        cuentasXPagar: numeroNi(json['CuentasXPagar']),
        prestamoBancoCp: numeroNi(json['PrestamoBancoCP']),
        prestamoBancoLp: numeroNi(json['PrestamoBancoLP']),
        otrasCuentasXPagar: numeroNi(json['OtrasCuentasXPagar']),
        totalPasivo: numeroNi(json['TotalPasivo']),
        patrimonio: numeroNi(json['Patrimonio']),
        pasivoPatrimonio: numeroNi(json['PasivoPatrimonio']),
        ingresoNetoSalario: numeroNi(json['IngresoNetoSalario']),
        otrosIngresos: numeroNi(json['OtrosIngresos']),
        totalIngresos: numeroNi(json['TotalIngresos']),
        alimentacion: numeroNi(json['Alimentacion']),
        educacion: numeroNi(json['Educacion']),
        serviciosBasicos: numeroNi(json['ServiciosBasicos']),
        aseoLimpieza: numeroNi(json['AseoLimpieza']),
        vestimentaCalzado: numeroNi(json['VestimentaCalzado']),
        transporteCombustibleMtto: numeroNi(json['TransporteCombustibleMtto']),
        imprevistos: numeroNi(json['Imprevistos']),
        amortizacionesDeudas: numeroNi(json['AmortizacionesDeudas']),
        otrosEgresos: numeroNi(json['OtrosEgresos']),
        totalEgresos: numeroNi(json['TotalEgresos']),
        disponible: numeroNi(json['Disponible']),
        referencias: referenciasAnalisisNi(json),
      );
}
