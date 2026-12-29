part of 'get_analisis_data_ni_cubit.dart';

class GetAnalisisDataNiState<T> extends Equatable {
  final Status status;
  final String errorMsg;

  /// El análisis leído; solo con `Status.done`.
  final T? data;

  const GetAnalisisDataNiState({
    this.status = Status.notStarted,
    this.errorMsg = '',
    this.data,
  });

  GetAnalisisDataNiState<T> copyWith({
    Status? status,
    String? errorMsg,
  }) =>
      GetAnalisisDataNiState<T>(
        status: status ?? this.status,
        errorMsg: errorMsg ?? this.errorMsg,
        data: data,
      );

  @override
  List<Object?> get props => [status, errorMsg, data];
}
