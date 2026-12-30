import 'package:core_financiero_app/src/datasource/supervisiones/ni/create_supervision_ni_requests.dart';
import 'package:core_financiero_app/src/datasource/supervisiones/ni/supervision_estado_ni.dart';

// Lógica pura de los formularios de supervisión NI: opciones, borradores
// (lo que el supervisor va llenando) y si cada tipo se puede registrar.

/// Bueno / regular / malo. También alto / medio / bajo (conocimiento del
/// negocio) y bueno / regular / malo de las referencias de la comunidad.
enum CalificacionNi { bueno, regular, malo }

/// Sí / no / no aplica.
enum SiNoNaNi { si, no, na }

enum ViviendaNi { alquilada, propia, familiar }

/// Si un tipo de supervisión se puede registrar, según `GET estado`.
enum DisponibilidadSupervisionNi {
  disponible,

  /// Ya existe una supervisión de ese tipo: el `POST` respondería `409`.
  yaRegistrada,

  /// La solicitud no tiene análisis. Todas lo exigen, menos crédito.
  requiereAnalisis,
}

DisponibilidadSupervisionNi disponibilidadSupervisionNi(
  SupervisionEstadoNi estado,
  TipoSupervisionNi tipo,
) {
  if (estado.existe(tipo)) return DisponibilidadSupervisionNi.yaRegistrada;
  if (tipo != TipoSupervisionNi.credito && !estado.tieneAnalisis) {
    return DisponibilidadSupervisionNi.requiereAnalisis;
  }
  return DisponibilidadSupervisionNi.disponible;
}

/// Máximos del backend.
abstract final class LimitesSupervisionNi {
  static const nombreReferencia = 100;
  static const direccionReferencia = 1000;
  static const tiempoNegocio = 100;
  static const planInversionObservacion = 500;

  /// Decimal (18,2).
  static const montoMaximo = 9999999999999999.99;
}

/// Producto del catálogo local que corresponde al `Producto` de la solicitud:
/// por código o por nombre (sin distinguir mayúsculas). `null` si no hay.
T? productoDeSolicitudNi<T>(
  String? producto,
  List<T> catalogo, {
  required String Function(T) valor,
  required String Function(T) nombre,
}) {
  final buscado = (producto ?? '').trim().toUpperCase();
  if (buscado.isEmpty) return null;
  for (final item in catalogo) {
    if (valor(item).trim().toUpperCase() == buscado) return item;
  }
  for (final item in catalogo) {
    if (nombre(item).trim().toUpperCase() == buscado) return item;
  }
  return null;
}

/// Lo que el supervisor llena en coordinador y regional (mismo body).
class BorradorCoordinadorNi {
  CalificacionNi? buroCredito;
  String nombreRefComunidad1 = '';
  String direccionRefComunidad1 = '';
  CalificacionNi? referenciaComunidad1;
  String nombreRefComunidad2 = '';
  String direccionRefComunidad2 = '';
  CalificacionNi? referenciaComunidad2;
  ViviendaNi? vivienda;
  String tiempoNegocio = '';
  CalificacionNi? conocimientoNegocio;

  SiNoNaNi? nivelVentasAcorde;
  SiNoNaNi? costoVentaAdecuado;
  SiNoNaNi? realidadCliente;
  SiNoNaNi? razonCuota;

  /// Se digita: sin valor precargado, para no enviar un 0 que nadie ingresó.
  num? razonCuotaMonto;
  SiNoNaNi? razonEndeudamiento;
  SiNoNaNi? garantiaRevisada;
  SiNoNaNi? fiadorRevisado;

  String infoSocioEconomica = '';
  String infoFinanciera = '';
  String recomendacionFinal = '';

  num? monto;
  int? plazo;
  String? productoCodigo;
  String? frecuenciaCodigo;

  /// Si ya hay algo que se perdería al salir.
  bool get tieneDatos =>
      buroCredito != null ||
      referenciaComunidad1 != null ||
      referenciaComunidad2 != null ||
      vivienda != null ||
      conocimientoNegocio != null ||
      nivelVentasAcorde != null ||
      costoVentaAdecuado != null ||
      realidadCliente != null ||
      razonCuota != null ||
      razonCuotaMonto != null ||
      razonEndeudamiento != null ||
      garantiaRevisada != null ||
      fiadorRevisado != null ||
      [
        nombreRefComunidad1,
        direccionRefComunidad1,
        nombreRefComunidad2,
        direccionRefComunidad2,
        infoSocioEconomica,
        infoFinanciera,
        recomendacionFinal,
      ].any((t) => t.trim().isNotEmpty);

  CreateSupervisionCoordinadorNi toRequest({
    required int numeroSolicitud,
    required String tipoSolicitud,
  }) {
    final cuota = razonCuotaMonto;
    final montoPropuesto = monto;
    final plazoPropuesto = plazo;
    final producto = productoCodigo;
    final frecuencia = frecuenciaCodigo;
    if (cuota == null ||
        montoPropuesto == null ||
        plazoPropuesto == null ||
        producto == null ||
        frecuencia == null) {
      throw StateError('Borrador de coordinador incompleto');
    }
    return CreateSupervisionCoordinadorNi(
      numeroSolicitud: numeroSolicitud,
      tipoSolicitud: tipoSolicitud,
      buroCreditoBueno: buroCredito == CalificacionNi.bueno,
      buroCreditoRegular: buroCredito == CalificacionNi.regular,
      buroCreditoMalas: buroCredito == CalificacionNi.malo,
      nombreRefComunidad1: nombreRefComunidad1,
      direccionRefComunidad1: direccionRefComunidad1,
      referenciaComunidadBuena: referenciaComunidad1 == CalificacionNi.bueno,
      referenciaComunidadRegular:
          referenciaComunidad1 == CalificacionNi.regular,
      referenciaComunidadMala: referenciaComunidad1 == CalificacionNi.malo,
      nombreRefComunidad2: nombreRefComunidad2,
      direccionRefComunidad2: direccionRefComunidad2,
      referenciaComunidadBuena2: referenciaComunidad2 == CalificacionNi.bueno,
      referenciaComunidadRegular2:
          referenciaComunidad2 == CalificacionNi.regular,
      referenciaComunidadMala2: referenciaComunidad2 == CalificacionNi.malo,
      tipoViviendaAlquilada: vivienda == ViviendaNi.alquilada,
      tipoViviendaPropia: vivienda == ViviendaNi.propia,
      tipoViviendaFamiliar: vivienda == ViviendaNi.familiar,
      tiempoNegocio: tiempoNegocio,
      conocimientoNegocioAlto: conocimientoNegocio == CalificacionNi.bueno,
      conocimientoNegocioMedio: conocimientoNegocio == CalificacionNi.regular,
      conocimientoNegocioBajo: conocimientoNegocio == CalificacionNi.malo,
      nivelVentasAcordeSi: nivelVentasAcorde == SiNoNaNi.si,
      nivelVentasAcordeNo: nivelVentasAcorde == SiNoNaNi.no,
      nivelVentasAcordeNa: nivelVentasAcorde == SiNoNaNi.na,
      costoVentaAdecuadoSi: costoVentaAdecuado == SiNoNaNi.si,
      costoVentaAdecuadoNo: costoVentaAdecuado == SiNoNaNi.no,
      costoVentaAdecuadoNa: costoVentaAdecuado == SiNoNaNi.na,
      realidadClienteSi: realidadCliente == SiNoNaNi.si,
      realidadClienteNo: realidadCliente == SiNoNaNi.no,
      realidadClienteNa: realidadCliente == SiNoNaNi.na,
      razonCuotaSi: razonCuota == SiNoNaNi.si,
      razonCuotaNo: razonCuota == SiNoNaNi.no,
      razonCuotaNa: razonCuota == SiNoNaNi.na,
      razonCuotaMonto: cuota,
      razonEndeudamientoSi: razonEndeudamiento == SiNoNaNi.si,
      razonEndeudamientoNo: razonEndeudamiento == SiNoNaNi.no,
      razonEndeudamientoNa: razonEndeudamiento == SiNoNaNi.na,
      garantiaRevisadaSi: garantiaRevisada == SiNoNaNi.si,
      garantiaRevisadaNo: garantiaRevisada == SiNoNaNi.no,
      garantiaRevisadaNa: garantiaRevisada == SiNoNaNi.na,
      fiadorRevisadoSi: fiadorRevisado == SiNoNaNi.si,
      fiadorRevisadoNo: fiadorRevisado == SiNoNaNi.no,
      fiadorRevisadoNa: fiadorRevisado == SiNoNaNi.na,
      infoSocioEconomica: infoSocioEconomica,
      infoFinanciera: infoFinanciera,
      recomendacionFinal: recomendacionFinal,
      monto: montoPropuesto,
      plazo: plazoPropuesto,
      productoCodigo: producto,
      frecuenciaCodigo: frecuencia,
    );
  }
}

/// Lo que el supervisor llena en crédito.
class BorradorCreditoNi {
  /// Solo buena o mala (el backend no tiene regular aquí).
  CalificacionNi? referenciaComunidad;
  CalificacionNi? buroCredito;
  bool? razonCuota;
  bool? endeudamientoFuturo;
  bool? documentos;
  bool? ingresosFueraNegocio;
  bool? garantiaDictamenLegal;
  String planInversionObservacion = '';
  num? monto;
  int? plazo;
  num? tasa;
  String? productoCodigo;

  bool get tieneDatos =>
      referenciaComunidad != null ||
      buroCredito != null ||
      razonCuota != null ||
      endeudamientoFuturo != null ||
      documentos != null ||
      ingresosFueraNegocio != null ||
      garantiaDictamenLegal != null ||
      planInversionObservacion.trim().isNotEmpty;

  CreateSupervisionCreditoNi toRequest({
    required int numeroSolicitud,
    required String tipoSolicitud,
  }) {
    final montoPropuesto = monto;
    final plazoPropuesto = plazo;
    final tasaPropuesta = tasa;
    final producto = productoCodigo;
    if (montoPropuesto == null ||
        plazoPropuesto == null ||
        tasaPropuesta == null ||
        producto == null ||
        planInversionObservacion.trim().isEmpty) {
      throw StateError('Borrador de crédito incompleto');
    }
    return CreateSupervisionCreditoNi(
      numeroSolicitud: numeroSolicitud,
      tipoSolicitud: tipoSolicitud,
      referenciaComunidadBuena: referenciaComunidad == CalificacionNi.bueno,
      referenciaComunidadMala: referenciaComunidad == CalificacionNi.malo,
      buroCreditoBueno: buroCredito == CalificacionNi.bueno,
      buroCreditoRegular: buroCredito == CalificacionNi.regular,
      buroCreditoMalas: buroCredito == CalificacionNi.malo,
      razonCuota: razonCuota ?? false,
      endeudamientoFuturo: endeudamientoFuturo ?? false,
      documentos: documentos ?? false,
      ingresosFueraNegocio: ingresosFueraNegocio ?? false,
      garantiaDictamenLegal: garantiaDictamenLegal ?? false,
      monto: montoPropuesto,
      plazo: plazoPropuesto,
      tasa: tasaPropuesta,
      productoCodigo: producto,
      planInversionObservacion: planInversionObservacion,
    );
  }
}

/// Lo que el supervisor llena en riesgo.
class BorradorRiesgoNi {
  bool? todaDocumentacionDdc;
  bool? garantiaPoliticaVigente;
  bool? evaluacionFinanciera;
  bool? filtracionListasRiesgo;
  bool? pic;
  bool? centralesRiesgo;
  bool? documentosLegibles;
  bool? informeSupervisionCreditoCoordinador;
  String conclusiones = '';
  String observaciones = '';

  bool get tieneDatos =>
      [
        todaDocumentacionDdc,
        garantiaPoliticaVigente,
        evaluacionFinanciera,
        filtracionListasRiesgo,
        pic,
        centralesRiesgo,
        documentosLegibles,
        informeSupervisionCreditoCoordinador,
      ].any((v) => v != null) ||
      conclusiones.trim().isNotEmpty ||
      observaciones.trim().isNotEmpty;

  CreateSupervisionRiesgoNi toRequest({
    required int numeroSolicitud,
    required String tipoSolicitud,
  }) {
    if (conclusiones.trim().isEmpty || observaciones.trim().isEmpty) {
      throw StateError('Borrador de riesgo incompleto');
    }
    return CreateSupervisionRiesgoNi(
      numeroSolicitud: numeroSolicitud,
      tipoSolicitud: tipoSolicitud,
      todaDocumentacionDdc: todaDocumentacionDdc ?? false,
      garantiaPoliticaVigente: garantiaPoliticaVigente ?? false,
      evaluacionFinanciera: evaluacionFinanciera ?? false,
      filtracionListasRiesgo: filtracionListasRiesgo ?? false,
      pic: pic ?? false,
      centralesRiesgo: centralesRiesgo ?? false,
      documentosLegibles: documentosLegibles ?? false,
      informeSupervisionCreditoCoordinador:
          informeSupervisionCreditoCoordinador ?? false,
      conclusiones: conclusiones,
      observaciones: observaciones,
    );
  }
}
