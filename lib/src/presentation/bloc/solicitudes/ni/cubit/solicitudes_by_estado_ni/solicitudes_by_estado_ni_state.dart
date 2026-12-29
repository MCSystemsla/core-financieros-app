// ignore_for_file: public_member_api_docs, sort_constructors_first
part of 'solicitudes_by_estado_ni_cubit.dart';

class SolicitudesByEstadoNiState extends Equatable {
  final Status status;
  final String errorMsg;
  final List<SolicitudEstado> solicitudes;
  final EstadoCredito estadoCredito;
  final bool isAsignadaToAsesorCredito;
  final bool hasMore;
  final String numeroSolicitud;
  final String cedulaCliente;
  final String nombreCompleto;
  final bool isNumeroSolicitudFilter;
  final bool isCedulaSolicitudFilter;
  final bool isNombreCompletoFilter;
  final int pagina;
  final bool isLoadingMore;

  /// `true` cuando el último [Status.error] fue por falta de conexión o
  /// timeout (no un rechazo del backend).
  final bool isNetworkError;
  const SolicitudesByEstadoNiState({
    this.status = Status.notStarted,
    this.errorMsg = '',
    this.solicitudes = const [],
    this.estadoCredito = EstadoCredito.registrada,
    this.isAsignadaToAsesorCredito = false,
    this.hasMore = false,
    this.isNumeroSolicitudFilter = false,
    this.isCedulaSolicitudFilter = false,
    this.isNombreCompletoFilter = false,
    this.numeroSolicitud = '',
    this.cedulaCliente = '',
    this.nombreCompleto = '',
    this.pagina = 1,
    this.isLoadingMore = false,
    this.isNetworkError = false,
  });

  @override
  List<Object> get props => [
        status,
        errorMsg,
        solicitudes,
        estadoCredito,
        isAsignadaToAsesorCredito,
        hasMore,
        isNumeroSolicitudFilter,
        isCedulaSolicitudFilter,
        isNombreCompletoFilter,
        numeroSolicitud,
        cedulaCliente,
        nombreCompleto,
        pagina,
        isLoadingMore,
        isNetworkError,
      ];

  SolicitudesByEstadoNiState copyWith({
    Status? status,
    String? errorMsg,
    List<SolicitudEstado>? solicitudes,
    EstadoCredito? estadoCredito,
    bool? isAsignadaToAsesorCredito,
    bool? hasMore,
    String? numeroSolicitud,
    String? cedulaCliente,
    String? nombreCompleto,
    bool? isNumeroSolicitudFilter,
    bool? isCedulaSolicitudFilter,
    bool? isNombreCompletoFilter,
    int? pagina,
    bool? isLoadingMore,
    bool? isNetworkError,
  }) {
    return SolicitudesByEstadoNiState(
      status: status ?? this.status,
      errorMsg: errorMsg ?? this.errorMsg,
      solicitudes: solicitudes ?? this.solicitudes,
      estadoCredito: estadoCredito ?? this.estadoCredito,
      isAsignadaToAsesorCredito:
          isAsignadaToAsesorCredito ?? this.isAsignadaToAsesorCredito,
      hasMore: hasMore ?? this.hasMore,
      numeroSolicitud: numeroSolicitud ?? this.numeroSolicitud,
      cedulaCliente: cedulaCliente ?? this.cedulaCliente,
      nombreCompleto: nombreCompleto ?? this.nombreCompleto,
      isNumeroSolicitudFilter:
          isNumeroSolicitudFilter ?? this.isNumeroSolicitudFilter,
      isCedulaSolicitudFilter:
          isCedulaSolicitudFilter ?? this.isCedulaSolicitudFilter,
      isNombreCompletoFilter:
          isNombreCompletoFilter ?? this.isNombreCompletoFilter,
      pagina: pagina ?? this.pagina,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isNetworkError: isNetworkError ?? this.isNetworkError,
    );
  }
}

final class SolicitudesByEstadoNiInitial extends SolicitudesByEstadoNiState {}
