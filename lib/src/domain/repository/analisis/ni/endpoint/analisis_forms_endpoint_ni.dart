import 'package:core_financiero_app/src/api/endpoint.dart';
import 'package:core_financiero_app/src/config/local_storage/local_storage.dart';
import 'package:core_financiero_app/src/datasource/analisis/hn/analisis_asalariado_hn.dart';
import 'package:core_financiero_app/src/datasource/analisis/hn/analisis_menor_mil.dart';
import 'package:core_financiero_app/src/datasource/analisis/hn/analisis_nueva_mayor_a_mil_hn.dart';
import 'package:core_financiero_app/src/datasource/analisis/hn/analisis_represtamo_hn.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_ni_request.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/fiadores/analisis_fiador_ni.dart';

/// Campos que el backend de Nicaragua ya no acepta en los análisis.
///
/// Los modelos son los de Honduras (compartidos), así que se quitan aquí, al
/// armar el body, para no tocar lo que envía Honduras.
const _camposEliminadosNi = <String>{
  'Salud',
  'PermisoOperacionNumero',
  'PermisoOperacionNombreInstitucion',
  'PermisoOperacionFechaEmision',
  'PermisoOperacionFechaVencimiento',
  'NombreReferencia3',
  'CedulaReferencia3',
  'DireccionReferencia3',
  'TelefonoReferencia3',
  'LugarTrabajoReferencia3',
  'AniosConocerReferido3',
  'ParentescoReferenciaCodigo3',
  'FechaVerificacion3',
  'ResultadoVerificacion3',
  'objEmpleadoVerificaReferenciaID3',
};

Map<String, dynamic> _sinCamposEliminados(Map<String, dynamic> body) =>
    Map.of(body)..removeWhere((key, _) => _camposEliminadosNi.contains(key));

class CreateAnalisisNuevaMayorMilNiEndpoint extends Endpoint {
  final AnalisisNuevaMayorMilHn analisisSolicitudNuevaMenor;
  CreateAnalisisNuevaMayorMilNiEndpoint({
    required this.analisisSolicitudNuevaMenor,
  });
  @override
  Method get method => Method.post;

  @override
  String get path => '/cartera/analisis/nueva-menor/mayor-mil';
  @override
  Map<String, String> get headers => {
        'Authorization': 'Bearer ${LocalStorage().jwt}',
      };
  @override
  Map<String, dynamic> get body =>
      _sinCamposEliminados(analisisSolicitudNuevaMenor.toJson());
}

class CreateAnalisisAsalariadoNiEndpoint extends Endpoint {
  final AnalisisAsalariadoHn analisisSolicitudAsalariado;
  CreateAnalisisAsalariadoNiEndpoint({
    required this.analisisSolicitudAsalariado,
  });
  @override
  Method get method => Method.post;

  @override
  String get path => '/cartera/analisis/asalariado';
  @override
  Map<String, String> get headers => {
        'Authorization': 'Bearer ${LocalStorage().jwt}',
      };
  @override
  Map<String, dynamic> get body =>
      _sinCamposEliminados(analisisSolicitudAsalariado.toJson());
}

class CreateAnalisisReprestamoNiEndpoint extends Endpoint {
  final AnalisisReprestamoHn analisisSolicitudReprestamo;
  CreateAnalisisReprestamoNiEndpoint({
    required this.analisisSolicitudReprestamo,
  });
  @override
  Method get method => Method.post;

  @override
  String get path => '/cartera/analisis/represtamo/mayor-mil';
  @override
  Map<String, String> get headers => {
        'Authorization': 'Bearer ${LocalStorage().jwt}',
      };
  @override
  Map<String, dynamic> get body =>
      _sinCamposEliminados(analisisSolicitudReprestamo.toJson());
}

class CrearAnalisisMenorMilNuevaNiEndpoint extends Endpoint {
  final AnalisisMenorMilHN analisisSolicitudMenorMil;

  CrearAnalisisMenorMilNuevaNiEndpoint({
    required this.analisisSolicitudMenorMil,
  });
  @override
  Method get method => Method.post;

  @override
  String get path => '/cartera/analisis/nueva-menor/menor-mil';
  @override
  Map<String, String> get headers => {
        'Authorization': 'Bearer ${LocalStorage().jwt}',
      };
  @override
  Map<String, dynamic> get body => {
        ..._sinCamposEliminados(analisisSolicitudMenorMil.toJson()),
        'database': LocalStorage().database,
      };
}

class CrearAnalisisMenorMilReprestamoNiEndpoint extends Endpoint {
  final AnalisisMenorMilHN analisisSolicitudMenorMil;

  CrearAnalisisMenorMilReprestamoNiEndpoint({
    required this.analisisSolicitudMenorMil,
  });
  @override
  Method get method => Method.post;

  @override
  String get path => '/cartera/analisis/represtamo/menor-mil';
  @override
  Map<String, String> get headers => {
        'Authorization': 'Bearer ${LocalStorage().jwt}',
      };
  @override
  Map<String, dynamic> get body =>
      _sinCamposEliminados(analisisSolicitudMenorMil.toJson());
}

class CreateAnalisisFiadorEndpointNi extends Endpoint {
  final AnalisisFiadorNi analisisFiadorNi;

  CreateAnalisisFiadorEndpointNi({
    required this.analisisFiadorNi,
  });
  @override
  Method get method => Method.post;

  @override
  String get path => '/cartera/analisis-fiador/create';
  @override
  Map<String, String> get headers => {
        'Authorization': 'Bearer ${LocalStorage().jwt}',
      };
  @override
  Map<String, dynamic> get body => analisisFiadorNi.toJson();
}

/// Lee el análisis guardado para prellenar el formulario de actualizar.
///
/// Misma ruta que usa Honduras, pero con clase propia para no tocar HN.
/// [tipoSolicitud] es `NUEVAMENOR`, `REPRESTAMO` o `ASALARIADO` (el backend
/// convierte `ASALARIADO` a `ASAL`). El backend decide menor o mayor a mil por
/// el monto actual de la solicitud.
class GetAnalisisDataNiEndpoint extends Endpoint {
  final int numeroSolicitud;
  final String tipoSolicitud;

  GetAnalisisDataNiEndpoint({
    required this.numeroSolicitud,
    required this.tipoSolicitud,
  });

  @override
  Method get method => Method.get;

  @override
  String get path => '/cartera/solicitudes/general/analisis/data-by-number';

  @override
  Map<String, String> get headers => {
        'Authorization': 'Bearer ${LocalStorage().jwt}',
      };

  @override
  Map<String, dynamic> get queryParameters => {
        'database': LocalStorage().database,
        'NumeroSolicitud': numeroSolicitud.toString(),
        'TipoSolicitud': tipoSolicitud,
      };
}

/// Base de los `PATCH` de actualización de análisis NI. No envía
/// `UsuarioModificacion`/`MaquinaModificacion` (los inyecta el backend) y quita
/// los campos que NI ya no acepta, igual que en los `POST`.
abstract class _ActualizarAnalisisNiEndpoint extends Endpoint {
  Map<String, dynamic> get cuerpo;

  @override
  Method get method => Method.patch;

  @override
  Map<String, String> get headers => {
        'Authorization': 'Bearer ${LocalStorage().jwt}',
      };

  @override
  Map<String, dynamic> get body => _sinCamposEliminados(cuerpo);
}

class ActualizarAnalisisMenorMilNuevaNiEndpoint
    extends _ActualizarAnalisisNiEndpoint {
  final ActualizarAnalisisMenorMilNiRequest request;

  ActualizarAnalisisMenorMilNuevaNiEndpoint({required this.request})
      : assert(!request.esReprestamo);

  @override
  String get path => '/cartera/analisis/nueva-menor/menor-mil';

  @override
  Map<String, dynamic> get cuerpo => request.toJson();
}

class ActualizarAnalisisMenorMilReprestamoNiEndpoint
    extends _ActualizarAnalisisNiEndpoint {
  final ActualizarAnalisisMenorMilNiRequest request;

  ActualizarAnalisisMenorMilReprestamoNiEndpoint({required this.request})
      : assert(request.esReprestamo);

  @override
  String get path => '/cartera/analisis/represtamo/menor-mil';

  @override
  Map<String, dynamic> get cuerpo => request.toJson();
}

class ActualizarAnalisisNuevaMayorMilNiEndpoint
    extends _ActualizarAnalisisNiEndpoint {
  final ActualizarAnalisisNuevaMayorMilNiRequest request;

  ActualizarAnalisisNuevaMayorMilNiEndpoint({required this.request});

  @override
  String get path => '/cartera/analisis/nueva-menor/mayor-mil';

  @override
  Map<String, dynamic> get cuerpo => request.toJson();
}

class ActualizarAnalisisReprestamoNiEndpoint
    extends _ActualizarAnalisisNiEndpoint {
  final ActualizarAnalisisReprestamoMayorMilNiRequest request;

  ActualizarAnalisisReprestamoNiEndpoint({required this.request});

  @override
  String get path => '/cartera/analisis/represtamo/mayor-mil';

  @override
  Map<String, dynamic> get cuerpo => request.toJson();
}

class ActualizarAnalisisAsalariadoNiEndpoint
    extends _ActualizarAnalisisNiEndpoint {
  final ActualizarAnalisisAsalariadoNiRequest request;

  ActualizarAnalisisAsalariadoNiEndpoint({required this.request});

  @override
  String get path => '/cartera/analisis/asalariado';

  @override
  Map<String, dynamic> get cuerpo => request.toJson();
}
