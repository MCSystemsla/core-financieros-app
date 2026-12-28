// ignore_for_file: deprecated_member_use

import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/responses/asalariado_responses_local_db.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/responses/represtamo_responses_local_db.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/responses/responses_local_db.dart';
import 'package:core_financiero_app/src/presentation/screens/solicitudes/ni/offline/crear_solicitud_offline_screen.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/asalariado/asalariado_offline_view.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/represtamo/offline/represtamo_offline_view.dart';
import 'package:core_financiero_app/src/utils/extensions/date/date_extension.dart';
import 'package:core_financiero_app/src/utils/extensions/string/string_extension.dart';
import 'package:flutter/material.dart';

class SolicitudesPendientesNIWidget extends StatelessWidget {
  final ResponseLocalDb solicitud;
  const SolicitudesPendientesNIWidget({
    super.key,
    required this.solicitud,
  });

  @override
  Widget build(BuildContext context) {
    double calcularPorcentajeLlenado(ResponseLocalDb respuesta) {
      var valores = [
        respuesta.nombre1,
        respuesta.nombre2,
        respuesta.apellido1,
        respuesta.apellido2,
        respuesta.cedula,
        respuesta.objPaisEmisorCedula,
        respuesta.fechaEmisionCedula,
        respuesta.fechaVencimientoCedula,
        respuesta.fechaNacimiento,
        respuesta.telefono,
        respuesta.celular,
        respuesta.direccionCasa,
        respuesta.barrioCasa,
        respuesta.objMunicipioCasaId,
        respuesta.objDepartamentoCasaId,
        respuesta.objPaisCasaId,
        respuesta.profesion,
        respuesta.ocupacion,
        respuesta.nacionalidad,
        respuesta.objCondicionCasaId,
        respuesta.anosResidirCasa,
        respuesta.email,
        respuesta.monto,
        respuesta.objMonedaId,
        respuesta.objPropositoId,
        respuesta.objFrecuenciaId,
        respuesta.cuota,
        respuesta.objActividadId,
        respuesta.objActividadId1,
        respuesta.objActividadId2,
        respuesta.objSectorId,
        respuesta.nombreNegocio,
        respuesta.tiempoFuncionamientoNegocio,
        respuesta.direccionNegocio,
        respuesta.barrioNegocio,
        respuesta.objMunicipioNegocioId,
        respuesta.objCondicionNegocioId,
        respuesta.horarioTrabajo,
        respuesta.horarioVisita,
        respuesta.personasACargo,
        respuesta.objEstadoCivilId,
        respuesta.nombreConyugue,
        respuesta.trabajaConyugue,
        respuesta.trabajoConyugue,
        respuesta.direccionTrabajoConyugue,
        respuesta.telefonoTrabajoConyugue,
        respuesta.beneficiarioSeguro,
        respuesta.cedulaBeneficiarioSeguro,
        respuesta.objParentescoBeneficiarioSeguroId,
        respuesta.beneficiarioSeguro1,
        respuesta.cedulaBeneficiarioSeguro1,
        respuesta.objParentescoBeneficiarioSeguroId1,
        respuesta.objEstadoSolicitudId,
        respuesta.objOficialCreditoId,
        respuesta.objProductoId,
        respuesta.observacion,
        respuesta.sucursal,
        respuesta.ubicacionLongitud,
        respuesta.ubicacionLatitud,
        respuesta.ubicacionGradosLongitud,
        respuesta.ubicacionGradosLatitud,
        respuesta.objEscolaridadId,
        respuesta.cantidadHijos,
        respuesta.nombrePublico,
        respuesta.objSexoId,
        respuesta.objPaisNacimientoId,
        respuesta.nacionalidadConyugue,
        respuesta.database,
        respuesta.ubicacion,
        respuesta.espeps,
        respuesta.nombreDeEntidadPeps,
        respuesta.paisPeps,
        respuesta.periodoPeps,
        respuesta.cargoOficialPeps,
        respuesta.tieneFamiliarPeps,
        respuesta.nombreFamiliarPeps2,
        respuesta.parentescoFamiliarPeps2,
        respuesta.cargoFamiliarPeps2,
        respuesta.nombreEntidadPeps2,
        respuesta.periodoPeps2,
        respuesta.paisPeps2,
        respuesta.objRubroActividad,
        respuesta.objActividadPredominante,
        respuesta.esFamiliarEmpleado,
        respuesta.nombreFamiliar,
        respuesta.cedulaFamiliar,
        respuesta.objTipoDocumentoId,
        respuesta.objRubroActividad2,
        respuesta.objRubroActividad3,
        respuesta.objRubroActividadPredominante,
        respuesta.tipoPersona,
        respuesta.objTipoPersonaId,
        respuesta.telefonoBeneficiario,
        respuesta.telefonoBeneficiarioSeguro1,
        respuesta.plazoSolicitud,
        respuesta.fechaPrimerPagoSolicitud
      ];

      int camposLlenos = valores
          .where((valor) => valor != null && valor.toString().trim().isNotEmpty)
          .length;
      int totalCampos = valores.length;

      return (camposLlenos / totalCampos) * 100;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: AdvanceCardState(
        conError: solicitud.errorMsg?.isNotEmpty ?? false,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CrearSolicitudOfflineScreen(
                responseLocalDb: solicitud,
              ),
            ),
          );
        },
        title:
            '${solicitud.nombre1} ${solicitud.nombre2} ${solicitud.apellido1} ${solicitud.apellido2}'
                .capitalizeAll,
        cedula: solicitud.cedula ?? 'N/A',
        dateToStart: solicitud.createdAt?.toLocal().selectorFormat(),
        dateToEnd: solicitud.createdAt
            ?.toUtc()
            .toLocal()
            .add(const Duration(days: 30))
            .formatDateToTimePeriod(),
        percentage:
            (solicitud.isDone) ? 100 : calcularPorcentajeLlenado(solicitud),
      ),
    );
  }
}

class SolciitudesEnviadasNiWidget extends StatelessWidget {
  final ResponseLocalDb solicitud;
  const SolciitudesEnviadasNiWidget({
    super.key,
    required this.solicitud,
  });

  @override
  Widget build(BuildContext context) {
    double calcularPorcentajeLlenado(ResponseLocalDb respuesta) {
      var valores = [
        respuesta.nombre1,
        respuesta.nombre2,
        respuesta.apellido1,
        respuesta.apellido2,
        respuesta.cedula,
        respuesta.objPaisEmisorCedula,
        respuesta.fechaEmisionCedula,
        respuesta.fechaVencimientoCedula,
        respuesta.fechaNacimiento,
        respuesta.telefono,
        respuesta.celular,
        respuesta.direccionCasa,
        respuesta.barrioCasa,
        respuesta.objMunicipioCasaId,
        respuesta.objDepartamentoCasaId,
        respuesta.objPaisCasaId,
        respuesta.profesion,
        respuesta.ocupacion,
        respuesta.nacionalidad,
        respuesta.objCondicionCasaId,
        respuesta.anosResidirCasa,
        respuesta.email,
        respuesta.monto,
        respuesta.objMonedaId,
        respuesta.objPropositoId,
        respuesta.objFrecuenciaId,
        respuesta.cuota,
        respuesta.objActividadId,
        respuesta.objActividadId1,
        respuesta.objActividadId2,
        respuesta.objSectorId,
        respuesta.nombreNegocio,
        respuesta.tiempoFuncionamientoNegocio,
        respuesta.direccionNegocio,
        respuesta.barrioNegocio,
        respuesta.objMunicipioNegocioId,
        respuesta.objCondicionNegocioId,
        respuesta.horarioTrabajo,
        respuesta.horarioVisita,
        respuesta.personasACargo,
        respuesta.objEstadoCivilId,
        respuesta.nombreConyugue,
        respuesta.trabajaConyugue,
        respuesta.trabajoConyugue,
        respuesta.direccionTrabajoConyugue,
        respuesta.telefonoTrabajoConyugue,
        respuesta.beneficiarioSeguro,
        respuesta.cedulaBeneficiarioSeguro,
        respuesta.objParentescoBeneficiarioSeguroId,
        respuesta.beneficiarioSeguro1,
        respuesta.cedulaBeneficiarioSeguro1,
        respuesta.objParentescoBeneficiarioSeguroId1,
        respuesta.objEstadoSolicitudId,
        respuesta.objOficialCreditoId,
        respuesta.objProductoId,
        respuesta.observacion,
        respuesta.sucursal,
        respuesta.ubicacionLongitud,
        respuesta.ubicacionLatitud,
        respuesta.ubicacionGradosLongitud,
        respuesta.ubicacionGradosLatitud,
        respuesta.objEscolaridadId,
        respuesta.cantidadHijos,
        respuesta.nombrePublico,
        respuesta.objSexoId,
        respuesta.objPaisNacimientoId,
        respuesta.nacionalidadConyugue,
        respuesta.database,
        respuesta.ubicacion,
        respuesta.espeps,
        respuesta.nombreDeEntidadPeps,
        respuesta.paisPeps,
        respuesta.periodoPeps,
        respuesta.cargoOficialPeps,
        respuesta.tieneFamiliarPeps,
        respuesta.nombreFamiliarPeps2,
        respuesta.parentescoFamiliarPeps2,
        respuesta.cargoFamiliarPeps2,
        respuesta.nombreEntidadPeps2,
        respuesta.periodoPeps2,
        respuesta.paisPeps2,
        respuesta.objRubroActividad,
        respuesta.objActividadPredominante,
        respuesta.esFamiliarEmpleado,
        respuesta.nombreFamiliar,
        respuesta.cedulaFamiliar,
        respuesta.objTipoDocumentoId,
        respuesta.objRubroActividad2,
        respuesta.objRubroActividad3,
        respuesta.objRubroActividadPredominante,
        respuesta.tipoPersona,
        respuesta.objTipoPersonaId,
        respuesta.telefonoBeneficiario,
        respuesta.telefonoBeneficiarioSeguro1,
        respuesta.plazoSolicitud,
        respuesta.fechaPrimerPagoSolicitud
      ];

      int camposLlenos = valores
          .where((valor) => valor != null && valor.toString().trim().isNotEmpty)
          .length;
      int totalCampos = valores.length;

      return (camposLlenos / totalCampos) * 100;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: AdvanceCardState(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CrearSolicitudOfflineScreen(
                responseLocalDb: solicitud,
              ),
            ),
          );
        },
        title:
            '${solicitud.nombre1} ${solicitud.nombre2} ${solicitud.apellido1} ${solicitud.apellido2}'
                .capitalizeAll,
        cedula: solicitud.cedula ?? 'N/A',
        dateToStart: solicitud.createdAt?.toLocal().selectorFormat(),
        dateToEnd: solicitud.createdAt
            ?.toUtc()
            .toLocal()
            .add(const Duration(days: 30))
            .formatDateToTimePeriod(),
        percentage:
            (solicitud.isDone) ? 100 : calcularPorcentajeLlenado(solicitud),
      ),
    );
  }
}

class SolicitudesReprestamoPendientesWidget extends StatelessWidget {
  final ReprestamoResponsesLocalDb solicitud;
  const SolicitudesReprestamoPendientesWidget({
    super.key,
    required this.solicitud,
  });

  @override
  Widget build(BuildContext context) {
    double calcularPorcentajeLlenado(ReprestamoResponsesLocalDb respuesta) {
      var valores = [
        respuesta.database,
        respuesta.cedula,
        respuesta.monto,
        respuesta.objMonedaId,
        respuesta.objPropositoId,
        respuesta.objFrecuenciaId,
        respuesta.cuota,
        respuesta.objActividadId,
        respuesta.objActividadId1,
        respuesta.objActividadId2,
        respuesta.objSectorId,
        respuesta.beneficiarioSeguro,
        respuesta.cedulaBeneficiarioSeguro,
        respuesta.objParentescoBeneficiarioSeguroId,
        respuesta.objProductoId,
        respuesta.observacion,
        respuesta.ubicacionLongitud,
        respuesta.ubicacionLatitud,
        respuesta.sucursal,
        respuesta.ubicacion,
        respuesta.esPeps,
        respuesta.nombreDeEntidadPeps,
        respuesta.paisPeps,
        respuesta.periodoPeps,
        respuesta.cargoOficialPeps,
        respuesta.tieneFamiliarPeps,
        respuesta.nombreFamiliarPeps2,
        respuesta.parentescoFamiliarPeps2,
        respuesta.cargoFamiliarPeps2,
        respuesta.nombreEntidadPeps2,
        respuesta.periodoPeps2,
        respuesta.paisPeps2,
        respuesta.objRubroActividad,
        respuesta.objActividadPredominante,
        respuesta.objTipoDocumentoId,
        respuesta.objRubroActividad2,
        respuesta.objRubroActividad3,
        respuesta.objRubroActividadPredominante,
        respuesta.tipoPersona,
        respuesta.objTipoPersonaId,
        respuesta.telefonoBeneficiario,
        respuesta.celularReprestamo,
        respuesta.esFamiliarEmpleado,
        respuesta.nombreFamiliar,
        respuesta.cedulaFamiliar,
        respuesta.plazoSolicitud,
        respuesta.fechaPrimerPagoSolicitud,
      ];

      int camposLlenos = valores
          .where((valor) => valor != null && valor.toString().trim().isNotEmpty)
          .length;
      int totalCampos = valores.length;

      return (camposLlenos / totalCampos) * 100;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: AdvanceCardState(
        conError: solicitud.errorMsg?.isNotEmpty ?? false,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ReprestamoOfflineView(
                solicitudReprestamoOffline: solicitud,
              ),
            ),
          );
        },
        title: solicitud.nombreCompletoCliente ?? 'N/A',
        cedula: solicitud.cedula ?? 'N/A',
        dateToStart: solicitud.createdAt?.toLocal().selectorFormat(),
        dateToEnd: solicitud.createdAt
            ?.toUtc()
            .toLocal()
            .add(const Duration(days: 30))
            .formatDateToTimePeriod(),
        percentage:
            (solicitud.isDone) ? 100 : calcularPorcentajeLlenado(solicitud),
      ),
    );
  }
}

class SolciitudesEnviadasReprestamoWidget extends StatelessWidget {
  final ReprestamoResponsesLocalDb solicitud;
  const SolciitudesEnviadasReprestamoWidget({
    super.key,
    required this.solicitud,
  });

  @override
  Widget build(BuildContext context) {
    double calcularPorcentajeLlenado(ReprestamoResponsesLocalDb respuesta) {
      var valores = [
        respuesta.database,
        respuesta.cedula,
        respuesta.monto,
        respuesta.objMonedaId,
        respuesta.objPropositoId,
        respuesta.objFrecuenciaId,
        respuesta.cuota,
        respuesta.objActividadId,
        respuesta.objActividadId1,
        respuesta.objActividadId2,
        respuesta.objSectorId,
        respuesta.beneficiarioSeguro,
        respuesta.cedulaBeneficiarioSeguro,
        respuesta.objParentescoBeneficiarioSeguroId,
        respuesta.objProductoId,
        respuesta.observacion,
        respuesta.ubicacionLongitud,
        respuesta.ubicacionLatitud,
        respuesta.sucursal,
        respuesta.ubicacion,
        respuesta.esPeps,
        respuesta.nombreDeEntidadPeps,
        respuesta.paisPeps,
        respuesta.periodoPeps,
        respuesta.cargoOficialPeps,
        respuesta.tieneFamiliarPeps,
        respuesta.nombreFamiliarPeps2,
        respuesta.parentescoFamiliarPeps2,
        respuesta.cargoFamiliarPeps2,
        respuesta.nombreEntidadPeps2,
        respuesta.periodoPeps2,
        respuesta.paisPeps2,
        respuesta.objRubroActividad,
        respuesta.objActividadPredominante,
        respuesta.objTipoDocumentoId,
        respuesta.objRubroActividad2,
        respuesta.objRubroActividad3,
        respuesta.objRubroActividadPredominante,
        respuesta.tipoPersona,
        respuesta.objTipoPersonaId,
        respuesta.telefonoBeneficiario,
        respuesta.celularReprestamo,
        respuesta.esFamiliarEmpleado,
        respuesta.nombreFamiliar,
        respuesta.cedulaFamiliar,
        respuesta.plazoSolicitud,
        respuesta.fechaPrimerPagoSolicitud,
      ];

      int camposLlenos = valores
          .where((valor) => valor != null && valor.toString().trim().isNotEmpty)
          .length;
      int totalCampos = valores.length;

      return (camposLlenos / totalCampos) * 100;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: AdvanceCardState(
        conError: solicitud.errorMsg?.isNotEmpty ?? false,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ReprestamoOfflineView(
                solicitudReprestamoOffline: solicitud,
              ),
            ),
          );
        },
        title: solicitud.nombreCompletoCliente ?? 'N/A',
        cedula: solicitud.cedula ?? 'N/A',
        dateToStart: solicitud.createdAt?.toLocal().selectorFormat(),
        dateToEnd: solicitud.createdAt
            ?.toUtc()
            .toLocal()
            .add(const Duration(days: 30))
            .formatDateToTimePeriod(),
        percentage:
            (solicitud.isDone) ? 100 : calcularPorcentajeLlenado(solicitud),
      ),
    );
  }
}

class SolicitudesAsalariadoPendientesWidget extends StatelessWidget {
  final AsalariadoResponsesLocalDb solicitud;
  const SolicitudesAsalariadoPendientesWidget({
    super.key,
    required this.solicitud,
  });

  @override
  Widget build(BuildContext context) {
    double calcularPorcentajeLlenado(AsalariadoResponsesLocalDb respuesta) {
      var valores = [
        respuesta.nombre1,
        respuesta.nombre2,
        respuesta.apellido1,
        respuesta.apellido2,
        respuesta.cedula,
        respuesta.objPaisEmisorCedula,
        respuesta.fechaEmisionCedula,
        respuesta.fechaVencimientoCedula,
        respuesta.fechaNacimiento,
        respuesta.telefono,
        respuesta.celular,
        respuesta.direccionCasa,
        respuesta.barrioCasa,
        respuesta.objMunicipioCasaId,
        respuesta.objDepartamentoCasaId,
        respuesta.objPaisCasaId,
        respuesta.profesion,
        respuesta.ocupacion,
        respuesta.nacionalidad,
        respuesta.objCondicionCasaId,
        respuesta.anosResidirCasa,
        respuesta.email,
        respuesta.monto,
        respuesta.objMonedaId,
        respuesta.objPropositoId,
        respuesta.objFrecuenciaId,
        respuesta.cuota,
        respuesta.objSectorId,
        respuesta.personasACargo,
        respuesta.objEstadoCivilId,
        respuesta.nombreConyugue,
        respuesta.trabajaConyugue,
        respuesta.trabajoConyugue,
        respuesta.direccionTrabajoConyugue,
        respuesta.telefonoTrabajoConyugue,
        respuesta.beneficiarioSeguro,
        respuesta.cedulaBeneficiarioSeguro,
        respuesta.objParentescoBeneficiarioSeguroId,
        respuesta.objEstadoSolicitudId,
        respuesta.objOficialCreditoId,
        respuesta.objProductoId,
        respuesta.observacion,
        respuesta.sucursal,
        respuesta.ubicacionLongitud,
        respuesta.ubicacionLatitud,
        respuesta.ubicacionGradosLongitud,
        respuesta.ubicacionGradosLatitud,
        respuesta.objEscolaridadId,
        respuesta.cantidadHijos,
        respuesta.nombrePublico,
        respuesta.objSexoId,
        respuesta.objPaisNacimientoId,
        respuesta.nacionalidadConyugue,
        respuesta.ubicacion,
        respuesta.espeps,
        respuesta.nombreDeEntidadPeps,
        respuesta.paisPeps,
        respuesta.periodoPeps,
        respuesta.cargoOficialPeps,
        respuesta.tieneFamiliarPeps,
        respuesta.nombreFamiliarPeps2,
        respuesta.parentescoFamiliarPeps2,
        respuesta.cargoFamiliarPeps2,
        respuesta.nombreEntidadPeps2,
        respuesta.periodoPeps2,
        respuesta.paisPeps2,
        respuesta.objRubroActividad,
        respuesta.objActividadPredominante,
        respuesta.esFamiliarEmpleado,
        respuesta.nombreFamiliar,
        respuesta.cedulaFamiliar,
        respuesta.objTipoDocumentoId,
        respuesta.objRubroActividad2,
        respuesta.objRubroActividad3,
        respuesta.objRubroActividadPredominante,
        respuesta.tipoPersona,
        respuesta.objTipoPersonaId,
        respuesta.telefonoBeneficiario,
        respuesta.codigoRed,
        respuesta.plazoSolicitud,
        respuesta.fechaPrimerPagoSolicitud,
        respuesta.nombreTrabajo,
        respuesta.direccionTrabajo,
        respuesta.barrioTrabajo,
        respuesta.objActividadEconomicaId,
        respuesta.objActividadEconomicaId1,
        respuesta.objActividadEconomicaId2,
        respuesta.cargo,
        respuesta.direccionFamiliarCercano,
        respuesta.duenoVivienda,
        respuesta.fechaVenceAvaluoAsalariado,
        respuesta.fuenteOtrosIngresos,
        respuesta.fuenteOtrosIngresosConyugue,
        respuesta.lugarTrabajoAnterior,
        respuesta.nombreFamiliarCercano,
        respuesta.objParentescoFamiliarCercanoId,
        respuesta.otrosIngresosConyugue,
        respuesta.otrosIngresosCordoba,
        respuesta.pagoAlquiler,
        respuesta.profesionConyugue,
        respuesta.salarioNetoCordoba,
        respuesta.sueldoMesConyugue,
        respuesta.telefonoFamiliarCercano,
        respuesta.telefonoTrabajo,
        respuesta.tiempoLaborar,
        respuesta.tiempoLaborarConyugue,
        respuesta.totalIngresoMes,
        respuesta.totalIngresoMesConyugue,
      ];

      int camposLlenos = valores
          .where((valor) => valor != null && valor.toString().trim().isNotEmpty)
          .length;
      int totalCampos = valores.length;

      return (camposLlenos / totalCampos) * 100;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: AdvanceCardState(
        conError: solicitud.errorMsg?.isNotEmpty ?? false,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AsalariadoOfflineView(
                asalariadoResponsesLocalDb: solicitud,
              ),
            ),
          );
        },
        title:
            '${solicitud.nombre1} ${solicitud.nombre2} ${solicitud.apellido1}'
                .capitalizeAll,
        cedula: solicitud.cedula ?? 'N/A',
        dateToStart: solicitud.createdAt?.toLocal().selectorFormat(),
        dateToEnd: solicitud.createdAt
            ?.toUtc()
            .toLocal()
            .add(const Duration(days: 30))
            .formatDateToTimePeriod(),
        percentage:
            (solicitud.isDone) ? 100 : calcularPorcentajeLlenado(solicitud),
      ),
    );
  }
}

class SolicitudesEnviadasAsalariadoWidget extends StatelessWidget {
  final AsalariadoResponsesLocalDb solicitud;
  const SolicitudesEnviadasAsalariadoWidget({
    super.key,
    required this.solicitud,
  });

  @override
  Widget build(BuildContext context) {
    double calcularPorcentajeLlenado(AsalariadoResponsesLocalDb respuesta) {
      var valores = [
        respuesta.nombre1,
        respuesta.nombre2,
        respuesta.apellido1,
        respuesta.apellido2,
        respuesta.cedula,
        respuesta.objPaisEmisorCedula,
        respuesta.fechaEmisionCedula,
        respuesta.fechaVencimientoCedula,
        respuesta.fechaNacimiento,
        respuesta.telefono,
        respuesta.celular,
        respuesta.direccionCasa,
        respuesta.barrioCasa,
        respuesta.objMunicipioCasaId,
        respuesta.objDepartamentoCasaId,
        respuesta.objPaisCasaId,
        respuesta.profesion,
        respuesta.ocupacion,
        respuesta.nacionalidad,
        respuesta.objCondicionCasaId,
        respuesta.anosResidirCasa,
        respuesta.email,
        respuesta.monto,
        respuesta.objMonedaId,
        respuesta.objPropositoId,
        respuesta.objFrecuenciaId,
        respuesta.cuota,
        respuesta.objSectorId,
        respuesta.personasACargo,
        respuesta.objEstadoCivilId,
        respuesta.nombreConyugue,
        respuesta.trabajaConyugue,
        respuesta.trabajoConyugue,
        respuesta.direccionTrabajoConyugue,
        respuesta.telefonoTrabajoConyugue,
        respuesta.beneficiarioSeguro,
        respuesta.cedulaBeneficiarioSeguro,
        respuesta.objParentescoBeneficiarioSeguroId,
        respuesta.objEstadoSolicitudId,
        respuesta.objOficialCreditoId,
        respuesta.objProductoId,
        respuesta.observacion,
        respuesta.sucursal,
        respuesta.ubicacionLongitud,
        respuesta.ubicacionLatitud,
        respuesta.ubicacionGradosLongitud,
        respuesta.ubicacionGradosLatitud,
        respuesta.objEscolaridadId,
        respuesta.cantidadHijos,
        respuesta.nombrePublico,
        respuesta.objSexoId,
        respuesta.objPaisNacimientoId,
        respuesta.nacionalidadConyugue,
        respuesta.ubicacion,
        respuesta.espeps,
        respuesta.nombreDeEntidadPeps,
        respuesta.paisPeps,
        respuesta.periodoPeps,
        respuesta.cargoOficialPeps,
        respuesta.tieneFamiliarPeps,
        respuesta.nombreFamiliarPeps2,
        respuesta.parentescoFamiliarPeps2,
        respuesta.cargoFamiliarPeps2,
        respuesta.nombreEntidadPeps2,
        respuesta.periodoPeps2,
        respuesta.paisPeps2,
        respuesta.objRubroActividad,
        respuesta.objActividadPredominante,
        respuesta.esFamiliarEmpleado,
        respuesta.nombreFamiliar,
        respuesta.cedulaFamiliar,
        respuesta.objTipoDocumentoId,
        respuesta.objRubroActividad2,
        respuesta.objRubroActividad3,
        respuesta.objRubroActividadPredominante,
        respuesta.tipoPersona,
        respuesta.objTipoPersonaId,
        respuesta.telefonoBeneficiario,
        respuesta.codigoRed,
        respuesta.plazoSolicitud,
        respuesta.fechaPrimerPagoSolicitud,
        respuesta.nombreTrabajo,
        respuesta.direccionTrabajo,
        respuesta.barrioTrabajo,
        respuesta.objActividadEconomicaId,
        respuesta.objActividadEconomicaId1,
        respuesta.objActividadEconomicaId2,
        respuesta.cargo,
        respuesta.direccionFamiliarCercano,
        respuesta.duenoVivienda,
        respuesta.fechaVenceAvaluoAsalariado,
        respuesta.fuenteOtrosIngresos,
        respuesta.fuenteOtrosIngresosConyugue,
        respuesta.lugarTrabajoAnterior,
        respuesta.nombreFamiliarCercano,
        respuesta.objParentescoFamiliarCercanoId,
        respuesta.otrosIngresosConyugue,
        respuesta.otrosIngresosCordoba,
        respuesta.pagoAlquiler,
        respuesta.profesionConyugue,
        respuesta.salarioNetoCordoba,
        respuesta.sueldoMesConyugue,
        respuesta.telefonoFamiliarCercano,
        respuesta.telefonoTrabajo,
        respuesta.tiempoLaborar,
        respuesta.tiempoLaborarConyugue,
        respuesta.totalIngresoMes,
        respuesta.totalIngresoMesConyugue,
      ];

      int camposLlenos = valores
          .where((valor) => valor != null && valor.toString().trim().isNotEmpty)
          .length;
      int totalCampos = valores.length;

      return (camposLlenos / totalCampos) * 100;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: AdvanceCardState(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AsalariadoOfflineView(
                asalariadoResponsesLocalDb: solicitud,
              ),
            ),
          );
        },
        title:
            '${solicitud.nombre1} ${solicitud.nombre2} ${solicitud.apellido1}'
                .capitalizeAll,
        cedula: solicitud.cedula ?? 'N/A',
        dateToStart: solicitud.createdAt?.toLocal().selectorFormat(),
        dateToEnd: solicitud.createdAt
            ?.toUtc()
            .toLocal()
            .add(const Duration(days: 30))
            .formatDateToTimePeriod(),
        percentage:
            (solicitud.isDone) ? 100 : calcularPorcentajeLlenado(solicitud),
      ),
    );
  }
}

/// Tarjeta de una solicitud guardada en el teléfono (listas de solicitudes
/// pendientes, HN y NI), con el estilo del rediseño 2026. Misma información y
/// mismo toque que antes: toda la tarjeta abre la solicitud.
class AdvanceCardState extends StatelessWidget {
  final VoidCallback onPressed;
  final String title;
  final String cedula;
  final String? dateToStart;
  final String? dateToEnd;
  final double percentage;

  /// La solicitud quedó con un error al sincronizar: la tarjeta se pinta en
  /// rojo suave (antes era el fondo rojo de `backgroundColor`).
  final bool conError;
  const AdvanceCardState({
    required this.title,
    required this.cedula,
    required this.dateToStart,
    required this.dateToEnd,
    required this.percentage,
    required this.onPressed,
    this.conError = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final titulo = title.trim();
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          color: conError ? RedesignColors.redTint : RedesignColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: conError
                ? RedesignColors.red.withOpacity(.35)
                : RedesignColors.border,
          ),
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (titulo.isNotEmpty) ...[
                        Text(
                          titulo,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: RedesignColors.ink,
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      _DatoTarjeta(etiqueta: 'Cédula: ', valor: cedula),
                      const SizedBox(height: 4),
                      _DatoTarjeta(
                        etiqueta: 'Fecha de creación: ',
                        valor: dateToStart ?? '--/--/----',
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: RedesignColors.amberTint,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text.rich(
                          TextSpan(
                            text:
                                'Esta solicitud será eliminada automáticamente: ',
                            children: [
                              TextSpan(
                                text: dateToEnd ?? '--/--/----',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.4,
                            color: RedesignColors.amber,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 76,
                  child: Column(
                    children: [
                      const Text(
                        'Porcentaje',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: RedesignColors.green,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Char(percent: percentage),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DatoTarjeta extends StatelessWidget {
  final String etiqueta;
  final String valor;
  const _DatoTarjeta({required this.etiqueta, required this.valor});

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: etiqueta,
        children: [
          TextSpan(
            text: valor,
            style: const TextStyle(
              color: RedesignColors.ink,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
      style: const TextStyle(fontSize: 13, color: RedesignColors.inkMuted),
    );
  }
}

class Char extends StatelessWidget {
  final double percent;
  final Color? color;
  const Char({
    required this.percent,
    this.color,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox.square(
          dimension: 64,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: percent),
            duration: const Duration(milliseconds: 1200),
            builder: (context, value, _) => CircularProgressIndicator(
              value: (value / 100),
              backgroundColor: color ?? RedesignColors.greenTint,
              color: RedesignColors.green,
              strokeWidth: 8,
              strokeCap: StrokeCap.round,
            ),
          ),
        ),
        Text(
          '${percent.toStringAsFixed(0)}%',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: RedesignColors.ink,
          ),
        ),
      ],
    );
  }
}
