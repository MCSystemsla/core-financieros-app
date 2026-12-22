import 'package:core_financiero_app/src/config/local_storage/local_storage.dart';

/// Un elemento del body de `POST /credito/upsert-credito-cancelar`.
///
/// `activo: true` registra el crédito para cancelarlo con el nuevo crédito;
/// `false` quita un registro previo. Los campos de auditoría van vacíos: el
/// backend los completa.
class CreditoCancelarRequest {
  final int numeroSolicitud;
  final String numeroCredito;
  final String sucursalSiglas;
  final String nombreBaseDatos;
  final bool activo;

  const CreditoCancelarRequest({
    required this.numeroSolicitud,
    required this.numeroCredito,
    required this.sucursalSiglas,
    required this.nombreBaseDatos,
    required this.activo,
  });

  Map<String, dynamic> toJson() => {
        'NumeroSolicitud': numeroSolicitud,
        'NumeroCredito': numeroCredito,
        'SucursalSiglas': sucursalSiglas,
        'NombreBaseDatos': nombreBaseDatos,
        'Activo': activo,
        'UsuarioCreacion': '',
        'MaquinaCreacion': '',
        'UsuarioModificacion': '',
        'MaquinaModificacion': '',
        'database': LocalStorage().database,
      };
}
