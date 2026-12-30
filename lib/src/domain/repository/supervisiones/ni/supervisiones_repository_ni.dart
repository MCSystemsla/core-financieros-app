import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/api/api_repository.dart';
import 'package:core_financiero_app/src/api/endpoint.dart';
import 'package:core_financiero_app/src/config/helpers/error_handler/http_error_handler.dart';
import 'package:core_financiero_app/src/datasource/supervisiones/ni/create_supervision_ni_requests.dart';
import 'package:core_financiero_app/src/datasource/supervisiones/ni/supervision_data_ni.dart';
import 'package:core_financiero_app/src/datasource/supervisiones/ni/supervision_estado_ni.dart';
import 'package:core_financiero_app/src/datasource/supervisiones/ni/supervision_montos_ni.dart';
import 'package:core_financiero_app/src/domain/exceptions/app_exception.dart';
import 'package:core_financiero_app/src/domain/repository/supervisiones/ni/endpoint/supervisiones_ni_endpoint.dart';
import 'package:logger/logger.dart';

/// Supervisiones de Nicaragua (`/cartera/supervisiones`). No hay supervisión
/// grupal en NI. Los `POST` devuelven el `message` del backend; un `404`
/// (solicitud inexistente) o `409` (ya existe una supervisión de ese tipo)
/// llegan como [AppException] con el mensaje del backend.
abstract class SupervisionesRepositoryNi {
  Future<SupervisionDataNiResponse> getDataSolicitud({
    int? numeroSolicitud,
    String? cedulaIdentidad,
  });
  Future<SupervisionEstadoNi> getEstado({
    required int numeroSolicitud,
    required String tipoSolicitud,
  });
  Future<SupervisionMontosNi> getMontosAnalisis({required int numeroSolicitud});
  Future<String> createSupervisionCoordinador(
    CreateSupervisionCoordinadorNi request,
  );
  Future<String> createSupervisionRegional(
    CreateSupervisionCoordinadorNi request,
  );
  Future<String> createSupervisionCredito(CreateSupervisionCreditoNi request);
  Future<String> createSupervisionRiesgo(CreateSupervisionRiesgoNi request);
}

class SupervisionesRepositoryNiImpl implements SupervisionesRepositoryNi {
  final _api = global<APIRepository>();
  final _logger = Logger();

  static const _msgConexion =
      'Tienes problemas de conexión. Revisa tu conexión a internet.';

  @override
  Future<SupervisionDataNiResponse> getDataSolicitud({
    int? numeroSolicitud,
    String? cedulaIdentidad,
  }) async {
    final cedula = cedulaIdentidad?.trim() ?? '';
    if (numeroSolicitud == null && cedula.isEmpty) {
      throw AppException(
        optionalMsg: 'Ingresa el número de solicitud o la cédula.',
      );
    }
    final resp = await _get(
      GetSupervisionDataNIEndpoint(
        numeroSolicitud: numeroSolicitud,
        cedulaIdentidad: cedula.isEmpty ? null : cedula,
      ),
    );
    return SupervisionDataNiResponse.fromJson(resp);
  }

  @override
  Future<SupervisionEstadoNi> getEstado({
    required int numeroSolicitud,
    required String tipoSolicitud,
  }) async {
    final resp = await _get(
      GetSupervisionEstadoNIEndpoint(
        numeroSolicitud: numeroSolicitud,
        tipoSolicitud: tipoSolicitud,
      ),
    );
    return SupervisionEstadoNi.fromJson(resp);
  }

  @override
  Future<SupervisionMontosNi> getMontosAnalisis({
    required int numeroSolicitud,
  }) async {
    final resp = await _get(
      GetSupervisionMontosNIEndpoint(numeroSolicitud: numeroSolicitud),
    );
    return SupervisionMontosNi.fromJson(resp);
  }

  @override
  Future<String> createSupervisionCoordinador(
    CreateSupervisionCoordinadorNi request,
  ) =>
      _post(CreateSupervisionCoordinadorNIEndpoint(request: request));

  @override
  Future<String> createSupervisionRegional(
    CreateSupervisionCoordinadorNi request,
  ) =>
      _post(CreateSupervisionRegionalNIEndpoint(request: request));

  @override
  Future<String> createSupervisionCredito(
    CreateSupervisionCreditoNi request,
  ) =>
      _post(CreateSupervisionCreditoNIEndpoint(request: request));

  @override
  Future<String> createSupervisionRiesgo(CreateSupervisionRiesgoNi request) =>
      _post(CreateSupervisionRiesgoNIEndpoint(request: request));

  Future<Map<String, dynamic>> _get(Endpoint endpoint) async {
    try {
      final resp = await _api.request(endpoint: endpoint);
      if (resp['statusCode'] != 200) {
        _logger.e(resp);
        final (errorMsg, status) =
            getErrorMessage(resp, errorMsg: _msgConexion);
        throw AppException(optionalMsg: errorMsg, status: status);
      }
      return resp;
    } catch (e) {
      _logger.e(e);
      rethrow;
    }
  }

  /// Éxito: `201` (o `200`) con `ok: true`. Devuelve el `message` del backend.
  Future<String> _post(Endpoint endpoint) async {
    try {
      final resp = await _api.request(endpoint: endpoint);
      final code = resp['statusCode'];
      if ((code != 201 && code != 200) || resp['ok'] != true) {
        _logger.e({'body': endpoint.body, 'resp': resp});
        final (errorMsg, status) =
            getErrorMessage(resp, errorMsg: _msgConexion);
        throw AppException(optionalMsg: errorMsg, status: status);
      }
      return (resp['message'] ?? '').toString();
    } catch (e) {
      _logger.e(e);
      rethrow;
    }
  }
}
