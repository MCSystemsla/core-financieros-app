import 'package:bloc/bloc.dart';
import 'package:core_financiero_app/src/datasource/prospecciones/ni/prospecto.dart';
import 'package:core_financiero_app/src/domain/exceptions/app_exception.dart';
import 'package:core_financiero_app/src/domain/repository/prospecciones/ni/prospecciones_repository_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:equatable/equatable.dart';

part 'prospecciones_ni_state.dart';

class ProspeccionesNiCubit extends Cubit<ProspeccionesNiState> {
  final ProspeccionesRepositoryNi _repository;

  /// Sube con cada `cargar()`. Una respuesta de una carga anterior
  /// (p. ej. un `cargarMas` en vuelo durante un pull-to-refresh) se descarta.
  int _generacion = 0;

  ProspeccionesNiCubit(this._repository) : super(const ProspeccionesNiState());

  /// Pide la página 1 y reemplaza la lista. También es el pull-to-refresh.
  Future<void> cargar() async {
    final generacion = ++_generacion;
    emit(state.copyWith(
      status: Status.inProgress,
      errorMsg: '',
      isLoadingMore: false,
      loadMoreError: false,
    ));

    try {
      final resp = await _repository.getProspecciones(page: 1);
      if (isClosed || generacion != _generacion) return;
      emit(state.copyWith(
        status: Status.done,
        prospectos: resp.data,
        pagina: resp.paginaActual,
        registrosTotales: resp.registrosTotales,
        hasMore: resp.hasMore,
      ));
    } on AppException catch (e) {
      _emitErrorCarga(e.optionalMsg, generacion);
    } catch (e) {
      _emitErrorCarga(e.toString(), generacion);
    }
  }

  /// Pide la página siguiente y la agrega al final de la lista.
  Future<void> cargarMas() async {
    if (state.status != Status.done || !state.hasMore || state.isLoadingMore) {
      return;
    }
    final generacion = _generacion;
    emit(state.copyWith(isLoadingMore: true, loadMoreError: false));

    try {
      final resp = await _repository.getProspecciones(page: state.pagina + 1);
      if (isClosed || generacion != _generacion) return;
      emit(state.copyWith(
        prospectos: [...state.prospectos, ...resp.data],
        pagina: resp.paginaActual,
        registrosTotales: resp.registrosTotales,
        hasMore: resp.hasMore,
        isLoadingMore: false,
      ));
    } catch (_) {
      if (isClosed || generacion != _generacion) return;
      // La lista ya cargada se queda y `pagina` no avanza: "Reintentar"
      // vuelve a pedir la misma página.
      emit(state.copyWith(isLoadingMore: false, loadMoreError: true));
    }
  }

  void _emitErrorCarga(String errorMsg, int generacion) {
    if (isClosed || generacion != _generacion) return;
    emit(state.copyWith(status: Status.error, errorMsg: errorMsg));
  }
}
