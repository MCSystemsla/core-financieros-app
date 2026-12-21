// ignore_for_file: public_member_api_docs, sort_constructors_first
part of 'user_by_document_cubit.dart';

enum UserByDocumentStatus { notStarted, inProgress, done, error, isNewUser }

class UserByDocumentState extends Equatable {
  final UserByDocumentStatus status;
  final String errorMsg;
  final String cedula;
  final String primerNombre;
  final String segundoNombre;
  final String primerApellido;
  final String segundoApellido;
  final String fechaNacimiento;
  final String sexo;
  final String pais;
  final String departamento;
  final String municipio;
  final String aldea;
  final String direccion;
  final String fechaEmision;
  final String fechaExpira;
  final String tipoDocumento;
  final bool esRecurrente;

  /// Datos de ahorros del autocompletado V2. `null` si la cédula no vino de
  /// ahorros.
  final AhorroClienteHn? ahorro;
  const UserByDocumentState({
    this.errorMsg = '',
    this.status = UserByDocumentStatus.notStarted,
    this.cedula = '',
    this.primerNombre = '',
    this.segundoNombre = '',
    this.primerApellido = '',
    this.segundoApellido = '',
    this.fechaNacimiento = '',
    this.sexo = '',
    this.pais = '',
    this.departamento = '',
    this.municipio = '',
    this.aldea = '',
    this.direccion = '',
    this.fechaEmision = '',
    this.fechaExpira = '',
    this.tipoDocumento = '',
    this.esRecurrente = false,
    this.ahorro,
  });

  @override
  List<Object?> get props => [
        status,
        errorMsg,
        cedula,
        primerNombre,
        segundoNombre,
        primerApellido,
        segundoApellido,
        fechaNacimiento,
        sexo,
        pais,
        departamento,
        municipio,
        aldea,
        direccion,
        fechaEmision,
        fechaExpira,
        tipoDocumento,
        esRecurrente,
      ];

  UserByDocumentState copyWith({
    UserByDocumentStatus? status,
    String? errorMsg,
    String? cedula,
    String? primerNombre,
    String? segundoNombre,
    String? primerApellido,
    String? segundoApellido,
    String? fechaNacimiento,
    String? sexo,
    String? pais,
    String? departamento,
    String? municipio,
    String? aldea,
    String? direccion,
    String? fechaEmision,
    String? fechaExpira,
    String? tipoDocumento,
    bool? esRecurrente,
    AhorroClienteHn? ahorro,

    /// Deja `ahorro` en `null` (una búsqueda nueva sin ahorros).
    bool limpiarAhorro = false,
  }) {
    return UserByDocumentState(
      status: status ?? this.status,
      errorMsg: errorMsg ?? this.errorMsg,
      cedula: cedula ?? this.cedula,
      primerNombre: primerNombre ?? this.primerNombre,
      segundoNombre: segundoNombre ?? this.segundoNombre,
      primerApellido: primerApellido ?? this.primerApellido,
      segundoApellido: segundoApellido ?? this.segundoApellido,
      fechaNacimiento: fechaNacimiento ?? this.fechaNacimiento,
      sexo: sexo ?? this.sexo,
      pais: pais ?? this.pais,
      departamento: departamento ?? this.departamento,
      municipio: municipio ?? this.municipio,
      aldea: aldea ?? this.aldea,
      direccion: direccion ?? this.direccion,
      fechaEmision: fechaEmision ?? this.fechaEmision,
      fechaExpira: fechaExpira ?? this.fechaExpira,
      tipoDocumento: tipoDocumento ?? this.tipoDocumento,
      esRecurrente: esRecurrente ?? this.esRecurrente,
      ahorro: limpiarAhorro ? null : ahorro ?? this.ahorro,
    );
  }
}

final class UserByDocumentInitial extends UserByDocumentState {}
