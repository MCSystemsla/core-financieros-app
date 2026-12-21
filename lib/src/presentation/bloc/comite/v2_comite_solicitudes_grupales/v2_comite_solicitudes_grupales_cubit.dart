import 'package:bloc/bloc.dart';
import 'package:core_financiero_app/src/datasource/comite/comite__approved_grupal_schema.dart';
import 'package:core_financiero_app/src/datasource/comite/comite_aproved_response.dart';
import 'package:core_financiero_app/src/domain/exceptions/app_exception.dart';
import 'package:core_financiero_app/src/domain/repository/comite/hn/comite_repository_hn.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:equatable/equatable.dart';

part 'v2_comite_solicitudes_grupales_state.dart';

class V2ComiteSolicitudesGrupalesCubit
    extends Cubit<V2ComiteSolicitudesGrupalesState> {
  final ComiteRepositoryHN _repository;
  V2ComiteSolicitudesGrupalesCubit(this._repository)
      : super(V2ComiteSolicitudesGrupalesInitial());

  Future<void> aprobarActasGrupal({required int grupoID}) async {
    emit(state.copyWith(status: Status.inProgress));
    try {
      final resp = await _repository.aprobarActasGrupal(
        data: ComiteApprovedGrupalSchema(
          grupoId: grupoID,
          groupMembers: state.groupMembers,
        ),
      );
      emit(state.copyWith(
        status: Status.done,
        successMsg: resp.message,
        responsables: resp.responsables,
      ));
    } on AppException catch (e) {
      emit(state.copyWith(status: Status.error, errorMsg: e.optionalMsg));
    } catch (e) {
      emit(state.copyWith(status: Status.error, errorMsg: e.toString()));
    }
  }

  /// Agrega el integrante verificado, o reemplaza su entrada si ya estaba
  /// (mismo `numeroSolicitud`). Devuelve `true` si reemplazó.
  bool upsertMember(ComiteGroupMember member) {
    final index = state.groupMembers.indexWhere(
      (m) => m.numeroSolicitud == member.numeroSolicitud,
    );
    if (index == -1) {
      emit(state.copyWith(groupMembers: [...state.groupMembers, member]));
      return false;
    }
    final members = [...state.groupMembers];
    members[index] = member;
    emit(state.copyWith(groupMembers: members));
    return true;
  }

  /// Quita los verificados que usan la configuración compartida.
  /// Devuelve cuántos quitó.
  int quitarVerificadosCompartidos() {
    final restantes = state.groupMembers
        .where((m) => !m.modificaActa.usaConfiguracionCompartida)
        .toList();
    final quitados = state.groupMembers.length - restantes.length;
    if (quitados > 0) {
      emit(state.copyWith(groupMembers: restantes));
    }
    return quitados;
  }

  void limpiarVerificados() {
    emit(state.copyWith(groupMembers: const []));
  }

  void onFieldChanged(V2ComiteSolicitudesGrupalesState Function() copyWithFn) {
    emit(copyWithFn());
  }
}
