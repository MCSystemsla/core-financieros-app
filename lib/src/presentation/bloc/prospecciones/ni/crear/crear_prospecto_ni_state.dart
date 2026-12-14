part of 'crear_prospecto_ni_cubit.dart';

class CrearProspectoNiState extends Equatable {
  // Catálogos
  final Status catalogosStatus;
  final String catalogosError;

  /// `GET /prospecciones/catalogos` → `data.origenes`.
  final List<OpcionCatalogoProspeccion> origenes;

  /// Catálogo general `ESTADOPROSPECCION`.
  final List<Catalogo> estados;

  // Campos
  final String nombre;
  final String cedula;
  final String celular;
  final String telefono;

  /// Solo vive en el form (filtra los municipios). No va en el body.
  final String departamentoCodigo;
  final String municipioCodigo;
  final String direccion;
  final String barrio;
  final String origen;
  final String estadoCodigo;
  final String observacion;

  // Envío
  final Status envioStatus;
  final String envioError;

  /// `data.id` del prospecto creado.
  final String idCreado;

  const CrearProspectoNiState({
    this.catalogosStatus = Status.notStarted,
    this.catalogosError = '',
    this.origenes = const [],
    this.estados = const [],
    this.nombre = '',
    this.cedula = '',
    this.celular = '',
    this.telefono = '',
    this.departamentoCodigo = '',
    this.municipioCodigo = '',
    this.direccion = '',
    this.barrio = '',
    this.origen = '',
    this.estadoCodigo = '',
    this.observacion = '',
    this.envioStatus = Status.notStarted,
    this.envioError = '',
    this.idCreado = '',
  });

  /// Algún campo tiene texto o selección: salir pide confirmación.
  bool get tieneDatos => [
        nombre,
        cedula,
        celular,
        telefono,
        departamentoCodigo,
        municipioCodigo,
        direccion,
        barrio,
        origen,
        estadoCodigo,
        observacion,
      ].any((valor) => valor.trim().isNotEmpty);

  CrearProspectoNiState copyWith({
    Status? catalogosStatus,
    String? catalogosError,
    List<OpcionCatalogoProspeccion>? origenes,
    List<Catalogo>? estados,
    String? nombre,
    String? cedula,
    String? celular,
    String? telefono,
    String? departamentoCodigo,
    String? municipioCodigo,
    String? direccion,
    String? barrio,
    String? origen,
    String? estadoCodigo,
    String? observacion,
    Status? envioStatus,
    String? envioError,
    String? idCreado,
  }) {
    return CrearProspectoNiState(
      catalogosStatus: catalogosStatus ?? this.catalogosStatus,
      catalogosError: catalogosError ?? this.catalogosError,
      origenes: origenes ?? this.origenes,
      estados: estados ?? this.estados,
      nombre: nombre ?? this.nombre,
      cedula: cedula ?? this.cedula,
      celular: celular ?? this.celular,
      telefono: telefono ?? this.telefono,
      departamentoCodigo: departamentoCodigo ?? this.departamentoCodigo,
      municipioCodigo: municipioCodigo ?? this.municipioCodigo,
      direccion: direccion ?? this.direccion,
      barrio: barrio ?? this.barrio,
      origen: origen ?? this.origen,
      estadoCodigo: estadoCodigo ?? this.estadoCodigo,
      observacion: observacion ?? this.observacion,
      envioStatus: envioStatus ?? this.envioStatus,
      envioError: envioError ?? this.envioError,
      idCreado: idCreado ?? this.idCreado,
    );
  }

  @override
  List<Object> get props => [
        catalogosStatus,
        catalogosError,
        origenes,
        estados,
        nombre,
        cedula,
        celular,
        telefono,
        departamentoCodigo,
        municipioCodigo,
        direccion,
        barrio,
        origen,
        estadoCodigo,
        observacion,
        envioStatus,
        envioError,
        idCreado,
      ];
}
