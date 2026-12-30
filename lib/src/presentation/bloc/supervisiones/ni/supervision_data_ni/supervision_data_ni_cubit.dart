import 'package:bloc/bloc.dart';
import 'package:core_financiero_app/src/datasource/supervisiones/ni/supervision_data_ni.dart';
import 'package:core_financiero_app/src/domain/exceptions/app_exception.dart';
import 'package:core_financiero_app/src/domain/repository/supervisiones/ni/supervisiones_repository_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:equatable/equatable.dart';

part 'supervision_data_ni_state.dart';

/// Busca la solicitud a supervisar por número o por cédula (NI).
class SupervisionDataNiCubit extends Cubit<SupervisionDataNiState> {
  final SupervisionesRepositoryNi _repository;

  SupervisionDataNiCubit(this._repository)
      : super(const SupervisionDataNiState());

  int _peticion = 0;

  Future<void> buscar({int? numeroSolicitud, String? cedulaIdentidad}) async {
    final peticion = ++_peticion;
    emit(const SupervisionDataNiState(status: Status.inProgress));
    try {
      final resp = await _repository.getDataSolicitud(
        numeroSolicitud: numeroSolicitud,
        cedulaIdentidad: cedulaIdentidad,
      );
      if (isClosed || peticion != _peticion) return;
      emit(
        SupervisionDataNiState(
          status: Status.done,
          solicitudes: resp.data,
          nombreCoordinador: resp.nombreCoordinador,
        ),
      );
    } on AppException catch (e) {
      if (isClosed || peticion != _peticion) return;
      emit(
        SupervisionDataNiState(status: Status.error, errorMsg: e.optionalMsg),
      );
    } catch (e) {
      if (isClosed || peticion != _peticion) return;
      emit(SupervisionDataNiState(status: Status.error, errorMsg: '$e'));
    }
  }

  void limpiar() {
    _peticion++;
    emit(const SupervisionDataNiState());
  }
}
