import 'dart:developer';

import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/api/api_repository.dart';
import 'package:core_financiero_app/src/config/helpers/error_handler/http_error_handler.dart';
import 'package:core_financiero_app/src/datasource/comite/comite__approved_grupal_schema.dart';
import 'package:core_financiero_app/src/datasource/comite/comite_aprobacion.dart';
import 'package:core_financiero_app/src/datasource/comite/comite_aproved_response.dart';
import 'package:core_financiero_app/src/datasource/comite/comite_calculo_datos_response.dart';
import 'package:core_financiero_app/src/datasource/comite/comite_create_configuration_grupal.dart';
import 'package:core_financiero_app/src/datasource/comite/comite_create_service_schema.dart';
import 'package:core_financiero_app/src/datasource/comite/comite_credito_cancelar_request.dart';
import 'package:core_financiero_app/src/datasource/comite/comite_creditos_pendientes_response.dart';
import 'package:core_financiero_app/src/datasource/comite/comite_fuentes_financiamiento_response.dart';
import 'package:core_financiero_app/src/datasource/comite/comite_get_configuration_data.dart';
import 'package:core_financiero_app/src/datasource/comite/comite_rechazar_acta.dart';
import 'package:core_financiero_app/src/datasource/comite/comite_servicios_response.dart';
import 'package:core_financiero_app/src/datasource/comite/comite_servicios_response_data.dart';
import 'package:core_financiero_app/src/datasource/comite/comite_solicitud_response.dart';
import 'package:core_financiero_app/src/datasource/comite/comite_solicitudes_grupales_on_comite_response.dart';
import 'package:core_financiero_app/src/datasource/comite/comite_solicitudes_on_comite_response.dart';
import 'package:core_financiero_app/src/datasource/comite/comite_tipos_credito_response.dart';
import 'package:core_financiero_app/src/domain/exceptions/app_exception.dart';
import 'package:core_financiero_app/src/domain/repository/comite/hn/endpoint/comite_endpoint_hn.dart';
import 'package:core_financiero_app/src/utils/extensions/order_type/order_type.dart';
import 'package:logger/logger.dart';

abstract class ComiteRepositoryHN {
  Future<ComiteSolicitudResponse> obtenerDataSolicitud({
    required int numeroSolicitud,
    required String tipoSolicitud,
  });
  Future<ComiteServicesResponse> obtenerServicios({
    required int comiteID,
    required int plazoCredito,
    required double montoCredito,
    required double capitalAdeudado,
    required int primaSegurosDanios,
    required int numeroSolicitud,
    required String tipoSolicitud,
  });
  Future<ComiteServiciosResponse> crearServicios({
    required ComiteCreateServiceSchema data,
  });
  Future<ComiteApprovedResponse> crearAprobacion({
    required ComiteAprobacion data,
  });
  Future<SolicitudesOnComiteResponse> obtenerSolicitudesEnComite({
    int? numeroSolicitud,
    String? documentoCliente,
    String? nombrePromotor,
    int? numeroActa,
    required OrderType orderType,
  });
  Future<ComiteSolicitudesGrupalesOnComiteResponse>
      obtenerSolicitudesGrupalesEnComite({
    int? numeroSolicitud,
    String? documentoCliente,
    String? nombrePromotor,
    int? numeroActa,
    required OrderType orderType,
    required int grupoId,
  });
  Future<ComiteTiposCreditoResponse> obtenerTiposCredito();
  Future<ComiteFuentesFinanciamientoResponse> obtenerFuentesFinanciamientos();
  Future<ComiteCalculoDatosResponse> obtenerCalculoDatos({
    required int actaID,
    required String productoCodigo,
    required num monto,
    required int plazoMeses,
    required String monedaCodigo,
    required DateTime fechaPrimerPago,
    required bool esRestructuracion,
    required bool esMantieneTasa,
    required String creditoCancelacion,
    required String creditoCancelacion2,
    required String formaPagoCodigo,
    required double comisionSegurosFinanciado,
    required String tipoCobroSaldoDeudorCodigo,
    required String paisCodigo,
  });
  Future<void> crearConfigurationGrupal({
    required ComiteCreateConfigurationGrupal data,
  });
  Future<ComiteGetConfigurationData> obtenerConfigurationGrupal({
    required int cicloGrupoId,
  });
  Future<ComiteApprovedResponse> aprobarActasGrupal({
    required ComiteApprovedGrupalSchema data,
  });
  Future<String> rechazarActa({
    required ComiteRechazarActa data,
  });
  Future<ComiteCreditosPendientesResponse> obtenerCreditosPendientes({
    required String cedula,
  });

  /// Lanza [AppException] si el status no es 200 o `ok` no es `true`.
  Future<void> upsertCreditosCancelar({
    required List<CreditoCancelarRequest> data,
  });
}

class ComiteRepositoryHNImpl implements ComiteRepositoryHN {
  final _logger = Logger();
  final _api = global<APIRepository>();
  @override
  Future<ComiteSolicitudResponse> obtenerDataSolicitud({
    required int numeroSolicitud,
    required String tipoSolicitud,
  }) async {
    final endpoint = ComiteObtenerDataSolicitudEndpointHN(
      numeroSolicitud: numeroSolicitud,
      tipoSolicitud: tipoSolicitud,
    );
    try {
      final resp = await _api.request(endpoint: endpoint);

      if (resp['statusCode'] != 200) {
        _logger.i(endpoint.body);
        final (errorMsg, errorCode) = getErrorMessage(resp);
        throw AppException(optionalMsg: errorMsg.toString());
      }
      log('Respuesta: $resp');
      final data = ComiteSolicitudResponse.fromJson(resp);
      return data;
    } catch (e) {
      _logger.e(e);
      rethrow;
    }
  }

  @override
  Future<ComiteServicesResponse> obtenerServicios({
    required int comiteID,
    required int plazoCredito,
    required double montoCredito,
    required double capitalAdeudado,
    required int primaSegurosDanios,
    required int numeroSolicitud,
    required String tipoSolicitud,
  }) async {
    final endpoint = ComiteServiciosHNEndpoint(
      comiteID: comiteID,
      plazoCredito: plazoCredito,
      montoCredito: montoCredito,
      capitalAdeudado: capitalAdeudado,
      primaSegurosDanios: primaSegurosDanios,
      numeroSolicitud: numeroSolicitud,
      tipoSolicitud: tipoSolicitud,
    );
    try {
      final resp = await _api.request(endpoint: endpoint);
      if (resp['statusCode'] != 200) {
        _logger.i(endpoint.body);
        final (errorMsg, errorCode) = getErrorMessage(resp);
        throw AppException(optionalMsg: errorMsg.toString());
      }
      final data = ComiteServicesResponse.fromJson(resp);
      return data;
    } catch (e) {
      _logger.e(e);
      rethrow;
    }
  }

  @override
  Future<ComiteServiciosResponse> crearServicios({
    required ComiteCreateServiceSchema data,
  }) async {
    final endpoint = ComiteCrearServiciosHNEndpoint(data: data);
    try {
      final resp = await _api.request(endpoint: endpoint);
      if (resp['statusCode'] != 201) {
        _logger.i(endpoint.body);
        final (errorMsg, errorCode) = getErrorMessage(resp);
        throw AppException(optionalMsg: errorMsg.toString());
      }
      final data = ComiteServiciosResponse.fromJson(resp);
      return data;
    } catch (e) {
      _logger.e(e);
      rethrow;
    }
  }

  @override
  Future<ComiteApprovedResponse> crearAprobacion(
      {required ComiteAprobacion data}) async {
    final endpoint = ComiteCrearAprobacionEndpoint(data: data);
    try {
      final resp = await _api.request(endpoint: endpoint);
      if (resp['statusCode'] != 200) {
        _logger.i(endpoint.body);
        final (errorMsg, errorCode) = getErrorMessage(resp);
        throw AppException(optionalMsg: errorMsg.toString());
      }
      final data = ComiteApprovedResponse.fromJson(resp);
      return data;
    } catch (e) {
      _logger.e(e);
      rethrow;
    }
  }

  @override
  Future<SolicitudesOnComiteResponse> obtenerSolicitudesEnComite({
    int? numeroSolicitud,
    String? documentoCliente,
    String? nombrePromotor,
    int? numeroActa,
    required OrderType orderType,
  }) async {
    final endpoint = GetSolicitudesOnComiteEndpoint(
      documentoCliente: documentoCliente,
      numeroSolicitud: numeroSolicitud,
      nombrePromotor: nombrePromotor,
      numeroActa: numeroActa,
      orderType: orderType,
    );
    try {
      final resp = await _api.request(endpoint: endpoint);
      if (resp['statusCode'] != 200) {
        _logger.i(endpoint.body);
        final (errorMsg, errorCode) = getErrorMessage(resp);
        throw AppException(optionalMsg: errorMsg.toString());
      }
      final data = SolicitudesOnComiteResponse.fromJson(resp);
      return data;
    } catch (e) {
      _logger.e(e);
      rethrow;
    }
  }

  @override
  Future<ComiteCalculoDatosResponse> obtenerCalculoDatos({
    required int actaID,
    required String productoCodigo,
    required num monto,
    required int plazoMeses,
    required String monedaCodigo,
    required DateTime fechaPrimerPago,
    required bool esRestructuracion,
    required bool esMantieneTasa,
    required String creditoCancelacion,
    required String creditoCancelacion2,
    required String formaPagoCodigo,
    required double comisionSegurosFinanciado,
    required String tipoCobroSaldoDeudorCodigo,
    required String paisCodigo,
  }) async {
    final endpoint = GetCalculosDatosEndpoint(
      actaID: actaID,
      productoCodigo: productoCodigo,
      monto: monto,
      plazoMeses: plazoMeses,
      monedaCodigo: monedaCodigo,
      fechaPrimerPago: fechaPrimerPago,
      esRestructuracion: esRestructuracion,
      esMantieneTasa: esMantieneTasa,
      creditoCancelacion: creditoCancelacion,
      creditoCancelacion2: creditoCancelacion2,
      formaPagoCodigo: formaPagoCodigo,
      comisionSegurosFinanciado: comisionSegurosFinanciado,
      tipoCobroSaldoDeudorCodigo: tipoCobroSaldoDeudorCodigo,
      paisCodigo: paisCodigo,
    );
    try {
      final resp = await _api.request(endpoint: endpoint);
      if (resp['statusCode'] != 200) {
        _logger.i(endpoint.body);
        _logger.i(endpoint.queryParameters);

        final (errorMsg, errorCode) = getErrorMessage(resp);
        throw AppException(optionalMsg: errorMsg.toString());
      }
      _logger.i(resp);
      final data = ComiteCalculoDatosResponse.fromJson(resp);
      return data;
    } catch (e) {
      _logger.e(e);
      rethrow;
    }
  }

  @override
  Future<ComiteTiposCreditoResponse> obtenerTiposCredito() async {
    final endpoint = ObtenerTiposCreditosHNEndpoint();
    try {
      final resp = await _api.request(endpoint: endpoint);
      if (resp['statusCode'] != 200) {
        _logger.i(endpoint.body);
        final (errorMsg, errorCode) = getErrorMessage(resp);
        throw AppException(optionalMsg: errorMsg.toString());
      }
      final data = ComiteTiposCreditoResponse.fromJson(resp);
      return data;
    } catch (e) {
      _logger.e(e);
      rethrow;
    }
  }

  @override
  Future<ComiteFuentesFinanciamientoResponse>
      obtenerFuentesFinanciamientos() async {
    final endpoint = ObtenerFuentesFinanciamientosHNEndpoint();
    try {
      final resp = await _api.request(endpoint: endpoint);
      if (resp['statusCode'] != 200) {
        _logger.i(endpoint.body);
        final (errorMsg, errorCode) = getErrorMessage(resp);
        throw AppException(optionalMsg: errorMsg.toString());
      }
      final data = ComiteFuentesFinanciamientoResponse.fromJson(resp);
      return data;
    } catch (e) {
      _logger.e(e);
      rethrow;
    }
  }

  @override
  Future<ComiteSolicitudesGrupalesOnComiteResponse>
      obtenerSolicitudesGrupalesEnComite({
    int? numeroSolicitud,
    String? documentoCliente,
    String? nombrePromotor,
    int? numeroActa,
    required OrderType orderType,
    required int grupoId,
  }) async {
    final endpoint = GetSolicitudesGrupalesOnComiteEndpoint(
      documentoCliente: documentoCliente,
      numeroSolicitud: numeroSolicitud,
      nombrePromotor: nombrePromotor,
      numeroActa: numeroActa,
      orderType: orderType,
      grupoId: grupoId,
    );
    try {
      final resp = await _api.request(endpoint: endpoint);
      if (resp['statusCode'] != 200) {
        _logger.i(endpoint.body);
        final (errorMsg, errorCode) = getErrorMessage(resp);
        throw AppException(optionalMsg: errorMsg.toString());
      }
      final data = ComiteSolicitudesGrupalesOnComiteResponse.fromJson(resp);
      return data;
    } catch (e) {
      _logger.e(e);
      rethrow;
    }
  }

  @override
  Future<void> crearConfigurationGrupal({
    required ComiteCreateConfigurationGrupal data,
  }) async {
    final endpoint = CreateConfigurationGrupalHNEndpoint(data: data);
    try {
      final resp = await _api.request(endpoint: endpoint);
      if (resp['statusCode'] != 201) {
        _logger.i(endpoint.body);
        final (errorMsg, errorCode) = getErrorMessage(resp);
        throw AppException(optionalMsg: errorMsg.toString());
      }
    } catch (e) {
      _logger.e(e);
      rethrow;
    }
  }

  @override
  Future<ComiteGetConfigurationData> obtenerConfigurationGrupal({
    required int cicloGrupoId,
  }) async {
    final endpoint = GetConfigurationGrupalHNEndpoint(
      cicloGrupoId: cicloGrupoId,
    );
    try {
      final resp = await _api.request(endpoint: endpoint);
      if (resp['statusCode'] != 200) {
        _logger.i(endpoint.queryParameters);
        final (errorMsg, errorCode) = getErrorMessage(resp);
        throw AppException(optionalMsg: errorMsg.toString());
      }
      if (resp['data'] == null) {
        return ComiteGetConfigurationData(
          data: SharedConfigurationGrupalData(dataAreLoaded: false),
        );
      }
      final data = ComiteGetConfigurationData.fromJson(resp);
      return data;
    } catch (e) {
      _logger.e(e);
      rethrow;
    }
  }

  @override
  Future<ComiteApprovedResponse> aprobarActasGrupal({
    required ComiteApprovedGrupalSchema data,
  }) async {
    final endpoint = ApproveActasComiteGrupaHnEndpoint(data: data);
    try {
      final resp = await _api.request(endpoint: endpoint);
      if (resp['statusCode'] != 200) {
        _logger.i(endpoint.body);
        final (errorMsg, errorCode) = getErrorMessage(resp);
        throw AppException(optionalMsg: errorMsg.toString());
      }
      _logger.i(endpoint.body);
      return ComiteApprovedResponse.fromJson(resp);
    } catch (e) {
      _logger.e(e);
      rethrow;
    }
  }

  @override
  Future<String> rechazarActa({
    required ComiteRechazarActa data,
  }) async {
    final endpoint = RechazarActaComiteHnEndpoint(data: data);
    try {
      final resp = await _api.request(endpoint: endpoint);
      if (resp['statusCode'] != 200) {
        _logger.i(endpoint.body);
        final (errorMsg, errorCode) = getErrorMessage(resp);
        throw AppException(optionalMsg: errorMsg.toString());
      }
      return resp['message'];
    } catch (e) {
      _logger.e(e);
      rethrow;
    }
  }

  @override
  Future<ComiteCreditosPendientesResponse> obtenerCreditosPendientes({
    required String cedula,
  }) async {
    final endpoint = ObtenerCreditosPendientesHnEndpoint(cedula: cedula);
    try {
      final resp = await _api.request(endpoint: endpoint);
      if (resp['statusCode'] != 200) {
        final (errorMsg, _) = getErrorMessage(resp);
        throw AppException(optionalMsg: errorMsg.toString());
      }
      return ComiteCreditosPendientesResponse.fromJson(resp);
    } catch (e) {
      _logger.e(e);
      rethrow;
    }
  }

  @override
  Future<void> upsertCreditosCancelar({
    required List<CreditoCancelarRequest> data,
  }) async {
    final endpoint = UpsertCreditoCancelarHnEndpoint(data: data);
    try {
      final resp = await _api.request(endpoint: endpoint);
      // El backend responde 201 al crear/actualizar; se acepta también 200.
      final statusOk = resp['statusCode'] == 200 || resp['statusCode'] == 201;
      if (!statusOk || resp['ok'] != true) {
        _logger.i(endpoint.bodyList);
        final (errorMsg, _) = getErrorMessage(resp);
        throw AppException(optionalMsg: errorMsg.toString());
      }
    } catch (e) {
      _logger.e(e);
      rethrow;
    }
  }
}
