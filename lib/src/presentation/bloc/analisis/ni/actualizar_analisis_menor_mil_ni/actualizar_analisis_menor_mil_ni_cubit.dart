import 'package:bloc/bloc.dart';
import 'package:core_financiero_app/src/config/local_storage/local_storage.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_filas_ni.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_ni_request.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_menor_mil_data_ni.dart';
import 'package:core_financiero_app/src/domain/exceptions/app_exception.dart';
import 'package:core_financiero_app/src/domain/repository/analisis/ni/analisis_forms_repository_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_ni_comun.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:equatable/equatable.dart';

part 'actualizar_analisis_menor_mil_ni_state.dart';

/// Actualiza un análisis NI menor a mil ya enviado (nueva menor y represtamo).
/// Copia el cálculo de `AnalisisMenorMilNiCubit`, sin autoguardado local.
class ActualizarAnalisisMenorMilNiCubit
    extends Cubit<ActualizarAnalisisMenorMilNiState> {
  final AnalisisFormsRepositoryNi _repository;
  final ParametroNumeroNi _parametro;

  ActualizarAnalisisMenorMilNiCubit(
    this._repository, {
    ParametroNumeroNi parametro = parametroNumeroNi,
  })  : _parametro = parametro,
        super(const ActualizarAnalisisMenorMilNiState());

  void cargarDatosIniciales(
    AnalisisMenorMilDataNi data, {
    required int numeroSolicitud,
  }) {
    final r1 = data.referencias.where((r) => r.numero == 1).firstOrNull;
    final r2 = data.referencias.where((r) => r.numero == 2).firstOrNull;
    emit(
      ActualizarAnalisisMenorMilNiState(
        numeroSolicitud: numeroSolicitud,
        caja: (data.caja ?? 0).toDouble(),
        banco: (data.banco ?? 0).toDouble(),
        cuentasXCobrar: (data.cuentasXCobrar ?? 0).toDouble(),
        inventario: (data.inventario ?? 0).toDouble(),
        otrosActivos: (data.otrosActivos ?? 0).toDouble(),
        totalAc: (data.totalAc ?? 0).toDouble(),
        activoFijo: (data.activoFijo ?? 0).toDouble(),
        totalActivo: (data.totalActivo ?? 0).toDouble(),
        proveedores: (data.proveedores ?? 0).toDouble(),
        cuentasXPagar: (data.cuentasXPagar ?? 0).toDouble(),
        otrasDeudas: (data.otrasDeudas ?? 0).toDouble(),
        totalPasivo: (data.totalPasivo ?? 0).toDouble(),
        capital: (data.capital ?? 0).toDouble(),
        pasivoCapital: (data.pasivoCapital ?? 0).toDouble(),
        ventasContado: (data.ventasContado ?? 0).toDouble(),
        recuperaciones: (data.recuperaciones ?? 0).toDouble(),
        otrosIngresos: (data.otrosIngresos ?? 0).toDouble(),
        gastosUnidadFamiliar: (data.gastosUnidadFamiliar ?? 0).toDouble(),
        totalIngresos: (data.totalIngresos ?? 0).toDouble(),
        costoVentaPorcentaje: (data.costoVentaPorcentaje ?? 0).toDouble(),
        costoVenta: (data.costoVenta ?? 0).toDouble(),
        gastosOperativos: (data.gastosOperativos ?? 0).toDouble(),
        margenBrutoNegocio: (data.margenBrutoNegocio ?? 0).toDouble(),
        disponidadFamiliar: (data.disponidadFamiliar ?? 0).toDouble(),
        dppPorcentaje: (data.dppPorcentaje ?? 0).toDouble(),
        dpp: (data.dpp ?? 0).toDouble(),
        numeroRuc: data.numeroRuc ?? '',
        nombreInstitucionRuc: data.nombreInstitucionRuc ?? '',
        fechaEmisionRuc: data.fechaEmisionRuc?.toIso8601String() ?? '',
        fechaVencimientoRuc: data.fechaVencimientoRuc?.toIso8601String() ?? '',
        numeroMatricula: data.numeroMatricula ?? '',
        nombreInstitucionMatricula: data.nombreInstitucionMatricula ?? '',
        fechaEmisionMatricula:
            data.fechaEmisionMatricula?.toIso8601String() ?? '',
        fechaVencimientoMatricula:
            data.fechaVencimientoMatricula?.toIso8601String() ?? '',
        numeroLicencia: data.numeroLicencia ?? '',
        nombreInstitucionLicencia: data.nombreInstitucionLicencia ?? '',
        fechaEmisionLicencia:
            data.fechaEmisionLicencia?.toIso8601String() ?? '',
        fechaVencimientoLicencia:
            data.fechaVencimientoLicencia?.toIso8601String() ?? '',
        ingresoAnual: (data.ingresoAnual ?? 0).toDouble(),
        cliente1: data.clientes.elementAtOrNull(0) ?? '',
        proveedor1: data.proveedoresPrincipales.elementAtOrNull(0) ?? '',
        cliente2: data.clientes.elementAtOrNull(1) ?? '',
        proveedor2: data.proveedoresPrincipales.elementAtOrNull(1) ?? '',
        cliente3: data.clientes.elementAtOrNull(2) ?? '',
        proveedor3: data.proveedoresPrincipales.elementAtOrNull(2) ?? '',
        fechaVerificacion1: r1?.fechaVerificacion?.toIso8601String() ?? '',
        nombreReferencia1: r1?.nombre ?? '',
        cedulaReferencia1: r1?.cedula ?? '',
        direccionReferencia1: r1?.direccion ?? '',
        telefonoReferencia1: r1?.telefono ?? '',
        lugarTrabajoReferencia1: r1?.lugarTrabajo ?? '',
        aniosConocerReferido1: (r1?.aniosConocer ?? 0).toInt(),
        parentescoReferenciaCodigo1: r1?.parentescoCodigo ?? '',
        resultadoVerificacion1: r1?.resultadoVerificacion ?? '',
        objEmpleadoVerificaReferenciaId1: idTextoNi(r1?.empleadoVerificaId),
        fechaVerificacion2: r2?.fechaVerificacion?.toIso8601String() ?? '',
        nombreReferencia2: r2?.nombre ?? '',
        cedulaReferencia2: r2?.cedula ?? '',
        direccionReferencia2: r2?.direccion ?? '',
        telefonoReferencia2: r2?.telefono ?? '',
        lugarTrabajoReferencia2: r2?.lugarTrabajo ?? '',
        aniosConocerReferido2: (r2?.aniosConocer ?? 0).toInt(),
        parentescoReferenciaCodigo2: r2?.parentescoCodigo ?? '',
        resultadoVerificacion2: r2?.resultadoVerificacion ?? '',
        objEmpleadoVerificaReferenciaId2: idTextoNi(r2?.empleadoVerificaId),
        inventarioTb:
            data.inventarioTb.map(InventarioActualizarNi.desde).toList(),
      ),
    );
  }

  void onFieldChanged(
    ActualizarAnalisisMenorMilNiState Function() copyWithFn,
  ) {
    emit(copyWithFn());
  }

  void guardarInventario(InventarioActualizarNi fila) {
    emit(state.copyWith(inventarioTb: agregarFilaNi(state.inventarioTb, fila)));
  }

  /// [fila] debe llevar el `ID` de la fila que reemplaza.
  void editarInventario(int index, InventarioActualizarNi fila) {
    emit(state.copyWith(
      inventarioTb: reemplazarFilaNi(state.inventarioTb, index, fila),
    ));
  }

  /// Solo quita filas agregadas en esta edición (ver `quitarFilaNuevaNi`).
  void quitarInventario(int index) {
    emit(state.copyWith(
      inventarioTb: quitarFilaNuevaNi(state.inventarioTb, index, (f) => f.id),
    ));
  }

  /// Arma el body con los totales recalculados, igual que
  /// `AnalisisMenorMilNiCubit.createAnalisisMenorMil`.
  ActualizarAnalisisMenorMilNiRequest construirRequest({
    required bool esReprestamo,
  }) {
    final totalInventario =
        state.inventarioTb.fold<double>(0, (suma, f) => suma + f.total);
    final totalAc = state.caja +
        state.banco +
        state.cuentasXCobrar +
        state.otrosActivos +
        totalInventario;
    final totalActivo = state.activoFijo + totalAc;
    final totalPasivo =
        state.proveedores + state.cuentasXPagar + state.otrasDeudas;
    final capital = totalActivo - totalPasivo;
    final totalIngresos = state.ventasContado + state.recuperaciones;
    final costoVentaPorcentaje = costoVentaPromedioNi(state.inventarioTb);
    final costoVenta = totalIngresos * costoVentaPorcentaje;
    final margenBruto = totalIngresos - costoVenta - state.gastosOperativos;
    final disponibilidad =
        margenBruto + state.otrosIngresos - state.gastosUnidadFamiliar;
    final dppPorcentaje = _parametro('RELACIONMAXRAZONCUOTACREDITONUEVO');

    return ActualizarAnalisisMenorMilNiRequest(
      database: LocalStorage().database,
      numeroSolicitud: state.numeroSolicitud,
      esReprestamo: esReprestamo,
      campos: {
        'Caja': state.caja,
        'Banco': state.banco,
        'CuentasXCobrar': state.cuentasXCobrar,
        'OtrosActivos': state.otrosActivos,
        'ActivoFijo': state.activoFijo,
        'Proveedores': state.proveedores,
        'CuentasXPagar': state.cuentasXPagar,
        'OtrasDeudas': state.otrasDeudas,
        'VentasContado': state.ventasContado,
        'Recuperaciones': state.recuperaciones,
        'OtrosIngresos': state.otrosIngresos,
        'GastosUnidadFamiliar': state.gastosUnidadFamiliar,
        'GastosOperativos': state.gastosOperativos,
        'NumeroRUC': state.numeroRuc,
        'NombreInstitucionRUC': state.nombreInstitucionRuc,
        'FechaEmisionRUC': DateTime.tryParse(state.fechaEmisionRuc),
        'FechaVencimientoRUC': DateTime.tryParse(state.fechaVencimientoRuc),
        'NumeroMatricula': state.numeroMatricula,
        'NombreInstitucionMatricula': state.nombreInstitucionMatricula,
        'FechaEmisionMatricula': DateTime.tryParse(state.fechaEmisionMatricula),
        'FechaVencimientoMatricula':
            DateTime.tryParse(state.fechaVencimientoMatricula),
        'NumeroLicencia': state.numeroLicencia,
        'NombreInstitucionLicencia': state.nombreInstitucionLicencia,
        'FechaEmisionLicencia': DateTime.tryParse(state.fechaEmisionLicencia),
        'FechaVencimientoLicencia':
            DateTime.tryParse(state.fechaVencimientoLicencia),
        'Cliente1': state.cliente1,
        'Proveedor1': state.proveedor1,
        'Cliente2': state.cliente2,
        'Proveedor2': state.proveedor2,
        'Cliente3': state.cliente3,
        'Proveedor3': state.proveedor3,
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
            int.tryParse(state.objEmpleadoVerificaReferenciaId1),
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
            int.tryParse(state.objEmpleadoVerificaReferenciaId2),
        'Inventario': totalInventario,
        'TotalAC': totalAc,
        'TotalActivo': totalActivo,
        'TotalPasivo': totalPasivo,
        'Capital': capital,
        'PasivoCapital': totalPasivo + capital,
        'TotalIngresos': totalIngresos,
        'IngresoAnual': totalIngresos * 12,
        'CostoVentaPorcentaje': costoVentaPorcentaje,
        'CostoVenta': costoVenta,
        'MargenBrutoNegocio': margenBruto,
        'DisponidadFamiliar': disponibilidad,
        'DPPPorcentaje': dppPorcentaje,
        'DPP': (dppPorcentaje / 100) * disponibilidad,
      },
      inventarioTb: state.inventarioTb,
    );
  }

  Future<void> enviar({required bool esReprestamo}) async {
    emit(state.copyWith(status: Status.inProgress, errorMsg: ''));
    try {
      final request = construirRequest(esReprestamo: esReprestamo);
      if (esReprestamo) {
        await _repository.actualizarAnalisisReprestamoMenorMil(
          request: request,
        );
      } else {
        await _repository.actualizarAnalisisNuevaMenorMil(request: request);
      }
      emit(state.copyWith(status: Status.done));
    } on AppException catch (e) {
      emit(state.copyWith(status: Status.error, errorMsg: e.optionalMsg));
    } catch (e) {
      emit(state.copyWith(status: Status.error, errorMsg: e.toString()));
    }
  }
}
