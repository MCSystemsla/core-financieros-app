import 'package:bloc/bloc.dart';
import 'package:core_financiero_app/src/config/local_storage/local_storage.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_ni_request.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_asalariado_data_ni.dart';
import 'package:core_financiero_app/src/domain/exceptions/app_exception.dart';
import 'package:core_financiero_app/src/domain/repository/analisis/ni/analisis_forms_repository_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_ni_comun.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:equatable/equatable.dart';

part 'actualizar_analisis_asalariado_ni_state.dart';

/// Actualiza un análisis NI de asalariado ya enviado. Copia el cálculo de
/// `AnalisisAsalariadoNiCubit`, sin autoguardado local.
class ActualizarAnalisisAsalariadoNiCubit
    extends Cubit<ActualizarAnalisisAsalariadoNiState> {
  final AnalisisFormsRepositoryNi _repository;
  final ParametroNumeroNi _parametro;

  ActualizarAnalisisAsalariadoNiCubit(
    this._repository, {
    ParametroNumeroNi parametro = parametroNumeroNi,
  })  : _parametro = parametro,
        super(const ActualizarAnalisisAsalariadoNiState());

  void cargarDatosIniciales(
    AnalisisAsalariadoDataNi data, {
    required int numeroSolicitud,
  }) {
    final r1 = data.referencias.where((r) => r.numero == 1).firstOrNull;
    final r2 = data.referencias.where((r) => r.numero == 2).firstOrNull;
    emit(
      ActualizarAnalisisAsalariadoNiState(
        numeroSolicitud: numeroSolicitud,
        activo: (data.activo ?? 0).toDouble(),
        cuentasXCobrar: (data.cuentasXCobrar ?? 0).toDouble(),
        valoresAcciones: (data.valoresAcciones ?? 0).toInt(),
        menajeHogar: (data.menajeHogar ?? 0).toDouble(),
        vehiculo: (data.vehiculo ?? 0).toInt(),
        maquinaria: (data.maquinaria ?? 0).toDouble(),
        bienesInmuebles: (data.bienesInmuebles ?? 0).toInt(),
        totalActivo: (data.totalActivo ?? 0).toDouble(),
        cuentasXPagar: (data.cuentasXPagar ?? 0).toInt(),
        prestamoBancoCp: (data.prestamoBancoCp ?? 0).toDouble(),
        prestamoBancoLp: (data.prestamoBancoLp ?? 0).toInt(),
        otrasCuentasXPagar: (data.otrasCuentasXPagar ?? 0).toDouble(),
        totalPasivo: (data.totalPasivo ?? 0).toDouble(),
        patrimonio: (data.patrimonio ?? 0).toInt(),
        pasivoPatrimonio: (data.pasivoPatrimonio ?? 0).toDouble(),
        ingresoNetoSalario: (data.ingresoNetoSalario ?? 0).toDouble(),
        otrosIngresos: (data.otrosIngresos ?? 0).toDouble(),
        totalIngresos: (data.totalIngresos ?? 0).toDouble(),
        alimentacion: (data.alimentacion ?? 0).toInt(),
        educacion: (data.educacion ?? 0).toInt(),
        serviciosBasicos: (data.serviciosBasicos ?? 0).toInt(),
        aseoLimpieza: (data.aseoLimpieza ?? 0).toInt(),
        vestimentaCalzado: (data.vestimentaCalzado ?? 0).toInt(),
        transporteCombustibleMtto:
            (data.transporteCombustibleMtto ?? 0).toInt(),
        imprevistos: (data.imprevistos ?? 0).toInt(),
        amortizacionesDeudas: (data.amortizacionesDeudas ?? 0).toInt(),
        otrosEgresos: (data.otrosEgresos ?? 0).toInt(),
        totalEgresos: (data.totalEgresos ?? 0).toInt(),
        disponible: (data.disponible ?? 0).toDouble(),
        fechaVerificacion1: r1?.fechaVerificacion?.toIso8601String() ?? '',
        nombreReferencia1: r1?.nombre ?? '',
        cedulaReferencia1: r1?.cedula ?? '',
        direccionReferencia1: r1?.direccion ?? '',
        telefonoReferencia1: r1?.telefono ?? '',
        lugarTrabajoReferencia1: r1?.lugarTrabajo ?? '',
        aniosConocerReferido1: (r1?.aniosConocer ?? 0).toInt(),
        parentescoReferenciaCodigo1: r1?.parentescoCodigo ?? '',
        resultadoVerificacion1: r1?.resultadoVerificacion ?? '',
        objEmpleadoVerificaReferenciaID1: idTextoNi(r1?.empleadoVerificaId),
        fechaVerificacion2: r2?.fechaVerificacion?.toIso8601String() ?? '',
        nombreReferencia2: r2?.nombre ?? '',
        cedulaReferencia2: r2?.cedula ?? '',
        direccionReferencia2: r2?.direccion ?? '',
        telefonoReferencia2: r2?.telefono ?? '',
        lugarTrabajoReferencia2: r2?.lugarTrabajo ?? '',
        aniosConocerReferido2: (r2?.aniosConocer ?? 0).toInt(),
        parentescoReferenciaCodigo2: r2?.parentescoCodigo ?? '',
        resultadoVerificacion2: r2?.resultadoVerificacion ?? '',
        objEmpleadoVerificaReferenciaID2: idTextoNi(r2?.empleadoVerificaId),
      ),
    );
  }

  void onFieldChanged(
    ActualizarAnalisisAsalariadoNiState Function() copyWithFn,
  ) {
    emit(copyWithFn());
  }

  /// Arma el body con los totales recalculados, igual que
  /// `AnalisisAsalariadoNiCubit.createAnalisisAsalariado`.
  ActualizarAnalisisAsalariadoNiRequest construirRequest() {
    final totalActivo = state.activo +
        state.cuentasXCobrar +
        state.valoresAcciones +
        state.menajeHogar +
        state.vehiculo +
        state.maquinaria +
        state.bienesInmuebles;
    final totalPasivo = state.cuentasXPagar +
        state.prestamoBancoCp +
        state.prestamoBancoLp +
        state.otrasCuentasXPagar;
    final patrimonio = totalActivo - totalPasivo;
    final totalIngresos = state.ingresoNetoSalario + state.otrosIngresos;
    final gastosBase = state.alimentacion +
        state.educacion +
        state.serviciosBasicos +
        state.aseoLimpieza +
        state.vestimentaCalzado +
        state.transporteCombustibleMtto;
    final imprevistos = gastosBase * _parametro('INCOBRABLESDECXCOBRAR');
    final totalEgresos = gastosBase +
        imprevistos +
        state.otrosEgresos +
        state.amortizacionesDeudas;

    return ActualizarAnalisisAsalariadoNiRequest(
      database: LocalStorage().database,
      numeroSolicitud: state.numeroSolicitud,
      campos: {
        'Activo': state.activo,
        'CuentasXCobrar': state.cuentasXCobrar,
        'ValoresAcciones': state.valoresAcciones,
        'MenajeHogar': state.menajeHogar,
        'Vehiculo': state.vehiculo,
        'Maquinaria': state.maquinaria,
        'BienesInmuebles': state.bienesInmuebles,
        'CuentasXPagar': state.cuentasXPagar,
        'PrestamoBancoCP': state.prestamoBancoCp,
        'PrestamoBancoLP': state.prestamoBancoLp,
        'OtrasCuentasXPagar': state.otrasCuentasXPagar,
        'IngresoNetoSalario': state.ingresoNetoSalario,
        'OtrosIngresos': state.otrosIngresos,
        'Alimentacion': state.alimentacion,
        'Educacion': state.educacion,
        'ServiciosBasicos': state.serviciosBasicos,
        'AseoLimpieza': state.aseoLimpieza,
        'VestimentaCalzado': state.vestimentaCalzado,
        'TransporteCombustibleMtto': state.transporteCombustibleMtto,
        'AmortizacionesDeudas': state.amortizacionesDeudas,
        'OtrosEgresos': state.otrosEgresos,
        'FechaVerificacion1': DateTime.tryParse(state.fechaVerificacion1),
        'NombreReferencia1': state.nombreReferencia1,
        'CedulaReferencia1': state.cedulaReferencia1,
        'DireccionReferencia1': state.direccionReferencia1,
        'TelefonoReferencia1': state.telefonoReferencia1,
        'LugarTrabajoReferencia1': state.lugarTrabajoReferencia1,
        'AniosConocerReferido1': state.aniosConocerReferido1,
        'ParentescoReferenciaCodigo1': state.parentescoReferenciaCodigo1,
        'ResultadoVerificacion1': state.resultadoVerificacion1,
        'objEmpleadoVerificaReferenciaID1':
            int.tryParse(state.objEmpleadoVerificaReferenciaID1),
        'FechaVerificacion2': DateTime.tryParse(state.fechaVerificacion2),
        'NombreReferencia2': state.nombreReferencia2,
        'CedulaReferencia2': state.cedulaReferencia2,
        'DireccionReferencia2': state.direccionReferencia2,
        'TelefonoReferencia2': state.telefonoReferencia2,
        'LugarTrabajoReferencia2': state.lugarTrabajoReferencia2,
        'AniosConocerReferido2': state.aniosConocerReferido2,
        'ParentescoReferenciaCodigo2': state.parentescoReferenciaCodigo2,
        'ResultadoVerificacion2': state.resultadoVerificacion2,
        'objEmpleadoVerificaReferenciaID2':
            int.tryParse(state.objEmpleadoVerificaReferenciaID2),
        'TotalActivo': totalActivo,
        'TotalPasivo': totalPasivo,
        'Patrimonio': patrimonio.toInt(),
        'PasivoPatrimonio': totalPasivo + patrimonio,
        'TotalIngresos': totalIngresos,
        'Imprevistos': imprevistos.toInt(),
        'TotalEgresos': totalEgresos.toInt(),
        'Disponible': totalIngresos - totalEgresos,
      },
    );
  }

  Future<void> enviar() async {
    emit(state.copyWith(status: Status.inProgress, errorMsg: ''));
    try {
      await _repository.actualizarAnalisisAsalariado(
        request: construirRequest(),
      );
      emit(state.copyWith(status: Status.done));
    } on AppException catch (e) {
      emit(state.copyWith(status: Status.error, errorMsg: e.optionalMsg));
    } catch (e) {
      emit(state.copyWith(status: Status.error, errorMsg: e.toString()));
    }
  }
}
