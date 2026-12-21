import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/api/api_repository.dart';
import 'package:core_financiero_app/src/config/helpers/error_handler/http_error_handler.dart';
import 'package:core_financiero_app/src/datasource/prospecciones/ni/crear_prospecto_request.dart';
import 'package:core_financiero_app/src/datasource/prospecciones/ni/prospecciones_catalogos.dart';
import 'package:core_financiero_app/src/datasource/prospecciones/ni/prospecciones_response.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/catalogo/catalogo_valor.dart';
import 'package:core_financiero_app/src/domain/exceptions/app_exception.dart';
import 'package:core_financiero_app/src/domain/repository/prospecciones/ni/endpoint/prospecciones_endpoint_ni.dart';
import 'package:logger/logger.dart';

abstract class ProspeccionesRepositoryNi {
  Future<ProspeccionesResponse> getProspecciones({required int page});
  Future<ProspeccionesCatalogos> getCatalogos();

  /// Temporal: `ESTADOPROSPECCION` desde el server de prospecciones
  /// (ver `GetEstadosProspeccionNiEndpoint`).
  Future<CatalogoValor> getEstadosProspeccion();

  /// Devuelve el `data.id` del prospecto creado (`''` si no viene).
  Future<String> crearProspecto(CrearProspectoRequest request);
}

class ProspeccionesRepositoryNiImpl implements ProspeccionesRepositoryNi {
  final _api = global<APIRepository>();
  final _logger = Logger();

  @override
  Future<ProspeccionesResponse> getProspecciones({required int page}) async {
    final endpoint = GetProspeccionesNiEndpoint(page: page);
    try {
      final resp = await _api.request(endpoint: endpoint);
      if (resp['statusCode'] != 200) {
        _logger.e(resp);
        final (errorMsg, _) = getErrorMessage(
          resp,
          errorMsg:
              'Tienes problemas de conexión. Revisa tu conexión a internet.',
        );
        throw AppException(optionalMsg: errorMsg);
      }
      return ProspeccionesResponse.fromJson(resp);
    } catch (e) {
      _logger.e(e);
      rethrow;
    }
  }

  @override
  Future<ProspeccionesCatalogos> getCatalogos() async {
    final endpoint = GetProspeccionesCatalogosNiEndpoint();
    try {
      final resp = await _api.request(endpoint: endpoint);
      if (resp['statusCode'] != 200) {
        _logger.e(resp);
        final (errorMsg, _) = getErrorMessage(
          resp,
          errorMsg:
              'Tienes problemas de conexión. Revisa tu conexión a internet.',
        );
        throw AppException(optionalMsg: errorMsg);
      }
      return ProspeccionesCatalogos.fromJson(resp);
    } catch (e) {
      _logger.e(e);
      rethrow;
    }
  }

  @override
  Future<CatalogoValor> getEstadosProspeccion() async {
    final endpoint = GetEstadosProspeccionNiEndpoint();
    try {
      final resp = await _api.request(endpoint: endpoint);
      if (resp['statusCode'] != 200) {
        _logger.e(resp);
        final (errorMsg, _) = getErrorMessage(
          resp,
          errorMsg:
              'Tienes problemas de conexión. Revisa tu conexión a internet.',
        );
        throw AppException(optionalMsg: errorMsg);
      }
      return CatalogoValor.fromJson(resp);
    } catch (e) {
      _logger.e(e);
      rethrow;
    }
  }

  @override
  Future<String> crearProspecto(CrearProspectoRequest request) async {
    final endpoint = CreateProspectoNiEndpoint(request: request);
    try {
      final resp = await _api.request(endpoint: endpoint);
      // El backend no confirmó el status de éxito: se aceptan 200 y 201.
      final status = resp['statusCode'];
      if (status != 200 && status != 201) {
        _logger.e(resp);
        final (errorMsg, _) = getErrorMessage(
          resp,
          errorMsg:
              'Tienes problemas de conexión. Revisa tu conexión a internet.',
        );
        throw AppException(optionalMsg: errorMsg);
      }
      final data = resp['data'];
      return data is Map ? data['id']?.toString() ?? '' : '';
    } catch (e) {
      _logger.e(e);
      rethrow;
    }
  }
}
