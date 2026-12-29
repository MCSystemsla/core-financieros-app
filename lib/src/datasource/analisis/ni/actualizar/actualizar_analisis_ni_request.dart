/// Bodies de los `PATCH` de actualización de análisis de Nicaragua.
///
/// `campos` trae los campos simples con su nombre de columna del backend
/// (`Caja`, `NombreReferencia1`, …); `toJson` deja solo los que acepta el
/// `update.schema.ts` del tipo, sin auditoría ni vacíos (ver `camposPatchNi`).
/// Las filas hijas van tipadas porque llevan su `ID`.
///
/// `_sinCamposEliminados` se aplica además en el endpoint, como en los `POST`.
library;

import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_filas_ni.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_ni_body.dart';

const _camposMenorMilNi = <String>{
  'Caja',
  'Banco',
  'CuentasXCobrar',
  'Inventario',
  'OtrosActivos',
  'TotalAC',
  'ActivoFijo',
  'TotalActivo',
  'Proveedores',
  'CuentasXPagar',
  'OtrasDeudas',
  'TotalPasivo',
  'Capital',
  'PasivoCapital',
  'VentasContado',
  'Recuperaciones',
  'OtrosIngresos',
  'GastosUnidadFamiliar',
  'TotalIngresos',
  'CostoVentaPorcentaje',
  'CostoVenta',
  'GastosOperativos',
  'MargenBrutoNegocio',
  'DisponidadFamiliar',
  'DPPPorcentaje',
  'DPP',
  'NumeroRUC',
  'NombreInstitucionRUC',
  'FechaEmisionRUC',
  'FechaVencimientoRUC',
  'NumeroMatricula',
  'NombreInstitucionMatricula',
  'FechaEmisionMatricula',
  'FechaVencimientoMatricula',
  'NumeroLicencia',
  'NombreInstitucionLicencia',
  'FechaEmisionLicencia',
  'FechaVencimientoLicencia',
  'IngresoAnual',
  ...camposClientesProveedoresNi,
  ...camposReferenciasNi,
};

/// Nueva menor y represtamo, menor a mil
/// (`PATCH /cartera/analisis/nueva-menor/menor-mil` y
/// `PATCH /cartera/analisis/represtamo/menor-mil`).
///
/// El inventario va en `InventarioTB`. Represtamo no acepta el campo simple
/// `Inventario` (`update.schema.ts` lo omite), así que no se envía.
class ActualizarAnalisisMenorMilNiRequest {
  final String database;
  final int numeroSolicitud;
  final bool esReprestamo;
  final Map<String, dynamic> campos;
  final List<InventarioActualizarNi> inventarioTb;

  const ActualizarAnalisisMenorMilNiRequest({
    required this.database,
    required this.numeroSolicitud,
    required this.esReprestamo,
    required this.campos,
    this.inventarioTb = const [],
  });

  Set<String> get _permitidos => esReprestamo
      ? (Set.of(_camposMenorMilNi)..remove('Inventario'))
      : _camposMenorMilNi;

  Map<String, dynamic> toJson() => {
        ...camposPatchNi(campos, _permitidos),
        'database': database,
        'NumeroSolicitud': numeroSolicitud,
        'InventarioTB': inventarioTb.map((f) => f.toJson()).toList(),
      };
}

const _camposAsalariadoNi = <String>{
  'Activo',
  'CuentasXCobrar',
  'ValoresAcciones',
  'MenajeHogar',
  'Vehiculo',
  'Maquinaria',
  'BienesInmuebles',
  'TotalActivo',
  'CuentasXPagar',
  'PrestamoBancoCP',
  'PrestamoBancoLP',
  'OtrasCuentasXPagar',
  'TotalPasivo',
  'Patrimonio',
  'PasivoPatrimonio',
  'IngresoNetoSalario',
  'OtrosIngresos',
  'TotalIngresos',
  'Alimentacion',
  'Educacion',
  'ServiciosBasicos',
  'AseoLimpieza',
  'VestimentaCalzado',
  'TransporteCombustibleMtto',
  'Imprevistos',
  'AmortizacionesDeudas',
  'OtrosEgresos',
  'TotalEgresos',
  'Disponible',
  ...camposReferenciasNi,
};

/// Asalariado (`PATCH /cartera/analisis/asalariado`): el body del `POST` sin
/// auditoría. No tiene filas hijas.
class ActualizarAnalisisAsalariadoNiRequest {
  final String database;
  final int numeroSolicitud;
  final Map<String, dynamic> campos;

  const ActualizarAnalisisAsalariadoNiRequest({
    required this.database,
    required this.numeroSolicitud,
    required this.campos,
  });

  Map<String, dynamic> toJson() => {
        ...camposPatchNi(campos, _camposAsalariadoNi),
        'database': database,
        'NumeroSolicitud': numeroSolicitud,
      };
}

const _camposNuevaMayorMilNi = <String>{
  'TotalIngresosFueraNegocio',
  'AlimentacionFam',
  'EducacionFam',
  'AguaFam',
  'AlquilerFam',
  'AseoLimpiezaFam',
  'VestimentaCalzadoFam',
  'TransporteFam',
  'OtrosGastosFam',
  'PagoCreditosFam',
  'TotalConsumoFamiliar',
  'NumeroLicencia',
  'NombreInstitucionLicencia',
  'FechaEmisionLicencia',
  'FechaVencimientoLicencia',
  'IngresoAnual',
  'SemanasBuenas',
  'SemanasNormales',
  'SemanasMalas',
  'TotalComprasMensuales',
  'TotalVentasSegunCompras',
  'TotalCostoPersonal',
  'TotalUltimaCompra',
  'DiasBuenosVenta',
  'DiasNormalesVenta',
  'DiasMalosVenta',
  'TotalVentasDiarias',
  'TotalVentasMensuales',
  'TotalAbono',
  'TotalVentasMensualSegunNumClientes',
  'TotalVentasSegunNivelProduccion',
  'PorcentajeProdAltaRotacion',
  'ValorAltaRotacion',
  'PorcentajeProdBajaRotacion',
  'ValorBajaRotacion',
  'Caja',
  'Reservas',
  'CuentasAhorro',
  'TotalDisponibleActivo',
  'Incobrables',
  'TotalClientes',
  'AdelantoProveedores',
  'TotalCuentasXCobrar',
  'TotalInventario',
  'TotalActivosCorrientes',
  'TotalActivosFijos',
  'TotalActivos',
  'TotalProveedoresAdelantos',
  'TotalCreditosInstAmigos',
  'TotalPasivos',
  'Patrimonio',
  'PasivosMasPatrimonio',
  'VentasContado',
  'Recuperaciones',
  'TotalIngresos',
  'CostoVentaProduccion',
  'UtilidadBruta',
  'GastosPersonalAlimentacion',
  'SubContratos',
  'Alquilerlocal',
  'Agua',
  'Combustible',
  'Transporte',
  'PagoCuotaCredito',
  'Impuesto',
  'Otros',
  'TotalCostosOperativos',
  'ResultadoLiquido',
  'ConsumoFamiliar',
  'IngresosFueraNegocio',
  'SaldoDisponibleUF',
  'CostoVentaPorcentaje',
  ...camposClientesProveedoresNi,
  ...camposReferenciasNi,
};

/// Nueva menor, mayor a mil (`PATCH /cartera/analisis/nueva-menor/mayor-mil`).
/// Los 3 ciclos son obligatorios y llevan sus `IDs`.
class ActualizarAnalisisNuevaMayorMilNiRequest {
  final String database;
  final int numeroSolicitud;
  final Map<String, dynamic> campos;
  final CicloActualizarNi cicloVentaMensual;
  final CicloActualizarNi cicloVentaDiaria;
  final CicloActualizarNi cicloDeComprasSemanales;
  final List<NivelProduccionActualizarNi> nivelProduccion;
  final List<ClienteCreditoActualizarNi> cuentasPorCobrar;
  final List<CompraProveedorActualizarNi> comprasProveedorArticulo;
  final List<CostoPersonalActualizarNi> costoDePersonal;
  final List<IngresoFamiliarActualizarNi> ingresosFamiliaresFueraNegocio;
  final List<NombreMontoActualizarNi> otrosCreditos;
  final List<InventarioActualizarNi> inventario;
  final List<NombreMontoActualizarNi> pasivos;
  final List<NombreMontoActualizarNi> activos;

  const ActualizarAnalisisNuevaMayorMilNiRequest({
    required this.database,
    required this.numeroSolicitud,
    required this.campos,
    required this.cicloVentaMensual,
    required this.cicloVentaDiaria,
    required this.cicloDeComprasSemanales,
    this.nivelProduccion = const [],
    this.cuentasPorCobrar = const [],
    this.comprasProveedorArticulo = const [],
    this.costoDePersonal = const [],
    this.ingresosFamiliaresFueraNegocio = const [],
    this.otrosCreditos = const [],
    this.inventario = const [],
    this.pasivos = const [],
    this.activos = const [],
  });

  Map<String, dynamic> toJson() => {
        ...camposPatchNi(campos, _camposNuevaMayorMilNi),
        'database': database,
        'NumeroSolicitud': numeroSolicitud,
        'CicloVentaMensual': cicloVentaMensual.toJson(),
        'CicloVentaDiaria': cicloVentaDiaria.toJson(),
        'CicloDeComprasSemanales': cicloDeComprasSemanales.toJson(),
        'NivelProduccion': nivelProduccion.map((f) => f.toJson()).toList(),
        'CuentasPorCobrar': cuentasPorCobrar.map((f) => f.toJson()).toList(),
        'ComprasProveedorArticulo':
            comprasProveedorArticulo.map((f) => f.toJson()).toList(),
        'CostoDePersonal': costoDePersonal.map((f) => f.toJson()).toList(),
        'IngresosFamilaresFueraNegocio':
            ingresosFamiliaresFueraNegocio.map((f) => f.toJson()).toList(),
        'OtrosCreditos': otrosCreditos.map((f) => f.toJson()).toList(),
        'Inventario': inventario.map((f) => f.toJson()).toList(),
        'Pasivos': pasivos.map((f) => f.toJson()).toList(),
        'Activos': activos.map((f) => f.toJson()).toList(),
      };
}

const _camposReprestamoMayorMilNi = <String>{
  'DiasBuenosVenta',
  'DiasNormalesVenta',
  'DiasMalosVenta',
  'TotalVentasDiarias',
  'TotalVentasMensuales',
  'SemanasBuenas',
  'SemanasNormales',
  'SemanasMalas',
  'TotalComprasMensuales',
  'VentasMensualesCompras',
  'VentasMensualesProduccion',
  'Caja',
  'Reservas',
  'CuentasAhorro',
  'TotalDisponibleActivo',
  'AdelantoProveedores',
  'Incobrables',
  'TotalCuentasXCobrar',
  'TotalInventario',
  'TotalActivosFijos',
  'TotalActivos',
  'Proveedores',
  'AdelantoClientes',
  'ProveedoresAdelantosOtros',
  'CreditosInstFinancieras',
  'PrestamosAmigos',
  'TotalInstFinancierasAmigosOtros',
  'TotalPasivos',
  'Patrimonio',
  'PasivosMasPatrimonio',
  'VentasContado',
  'Recuperaciones',
  'TotalIngresos',
  'CostoVentaProduccionValor',
  'CostoVentaProduccion',
  'GastosPersonalAlimentacion',
  'SubContratos',
  'Alquilerlocal',
  'AguaElectricidad',
  'Combustible',
  'Transporte',
  'PagoCuotaCredito',
  'Impuesto',
  'Otros',
  'TotalCostosOperativos',
  'ResultadoLiquido',
  'Alimentacion',
  'Educacion',
  'AguaElectricidadGas',
  'AlquilerFamiliar',
  'AseoLimpieza',
  'VestimentaCalzado',
  'TransporteFamiliar',
  'OtrosGastosImprevistos',
  'PagoCreditosPrivados',
  'TotalConsumoFamiliar',
  'IngresosFueraNegocio',
  'SaldoDisponibleUF',
  'DestinoExcedentes',
  'NumeroLicencia',
  'NombreInstitucionLicencia',
  'FechaEmisionLicencia',
  'FechaVencimientoLicencia',
  'NumeroRUC',
  'NombreInstitucionRUC',
  'FechaEmisionRUC',
  'NumeroMatricula',
  'NombreInstitucionMatricula',
  'FechaEmisionMatricula',
  'IngresoAnual',
  ...camposClientesProveedoresNi,
  ...camposReferenciasNi,
};

/// Represtamo, mayor a mil (`PATCH /cartera/analisis/represtamo/mayor-mil`).
/// Los 3 ciclos son obligatorios y llevan sus `IDs`. Sus cuentas por cobrar son
/// filas `Cliente` + `Monto`.
class ActualizarAnalisisReprestamoMayorMilNiRequest {
  final String database;
  final int numeroSolicitud;
  final Map<String, dynamic> campos;
  final CicloActualizarNi cicloVentaMensual;
  final CicloActualizarNi cicloVentaDiaria;
  final CicloActualizarNi cicloDeComprasSemanales;
  final List<NivelProduccionActualizarNi> nivelProduccion;
  final List<CompraProveedorActualizarNi> comprasProveedorArticulo;
  final List<InventarioActualizarNi> inventario;
  final List<NombreMontoActualizarNi> cuentasPorCobrar;
  final List<NombreMontoActualizarNi> activos;

  const ActualizarAnalisisReprestamoMayorMilNiRequest({
    required this.database,
    required this.numeroSolicitud,
    required this.campos,
    required this.cicloVentaMensual,
    required this.cicloVentaDiaria,
    required this.cicloDeComprasSemanales,
    this.nivelProduccion = const [],
    this.comprasProveedorArticulo = const [],
    this.inventario = const [],
    this.cuentasPorCobrar = const [],
    this.activos = const [],
  });

  Map<String, dynamic> toJson() => {
        ...camposPatchNi(campos, _camposReprestamoMayorMilNi),
        'database': database,
        'NumeroSolicitud': numeroSolicitud,
        'CicloVentaMensual': cicloVentaMensual.toJson(),
        'CicloVentaDiaria': cicloVentaDiaria.toJson(),
        'CicloDeComprasSemanales': cicloDeComprasSemanales.toJson(),
        'NivelProduccion': nivelProduccion.map((f) => f.toJson()).toList(),
        'ComprasProveedorArticulo':
            comprasProveedorArticulo.map((f) => f.toJson()).toList(),
        'Inventario': inventario.map((f) => f.toJson()).toList(),
        'CuentasPorCobrar': cuentasPorCobrar.map((f) => f.toJson()).toList(),
        'Activos': activos.map((f) => f.toJson()).toList(),
      };
}
