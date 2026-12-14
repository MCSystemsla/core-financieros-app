/// Body de `POST /prospecciones` (Nicaragua, SPEC 13).
///
/// Los obligatorios se mandan siempre. `Telefono`, `Direccion`, `Barrio` y
/// `Observacion` se omiten si quedan vacíos después de `trim()`.
class CrearProspectoRequest {
  final String nombre;
  final String cedula;
  final String celular;
  final String telefono;
  final String direccion;
  final String barrio;
  final String municipioCodigo;

  /// `LocalStorage().database`, como en el curl del backend.
  final String sucursal;
  final String estadoCodigo;
  final String origen;
  final String observacion;

  const CrearProspectoRequest({
    required this.nombre,
    required this.cedula,
    required this.celular,
    this.telefono = '',
    this.direccion = '',
    this.barrio = '',
    required this.municipioCodigo,
    required this.sucursal,
    required this.estadoCodigo,
    required this.origen,
    this.observacion = '',
  });

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'Nombre': nombre.trim(),
      // Sin guiones y en mayúsculas: 14 caracteres terminados en letra.
      'Cedula': cedula.trim().toUpperCase(),
      'Celular': celular.trim(),
      'MunicipioCodigo': municipioCodigo.trim(),
      'Sucursal': sucursal.trim(),
      'EstadoCodigo': estadoCodigo.trim(),
      'Origen': origen.trim(),
    };

    void opcional(String llave, String valor) {
      final limpio = valor.trim();
      if (limpio.isNotEmpty) json[llave] = limpio;
    }

    opcional('Telefono', telefono);
    opcional('Direccion', direccion);
    opcional('Barrio', barrio);
    opcional('Observacion', observacion);

    return json;
  }
}
