import 'package:core_financiero_app/src/api/endpoint.dart';
import 'package:core_financiero_app/src/config/local_storage/local_storage.dart';
import 'package:core_financiero_app/src/datasource/supervisiones/ni/create_supervision_ni_requests.dart';

const _base = '/cartera/supervisiones';

Map<String, String> get _authHeaders => {
      'Authorization': 'Bearer ${LocalStorage().jwt}',
    };

/// `GET obtener-data-solicitud`: al menos uno de [numeroSolicitud] o
/// [cedulaIdentidad]. Si llegan los dos, el backend busca por número.
class GetSupervisionDataNIEndpoint extends Endpoint {
  final int? numeroSolicitud;
  final String? cedulaIdentidad;

  GetSupervisionDataNIEndpoint({this.numeroSolicitud, this.cedulaIdentidad})
      : assert(
          numeroSolicitud != null ||
              (cedulaIdentidad != null && cedulaIdentidad.trim() != ''),
          'Se requiere NumeroSolicitud o CedulaIdentidad',
        );

  @override
  Method get method => Method.get;

  @override
  String get path => '$_base/obtener-data-solicitud';

  @override
  Map<String, String> get headers => _authHeaders;

  @override
  Map<String, dynamic> get queryParameters => {
        'database': LocalStorage().database,
        if (numeroSolicitud != null)
          'NumeroSolicitud': numeroSolicitud.toString(),
        if (cedulaIdentidad != null && cedulaIdentidad!.trim().isNotEmpty)
          'CedulaIdentidad': cedulaIdentidad!.trim(),
      };
}

/// `GET estado`: niveles de supervisión de la solicitud.
class GetSupervisionEstadoNIEndpoint extends Endpoint {
  final int numeroSolicitud;

  /// `NUEVAMENOR`, `ASAL`/`ASALARIADO` o `REPRESTAMO`.
  final String tipoSolicitud;

  GetSupervisionEstadoNIEndpoint({
    required this.numeroSolicitud,
    required this.tipoSolicitud,
  });

  @override
  Method get method => Method.get;

  @override
  String get path => '$_base/estado';

  @override
  Map<String, String> get headers => _authHeaders;

  @override
  Map<String, dynamic> get queryParameters => {
        'database': LocalStorage().database,
        'NumeroSolicitud': numeroSolicitud.toString(),
        'TipoSolicitud': tipoSolicitud,
      };
}

/// `GET obtener-montos-analisis`.
class GetSupervisionMontosNIEndpoint extends Endpoint {
  final int numeroSolicitud;

  GetSupervisionMontosNIEndpoint({required this.numeroSolicitud});

  @override
  Method get method => Method.get;

  @override
  String get path => '$_base/obtener-montos-analisis';

  @override
  Map<String, String> get headers => _authHeaders;

  @override
  Map<String, dynamic> get queryParameters => {
        'database': LocalStorage().database,
        'NumeroSolicitud': numeroSolicitud.toString(),
      };
}

/// `POST create-supervision-coordinador`.
class CreateSupervisionCoordinadorNIEndpoint extends Endpoint {
  final CreateSupervisionCoordinadorNi request;

  CreateSupervisionCoordinadorNIEndpoint({required this.request});

  @override
  Method get method => Method.post;

  @override
  String get path => '$_base/create-supervision-coordinador';

  @override
  Map<String, String> get headers => _authHeaders;

  @override
  Map<String, dynamic> get body => request.toJson();
}

/// `POST create-supervision-regional` (mismo body que coordinador).
class CreateSupervisionRegionalNIEndpoint extends Endpoint {
  final CreateSupervisionCoordinadorNi request;

  CreateSupervisionRegionalNIEndpoint({required this.request});

  @override
  Method get method => Method.post;

  @override
  String get path => '$_base/create-supervision-regional';

  @override
  Map<String, String> get headers => _authHeaders;

  @override
  Map<String, dynamic> get body => request.toJson();
}

/// `POST create-supervision-credito`.
class CreateSupervisionCreditoNIEndpoint extends Endpoint {
  final CreateSupervisionCreditoNi request;

  CreateSupervisionCreditoNIEndpoint({required this.request});

  @override
  Method get method => Method.post;

  @override
  String get path => '$_base/create-supervision-credito';

  @override
  Map<String, String> get headers => _authHeaders;

  @override
  Map<String, dynamic> get body => request.toJson();
}

/// `POST create-supervision-riesgo`.
class CreateSupervisionRiesgoNIEndpoint extends Endpoint {
  final CreateSupervisionRiesgoNi request;

  CreateSupervisionRiesgoNIEndpoint({required this.request});

  @override
  Method get method => Method.post;

  @override
  String get path => '$_base/create-supervision-riesgo';

  @override
  Map<String, String> get headers => _authHeaders;

  @override
  Map<String, dynamic> get body => request.toJson();
}
