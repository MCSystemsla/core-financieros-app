import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/api/api_repository.dart';
import 'package:core_financiero_app/src/api/endpoint.dart';
import 'package:core_financiero_app/src/config/helpers/error_handler/http_error_handler.dart';
import 'package:core_financiero_app/src/datasource/analisis/hn/analisis_asalariado_hn.dart';
import 'package:core_financiero_app/src/datasource/analisis/hn/analisis_menor_mil.dart';
import 'package:core_financiero_app/src/datasource/analisis/hn/analisis_nueva_mayor_a_mil_hn.dart';
import 'package:core_financiero_app/src/datasource/analisis/hn/analisis_represtamo_hn.dart';
import 'package:core_financiero_app/src/datasource/analisis/hn/fiadores/crear_fiadores_response_hn.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_ni_request.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/fiadores/analisis_fiador_ni.dart';
import 'package:core_financiero_app/src/domain/exceptions/app_exception.dart';
import 'package:core_financiero_app/src/domain/repository/analisis/ni/endpoint/analisis_forms_endpoint_ni.dart';
import 'package:core_financiero_app/src/presentation/screens/cartera/analisis_solicitudes/analisis_solicitudes_interceptor_type.dart';
import 'package:logger/logger.dart';

/// Repositorio de los formularios de análisis de Nicaragua.
///
/// Espeja a `AnalisisRepositoryHn` pero vive aparte para que un cambio de
/// Nicaragua no toque Honduras.
abstract class AnalisisFormsRepositoryNi {
  Future<void> createAnalisisNuevaMayorMil({
    required AnalisisNuevaMayorMilHn analisisSolicitudNuevaMenor,
  });
  Future<void> createAnalisisAsalariado({
    required AnalisisAsalariadoHn analisisSolicitudAsalariado,
  });
  Future<void> createAnalisisReprestamo({
    required AnalisisReprestamoHn analisisSolicitudReprestamo,
  });
  Future<void> createAnalisisNuevaMenorMil({
    required AnalisisMenorMilHN analisis,
  });
  Future<void> createAnalisisReprestamoMenorMil({
    required AnalisisMenorMilHN analisis,
  });
  Future<void> createAnalisisMenorMilByTipoSolicitud({
    required AnalisisMenorMilHN analisis,
    required AnalisisSolicitudesInterceptorType tipoSolicitud,
  });
  Future<CrearFiadorResponseHn> createAnalisisFiador({
    required AnalisisFiadorNi analisisFiadorNi,
  });

  /// `data` del análisis guardado (`GET .../analisis/data-by-number`). Su forma
  /// depende del tipo y del monto actual de la solicitud: usar
  /// `detectarFormaAnalisisNi` antes de leerla con el modelo de cada tipo.
  /// [tipoSolicitud] es `NUEVAMENOR`, `REPRESTAMO` o `ASALARIADO`.
  Future<Map<String, dynamic>> getAnalisisData({
    required int numeroSolicitud,
    required String tipoSolicitud,
  });
  Future<void> actualizarAnalisisNuevaMenorMil({
    required ActualizarAnalisisMenorMilNiRequest request,
  });
  Future<void> actualizarAnalisisReprestamoMenorMil({
    required ActualizarAnalisisMenorMilNiRequest request,
  });
  Future<void> actualizarAnalisisNuevaMayorMil({
    required ActualizarAnalisisNuevaMayorMilNiRequest request,
  });
  Future<void> actualizarAnalisisReprestamoMayorMil({
    required ActualizarAnalisisReprestamoMayorMilNiRequest request,
  });
  Future<void> actualizarAnalisisAsalariado({
    required ActualizarAnalisisAsalariadoNiRequest request,
  });
}

class AnalisisFormsRepositoryNiImpl extends AnalisisFormsRepositoryNi {
  final _logger = Logger();
  final _api = global<APIRepository>();

  @override
  Future<void> createAnalisisNuevaMayorMil({
    required AnalisisNuevaMayorMilHn analisisSolicitudNuevaMenor,
  }) async {
    final endpoint = CreateAnalisisNuevaMayorMilNiEndpoint(
      analisisSolicitudNuevaMenor: analisisSolicitudNuevaMenor,
    );
    await _post(endpoint);
  }

  @override
  Future<void> createAnalisisAsalariado({
    required AnalisisAsalariadoHn analisisSolicitudAsalariado,
  }) async {
    final endpoint = CreateAnalisisAsalariadoNiEndpoint(
      analisisSolicitudAsalariado: analisisSolicitudAsalariado,
    );
    await _post(endpoint);
  }

  @override
  Future<void> createAnalisisReprestamo({
    required AnalisisReprestamoHn analisisSolicitudReprestamo,
  }) async {
    final endpoint = CreateAnalisisReprestamoNiEndpoint(
      analisisSolicitudReprestamo: analisisSolicitudReprestamo,
    );
    await _post(endpoint);
  }

  @override
  Future<void> createAnalisisNuevaMenorMil({
    required AnalisisMenorMilHN analisis,
  }) async {
    final endpoint = CrearAnalisisMenorMilNuevaNiEndpoint(
      analisisSolicitudMenorMil: analisis,
    );
    await _post(endpoint);
  }

  @override
  Future<void> createAnalisisReprestamoMenorMil({
    required AnalisisMenorMilHN analisis,
  }) async {
    final endpoint = CrearAnalisisMenorMilReprestamoNiEndpoint(
      analisisSolicitudMenorMil: analisis,
    );
    await _post(endpoint);
  }

  @override
  Future<void> createAnalisisMenorMilByTipoSolicitud({
    required AnalisisMenorMilHN analisis,
    required AnalisisSolicitudesInterceptorType tipoSolicitud,
  }) async {
    return switch (tipoSolicitud) {
      AnalisisSolicitudesInterceptorType.nueva => createAnalisisNuevaMenorMil(
          analisis: analisis,
        ),
      AnalisisSolicitudesInterceptorType.represtamo =>
        createAnalisisReprestamoMenorMil(
          analisis: analisis,
        ),
      _ => throw Exception('Tipo Solicitud no reconocido: $tipoSolicitud'),
    };
  }

  @override
  Future<CrearFiadorResponseHn> createAnalisisFiador({
    required AnalisisFiadorNi analisisFiadorNi,
  }) async {
    final endpoint = CreateAnalisisFiadorEndpointNi(
      analisisFiadorNi: analisisFiadorNi,
    );
    try {
      final resp = await _api.request(endpoint: endpoint);
      if (resp['statusCode'] != 201) {
        _logger.i(endpoint.body);
        // El status distingue un error de red (noConnection / timeOutError)
        // de uno de backend, para ofrecer guardar el fiador en el teléfono.
        final (errorMsg, status) = getErrorMessage(
          resp,
          errorMsg: 'el fiador no se envió.',
        );
        throw AppException(optionalMsg: errorMsg.toString(), status: status);
      }
      return CrearFiadorResponseHn.fromJson(resp);
    } catch (e) {
      _logger.e(e);
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> getAnalisisData({
    required int numeroSolicitud,
    required String tipoSolicitud,
  }) async {
    final endpoint = GetAnalisisDataNiEndpoint(
      numeroSolicitud: numeroSolicitud,
      tipoSolicitud: tipoSolicitud,
    );
    try {
      final resp = await _api.request(endpoint: endpoint);
      if (resp['statusCode'] != 200) {
        _logger.i(endpoint.queryParameters);
        final (errorMsg, status) = getErrorMessage(
          resp,
          errorMsg: 'No se pudo cargar el análisis guardado.',
        );
        throw AppException(optionalMsg: errorMsg.toString(), status: status);
      }
      final data = resp['data'];
      if (data is! Map) {
        throw AppException(
          optionalMsg: 'El análisis de la solicitud $numeroSolicitud no tiene '
              'datos guardados.',
        );
      }
      return Map<String, dynamic>.from(data);
    } catch (e) {
      _logger.e(e);
      rethrow;
    }
  }

  @override
  Future<void> actualizarAnalisisNuevaMenorMil({
    required ActualizarAnalisisMenorMilNiRequest request,
  }) =>
      _patch(ActualizarAnalisisMenorMilNuevaNiEndpoint(request: request));

  @override
  Future<void> actualizarAnalisisReprestamoMenorMil({
    required ActualizarAnalisisMenorMilNiRequest request,
  }) =>
      _patch(ActualizarAnalisisMenorMilReprestamoNiEndpoint(request: request));

  @override
  Future<void> actualizarAnalisisNuevaMayorMil({
    required ActualizarAnalisisNuevaMayorMilNiRequest request,
  }) =>
      _patch(ActualizarAnalisisNuevaMayorMilNiEndpoint(request: request));

  @override
  Future<void> actualizarAnalisisReprestamoMayorMil({
    required ActualizarAnalisisReprestamoMayorMilNiRequest request,
  }) =>
      _patch(ActualizarAnalisisReprestamoNiEndpoint(request: request));

  @override
  Future<void> actualizarAnalisisAsalariado({
    required ActualizarAnalisisAsalariadoNiRequest request,
  }) =>
      _patch(ActualizarAnalisisAsalariadoNiEndpoint(request: request));

  /// Los `PATCH` de NestJS responden `200`; se acepta también `201` por si el
  /// backend cambia el código. Cualquier otra respuesta lanza [AppException]
  /// con el mensaje del backend.
  Future<void> _patch(Endpoint endpoint) async {
    try {
      final resp = await _api.request(endpoint: endpoint);
      final statusCode = resp['statusCode'];
      if (statusCode != 200 && statusCode != 201) {
        _logger.i(endpoint.body);
        final (errorMsg, status) = getErrorMessage(
          resp,
          errorMsg: 'El análisis no se actualizó.',
        );
        throw AppException(optionalMsg: errorMsg.toString(), status: status);
      }
    } catch (e) {
      _logger.e(e);
      rethrow;
    }
  }

  Future<void> _post(Endpoint endpoint) async {
    try {
      final resp = await _api.request(endpoint: endpoint);
      if (resp['statusCode'] != 201) {
        _logger.i(endpoint.body);
        final (errorMsg, _) = getErrorMessage(resp);
        throw AppException(optionalMsg: errorMsg.toString());
      }
    } catch (e) {
      _logger.e(e);
      rethrow;
    }
  }
}
