part of 'supervision_estado_ni_cubit.dart';

class SupervisionEstadoNiState extends Equatable {
  final Status status;
  final String errorMsg;
  final SupervisionEstadoNi? estado;

  const SupervisionEstadoNiState({
    this.status = Status.notStarted,
    this.errorMsg = '',
    this.estado,
  });

  @override
  List<Object?> get props => [status, errorMsg, estado];
}
