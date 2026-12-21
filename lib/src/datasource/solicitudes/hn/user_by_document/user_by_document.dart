import 'dart:convert';

import 'package:core_financiero_app/src/config/helpers/parsers/parse_format.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/hn/user_by_document/ahorro_cliente_hn.dart';

UserByDocumentHn userByDocumentHnFromJson(String str) =>
    UserByDocumentHn.fromJson(json.decode(str));

class UserByDocumentHn {
  final UserDocumentDataHN data;

  UserByDocumentHn({
    required this.data,
  });

  factory UserByDocumentHn.fromJson(Map<String, dynamic> json) =>
      UserByDocumentHn(
        data: UserDocumentDataHN.fromJson(json['data']),
      );
}

class UserDocumentDataHN {
  final String? cedula;
  final String? primerNombre;
  final String? segundoNombre;
  final String? primerApellido;
  final String? segundoApellido;
  final DateTime? fechaNacimiento;
  final String? sexo;
  final String? pais;
  final String? departamento;
  final String? municipio;
  final String? aldea;
  final String? direccion;
  final DateTime? fechaEmision;
  final DateTime? fechaExpira;
  final String? tipoDocumento;
  final bool? esRecurrente;

  /// Datos de ahorros (autocompletado V2). `null` si la cédula no vino de
  /// ahorros.
  final AhorroClienteHn? ahorro;

  UserDocumentDataHN({
    this.cedula,
    this.primerNombre,
    this.segundoNombre,
    this.primerApellido,
    this.segundoApellido,
    this.fechaNacimiento,
    this.sexo,
    this.pais,
    this.departamento,
    this.municipio,
    this.aldea,
    this.direccion,
    this.fechaEmision,
    this.fechaExpira,
    this.tipoDocumento,
    this.esRecurrente,
    this.ahorro,
  });

  factory UserDocumentDataHN.fromJson(Map<String, dynamic> json) =>
      UserDocumentDataHN(
        cedula: json['Cedula'],
        primerNombre: json['PrimerNombre'],
        segundoNombre: json['SegundoNombre'],
        primerApellido: json['PrimerApellido'],
        segundoApellido: json['SegundoApellido'],
        fechaNacimiento: parseDate(json['FechaNacimiento']),
        sexo: json['Sexo'],
        pais: json['Pais'],
        departamento: json['Departamento'],
        municipio: json['Municipio'],
        aldea: json['Aldea']?.toString(),
        direccion: json['Direccion'],
        fechaEmision: parseDate(json['FechaEmision']),
        fechaExpira: parseDate(json['FechaExpira']),
        tipoDocumento: json['TipoDocumento'],
        esRecurrente: parseBool(json['EsRecurrente']),
        ahorro: AhorroClienteHn.tryParse(json['ahorro']),
      );
}
