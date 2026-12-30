part of 'supervision_montos_ni_cubit.dart';

class SupervisionMontosNiState extends Equatable {
  final Status status;
  final String errorMsg;
  final SupervisionMontosNi? montos;

  const SupervisionMontosNiState({
    this.status = Status.notStarted,
    this.errorMsg = '',
    this.montos,
  });

  @override
  List<Object?> get props => [status, errorMsg, montos];
}
