import 'package:bloc/bloc.dart';
import 'package:core_financiero_app/src/config/helpers/analisis/ventas_contado.dart';
import 'package:core_financiero_app/src/config/local_storage/local_storage.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_filas_ni.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_ni_request.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_represtamo_mayor_mil_data_ni.dart';
import 'package:core_financiero_app/src/domain/exceptions/app_exception.dart';
import 'package:core_financiero_app/src/domain/repository/analisis/ni/analisis_forms_repository_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_ni_comun.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:equatable/equatable.dart';

part 'actualizar_analisis_represtamo_mayor_mil_ni_state.dart';

/// Actualiza un análisis NI de represtamo, mayor a mil, ya enviado. Copia el
/// cálculo de `AnalisisReprestamoNiCubit`, sin autoguardado local. Las filas
/// guardan su `ID`; las nuevas van con `ID: 0` y solo esas se pueden quitar.
///
/// Sus cuentas por cobrar son filas `Cliente` + `Monto` (el `PATCH` no tiene
/// abono ni frecuencia), así que sus totales salen de `Monto`.
class ActualizarAnalisisReprestamoMayorMilNiCubit
    extends Cubit<ActualizarAnalisisReprestamoMayorMilNiState> {
  final AnalisisFormsRepositoryNi _repository;
  final ParametroNumeroNi _parametro;

  ActualizarAnalisisReprestamoMayorMilNiCubit(
    this._repository, {
    ParametroNumeroNi parametro = parametroNumeroNi,
  })  : _parametro = parametro,
        super(const ActualizarAnalisisReprestamoMayorMilNiState());

  void cargarDatosIniciales(
    AnalisisReprestamoMayorMilDataNi data, {
    required int numeroSolicitud,
  }) {
    final r1 = data.referencias.where((r) => r.numero == 1).firstOrNull;
    final r2 = data.referencias.where((r) => r.numero == 2).firstOrNull;
    emit(
      ActualizarAnalisisReprestamoMayorMilNiState(
        numeroSolicitud: numeroSolicitud,
        diasBuenosVenta: (data.diasBuenosVenta ?? 0).toInt(),
        diasNormalesVenta: (data.diasNormalesVenta ?? 0).toInt(),
        diasMalosVenta: (data.diasMalosVenta ?? 0).toInt(),
        totalVentasDiarias: (data.totalVentasDiarias ?? 0).toInt(),
        totalVentasMensuales: (data.totalVentasMensuales ?? 0).toInt(),
        semanasBuenas: (data.semanasBuenas ?? 0).toInt(),
        semanasNormales: (data.semanasNormales ?? 0).toInt(),
        semanasMalas: (data.semanasMalas ?? 0).toInt(),
        totalComprasMensuales: (data.totalComprasMensuales ?? 0).toInt(),
        ventasMensualesCompras: (data.ventasMensualesCompras ?? 0).toInt(),
        ventasMensualesProduccion:
            (data.ventasMensualesProduccion ?? 0).toInt(),
        caja: (data.caja ?? 0).toInt(),
        reservas: (data.reservas ?? 0).toInt(),
        cuentasAhorro: (data.cuentasAhorro ?? 0).toInt(),
        totalDisponibleActivo: (data.totalDisponibleActivo ?? 0).toInt(),
        adelantoProveedores: (data.adelantoProveedores ?? 0).toInt(),
        incobrables: (data.incobrables ?? 0).toInt(),
        totalCuentasXCobrar: (data.totalCuentasXCobrar ?? 0).toDouble(),
        totalInventario: (data.totalInventario ?? 0).toDouble(),
        totalActivosFijos: (data.totalActivosFijos ?? 0).toInt(),
        totalActivos: (data.totalActivos ?? 0).toDouble(),
        proveedores: (data.proveedores ?? 0).toInt(),
        adelantoClientes: (data.adelantoClientes ?? 0).toInt(),
        proveedoresAdelantosOtros:
            (data.proveedoresAdelantosOtros ?? 0).toInt(),
        creditosInstFinancieras: (data.creditosInstFinancieras ?? 0).toInt(),
        prestamosAmigos: (data.prestamosAmigos ?? 0).toInt(),
        totalInstFinancierasAmigosOtros:
            (data.totalInstFinancierasAmigosOtros ?? 0).toInt(),
        totalPasivos: (data.totalPasivos ?? 0).toInt(),
        patrimonio: (data.patrimonio ?? 0).toDouble(),
        pasivosMasPatrimonio: (data.pasivosMasPatrimonio ?? 0).toDouble(),
        ventasContado: (data.ventasContado ?? 0).toInt(),
        recuperaciones: (data.recuperaciones ?? 0).toInt(),
        totalIngresos: (data.totalIngresos ?? 0).toInt(),
        costoVentaProduccionValor:
            (data.costoVentaProduccionValor ?? 0).toInt(),
        costoVentaProduccion: (data.costoVentaProduccion ?? 0).toInt(),
        gastosPersonalAlimentacion:
            (data.gastosPersonalAlimentacion ?? 0).toInt(),
        subContratos: (data.subContratos ?? 0).toInt(),
        alquilerlocal: (data.alquilerLocal ?? 0).toInt(),
        aguaElectricidad: (data.aguaElectricidad ?? 0).toInt(),
        combustible: (data.combustible ?? 0).toInt(),
        transporte: (data.transporte ?? 0).toInt(),
        pagoCuotaCredito: (data.pagoCuotaCredito ?? 0).toInt(),
        impuesto: (data.impuesto ?? 0).toInt(),
        otros: (data.otros ?? 0).toInt(),
        totalCostosOperativos: (data.totalCostosOperativos ?? 0).toInt(),
        resultadoLiquido: (data.resultadoLiquido ?? 0).toInt(),
        alimentacion: (data.alimentacion ?? 0).toInt(),
        educacion: (data.educacion ?? 0).toInt(),
        aguaElectricidadGas: (data.aguaElectricidadGas ?? 0).toInt(),
        alquilerFamiliar: (data.alquilerFamiliar ?? 0).toInt(),
        aseoLimpieza: (data.aseoLimpieza ?? 0).toInt(),
        vestimentaCalzado: (data.vestimentaCalzado ?? 0).toInt(),
        transporteFamiliar: (data.transporteFamiliar ?? 0).toInt(),
        otrosGastosImprevistos: (data.otrosGastosImprevistos ?? 0).toInt(),
        pagoCreditosPrivados: (data.pagoCreditosPrivados ?? 0).toInt(),
        totalConsumoFamiliar: (data.totalConsumoFamiliar ?? 0).toInt(),
        ingresosFueraNegocio: (data.ingresosFueraNegocio ?? 0).toInt(),
        saldoDisponibleUf: (data.saldoDisponibleUf ?? 0).toInt(),
        destinoExcedentes: data.destinoExcedentes ?? '',
        numeroLicencia: data.numeroLicencia ?? '',
        nombreInstitucionLicencia: data.nombreInstitucionLicencia ?? '',
        fechaEmisionLicencia:
            data.fechaEmisionLicencia?.toIso8601String() ?? '',
        fechaVencimientoLicencia:
            data.fechaVencimientoLicencia?.toIso8601String() ?? '',
        ingresoAnual: (data.ingresoAnual ?? 0).toInt(),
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
        cicloVentaMensual:
            cicloDesdeNi(data.cicloVentaMensual, TipoCicloNi.ventaMensual),
        cicloVentaDiaria:
            cicloDesdeNi(data.cicloVentaDiaria, TipoCicloNi.ventaDiaria),
        cicloDeComprasSemanales: cicloDesdeNi(
          data.cicloDeComprasSemanales,
          TipoCicloNi.compraSemanal,
        ),
        nivelProduccion: data.nivelProduccion
            .map(NivelProduccionActualizarNi.desde)
            .toList(),
        comprasProveedorArticulo: data.comprasProveedorArticulo
            .map(CompraProveedorActualizarNi.desde)
            .toList(),
        cuentasPorCobrar: data.cuentasPorCobrar
            .map((f) =>
                NombreMontoActualizarNi.desde(f, claveNombre: claveClienteNi))
            .toList(),
        activos: data.activos
            .map((f) =>
                NombreMontoActualizarNi.desde(f, claveNombre: claveActivosNi))
            .toList(),
        inventario: data.inventario.map(InventarioActualizarNi.desde).toList(),
      ),
    );
  }

  void onFieldChanged(
    ActualizarAnalisisReprestamoMayorMilNiState Function() copyWithFn,
  ) {
    emit(copyWithFn());
  }

  void actualizarPeriodo(
    TipoCicloNi tipo, {
    required String periodo,
    required num monto,
    required String valorizacion,
  }) {
    CicloActualizarNi cambiar(CicloActualizarNi ciclo) => actualizarPeriodoNi(
          ciclo,
          periodo: periodo,
          monto: monto,
          valorizacion: valorizacion,
        );
    emit(switch (tipo) {
      TipoCicloNi.ventaMensual =>
        state.copyWith(cicloVentaMensual: cambiar(state.cicloVentaMensual)),
      TipoCicloNi.ventaDiaria =>
        state.copyWith(cicloVentaDiaria: cambiar(state.cicloVentaDiaria)),
      TipoCicloNi.compraSemanal => state.copyWith(
          cicloDeComprasSemanales: cambiar(state.cicloDeComprasSemanales),
        ),
    });
  }

  // Filas. `editar...` recibe la fila con el `ID` de la que reemplaza;
  // `quitar...` solo quita filas nuevas.

  void guardarNivelProduccion(NivelProduccionActualizarNi f) => emit(
      state.copyWith(nivelProduccion: agregarFilaNi(state.nivelProduccion, f)));
  void editarNivelProduccion(int i, NivelProduccionActualizarNi f) =>
      emit(state.copyWith(
          nivelProduccion: reemplazarFilaNi(state.nivelProduccion, i, f)));
  void quitarNivelProduccion(int i) => emit(state.copyWith(
      nivelProduccion:
          quitarFilaNuevaNi(state.nivelProduccion, i, (f) => f.id)));

  void guardarCompraProveedor(CompraProveedorActualizarNi f) => emit(
      state.copyWith(
          comprasProveedorArticulo:
              agregarFilaNi(state.comprasProveedorArticulo, f)));
  void editarCompraProveedor(int i, CompraProveedorActualizarNi f) =>
      emit(state.copyWith(
          comprasProveedorArticulo:
              reemplazarFilaNi(state.comprasProveedorArticulo, i, f)));
  void quitarCompraProveedor(int i) => emit(state.copyWith(
      comprasProveedorArticulo:
          quitarFilaNuevaNi(state.comprasProveedorArticulo, i, (f) => f.id)));

  void guardarCuentaPorCobrar(NombreMontoActualizarNi f) => emit(state.copyWith(
      cuentasPorCobrar: agregarFilaNi(state.cuentasPorCobrar, f)));
  void editarCuentaPorCobrar(int i, NombreMontoActualizarNi f) =>
      emit(state.copyWith(
          cuentasPorCobrar: reemplazarFilaNi(state.cuentasPorCobrar, i, f)));
  void quitarCuentaPorCobrar(int i) => emit(state.copyWith(
      cuentasPorCobrar:
          quitarFilaNuevaNi(state.cuentasPorCobrar, i, (f) => f.id)));

  void guardarActivo(NombreMontoActualizarNi f) =>
      emit(state.copyWith(activos: agregarFilaNi(state.activos, f)));
  void editarActivo(int i, NombreMontoActualizarNi f) =>
      emit(state.copyWith(activos: reemplazarFilaNi(state.activos, i, f)));
  void quitarActivo(int i) => emit(state.copyWith(
      activos: quitarFilaNuevaNi(state.activos, i, (f) => f.id)));

  void guardarInventario(InventarioActualizarNi f) =>
      emit(state.copyWith(inventario: agregarFilaNi(state.inventario, f)));
  void editarInventario(int i, InventarioActualizarNi f) => emit(
      state.copyWith(inventario: reemplazarFilaNi(state.inventario, i, f)));
  void quitarInventario(int i) => emit(state.copyWith(
      inventario: quitarFilaNuevaNi(state.inventario, i, (f) => f.id)));

  /// Arma el body con los totales recalculados, igual que
  /// `AnalisisReprestamoNiCubit.createAnalisisReprestamo`.
  ActualizarAnalisisReprestamoMayorMilNiRequest construirRequest() {
    num sumar<T>(List<T> filas, num Function(T f) valor) =>
        filas.fold<num>(0, (suma, f) => suma + valor(f));

    final dias = buenoNormalMaloNi(state.cicloVentaDiaria);
    final semanas = buenoNormalMaloNi(state.cicloDeComprasSemanales);
    final ventasAnuales =
        sumar(state.cicloVentaMensual.periodos, (p) => p.monto);
    final totalVentasMensuales = ventasAnuales / 12;
    final totalVentasDiarias =
        sumar(state.cicloVentaDiaria.periodos, (p) => p.monto) * 4;
    final nivelProduccion =
        sumar(state.nivelProduccion, (f) => f.totalMensualProduccion);
    final comprasMensuales =
        sumar(state.cicloDeComprasSemanales.periodos, (p) => p.monto);
    final totalInventario = sumar(state.inventario, (f) => f.total);
    final costoVentaValor = state.inventario.isEmpty
        ? 0.0
        : sumar(state.inventario, (f) => f.costoVentaPorcentaje) /
            state.inventario.length;
    final costoVentaPorcentaje = costoVentaPromedioNi(state.inventario);
    final totalActivosFijos = sumar(state.activos, (f) => f.monto);
    final totalClientes = sumar(state.cuentasPorCobrar, (f) => f.monto);
    final incobrables = (totalClientes + state.adelantoProveedores) *
        _parametro('INCOBRABLESDECXCOBRAR');
    final totalDisponible = state.caja + state.reservas + state.cuentasAhorro;
    final totalActivos = totalActivosFijos +
        (totalClientes -
            incobrables +
            state.adelantoProveedores +
            totalDisponible +
            totalInventario);
    final totalCuentasXCobrar =
        totalClientes + state.adelantoProveedores - incobrables;
    final proveedoresAdelantos = state.proveedores + state.adelantoClientes;
    final instAmigos = state.creditosInstFinancieras + state.prestamosAmigos;
    final totalPasivos = proveedoresAdelantos + instAmigos;
    final patrimonio = totalActivos - totalPasivos;
    final ventasContado = calcularVentasDeContado(
      totalVentasMensuales: totalVentasMensuales,
      totalVentasDiarias: totalVentasDiarias,
      nivelProduccion: nivelProduccion,
    );
    final totalIngresos = ventasContado + state.recuperaciones;
    final totalCostosOperativos = state.gastosPersonalAlimentacion +
        state.subContratos +
        state.alquilerlocal +
        state.aguaElectricidad +
        state.combustible +
        state.transporte +
        state.pagoCuotaCredito +
        state.impuesto +
        state.otros;
    final totalConsumoFamiliar = state.alimentacion +
        state.educacion +
        state.aguaElectricidadGas +
        state.alquilerFamiliar +
        state.aseoLimpieza +
        state.vestimentaCalzado +
        state.transporteFamiliar +
        state.otrosGastosImprevistos +
        state.pagoCreditosPrivados;
    final utilidadBruta = totalIngresos - totalIngresos * costoVentaPorcentaje;
    final resultadoLiquido = utilidadBruta - totalCostosOperativos;
    final saldoDisponible =
        resultadoLiquido - totalConsumoFamiliar + state.ingresosFueraNegocio;

    return ActualizarAnalisisReprestamoMayorMilNiRequest(
      database: LocalStorage().database,
      numeroSolicitud: state.numeroSolicitud,
      campos: {
        'Caja': state.caja,
        'Reservas': state.reservas,
        'CuentasAhorro': state.cuentasAhorro,
        'AdelantoProveedores': state.adelantoProveedores,
        'Proveedores': state.proveedores,
        'AdelantoClientes': state.adelantoClientes,
        'CreditosInstFinancieras': state.creditosInstFinancieras,
        'PrestamosAmigos': state.prestamosAmigos,
        'Recuperaciones': state.recuperaciones,
        'GastosPersonalAlimentacion': state.gastosPersonalAlimentacion,
        'SubContratos': state.subContratos,
        'Alquilerlocal': state.alquilerlocal,
        'AguaElectricidad': state.aguaElectricidad,
        'Combustible': state.combustible,
        'Transporte': state.transporte,
        'PagoCuotaCredito': state.pagoCuotaCredito,
        'Impuesto': state.impuesto,
        'Otros': state.otros,
        'Alimentacion': state.alimentacion,
        'Educacion': state.educacion,
        'AguaElectricidadGas': state.aguaElectricidadGas,
        'AlquilerFamiliar': state.alquilerFamiliar,
        'AseoLimpieza': state.aseoLimpieza,
        'VestimentaCalzado': state.vestimentaCalzado,
        'TransporteFamiliar': state.transporteFamiliar,
        'OtrosGastosImprevistos': state.otrosGastosImprevistos,
        'PagoCreditosPrivados': state.pagoCreditosPrivados,
        'IngresosFueraNegocio': state.ingresosFueraNegocio,
        'DestinoExcedentes': state.destinoExcedentes,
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
        'DiasBuenosVenta': dias.bueno,
        'DiasNormalesVenta': dias.normal,
        'DiasMalosVenta': dias.malo,
        'TotalVentasDiarias': totalVentasDiarias,
        'TotalVentasMensuales': totalVentasMensuales.toInt(),
        'SemanasBuenas': semanas.bueno,
        'SemanasNormales': semanas.normal,
        'SemanasMalas': semanas.malo,
        'TotalComprasMensuales': comprasMensuales,
        'VentasMensualesCompras': comprasMensuales,
        'VentasMensualesProduccion': nivelProduccion,
        'TotalDisponibleActivo': totalDisponible,
        'Incobrables': incobrables.toInt(),
        'TotalCuentasXCobrar': totalCuentasXCobrar,
        'TotalInventario': totalInventario,
        'TotalActivosFijos': totalActivosFijos,
        'TotalActivos': totalActivos,
        'ProveedoresAdelantosOtros': proveedoresAdelantos,
        'TotalInstFinancierasAmigosOtros': instAmigos,
        'TotalPasivos': totalPasivos,
        'Patrimonio': patrimonio,
        'PasivosMasPatrimonio': totalPasivos + patrimonio,
        'VentasContado': ventasContado.toInt(),
        'TotalIngresos': totalIngresos.toInt(),
        'CostoVentaProduccionValor': costoVentaValor,
        'CostoVentaProduccion': nivelProduccion,
        'TotalCostosOperativos': totalCostosOperativos,
        'ResultadoLiquido': resultadoLiquido.toInt(),
        'TotalConsumoFamiliar': totalConsumoFamiliar,
        'SaldoDisponibleUF': saldoDisponible.toInt(),
        'IngresoAnual': ventasAnuales,
      },
      cicloVentaMensual: state.cicloVentaMensual,
      cicloVentaDiaria: state.cicloVentaDiaria,
      cicloDeComprasSemanales: state.cicloDeComprasSemanales,
      nivelProduccion: state.nivelProduccion,
      comprasProveedorArticulo: state.comprasProveedorArticulo,
      inventario: state.inventario,
      cuentasPorCobrar: state.cuentasPorCobrar,
      activos: state.activos,
    );
  }

  Future<void> enviar() async {
    if (!ciclosCompletosNi([
      state.cicloVentaMensual,
      state.cicloVentaDiaria,
      state.cicloDeComprasSemanales,
    ])) {
      emit(
          state.copyWith(status: Status.error, errorMsg: cicloIncompletoNiMsg));
      return;
    }
    emit(state.copyWith(status: Status.inProgress, errorMsg: ''));
    try {
      await _repository.actualizarAnalisisReprestamoMayorMil(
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
