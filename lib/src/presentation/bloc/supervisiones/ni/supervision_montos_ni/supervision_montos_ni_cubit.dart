import 'package:bloc/bloc.dart';
import 'package:core_financiero_app/src/datasource/supervisiones/ni/supervision_montos_ni.dart';
import 'package:core_financiero_app/src/domain/exceptions/app_exception.dart';
import 'package:core_financiero_app/src/domain/repository/supervisiones/ni/supervisiones_repository_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:equatable/equatable.dart';

part 'supervision_montos_ni_state.dart';

/// Nivel de ventas, costo de venta y disponible del análisis (NI).
class SupervisionMontosNiCubit extends Cubit<SupervisionMontosNiState> {
  final SupervisionesRepositoryNi _repository;

  SupervisionMontosNiCubit(this._repository)
      : super(const SupervisionMontosNiState());

  int _peticion = 0;

  Future<void> cargar({required int numeroSolicitud}) async {
    final peticion = ++_peticion;
    emit(const SupervisionMontosNiState(status: Status.inProgress));
    try {
      final montos =
          await _repository.getMontosAnalisis(numeroSolicitud: numeroSolicitud);
      if (isClosed || peticion != _peticion) return;
      emit(SupervisionMontosNiState(status: Status.done, montos: montos));
    } on AppException catch (e) {
      if (isClosed || peticion != _peticion) return;
      emit(
        SupervisionMontosNiState(status: Status.error, errorMsg: e.optionalMsg),
      );
    } catch (e) {
      if (isClosed || peticion != _peticion) return;
      emit(SupervisionMontosNiState(status: Status.error, errorMsg: '$e'));
    }
  }
}
