import 'package:bloc/bloc.dart';
import 'package:core_financiero_app/src/datasource/supervisiones/ni/supervision_estado_ni.dart';
import 'package:core_financiero_app/src/domain/exceptions/app_exception.dart';
import 'package:core_financiero_app/src/domain/repository/supervisiones/ni/supervisiones_repository_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:equatable/equatable.dart';

part 'supervision_estado_ni_state.dart';

/// Niveles de supervisión de una solicitud NI (cuáles se requieren y existen).
class SupervisionEstadoNiCubit extends Cubit<SupervisionEstadoNiState> {
  final SupervisionesRepositoryNi _repository;

  SupervisionEstadoNiCubit(this._repository)
      : super(const SupervisionEstadoNiState());

  int _peticion = 0;

  Future<void> cargar({
    required int numeroSolicitud,
    required String tipoSolicitud,
  }) async {
    final peticion = ++_peticion;
    emit(const SupervisionEstadoNiState(status: Status.inProgress));
    try {
      final estado = await _repository.getEstado(
        numeroSolicitud: numeroSolicitud,
        tipoSolicitud: tipoSolicitud,
      );
      if (isClosed || peticion != _peticion) return;
      emit(SupervisionEstadoNiState(status: Status.done, estado: estado));
    } on AppException catch (e) {
      if (isClosed || peticion != _peticion) return;
      emit(
        SupervisionEstadoNiState(status: Status.error, errorMsg: e.optionalMsg),
      );
    } catch (e) {
      if (isClosed || peticion != _peticion) return;
      emit(SupervisionEstadoNiState(status: Status.error, errorMsg: '$e'));
    }
  }
}
