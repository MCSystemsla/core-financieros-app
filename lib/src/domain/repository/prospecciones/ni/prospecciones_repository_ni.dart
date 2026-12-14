import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/api/api_repository.dart';
import 'package:core_financiero_app/src/config/helpers/error_handler/http_error_handler.dart';
import 'package:core_financiero_app/src/datasource/prospecciones/ni/prospecciones_response.dart';
import 'package:core_financiero_app/src/domain/exceptions/app_exception.dart';
import 'package:core_financiero_app/src/domain/repository/prospecciones/ni/endpoint/prospecciones_endpoint_ni.dart';
import 'package:logger/logger.dart';

abstract class ProspeccionesRepositoryNi {
  Future<ProspeccionesResponse> getProspecciones({required int page});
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
}
