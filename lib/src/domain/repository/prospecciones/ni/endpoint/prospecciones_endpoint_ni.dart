import 'package:core_financiero_app/src/api/endpoint.dart';
import 'package:core_financiero_app/src/config/local_storage/local_storage.dart';
import 'package:core_financiero_app/src/datasource/prospecciones/ni/crear_prospecto_request.dart';

/// `GET /prospecciones` (Nicaragua). Sin `database`: la base viaja en el JWT.
class GetProspeccionesNiEndpoint extends Endpoint {
  static const int pageSize = 25;

  /// No se sabe qué controla `direccion`; se manda fijo como en el curl.
  static const String direccion = 'primera';

  /// Temporal: prospecciones vive en otro server mientras no esté en el
  /// `apiUrl` de los api-key. Quitar cuando backend lo publique ahí.
  static const String prospeccionesApiUrl = 'ni-core-financiero.mcsystem.net';

  final int page;

  GetProspeccionesNiEndpoint({required this.page}) {
    setApiUrl = prospeccionesApiUrl;
  }

  @override
  Method get method => Method.get;

  @override
  String get path => '/prospecciones';

  @override
  Map<String, String> get headers => {
        'Authorization': 'Bearer ${LocalStorage().jwt}',
      };

  @override
  Map<String, dynamic> get queryParameters => {
        'page': page.toString(),
        'pageSize': pageSize.toString(),
        'direccion': direccion,
      };
}

/// `POST /prospecciones` (Nicaragua, SPEC 13). Sin `database`: la base viaja
/// en el JWT. Mismo server temporal que el listado.
class CreateProspectoNiEndpoint extends Endpoint {
  final CrearProspectoRequest request;

  CreateProspectoNiEndpoint({required this.request}) {
    setApiUrl = GetProspeccionesNiEndpoint.prospeccionesApiUrl;
  }

  @override
  Method get method => Method.post;

  @override
  String get path => '/prospecciones';

  @override
  Map<String, String> get headers => {
        'Authorization': 'Bearer ${LocalStorage().jwt}',
      };

  @override
  Map<String, dynamic> get body => request.toJson();
}

/// `GET /prospecciones/catalogos` (Nicaragua, SPEC 13): trae los orígenes.
/// Mismo server temporal que el listado.
class GetProspeccionesCatalogosNiEndpoint extends Endpoint {
  GetProspeccionesCatalogosNiEndpoint() {
    setApiUrl = GetProspeccionesNiEndpoint.prospeccionesApiUrl;
  }

  @override
  Method get method => Method.get;

  @override
  String get path => '/prospecciones/catalogos';

  @override
  Map<String, String> get headers => {
        'Authorization': 'Bearer ${LocalStorage().jwt}',
      };
}

/// Temporal: `ESTADOPROSPECCION` todavía no está migrado en el catálogo
/// general del `apiUrl` normal, así que se pide al mismo endpoint de catálogo
/// (`/catalogo/obtener-catalogo-activos`) pero en el server temporal de
/// prospecciones. Cuando backend lo migre, volver a
/// `SolicitudesCreditoRepository.getCatalogoByCodigo` y borrar esta clase.
class GetEstadosProspeccionNiEndpoint extends Endpoint {
  static const String codigo = 'ESTADOPROSPECCION';

  GetEstadosProspeccionNiEndpoint() {
    setApiUrl = GetProspeccionesNiEndpoint.prospeccionesApiUrl;
  }

  @override
  Method get method => Method.get;

  @override
  String get path => '/catalogo/obtener-catalogo-activos';

  @override
  Map<String, String> get headers => {
        'Authorization': 'Bearer ${LocalStorage().jwt}',
      };

  @override
  Map<String, dynamic> get queryParameters => {
        'database': 'MC_CM',
        'codigo': codigo,
      };
}
