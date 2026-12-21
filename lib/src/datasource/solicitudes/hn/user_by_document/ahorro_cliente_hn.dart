import 'package:core_financiero_app/src/config/helpers/parsers/parse_format.dart';

/// Objeto `ahorro` del autocompletado V2 HN
/// (`/cartera/solicitudes/general/obtener-auto-completado/V2`).
///
/// Solo viene cuando la cédula se encontró en ahorros. Todo es tolerante:
/// un campo ausente o `null` queda `null`, una lista ausente queda vacía y
/// un objeto vacío (`{}`) queda `null`.
class AhorroClienteHn {
  final AhorroClienteDatosHn? cliente;
  final AhorroPersonaNaturalHn? personaNatural;

  AhorroClienteHn({
    this.cliente,
    this.personaNatural,
  });

  factory AhorroClienteHn.fromJson(Map<String, dynamic> json) {
    final cliente = _map(json['cliente']);
    final personaNatural = _map(json['personaNatural']);
    return AhorroClienteHn(
      cliente: cliente == null ? null : AhorroClienteDatosHn.fromJson(cliente),
      personaNatural: personaNatural == null
          ? null
          : AhorroPersonaNaturalHn.fromJson(personaNatural),
    );
  }

  /// `null` si [value] no es un objeto o es un objeto vacío.
  static AhorroClienteHn? tryParse(dynamic value) {
    final json = _map(value);
    return json == null ? null : AhorroClienteHn.fromJson(json);
  }
}

class AhorroClienteDatosHn {
  final int? id;
  final String? codigo;
  final String? sucursal;
  final String? estatus;
  final String? tipoPersona;
  final String? tipoDocumento;
  final String? documento;
  final DateTime? fechaEmisionDocumento;
  final DateTime? fechaVenceDocumento;
  final String? paisEmisorDocumento;
  final String? rtn;
  final String? tipoCliente;
  final String? tipoPersonaCnbs;
  final String? nivelAproximadoIngresos;
  final String? correoElectronico;
  final bool? cargoPublicoUltimos4Anos;
  final bool? esApnfd;
  final bool? ejerceApnfd;
  final bool? vinculoUsa;
  final String? cedulaUsa;
  final bool? esEmpleado;

  AhorroClienteDatosHn({
    this.id,
    this.codigo,
    this.sucursal,
    this.estatus,
    this.tipoPersona,
    this.tipoDocumento,
    this.documento,
    this.fechaEmisionDocumento,
    this.fechaVenceDocumento,
    this.paisEmisorDocumento,
    this.rtn,
    this.tipoCliente,
    this.tipoPersonaCnbs,
    this.nivelAproximadoIngresos,
    this.correoElectronico,
    this.cargoPublicoUltimos4Anos,
    this.esApnfd,
    this.ejerceApnfd,
    this.vinculoUsa,
    this.cedulaUsa,
    this.esEmpleado,
  });

  factory AhorroClienteDatosHn.fromJson(Map<String, dynamic> json) =>
      AhorroClienteDatosHn(
        id: parseInt(json['id']),
        codigo: _str(json['Codigo']),
        sucursal: _str(json['Sucursal']),
        estatus: _str(json['Estatus']),
        tipoPersona: _str(json['TipoPersona']),
        tipoDocumento: _str(json['TipoDocumento']),
        documento: _str(json['Documento']),
        fechaEmisionDocumento: parseDate(json['FechaEmisionDocumento']),
        fechaVenceDocumento: parseDate(json['FechaVenceDocumento']),
        paisEmisorDocumento: _str(json['PaisEmisorDocumento']),
        rtn: _str(json['RTN']),
        tipoCliente: _str(json['TipoCliente']),
        tipoPersonaCnbs: _str(json['TipoPersonaCNBS']),
        nivelAproximadoIngresos: _str(json['NivelAproximadoIngresos']),
        correoElectronico: _str(json['CorreoElectronico']),
        cargoPublicoUltimos4Anos: parseBool(json['CargoPublicoUltimos4Anos']),
        esApnfd: parseBool(json['EsAPNFD']),
        ejerceApnfd: parseBool(json['EjerceAPNFD']),
        vinculoUsa: parseBool(json['VinculoUSA']),
        cedulaUsa: _str(json['CedulaUSA']),
        esEmpleado: parseBool(json['EsEmpleado']),
      );
}

class AhorroTelefonoHn {
  final int? id;
  final String? numero;

  AhorroTelefonoHn({
    this.id,
    this.numero,
  });

  factory AhorroTelefonoHn.fromJson(Map<String, dynamic> json) =>
      AhorroTelefonoHn(
        id: parseInt(json['ID']),
        numero: _str(json['Numero']),
      );
}

class AhorroPersonaNaturalHn {
  final List<AhorroTelefonoHn> telefono;
  final List<AhorroTelefonoHn> celular;
  final int? id;
  final String? nombre1;
  final String? nombre2;
  final String? apellido1;
  final String? apellido2;
  final String? sexo;
  final DateTime? fechaNacimiento;
  final String? lugarNacimiento;
  final String? paisNacimiento;
  final String? departamentoNacimientoCodigo;
  final String? municipioNacimientoCodigo;
  final String? nacionalidad1;
  final String? nacionalidad2;
  final String? nacionalidad3;
  final String? profesion;
  final String? ocupacion;
  final String? estadoCivil;
  final String? escolaridad;
  final int? cantidadDependientes;
  final int? cantidadHijos;
  final bool? sabeLeerEscribir;
  final bool? tieneTrabajo;
  final bool? tieneNegocio;
  final bool? tieneFamiliarPeps;
  final AhorroConyugeHn? conyugue;
  final AhorroDireccionHn? direccionCasa;
  final AhorroTrabajoHn? personaNaturalTrabajo;
  final AhorroNegocioHn? personaNaturalNegocio;
  final List<AhorroReferenciaPersonalHn> referenciasPersonales;

  AhorroPersonaNaturalHn({
    this.telefono = const [],
    this.celular = const [],
    this.id,
    this.nombre1,
    this.nombre2,
    this.apellido1,
    this.apellido2,
    this.sexo,
    this.fechaNacimiento,
    this.lugarNacimiento,
    this.paisNacimiento,
    this.departamentoNacimientoCodigo,
    this.municipioNacimientoCodigo,
    this.nacionalidad1,
    this.nacionalidad2,
    this.nacionalidad3,
    this.profesion,
    this.ocupacion,
    this.estadoCivil,
    this.escolaridad,
    this.cantidadDependientes,
    this.cantidadHijos,
    this.sabeLeerEscribir,
    this.tieneTrabajo,
    this.tieneNegocio,
    this.tieneFamiliarPeps,
    this.conyugue,
    this.direccionCasa,
    this.personaNaturalTrabajo,
    this.personaNaturalNegocio,
    this.referenciasPersonales = const [],
  });

  /// Primer celular de la lista, o `null` si no hay.
  String? get primerCelular => _primerNumero(celular);

  /// Primer teléfono de la lista, o `null` si no hay.
  String? get primerTelefono => _primerNumero(telefono);

  factory AhorroPersonaNaturalHn.fromJson(Map<String, dynamic> json) {
    final conyugue = _map(json['conyugue']);
    final direccionCasa = _map(json['direccionCasa']);
    final trabajo = _map(json['personaNaturalTrabajo']);
    final negocio = _map(json['personaNaturalNegocio']);
    return AhorroPersonaNaturalHn(
      telefono: _telefonos(json['Telefono']),
      celular: _telefonos(json['Celular']),
      id: parseInt(json['id']),
      nombre1: _str(json['Nombre1']),
      nombre2: _str(json['Nombre2']),
      apellido1: _str(json['Apellido1']),
      apellido2: _str(json['Apellido2']),
      sexo: _str(json['Sexo']),
      fechaNacimiento: parseDate(json['FechaNacimiento']),
      lugarNacimiento: _str(json['LugarNacimiento']),
      paisNacimiento: _str(json['PaisNacimiento']),
      departamentoNacimientoCodigo:
          _str(json['DepartamentoNacimientoCodigo']),
      municipioNacimientoCodigo: _str(json['MunicipioNacimientoCodigo']),
      nacionalidad1: _str(json['Nacionalidad1']),
      nacionalidad2: _str(json['Nacionalidad2']),
      nacionalidad3: _str(json['Nacionalidad3']),
      profesion: _str(json['Profesion']),
      ocupacion: _str(json['Ocupacion']),
      estadoCivil: _str(json['EstadoCivil']),
      escolaridad: _str(json['Escolaridad']),
      cantidadDependientes: parseInt(json['CantidadDependientes']),
      cantidadHijos: parseInt(json['CantidadHijos']),
      sabeLeerEscribir: parseBool(json['SabeLeerEscribir']),
      tieneTrabajo: parseBool(json['TieneTrabajo']),
      tieneNegocio: parseBool(json['TieneNegocio']),
      tieneFamiliarPeps: parseBool(json['TieneFamiliarPeps']),
      conyugue: conyugue == null ? null : AhorroConyugeHn.fromJson(conyugue),
      direccionCasa: direccionCasa == null
          ? null
          : AhorroDireccionHn.fromJson(direccionCasa),
      personaNaturalTrabajo:
          trabajo == null ? null : AhorroTrabajoHn.fromJson(trabajo),
      personaNaturalNegocio:
          negocio == null ? null : AhorroNegocioHn.fromJson(negocio),
      referenciasPersonales: _list(json['personaNaturalReferenciaPersonal'])
          .map(AhorroReferenciaPersonalHn.fromJson)
          .toList(),
    );
  }
}

class AhorroConyugeHn {
  final List<AhorroTelefonoHn> telConyugue;
  final int? id;
  final String? nombre1;
  final String? nombre2;
  final String? apellido1;
  final String? apellido2;
  final String? tipoDocumento;
  final String? documento;
  final String? nacionalidadCodigo;
  final String? lugarTrabajo;
  final String? actividadDescripcion;

  AhorroConyugeHn({
    this.telConyugue = const [],
    this.id,
    this.nombre1,
    this.nombre2,
    this.apellido1,
    this.apellido2,
    this.tipoDocumento,
    this.documento,
    this.nacionalidadCodigo,
    this.lugarTrabajo,
    this.actividadDescripcion,
  });

  factory AhorroConyugeHn.fromJson(Map<String, dynamic> json) =>
      AhorroConyugeHn(
        telConyugue: _telefonos(json['TelConyugue']),
        id: parseInt(json['id']),
        nombre1: _str(json['nombre1']),
        nombre2: _str(json['nombre2']),
        apellido1: _str(json['apellido1']),
        apellido2: _str(json['apellido2']),
        tipoDocumento: _str(json['TipoDocumento']),
        documento: _str(json['documento']),
        nacionalidadCodigo: _str(json['nacionalidadConyugueCodigo']),
        lugarTrabajo: _str(json['lugarTrabajoConyugue']),
        actividadDescripcion: _str(json['ActividadDescripcion']),
      );
}

/// Mismo formato para `direccionCasa`, `direccionNegocio` y
/// `direccionTrabajo`. País, departamento, municipio y aldea son códigos.
class AhorroDireccionHn {
  final String? tipoDireccion;
  final String? tipoPropiedad;
  final String? tipoLocalidad;
  final String? pais;
  final String? departamento;
  final String? municipio;
  final String? aldea;
  final String? barrio;
  final String? caserio;
  final String? direccion;
  final int? anosResidir;
  final double? latitud;
  final double? longitud;

  AhorroDireccionHn({
    this.tipoDireccion,
    this.tipoPropiedad,
    this.tipoLocalidad,
    this.pais,
    this.departamento,
    this.municipio,
    this.aldea,
    this.barrio,
    this.caserio,
    this.direccion,
    this.anosResidir,
    this.latitud,
    this.longitud,
  });

  factory AhorroDireccionHn.fromJson(Map<String, dynamic> json) =>
      AhorroDireccionHn(
        tipoDireccion: _str(json['TipoDireccion']),
        tipoPropiedad: _str(json['TipoPropiedad']),
        tipoLocalidad: _str(json['TipoLocalidad']),
        pais: _str(json['Pais']),
        departamento: _str(json['Departamento']),
        municipio: _str(json['Municipio']),
        aldea: _str(json['Aldea']),
        barrio: _str(json['Barrio']),
        caserio: _str(json['Caserio']),
        direccion: _str(json['DireccionCasa']),
        anosResidir: parseInt(json['AnosResidirCasa']),
        latitud: parseDouble(json['Latitud']),
        longitud: parseDouble(json['Longitud']),
      );

  static AhorroDireccionHn? _tryParse(dynamic value) {
    final json = _map(value);
    return json == null ? null : AhorroDireccionHn.fromJson(json);
  }
}

class AhorroNegocioHn {
  final String? nombreNegocio;
  final String? puesto;
  final double? ingresoNeto;
  final int? aniosEstarNegocio;
  final int? aniosExperiencia;
  final String? actividadEconomica1;
  final String? actividadEconomica2;
  final String? actividadEconomica3;
  final String? actividadEconomicaDescripcion1;
  final String? actividadEconomicaDescripcion2;
  final String? actividadEconomicaDescripcion3;
  final AhorroDireccionHn? direccionNegocio;
  final List<AhorroTelefonoHn> telefonoNegocio;

  AhorroNegocioHn({
    this.nombreNegocio,
    this.puesto,
    this.ingresoNeto,
    this.aniosEstarNegocio,
    this.aniosExperiencia,
    this.actividadEconomica1,
    this.actividadEconomica2,
    this.actividadEconomica3,
    this.actividadEconomicaDescripcion1,
    this.actividadEconomicaDescripcion2,
    this.actividadEconomicaDescripcion3,
    this.direccionNegocio,
    this.telefonoNegocio = const [],
  });

  factory AhorroNegocioHn.fromJson(Map<String, dynamic> json) =>
      AhorroNegocioHn(
        nombreNegocio: _str(json['NombreNegocio']),
        puesto: _str(json['Puesto']),
        ingresoNeto: parseDouble(json['IngresoNeto']),
        aniosEstarNegocio: parseInt(json['AniosEstarNegocio']),
        aniosExperiencia: parseInt(json['AniosExperiencia']),
        actividadEconomica1: _str(json['ActividadEconomica1']),
        actividadEconomica2: _str(json['ActividadEconomica2']),
        actividadEconomica3: _str(json['ActividadEconomica3']),
        actividadEconomicaDescripcion1:
            _str(json['ActividadEconomicaDescripcion1']),
        actividadEconomicaDescripcion2:
            _str(json['ActividadEconomicaDescripcion2']),
        actividadEconomicaDescripcion3:
            _str(json['ActividadEconomicaDescripcion3']),
        direccionNegocio: AhorroDireccionHn._tryParse(json['direccionNegocio']),
        telefonoNegocio: _telefonos(json['TelefonoNegocio']),
      );
}

class AhorroTrabajoHn {
  final String? empresa;
  final String? puesto;
  final double? ingresoNeto;
  final int? aniosEstarTrabajo;
  final String? actividadEconomica1;
  final String? actividadEconomica2;
  final String? actividadEconomica3;
  final String? actividadEconomicaDescripcion1;
  final String? actividadEconomicaDescripcion2;
  final String? actividadEconomicaDescripcion3;
  final AhorroDireccionHn? direccionTrabajo;
  final List<AhorroTelefonoHn> celular;

  AhorroTrabajoHn({
    this.empresa,
    this.puesto,
    this.ingresoNeto,
    this.aniosEstarTrabajo,
    this.actividadEconomica1,
    this.actividadEconomica2,
    this.actividadEconomica3,
    this.actividadEconomicaDescripcion1,
    this.actividadEconomicaDescripcion2,
    this.actividadEconomicaDescripcion3,
    this.direccionTrabajo,
    this.celular = const [],
  });

  factory AhorroTrabajoHn.fromJson(Map<String, dynamic> json) =>
      AhorroTrabajoHn(
        empresa: _str(json['Empresa']),
        puesto: _str(json['Puesto']),
        ingresoNeto: parseDouble(json['IngresoNeto']),
        aniosEstarTrabajo: parseInt(json['AniosEstarTrabajo']),
        actividadEconomica1: _str(json['ActividadEconomica1']),
        actividadEconomica2: _str(json['ActividadEconomica2']),
        actividadEconomica3: _str(json['ActividadEconomica3']),
        actividadEconomicaDescripcion1:
            _str(json['ActividadEconomicaDescripcion1']),
        actividadEconomicaDescripcion2:
            _str(json['ActividadEconomicaDescripcion2']),
        actividadEconomicaDescripcion3:
            _str(json['ActividadEconomicaDescripcion3']),
        direccionTrabajo: AhorroDireccionHn._tryParse(json['direccionTrabajo']),
        celular: _telefonos(json['Celular']),
      );
}

class AhorroReferenciaPersonalHn {
  final String? nombre;
  final String? parentesco;
  final String? celular;
  final String? direccion;

  AhorroReferenciaPersonalHn({
    this.nombre,
    this.parentesco,
    this.celular,
    this.direccion,
  });

  factory AhorroReferenciaPersonalHn.fromJson(Map<String, dynamic> json) =>
      AhorroReferenciaPersonalHn(
        nombre: _str(json['Nombre']),
        parentesco: _str(json['Parentesco']),
        celular: _str(json['Celular']),
        direccion: _str(json['Direccion']),
      );
}

String? _str(dynamic value) => value?.toString();

/// El objeto como mapa, o `null` si no es un mapa o está vacío.
Map<String, dynamic>? _map(dynamic value) {
  if (value is! Map || value.isEmpty) return null;
  return Map<String, dynamic>.from(value);
}

/// Los objetos de una lista, ignorando lo que no sea un mapa.
List<Map<String, dynamic>> _list(dynamic value) {
  if (value is! List) return const [];
  return value
      .whereType<Map>()
      .map((e) => Map<String, dynamic>.from(e))
      .toList();
}

List<AhorroTelefonoHn> _telefonos(dynamic value) =>
    _list(value).map(AhorroTelefonoHn.fromJson).toList();

String? _primerNumero(List<AhorroTelefonoHn> telefonos) =>
    telefonos.isEmpty ? null : telefonos.first.numero;
