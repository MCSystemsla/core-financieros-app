import 'package:bloc/bloc.dart';
import 'package:core_financiero_app/src/datasource/comite/comite_credito_cancelar_request.dart';
import 'package:core_financiero_app/src/datasource/comite/comite_creditos_pendientes_response.dart';
import 'package:core_financiero_app/src/domain/exceptions/app_exception.dart';
import 'package:core_financiero_app/src/domain/repository/comite/hn/comite_repository_hn.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:equatable/equatable.dart';

part 'comite_creditos_pendientes_state.dart';

/// Créditos vigentes del cliente que el comité individual HN puede cancelar
/// con el nuevo crédito (retanqueo). Ver SPEC 18.
class ComiteCreditosPendientesCubit extends Cubit<ComiteCreditosPendientesState> {
  final ComiteRepositoryHN _repository;

  ComiteCreditosPendientesCubit(this._repository)
      : super(const ComiteCreditosPendientesState());

  /// Pide los créditos y marca los que ya vienen con
  /// `SeleccionadoParaCancelar`.
  Future<void> cargar({required String cedula}) async {
    emit(state.copyWith(status: Status.inProgress, errorMsg: ''));
    try {
      final response =
          await _repository.obtenerCreditosPendientes(cedula: cedula);
      if (isClosed) return;
      emit(state.copyWith(
        status: Status.done,
        creditos: response.data,
        seleccionados: {
          for (final c in response.data)
            if (c.seleccionadoParaCancelar) c.numeroCredito,
        },
      ));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(status: Status.error, errorMsg: _mensaje(e)));
    }
  }

  void alternar(String numeroCredito) {
    if (state.statusGuardar == Status.inProgress) return;
    final seleccionados = {...state.seleccionados};
    if (!seleccionados.remove(numeroCredito)) {
      seleccionados.add(numeroCredito);
    }
    emit(state.copyWith(
      seleccionados: seleccionados,
      statusGuardar: Status.notStarted,
    ));
  }

  /// Manda al upsert solo los créditos cuya selección cambió. Sin cambios,
  /// termina en `done` sin llamar al backend.
  Future<void> guardar({required int numeroSolicitud}) async {
    if (state.statusGuardar == Status.inProgress) return;
    final cambios = state.cambios;
    if (cambios.isEmpty) {
      emit(state.copyWith(statusGuardar: Status.done, errorMsg: ''));
      return;
    }
    emit(state.copyWith(statusGuardar: Status.inProgress, errorMsg: ''));
    try {
      await _repository.upsertCreditosCancelar(
        data: cambios
            .map((c) => CreditoCancelarRequest(
                  numeroSolicitud: numeroSolicitud,
                  numeroCredito: c.numeroCredito,
                  sucursalSiglas: c.sucursalSiglas,
                  nombreBaseDatos: c.nombreBaseDatos,
                  activo: state.seleccionados.contains(c.numeroCredito),
                ))
            .toList(),
      );
      if (isClosed) return;
      emit(state.copyWith(statusGuardar: Status.done));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(statusGuardar: Status.error, errorMsg: _mensaje(e)));
    }
  }

  String _mensaje(Object e) => e is AppException ? e.optionalMsg : e.toString();
}
