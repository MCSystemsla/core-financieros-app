/// Un prospecto de `GET /prospecciones` (Nicaragua).
class Prospecto {
  final String id;
  final DateTime? fecha;
  final String nombre;
  final String cedula;
  final String telefono;
  final String celular;
  final String direccion;
  final String barrio;
  final String municipio;
  final String sucursal;
  final String sucursalNombre;
  final String estadoCodigo;
  final String estado;
  final String origen;
  final String observacion;
  final String direccionCorreo;
  final String usuarioCreacion;
  final DateTime? fechaCreacion;

  const Prospecto({
    required this.id,
    required this.fecha,
    required this.nombre,
    required this.cedula,
    required this.telefono,
    required this.celular,
    required this.direccion,
    required this.barrio,
    required this.municipio,
    required this.sucursal,
    required this.sucursalNombre,
    required this.estadoCodigo,
    required this.estado,
    required this.origen,
    required this.observacion,
    required this.direccionCorreo,
    required this.usuarioCreacion,
    required this.fechaCreacion,
  });

  factory Prospecto.fromJson(Map<String, dynamic> json) => Prospecto(
        id: _texto(json['ID']),
        fecha: _fecha(json['Fecha']),
        nombre: _texto(json['Nombre']).trim(),
        cedula: _texto(json['Cedula']),
        telefono: _texto(json['Telefono']).trim(),
        celular: _texto(json['Celular']).trim(),
        direccion: _texto(json['Direccion']).trim(),
        barrio: _texto(json['Barrio']),
        municipio: _texto(json['Municipio']),
        sucursal: _texto(json['Sucursal']),
        sucursalNombre: _texto(json['SucursalNombre']),
        estadoCodigo: _texto(json['EstadoCodigo']),
        estado: _texto(json['Estado']),
        origen: _texto(json['Origen']),
        observacion: _texto(json['Observacion']),
        direccionCorreo: _texto(json['DireccionCorreo']),
        usuarioCreacion: _texto(json['UsuarioCreacion']),
        fechaCreacion: _fecha(json['FechaCreacion']),
      );

  static String _texto(dynamic value) => value?.toString() ?? '';

  static DateTime? _fecha(dynamic value) =>
      value == null ? null : DateTime.tryParse(value.toString());
}
