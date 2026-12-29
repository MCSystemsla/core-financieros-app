import 'package:bloc/bloc.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_asalariado_data_ni.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_data_ni_parse.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_menor_mil_data_ni.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_nueva_mayor_mil_data_ni.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_represtamo_mayor_mil_data_ni.dart';
import 'package:core_financiero_app/src/domain/exceptions/app_exception.dart';
import 'package:core_financiero_app/src/domain/repository/analisis/ni/analisis_forms_repository_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:equatable/equatable.dart';

part 'get_analisis_data_ni_state.dart';

/// Mensaje cuando el análisis guardado es del otro rango de monto: el backend
/// elige la consulta (menor o mayor a mil) por el monto actual de la
/// solicitud, así que si el monto cruzó 1000 la forma no coincide.
const analisisOtroRangoNiMsg =
    'El monto de la solicitud cambió y el análisis guardado es de otro tipo '
    '(menor o mayor a mil). No se puede modificar desde aquí.';

/// Lee el análisis ya enviado (`GET .../analisis/data-by-number`) de un tipo.
/// Cada subclase fija la forma esperada y cómo se interpreta.
abstract class GetAnalisisDataNiCubit<T>
    extends Cubit<GetAnalisisDataNiState<T>> {
  final AnalisisFormsRepositoryNi _repository;

  GetAnalisisDataNiCubit(this._repository) : super(GetAnalisisDataNiState<T>());

  FormaAnalisisDataNi get formaEsperada;

  T interpretar(Map<String, dynamic> data);

  /// [tipoSolicitud] es `NUEVAMENOR`, `REPRESTAMO` o `ASALARIADO`.
  Future<void> cargar({
    required int numeroSolicitud,
    required String tipoSolicitud,
  }) async {
    emit(state.copyWith(status: Status.inProgress, errorMsg: ''));
    try {
      final data = await _repository.getAnalisisData(
        numeroSolicitud: numeroSolicitud,
        tipoSolicitud: tipoSolicitud,
      );
      if (detectarFormaAnalisisNi(data) != formaEsperada) {
        emit(state.copyWith(
          status: Status.error,
          errorMsg: analisisOtroRangoNiMsg,
        ));
        return;
      }
      emit(GetAnalisisDataNiState<T>(
        status: Status.done,
        data: interpretar(data),
      ));
    } on AppException catch (e) {
      emit(state.copyWith(status: Status.error, errorMsg: e.optionalMsg));
    } catch (e) {
      emit(state.copyWith(status: Status.error, errorMsg: e.toString()));
    }
  }
}

/// Nueva menor y represtamo, menor a mil.
class GetAnalisisMenorMilDataNiCubit
    extends GetAnalisisDataNiCubit<AnalisisMenorMilDataNi> {
  GetAnalisisMenorMilDataNiCubit(super.repository);

  @override
  FormaAnalisisDataNi get formaEsperada => FormaAnalisisDataNi.menorMil;

  @override
  AnalisisMenorMilDataNi interpretar(Map<String, dynamic> data) =>
      AnalisisMenorMilDataNi.fromJson(data);
}

class GetAnalisisNuevaMayorMilDataNiCubit
    extends GetAnalisisDataNiCubit<AnalisisNuevaMayorMilDataNi> {
  GetAnalisisNuevaMayorMilDataNiCubit(super.repository);

  @override
  FormaAnalisisDataNi get formaEsperada => FormaAnalisisDataNi.nuevaMayorMil;

  @override
  AnalisisNuevaMayorMilDataNi interpretar(Map<String, dynamic> data) =>
      AnalisisNuevaMayorMilDataNi.fromJson(data);
}

class GetAnalisisReprestamoMayorMilDataNiCubit
    extends GetAnalisisDataNiCubit<AnalisisReprestamoMayorMilDataNi> {
  GetAnalisisReprestamoMayorMilDataNiCubit(super.repository);

  @override
  FormaAnalisisDataNi get formaEsperada =>
      FormaAnalisisDataNi.represtamoMayorMil;

  @override
  AnalisisReprestamoMayorMilDataNi interpretar(Map<String, dynamic> data) =>
      AnalisisReprestamoMayorMilDataNi.fromJson(data);
}

class GetAnalisisAsalariadoDataNiCubit
    extends GetAnalisisDataNiCubit<AnalisisAsalariadoDataNi> {
  GetAnalisisAsalariadoDataNiCubit(super.repository);

  @override
  FormaAnalisisDataNi get formaEsperada => FormaAnalisisDataNi.asalariado;

  @override
  AnalisisAsalariadoDataNi interpretar(Map<String, dynamic> data) =>
      AnalisisAsalariadoDataNi.fromJson(data);
}
