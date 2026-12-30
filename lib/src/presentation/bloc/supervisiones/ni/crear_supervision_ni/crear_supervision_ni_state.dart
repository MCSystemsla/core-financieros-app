part of 'crear_supervision_ni_cubit.dart';

class CrearSupervisionNiState extends Equatable {
  final Status status;
  final String errorMsg;

  /// `message` del backend al crear.
  final String message;

  /// Tipo del último envío.
  final TipoSupervisionNi? tipo;

  const CrearSupervisionNiState({
    this.status = Status.notStarted,
    this.errorMsg = '',
    this.message = '',
    this.tipo,
  });

  @override
  List<Object?> get props => [status, errorMsg, message, tipo];
}
