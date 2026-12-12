import 'package:core_financiero_app/src/api/endpoint.dart';
import 'package:core_financiero_app/src/config/local_storage/local_storage.dart';

/// `GET /prospecciones` (Nicaragua). Sin `database`: la base viaja en el JWT.
class GetProspeccionesNiEndpoint extends Endpoint {
  static const int pageSize = 25;

  /// No se sabe qué controla `direccion`; se manda fijo como en el curl.
  static const String direccion = 'primera';

  final int page;

  GetProspeccionesNiEndpoint({required this.page});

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
