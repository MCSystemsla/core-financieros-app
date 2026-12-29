import 'package:bloc/bloc.dart';
import 'package:core_financiero_app/src/config/helpers/analisis/ventas_contado.dart';
import 'package:core_financiero_app/src/config/local_storage/local_storage.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_filas_ni.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_ni_request.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_nueva_mayor_mil_data_ni.dart';
import 'package:core_financiero_app/src/domain/exceptions/app_exception.dart';
import 'package:core_financiero_app/src/domain/repository/analisis/ni/analisis_forms_repository_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_ni_comun.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:equatable/equatable.dart';

part 'actualizar_analisis_nueva_mayor_mil_ni_state.dart';

/// Actualiza un análisis NI de nueva menor, mayor a mil, ya enviado. Copia el
/// cálculo de `AnalisisNuevaMayorMilNiCubit`, sin autoguardado local. Las
/// filas guardan su `ID`; las nuevas van con `ID: 0` y solo esas se pueden
/// quitar.
class ActualizarAnalisisNuevaMayorMilNiCubit
    extends Cubit<ActualizarAnalisisNuevaMayorMilNiState> {
  final AnalisisFormsRepositoryNi _repository;
  final ParametroNumeroNi _parametro;

  ActualizarAnalisisNuevaMayorMilNiCubit(
    this._repository, {
    ParametroNumeroNi parametro = parametroNumeroNi,
  })  : _parametro = parametro,
        super(const ActualizarAnalisisNuevaMayorMilNiState());

  void cargarDatosIniciales(
    AnalisisNuevaMayorMilDataNi data, {
    required int numeroSolicitud,
  }) {
    final r1 = data.referencias.where((r) => r.numero == 1).firstOrNull;
    final r2 = data.referencias.where((r) => r.numero == 2).firstOrNull;
    emit(
      ActualizarAnalisisNuevaMayorMilNiState(
        numeroSolicitud: numeroSolicitud,
        totalIngresosFueraNegocio:
            (data.totalIngresosFueraNegocio ?? 0).toDouble(),
        alimentacionFam: (data.alimentacionFam ?? 0).toDouble(),
        educacionFam: (data.educacionFam ?? 0).toDouble(),
        aguaFam: (data.aguaFam ?? 0).toDouble(),
        alquilerFam: (data.alquilerFam ?? 0).toDouble(),
        aseoLimpiezaFam: (data.aseoLimpiezaFam ?? 0).toDouble(),
        vestimentaCalzadoFam: (data.vestimentaCalzadoFam ?? 0).toDouble(),
        transporteFam: (data.transporteFam ?? 0).toDouble(),
        otrosGastosFam: (data.otrosGastosFam ?? 0).toDouble(),
        pagoCreditosFam: (data.pagoCreditosFam ?? 0).toDouble(),
        totalConsumoFamiliar: (data.totalConsumoFamiliar ?? 0).toDouble(),
        numeroLicencia: data.numeroLicencia ?? '',
        nombreInstitucionLicencia: data.nombreInstitucionLicencia ?? '',
        fechaEmisionLicencia:
            data.fechaEmisionLicencia?.toIso8601String() ?? '',
        fechaVencimientoLicencia:
            data.fechaVencimientoLicencia?.toIso8601String() ?? '',
        ingresoAnual: (data.ingresoAnual ?? 0).toDouble(),
        semanasBuenas: (data.semanasBuenas ?? 0).toDouble(),
        semanasNormales: (data.semanasNormales ?? 0).toDouble(),
        semanasMalas: (data.semanasMalas ?? 0).toDouble(),
        totalComprasMensuales: (data.totalComprasMensuales ?? 0).toDouble(),
        totalVentasSegunCompras: (data.totalVentasSegunCompras ?? 0).toDouble(),
        totalCostoPersonal: (data.totalCostoPersonal ?? 0).toDouble(),
        totalUltimaCompra: (data.totalUltimaCompra ?? 0).toDouble(),
        diasBuenosVenta: (data.diasBuenosVenta ?? 0).toDouble(),
        diasNormalesVenta: (data.diasNormalesVenta ?? 0).toDouble(),
        diasMalosVenta: (data.diasMalosVenta ?? 0).toDouble(),
        totalVentasDiarias: (data.totalVentasDiarias ?? 0).toDouble(),
        totalVentasMensuales: (data.totalVentasMensuales ?? 0).toDouble(),
        totalAbono: (data.totalAbono ?? 0).toDouble(),
        totalVentasMensualSegunNumClientes:
            (data.totalVentasMensualSegunNumClientes ?? 0).toDouble(),
        totalVentasSegunNivelProduccion:
            (data.totalVentasSegunNivelProduccion ?? 0).toDouble(),
        porcentajeProdAltaRotacion:
            (data.porcentajeProdAltaRotacion ?? 0).toDouble(),
        valorAltaRotacion: (data.valorAltaRotacion ?? 0).toDouble(),
        porcentajeProdBajaRotacion:
            (data.porcentajeProdBajaRotacion ?? 0).toDouble(),
        valorBajaRotacion: (data.valorBajaRotacion ?? 0).toDouble(),
        caja: (data.caja ?? 0).toDouble(),
        reservas: (data.reservas ?? 0).toDouble(),
        cuentasAhorro: (data.cuentasAhorro ?? 0).toDouble(),
        totalDisponibleActivo: (data.totalDisponibleActivo ?? 0).toDouble(),
        incobrables: (data.incobrables ?? 0).toDouble(),
        totalClientes: (data.totalClientes ?? 0).toDouble(),
        adelantoProveedores: (data.adelantoProveedores ?? 0).toDouble(),
        totalCuentasXCobrar: (data.totalCuentasXCobrar ?? 0).toDouble(),
        totalInventario: (data.totalInventario ?? 0).toDouble(),
        totalActivosCorrientes: (data.totalActivosCorrientes ?? 0).toDouble(),
        totalActivosFijos: (data.totalActivosFijos ?? 0).toDouble(),
        totalActivos: (data.totalActivos ?? 0).toDouble(),
        totalProveedoresAdelantos:
            (data.totalProveedoresAdelantos ?? 0).toDouble(),
        totalCreditosInstAmigos: (data.totalCreditosInstAmigos ?? 0).toDouble(),
        totalPasivos: (data.totalPasivos ?? 0).toDouble(),
        patrimonio: (data.patrimonio ?? 0).toDouble(),
        pasivosMasPatrimonio: (data.pasivosMasPatrimonio ?? 0).toDouble(),
        ventasContado: (data.ventasContado ?? 0).toDouble(),
        recuperaciones: (data.recuperaciones ?? 0).toDouble(),
        totalIngresos: (data.totalIngresos ?? 0).toDouble(),
        costoVentaProduccion: (data.costoVentaProduccion ?? 0).toDouble(),
        utilidadBruta: (data.utilidadBruta ?? 0).toDouble(),
        gastosPersonalAlimentacion:
            (data.gastosPersonalAlimentacion ?? 0).toDouble(),
        subContratos: (data.subContratos ?? 0).toDouble(),
        alquilerlocal: (data.alquilerLocal ?? 0).toDouble(),
        agua: (data.agua ?? 0).toDouble(),
        combustible: (data.combustible ?? 0).toDouble(),
        transporte: (data.transporte ?? 0).toDouble(),
        pagoCuotaCredito: (data.pagoCuotaCredito ?? 0).toDouble(),
        impuesto: (data.impuesto ?? 0).toDouble(),
        otros: (data.otros ?? 0).toDouble(),
        totalCostosOperativos: (data.totalCostosOperativos ?? 0).toDouble(),
        resultadoLiquido: (data.resultadoLiquido ?? 0).toDouble(),
        consumoFamiliar: (data.consumoFamiliar ?? 0).toDouble(),
        ingresosFueraNegocio: (data.ingresosFueraNegocio ?? 0).toDouble(),
        saldoDisponibleUf: (data.saldoDisponibleUf ?? 0).toDouble(),
        costoVentaPorcentaje: (data.costoVentaPorcentaje ?? 0).toDouble(),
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
        aniosConocerReferido1: (r1?.aniosConocer ?? 0).toDouble(),
        parentescoReferenciaCodigo1: r1?.parentescoCodigo ?? '',
        resultadoVerificacion1: r1?.resultadoVerificacion ?? '',
        objEmpleadoVerificaReferenciaID1: idTextoNi(r1?.empleadoVerificaId),
        fechaVerificacion2: r2?.fechaVerificacion?.toIso8601String() ?? '',
        nombreReferencia2: r2?.nombre ?? '',
        cedulaReferencia2: r2?.cedula ?? '',
        direccionReferencia2: r2?.direccion ?? '',
        telefonoReferencia2: r2?.telefono ?? '',
        lugarTrabajoReferencia2: r2?.lugarTrabajo ?? '',
        aniosConocerReferido2: (r2?.aniosConocer ?? 0).toDouble(),
        parentescoReferenciaCodigo2: r2?.parentescoCodigo ?? '',
        resultadoVerificacion2: r2?.resultadoVerificacion ?? '',
        objEmpleadoVerificaReferenciaID2: idTextoNi(r2?.empleadoVerificaId),
        cicloVentaMensual: cicloDesdeNi(
          data.cicloVentaMensual,
          TipoCicloNi.ventaMensual,
        ),
        cicloVentaDiaria: cicloDesdeNi(
          data.cicloVentaDiaria,
          TipoCicloNi.ventaDiaria,
        ),
        cicloDeComprasSemanales: cicloDesdeNi(
          data.cicloDeComprasSemanales,
          TipoCicloNi.compraSemanal,
        ),
        nivelProduccion: data.nivelProduccion
            .map(NivelProduccionActualizarNi.desde)
            .toList(),
        cuentasPorCobrar: data.cuentasPorCobrar
            .map(ClienteCreditoActualizarNi.desde)
            .toList(),
        comprasProveedorArticulo: data.comprasProveedorArticulo
            .map(CompraProveedorActualizarNi.desde)
            .toList(),
        costoDePersonal:
            data.costoDePersonal.map(CostoPersonalActualizarNi.desde).toList(),
        ingresosFamiliaresFueraNegocio: data.ingresosFamiliaresFueraNegocio
            .map(IngresoFamiliarActualizarNi.desde)
            .toList(),
        otrosCreditos: data.otrosCreditos
            .map((f) => NombreMontoActualizarNi.desde(
                  f,
                  claveNombre: claveOtrosCreditosNi,
                ))
            .toList(),
        pasivos: data.pasivos
            .map((f) =>
                NombreMontoActualizarNi.desde(f, claveNombre: clavePasivosNi))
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
    ActualizarAnalisisNuevaMayorMilNiState Function() copyWithFn,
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

  void guardarCuentaPorCobrar(ClienteCreditoActualizarNi f) => emit(state
      .copyWith(cuentasPorCobrar: agregarFilaNi(state.cuentasPorCobrar, f)));
  void editarCuentaPorCobrar(int i, ClienteCreditoActualizarNi f) =>
      emit(state.copyWith(
          cuentasPorCobrar: reemplazarFilaNi(state.cuentasPorCobrar, i, f)));
  void quitarCuentaPorCobrar(int i) => emit(state.copyWith(
      cuentasPorCobrar:
          quitarFilaNuevaNi(state.cuentasPorCobrar, i, (f) => f.id)));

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

  void guardarCostoPersonal(CostoPersonalActualizarNi f) => emit(
      state.copyWith(costoDePersonal: agregarFilaNi(state.costoDePersonal, f)));
  void editarCostoPersonal(int i, CostoPersonalActualizarNi f) =>
      emit(state.copyWith(
          costoDePersonal: reemplazarFilaNi(state.costoDePersonal, i, f)));
  void quitarCostoPersonal(int i) => emit(state.copyWith(
      costoDePersonal:
          quitarFilaNuevaNi(state.costoDePersonal, i, (f) => f.id)));

  void guardarIngresoFamiliar(IngresoFamiliarActualizarNi f) => emit(
      state.copyWith(
          ingresosFamiliaresFueraNegocio:
              agregarFilaNi(state.ingresosFamiliaresFueraNegocio, f)));
  void editarIngresoFamiliar(int i, IngresoFamiliarActualizarNi f) =>
      emit(state.copyWith(
          ingresosFamiliaresFueraNegocio:
              reemplazarFilaNi(state.ingresosFamiliaresFueraNegocio, i, f)));
  void quitarIngresoFamiliar(int i) => emit(state.copyWith(
      ingresosFamiliaresFueraNegocio: quitarFilaNuevaNi(
          state.ingresosFamiliaresFueraNegocio, i, (f) => f.id)));

  void guardarOtroCredito(NombreMontoActualizarNi f) => emit(
      state.copyWith(otrosCreditos: agregarFilaNi(state.otrosCreditos, f)));
  void editarOtroCredito(int i, NombreMontoActualizarNi f) => emit(state
      .copyWith(otrosCreditos: reemplazarFilaNi(state.otrosCreditos, i, f)));
  void quitarOtroCredito(int i) => emit(state.copyWith(
      otrosCreditos: quitarFilaNuevaNi(state.otrosCreditos, i, (f) => f.id)));

  void guardarPasivo(NombreMontoActualizarNi f) =>
      emit(state.copyWith(pasivos: agregarFilaNi(state.pasivos, f)));
  void editarPasivo(int i, NombreMontoActualizarNi f) =>
      emit(state.copyWith(pasivos: reemplazarFilaNi(state.pasivos, i, f)));
  void quitarPasivo(int i) => emit(state.copyWith(
      pasivos: quitarFilaNuevaNi(state.pasivos, i, (f) => f.id)));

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
  /// `AnalisisNuevaMayorMilNiCubit.createAnalisisNuevaMayorMil`.
  ActualizarAnalisisNuevaMayorMilNiRequest construirRequest() {
    num sumar<T>(List<T> filas, num Function(T f) valor) =>
        filas.fold<num>(0, (suma, f) => suma + valor(f));

    final semanas = buenoNormalMaloNi(state.cicloDeComprasSemanales);
    final dias = buenoNormalMaloNi(state.cicloVentaDiaria);
    final ventasAnuales =
        sumar(state.cicloVentaMensual.periodos, (p) => p.monto);
    final ventasDiarias =
        sumar(state.cicloVentaDiaria.periodos, (p) => p.monto);
    final comprasMensuales =
        sumar(state.cicloDeComprasSemanales.periodos, (p) => p.monto);
    final ingresosFueraNegocio =
        sumar(state.ingresosFamiliaresFueraNegocio, (f) => f.monto);
    final totalProveedores = sumar(state.pasivos, (f) => f.monto);
    final totalOtrosCreditos = sumar(state.otrosCreditos, (f) => f.monto);
    final totalPasivos = totalProveedores + totalOtrosCreditos;
    final totalInventario = sumar(state.inventario, (f) => f.total);
    final totalClientes =
        sumar(state.cuentasPorCobrar, (f) => f.totalMensualCredito);
    final incobrables = totalClientes * _parametro('INCOBRABLESDECXCOBRAR');
    final totalActivosFijos = sumar(state.activos, (f) => f.monto);
    final totalCuentasXCobrar =
        totalClientes - incobrables + state.adelantoProveedores;
    final totalDisponible = state.caja + state.reservas + state.cuentasAhorro;
    final totalActivosCorrientes =
        totalCuentasXCobrar + totalDisponible + totalInventario;
    final totalActivos = totalActivosFijos + totalActivosCorrientes;
    final patrimonio = totalActivos - totalPasivos;
    final totalVentasMensuales = ventasAnuales / 12;
    final totalVentasDiarias = ventasDiarias * 4;
    final nivelProduccion =
        sumar(state.nivelProduccion, (f) => f.totalMensualProduccion);
    final ventasContado = calcularVentasDeContado(
      totalVentasMensuales: totalVentasMensuales,
      totalVentasDiarias: totalVentasDiarias,
      nivelProduccion: nivelProduccion,
    );
    final recuperaciones = sumar(state.cuentasPorCobrar, (f) => f.abonoCredito);
    final costoVentaPorcentaje = costoVentaPromedioNi(state.inventario);
    final totalIngresos = (ventasContado + recuperaciones).round();
    final utilidadBruta = totalIngresos - totalIngresos * costoVentaPorcentaje;
    final subContratos = sumar(state.costoDePersonal, (f) => f.salarioMensual);
    final totalCostosOperativos = subContratos +
        state.gastosPersonalAlimentacion +
        state.alquilerlocal +
        state.agua +
        state.combustible +
        state.transporte +
        state.pagoCuotaCredito +
        state.impuesto +
        state.otros;
    final resultadoLiquido = utilidadBruta - totalCostosOperativos;
    final totalConsumoFamiliar = state.alimentacionFam +
        state.educacionFam +
        state.aguaFam +
        state.alquilerFam +
        state.aseoLimpiezaFam +
        state.vestimentaCalzadoFam +
        state.transporteFam +
        state.otrosGastosFam +
        state.pagoCreditosFam;

    return ActualizarAnalisisNuevaMayorMilNiRequest(
      database: LocalStorage().database,
      numeroSolicitud: state.numeroSolicitud,
      campos: {
        'AlimentacionFam': state.alimentacionFam,
        'EducacionFam': state.educacionFam,
        'AguaFam': state.aguaFam,
        'AlquilerFam': state.alquilerFam,
        'AseoLimpiezaFam': state.aseoLimpiezaFam,
        'VestimentaCalzadoFam': state.vestimentaCalzadoFam,
        'TransporteFam': state.transporteFam,
        'OtrosGastosFam': state.otrosGastosFam,
        'PagoCreditosFam': state.pagoCreditosFam,
        'NumeroLicencia': state.numeroLicencia,
        'NombreInstitucionLicencia': state.nombreInstitucionLicencia,
        'FechaEmisionLicencia': DateTime.tryParse(state.fechaEmisionLicencia),
        'FechaVencimientoLicencia':
            DateTime.tryParse(state.fechaVencimientoLicencia),
        'TotalCostoPersonal': state.totalCostoPersonal,
        'TotalUltimaCompra': state.totalUltimaCompra,
        'TotalVentasMensualSegunNumClientes':
            state.totalVentasMensualSegunNumClientes,
        'PorcentajeProdAltaRotacion': state.porcentajeProdAltaRotacion,
        'ValorAltaRotacion': state.valorAltaRotacion,
        'PorcentajeProdBajaRotacion': state.porcentajeProdBajaRotacion,
        'ValorBajaRotacion': state.valorBajaRotacion,
        'Caja': state.caja,
        'Reservas': state.reservas,
        'CuentasAhorro': state.cuentasAhorro,
        'AdelantoProveedores': state.adelantoProveedores,
        'GastosPersonalAlimentacion': state.gastosPersonalAlimentacion,
        'Alquilerlocal': state.alquilerlocal,
        'Agua': state.agua,
        'Combustible': state.combustible,
        'Transporte': state.transporte,
        'PagoCuotaCredito': state.pagoCuotaCredito,
        'Impuesto': state.impuesto,
        'Otros': state.otros,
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
        'TotalIngresosFueraNegocio': ingresosFueraNegocio,
        'TotalConsumoFamiliar': totalConsumoFamiliar,
        'IngresoAnual': ventasAnuales,
        'SemanasBuenas': semanas.bueno,
        'SemanasNormales': semanas.normal,
        'SemanasMalas': semanas.malo,
        'TotalComprasMensuales': comprasMensuales,
        'TotalVentasSegunCompras': nivelProduccion,
        'DiasBuenosVenta': dias.bueno,
        'DiasNormalesVenta': dias.normal,
        'DiasMalosVenta': dias.malo,
        'TotalVentasDiarias': totalVentasDiarias,
        'TotalVentasMensuales': totalVentasMensuales,
        'TotalAbono': recuperaciones,
        'TotalVentasSegunNivelProduccion': nivelProduccion,
        'TotalDisponibleActivo': totalDisponible,
        'Incobrables': incobrables,
        'TotalClientes': totalClientes,
        'TotalCuentasXCobrar': totalCuentasXCobrar,
        'TotalInventario': totalInventario,
        'TotalActivosCorrientes': totalActivosCorrientes,
        'TotalActivosFijos': totalActivosFijos,
        'TotalActivos': totalActivos,
        'TotalProveedoresAdelantos': totalProveedores,
        'TotalCreditosInstAmigos': totalOtrosCreditos,
        'TotalPasivos': totalPasivos,
        'Patrimonio': patrimonio,
        'PasivosMasPatrimonio': totalPasivos + patrimonio,
        'VentasContado': ventasContado,
        'Recuperaciones': recuperaciones,
        'TotalIngresos': totalIngresos,
        'CostoVentaProduccion': nivelProduccion,
        'UtilidadBruta': utilidadBruta,
        'SubContratos': subContratos,
        'TotalCostosOperativos': totalCostosOperativos,
        'ResultadoLiquido': resultadoLiquido,
        'ConsumoFamiliar': totalConsumoFamiliar,
        'IngresosFueraNegocio': ingresosFueraNegocio,
        'SaldoDisponibleUF':
            resultadoLiquido - totalConsumoFamiliar + ingresosFueraNegocio,
        'CostoVentaPorcentaje': costoVentaPorcentaje,
      },
      cicloVentaMensual: state.cicloVentaMensual,
      cicloVentaDiaria: state.cicloVentaDiaria,
      cicloDeComprasSemanales: state.cicloDeComprasSemanales,
      nivelProduccion: state.nivelProduccion,
      cuentasPorCobrar: state.cuentasPorCobrar,
      comprasProveedorArticulo: state.comprasProveedorArticulo,
      costoDePersonal: state.costoDePersonal,
      ingresosFamiliaresFueraNegocio: state.ingresosFamiliaresFueraNegocio,
      otrosCreditos: state.otrosCreditos,
      inventario: state.inventario,
      pasivos: state.pasivos,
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
      await _repository.actualizarAnalisisNuevaMayorMil(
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
