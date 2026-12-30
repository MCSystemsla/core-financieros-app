import 'package:bloc/bloc.dart';
import 'package:core_financiero_app/src/datasource/supervisiones/ni/create_supervision_ni_requests.dart';
import 'package:core_financiero_app/src/datasource/supervisiones/ni/supervision_estado_ni.dart';
import 'package:core_financiero_app/src/domain/exceptions/app_exception.dart';
import 'package:core_financiero_app/src/domain/repository/supervisiones/ni/supervisiones_repository_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:equatable/equatable.dart';

part 'crear_supervision_ni_state.dart';

/// Envía una supervisión NI (coordinador, regional, crédito o riesgo).
///
/// Mientras hay un envío en curso ignora llamadas nuevas, para no mandar la
/// misma supervisión dos veces (el segundo `POST` respondería `409`).
class CrearSupervisionNiCubit extends Cubit<CrearSupervisionNiState> {
  final SupervisionesRepositoryNi _repository;

  CrearSupervisionNiCubit(this._repository)
      : super(const CrearSupervisionNiState());

  Future<void> crearCoordinador(CreateSupervisionCoordinadorNi request) =>
      _enviar(
        TipoSupervisionNi.coordinador,
        () => _repository.createSupervisionCoordinador(request),
      );

  Future<void> crearRegional(CreateSupervisionCoordinadorNi request) => _enviar(
        TipoSupervisionNi.regional,
        () => _repository.createSupervisionRegional(request),
      );

  Future<void> crearCredito(CreateSupervisionCreditoNi request) => _enviar(
        TipoSupervisionNi.credito,
        () => _repository.createSupervisionCredito(request),
      );

  Future<void> crearRiesgo(CreateSupervisionRiesgoNi request) => _enviar(
        TipoSupervisionNi.riesgo,
        () => _repository.createSupervisionRiesgo(request),
      );

  /// Tras un error, regresa al formulario (sin vista de envío encima).
  void volverAlFormulario() {
    if (state.status == Status.inProgress) return;
    emit(const CrearSupervisionNiState());
  }

  Future<void> _enviar(
    TipoSupervisionNi tipo,
    Future<String> Function() enviar,
  ) async {
    if (state.status == Status.inProgress) return;
    emit(CrearSupervisionNiState(status: Status.inProgress, tipo: tipo));
    try {
      final message = await enviar();
      if (isClosed) return;
      emit(
        CrearSupervisionNiState(
          status: Status.done,
          tipo: tipo,
          message: message,
        ),
      );
    } on AppException catch (e) {
      if (isClosed) return;
      emit(
        CrearSupervisionNiState(
          status: Status.error,
          tipo: tipo,
          errorMsg: e.optionalMsg,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(
        CrearSupervisionNiState(
          status: Status.error,
          tipo: tipo,
          errorMsg: '$e',
        ),
      );
    }
  }
}
