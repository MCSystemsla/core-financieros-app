part of 'supervision_data_ni_cubit.dart';

class SupervisionDataNiState extends Equatable {
  final Status status;
  final String errorMsg;
  final List<SupervisionDataNi> solicitudes;
  final String nombreCoordinador;

  const SupervisionDataNiState({
    this.status = Status.notStarted,
    this.errorMsg = '',
    this.solicitudes = const [],
    this.nombreCoordinador = '',
  });

  /// La solicitud encontrada (el backend devuelve a lo sumo una).
  SupervisionDataNi? get solicitud =>
      solicitudes.isEmpty ? null : solicitudes.first;

  @override
  List<Object?> get props => [status, errorMsg, solicitudes, nombreCoordinador];
}
