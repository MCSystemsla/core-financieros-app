import 'package:core_financiero_app/src/config/local_storage/local_storage.dart';

// Bodies de los POST de `/cartera/supervisiones/create-supervision-*` (NI).
//
// Fuente de verdad: `packages/NI-Queries/src/Services/Solicitudes/Supervisiones/
// Schemas` del backend NI. `UsuarioCreacion` lo inyecta el servidor y no se
// envía. `database` se envía igual (el servidor lo sobrescribe cuando viene en
// el token). `tipoSolicitud` debe ser `NUEVAMENOR`, `ASAL` o `REPRESTAMO`
// (ver `tipoSolicitudSupervisionNi`).

/// Body de coordinador y de regional (el backend usa el mismo esquema).
class CreateSupervisionCoordinadorNi {
  /// `null` usa `LocalStorage().database`.
  final String? database;
  final int numeroSolicitud;
  final String tipoSolicitud;

  // Textos opcionales: se omiten si están vacíos (el backend exige mínimo 1
  // carácter). Máximos: nombres de referencia 100, direcciones 1000,
  // tiempo de negocio 100.
  final String? infoSocioEconomica;
  final String? infoFinanciera;
  final String? recomendacionFinal;
  final String? nombreRefComunidad1;
  final String? direccionRefComunidad1;
  final String? nombreRefComunidad2;
  final String? direccionRefComunidad2;
  final String? tiempoNegocio;

  final bool buroCreditoBueno;
  final bool buroCreditoRegular;
  final bool buroCreditoMalas;
  final bool referenciaComunidadBuena;
  final bool referenciaComunidadMala;
  final bool referenciaComunidadRegular;
  final bool referenciaComunidadBuena2;
  final bool referenciaComunidadMala2;
  final bool referenciaComunidadRegular2;
  final bool tipoViviendaAlquilada;
  final bool tipoViviendaPropia;
  final bool tipoViviendaFamiliar;
  final bool conocimientoNegocioAlto;
  final bool conocimientoNegocioMedio;
  final bool conocimientoNegocioBajo;
  final bool nivelVentasAcordeSi;
  final bool nivelVentasAcordeNo;
  final bool nivelVentasAcordeNa;
  final bool costoVentaAdecuadoSi;
  final bool costoVentaAdecuadoNo;
  final bool costoVentaAdecuadoNa;
  final bool realidadClienteSi;
  final bool realidadClienteNo;
  final bool realidadClienteNa;
  final bool razonCuotaSi;
  final bool razonCuotaNo;
  final bool razonCuotaNa;

  /// Decimal (18,2), no negativo.
  final num razonCuotaMonto;
  final bool razonEndeudamientoSi;
  final bool razonEndeudamientoNo;
  final bool razonEndeudamientoNa;
  final bool garantiaRevisadaSi;
  final bool garantiaRevisadaNo;
  final bool garantiaRevisadaNa;
  final bool fiadorRevisadoSi;
  final bool fiadorRevisadoNo;
  final bool fiadorRevisadoNa;

  /// Decimal (18,2), no negativo.
  final num monto;

  /// Entero positivo.
  final int plazo;
  final String productoCodigo;
  final String frecuenciaCodigo;

  const CreateSupervisionCoordinadorNi({
    this.database,
    required this.numeroSolicitud,
    required this.tipoSolicitud,
    this.infoSocioEconomica,
    this.infoFinanciera,
    this.recomendacionFinal,
    this.nombreRefComunidad1,
    this.direccionRefComunidad1,
    this.nombreRefComunidad2,
    this.direccionRefComunidad2,
    this.tiempoNegocio,
    this.buroCreditoBueno = false,
    this.buroCreditoRegular = false,
    this.buroCreditoMalas = false,
    this.referenciaComunidadBuena = false,
    this.referenciaComunidadMala = false,
    this.referenciaComunidadRegular = false,
    this.referenciaComunidadBuena2 = false,
    this.referenciaComunidadMala2 = false,
    this.referenciaComunidadRegular2 = false,
    this.tipoViviendaAlquilada = false,
    this.tipoViviendaPropia = false,
    this.tipoViviendaFamiliar = false,
    this.conocimientoNegocioAlto = false,
    this.conocimientoNegocioMedio = false,
    this.conocimientoNegocioBajo = false,
    this.nivelVentasAcordeSi = false,
    this.nivelVentasAcordeNo = false,
    this.nivelVentasAcordeNa = false,
    this.costoVentaAdecuadoSi = false,
    this.costoVentaAdecuadoNo = false,
    this.costoVentaAdecuadoNa = false,
    this.realidadClienteSi = false,
    this.realidadClienteNo = false,
    this.realidadClienteNa = false,
    this.razonCuotaSi = false,
    this.razonCuotaNo = false,
    this.razonCuotaNa = false,
    this.razonCuotaMonto = 0,
    this.razonEndeudamientoSi = false,
    this.razonEndeudamientoNo = false,
    this.razonEndeudamientoNa = false,
    this.garantiaRevisadaSi = false,
    this.garantiaRevisadaNo = false,
    this.garantiaRevisadaNa = false,
    this.fiadorRevisadoSi = false,
    this.fiadorRevisadoNo = false,
    this.fiadorRevisadoNa = false,
    required this.monto,
    required this.plazo,
    required this.productoCodigo,
    required this.frecuenciaCodigo,
  });

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'database': database ?? LocalStorage().database,
      'NumeroSolicitud': numeroSolicitud,
      'TipoSolicitud': tipoSolicitud,
      'BuroCreditoBueno': buroCreditoBueno,
      'BuroCreditoRegular': buroCreditoRegular,
      'BuroCreditoMalas': buroCreditoMalas,
      'ReferenciaComunidadBuena': referenciaComunidadBuena,
      'ReferenciaComunidadMala': referenciaComunidadMala,
      'ReferenciaComunidadRegular': referenciaComunidadRegular,
      'ReferenciaComunidadBuena2': referenciaComunidadBuena2,
      'ReferenciaComunidadMala2': referenciaComunidadMala2,
      'ReferenciaComunidadRegular2': referenciaComunidadRegular2,
      'TipoViviendaAlquilada': tipoViviendaAlquilada,
      'TipoViviendaPropia': tipoViviendaPropia,
      'TipoViviendaFamiliar': tipoViviendaFamiliar,
      'ConocimientoNegocioAlto': conocimientoNegocioAlto,
      'ConocimientoNegocioMedio': conocimientoNegocioMedio,
      'ConocimientoNegocioBajo': conocimientoNegocioBajo,
      'NivelVentasAcordeSi': nivelVentasAcordeSi,
      'NivelVentasAcordeNO': nivelVentasAcordeNo,
      'NivelVentasAcordeNA': nivelVentasAcordeNa,
      'CostoVentaAdecuadoSI': costoVentaAdecuadoSi,
      'CostoVentaAdecuadoNO': costoVentaAdecuadoNo,
      'CostoVentaAdecuadoNA': costoVentaAdecuadoNa,
      'RealidadClienteSI': realidadClienteSi,
      'RealidadClienteNO': realidadClienteNo,
      'RealidadClienteNA': realidadClienteNa,
      'RazonCuotaSI': razonCuotaSi,
      'RazonCuotaNO': razonCuotaNo,
      'RazonCuotaNA': razonCuotaNa,
      'RazonCuotaMonto': razonCuotaMonto,
      'RazonEndeudamientoSI': razonEndeudamientoSi,
      'RazonEndeudamientoNO': razonEndeudamientoNo,
      'RazonEndeudamientoNA': razonEndeudamientoNa,
      'GarantiaRevisadaSI': garantiaRevisadaSi,
      'GarantiaRevisadaNO': garantiaRevisadaNo,
      'GarantiaRevisadaNA': garantiaRevisadaNa,
      'FiadorRevisadoSI': fiadorRevisadoSi,
      'FiadorRevisadoNO': fiadorRevisadoNo,
      'FiadorRevisadoNA': fiadorRevisadoNa,
      'Monto': monto,
      'Plazo': plazo,
      'ProductoCodigo': productoCodigo,
      'FrecuenciaCodigo': frecuenciaCodigo,
    };
    void opcional(String campo, String? valor) {
      final v = valor?.trim() ?? '';
      if (v.isNotEmpty) json[campo] = v;
    }

    opcional('InfoSocioEconomica', infoSocioEconomica);
    opcional('InfoFinanciera', infoFinanciera);
    opcional('RecomendacionFinal', recomendacionFinal);
    opcional('NombreRefComunidad1', nombreRefComunidad1);
    opcional('DireccionRefComunidad1', direccionRefComunidad1);
    opcional('NombreRefComunidad2', nombreRefComunidad2);
    opcional('DireccionRefComunidad2', direccionRefComunidad2);
    opcional('TiempoNegocio', tiempoNegocio);
    return json;
  }
}

/// Body de `create-supervision-credito`. Es la única que no exige análisis.
class CreateSupervisionCreditoNi {
  /// `null` usa `LocalStorage().database`.
  final String? database;
  final int numeroSolicitud;
  final String tipoSolicitud;
  final bool referenciaComunidadBuena;
  final bool referenciaComunidadMala;
  final bool buroCreditoBueno;
  final bool buroCreditoRegular;
  final bool buroCreditoMalas;
  final bool razonCuota;
  final bool endeudamientoFuturo;
  final bool documentos;
  final bool ingresosFueraNegocio;
  final bool garantiaDictamenLegal;

  /// Decimal (18,2), no negativo.
  final num monto;

  /// Entero positivo.
  final int plazo;

  /// Decimal (18,2), no negativo.
  final num tasa;
  final String productoCodigo;

  /// Requerido, 1 a 500 caracteres.
  final String planInversionObservacion;

  const CreateSupervisionCreditoNi({
    this.database,
    required this.numeroSolicitud,
    required this.tipoSolicitud,
    this.referenciaComunidadBuena = false,
    this.referenciaComunidadMala = false,
    this.buroCreditoBueno = false,
    this.buroCreditoRegular = false,
    this.buroCreditoMalas = false,
    this.razonCuota = false,
    this.endeudamientoFuturo = false,
    this.documentos = false,
    this.ingresosFueraNegocio = false,
    this.garantiaDictamenLegal = false,
    required this.monto,
    required this.plazo,
    required this.tasa,
    required this.productoCodigo,
    required this.planInversionObservacion,
  });

  Map<String, dynamic> toJson() => {
        'database': database ?? LocalStorage().database,
        'NumeroSolicitud': numeroSolicitud,
        'TipoSolicitud': tipoSolicitud,
        'ReferenciaComunidadBuena': referenciaComunidadBuena,
        'ReferenciaComunidadMala': referenciaComunidadMala,
        'BuroCreditoBueno': buroCreditoBueno,
        'BuroCreditoRegular': buroCreditoRegular,
        'BuroCreditoMalas': buroCreditoMalas,
        'RazonCuota': razonCuota,
        'EndeudamientoFuturo': endeudamientoFuturo,
        'Documentos': documentos,
        'IngresosFueraNegocio': ingresosFueraNegocio,
        'GarantiaDictamenLegal': garantiaDictamenLegal,
        'Monto': monto,
        'Plazo': plazo,
        'Tasa': tasa,
        'ProductoCodigo': productoCodigo,
        'PlanInversionObservacion': planInversionObservacion.trim(),
      };
}

/// Body de `create-supervision-riesgo`.
class CreateSupervisionRiesgoNi {
  /// `null` usa `LocalStorage().database`.
  final String? database;
  final int numeroSolicitud;
  final String tipoSolicitud;
  final bool todaDocumentacionDdc;
  final bool garantiaPoliticaVigente;
  final bool evaluacionFinanciera;
  final bool filtracionListasRiesgo;
  final bool pic;
  final bool centralesRiesgo;
  final bool documentosLegibles;
  final bool informeSupervisionCreditoCoordinador;

  /// Requerido, mínimo 1 carácter.
  final String conclusiones;

  /// Requerido, mínimo 1 carácter.
  final String observaciones;

  const CreateSupervisionRiesgoNi({
    this.database,
    required this.numeroSolicitud,
    required this.tipoSolicitud,
    this.todaDocumentacionDdc = false,
    this.garantiaPoliticaVigente = false,
    this.evaluacionFinanciera = false,
    this.filtracionListasRiesgo = false,
    this.pic = false,
    this.centralesRiesgo = false,
    this.documentosLegibles = false,
    this.informeSupervisionCreditoCoordinador = false,
    required this.conclusiones,
    required this.observaciones,
  });

  Map<String, dynamic> toJson() => {
        'database': database ?? LocalStorage().database,
        'NumeroSolicitud': numeroSolicitud,
        'TipoSolicitud': tipoSolicitud,
        'TodaDocumentacionDDC': todaDocumentacionDdc,
        'GarantiaPoliticaVigente': garantiaPoliticaVigente,
        'EvaluacionFinanciera': evaluacionFinanciera,
        'FiltracionListasRiesgo': filtracionListasRiesgo,
        'PIC': pic,
        'CentralesRiesgo': centralesRiesgo,
        'DocumentosLegibles': documentosLegibles,
        'InformeSupervisionCreditoCoordinador':
            informeSupervisionCreditoCoordinador,
        'Conclusiones': conclusiones.trim(),
        'Observaciones': observaciones.trim(),
      };
}
