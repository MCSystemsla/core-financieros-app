import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_data_ni_comun.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_data_ni_parse.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_mayor_mil_filas_ni.dart';

/// `data` del `GET data-by-number` para represtamo mayor a mil
/// (`ScrAnalisisSolicitudReprestamoMayorMil` y sus tablas hijas). La fila
/// principal no trae `ID`; las hijas sí traen el `ID` de cada fila.
class AnalisisReprestamoMayorMilDataNi {
  final int? numeroSolicitud;

  // Ciclos y totales de ventas y compras.
  final num? diasBuenosVenta;
  final num? diasNormalesVenta;
  final num? diasMalosVenta;
  final num? totalVentasDiarias;
  final num? totalVentasMensuales;
  final num? semanasBuenas;
  final num? semanasNormales;
  final num? semanasMalas;
  final num? totalComprasMensuales;
  final num? ventasMensualesCompras;
  final num? ventasMensualesProduccion;

  // Balance general.
  final num? caja;
  final num? reservas;
  final num? cuentasAhorro;
  final num? totalDisponibleActivo;
  final num? adelantoProveedores;
  final num? incobrables;
  final num? totalCuentasXCobrar;
  final num? totalInventario;
  final num? totalActivosFijos;
  final num? totalActivos;
  final num? proveedores;
  final num? adelantoClientes;
  final num? proveedoresAdelantosOtros;
  final num? creditosInstFinancieras;
  final num? prestamosAmigos;
  final num? totalInstFinancierasAmigosOtros;
  final num? totalPasivos;
  final num? patrimonio;
  final num? pasivosMasPatrimonio;

  // Estado de resultado.
  final num? ventasContado;
  final num? recuperaciones;
  final num? totalIngresos;
  final num? costoVentaProduccionValor;
  final num? costoVentaProduccion;
  final num? gastosPersonalAlimentacion;
  final num? subContratos;
  final num? alquilerLocal;
  final num? aguaElectricidad;
  final num? combustible;
  final num? transporte;
  final num? pagoCuotaCredito;
  final num? impuesto;
  final num? otros;
  final num? totalCostosOperativos;
  final num? resultadoLiquido;

  // Consumo familiar.
  final num? alimentacion;
  final num? educacion;
  final num? aguaElectricidadGas;
  final num? alquilerFamiliar;
  final num? aseoLimpieza;
  final num? vestimentaCalzado;
  final num? transporteFamiliar;
  final num? otrosGastosImprevistos;
  final num? pagoCreditosPrivados;
  final num? totalConsumoFamiliar;
  final num? ingresosFueraNegocio;
  final num? saldoDisponibleUf;
  final String? destinoExcedentes;

  // Constancias y licencias.
  final String? numeroLicencia;
  final String? nombreInstitucionLicencia;
  final DateTime? fechaEmisionLicencia;
  final DateTime? fechaVencimientoLicencia;
  final num? ingresoAnual;
  final List<String?> clientes;
  final List<String?> proveedoresPrincipales;

  final List<ReferenciaAnalisisDataNi> referencias;

  // Filas hijas.
  final CicloAnalisisDataNi? cicloVentaMensual;
  final CicloAnalisisDataNi? cicloVentaDiaria;
  final CicloAnalisisDataNi? cicloDeComprasSemanales;
  final List<NivelProduccionDataNi> nivelProduccion;
  final List<CompraProveedorArticuloDataNi> comprasProveedorArticulo;
  final List<InventarioAnalisisDataNi> inventario;
  final List<NombreMontoDataNi> cuentasPorCobrar;
  final List<NombreMontoDataNi> activos;

  const AnalisisReprestamoMayorMilDataNi({
    this.numeroSolicitud,
    this.diasBuenosVenta,
    this.diasNormalesVenta,
    this.diasMalosVenta,
    this.totalVentasDiarias,
    this.totalVentasMensuales,
    this.semanasBuenas,
    this.semanasNormales,
    this.semanasMalas,
    this.totalComprasMensuales,
    this.ventasMensualesCompras,
    this.ventasMensualesProduccion,
    this.caja,
    this.reservas,
    this.cuentasAhorro,
    this.totalDisponibleActivo,
    this.adelantoProveedores,
    this.incobrables,
    this.totalCuentasXCobrar,
    this.totalInventario,
    this.totalActivosFijos,
    this.totalActivos,
    this.proveedores,
    this.adelantoClientes,
    this.proveedoresAdelantosOtros,
    this.creditosInstFinancieras,
    this.prestamosAmigos,
    this.totalInstFinancierasAmigosOtros,
    this.totalPasivos,
    this.patrimonio,
    this.pasivosMasPatrimonio,
    this.ventasContado,
    this.recuperaciones,
    this.totalIngresos,
    this.costoVentaProduccionValor,
    this.costoVentaProduccion,
    this.gastosPersonalAlimentacion,
    this.subContratos,
    this.alquilerLocal,
    this.aguaElectricidad,
    this.combustible,
    this.transporte,
    this.pagoCuotaCredito,
    this.impuesto,
    this.otros,
    this.totalCostosOperativos,
    this.resultadoLiquido,
    this.alimentacion,
    this.educacion,
    this.aguaElectricidadGas,
    this.alquilerFamiliar,
    this.aseoLimpieza,
    this.vestimentaCalzado,
    this.transporteFamiliar,
    this.otrosGastosImprevistos,
    this.pagoCreditosPrivados,
    this.totalConsumoFamiliar,
    this.ingresosFueraNegocio,
    this.saldoDisponibleUf,
    this.destinoExcedentes,
    this.numeroLicencia,
    this.nombreInstitucionLicencia,
    this.fechaEmisionLicencia,
    this.fechaVencimientoLicencia,
    this.ingresoAnual,
    this.clientes = const [],
    this.proveedoresPrincipales = const [],
    this.referencias = const [],
    this.cicloVentaMensual,
    this.cicloVentaDiaria,
    this.cicloDeComprasSemanales,
    this.nivelProduccion = const [],
    this.comprasProveedorArticulo = const [],
    this.inventario = const [],
    this.cuentasPorCobrar = const [],
    this.activos = const [],
  });

  factory AnalisisReprestamoMayorMilDataNi.fromJson(
    Map<String, dynamic> json,
  ) =>
      AnalisisReprestamoMayorMilDataNi(
        numeroSolicitud: enteroNi(json['NumeroSolicitud']),
        diasBuenosVenta: numeroNi(json['DiasBuenosVenta']),
        diasNormalesVenta: numeroNi(json['DiasNormalesVenta']),
        diasMalosVenta: numeroNi(json['DiasMalosVenta']),
        totalVentasDiarias: numeroNi(json['TotalVentasDiarias']),
        totalVentasMensuales: numeroNi(json['TotalVentasMensuales']),
        semanasBuenas: numeroNi(json['SemanasBuenas']),
        semanasNormales: numeroNi(json['SemanasNormales']),
        semanasMalas: numeroNi(json['SemanasMalas']),
        totalComprasMensuales: numeroNi(json['TotalComprasMensuales']),
        ventasMensualesCompras: numeroNi(json['VentasMensualesCompras']),
        ventasMensualesProduccion: numeroNi(json['VentasMensualesProduccion']),
        caja: numeroNi(json['Caja']),
        reservas: numeroNi(json['Reservas']),
        cuentasAhorro: numeroNi(json['CuentasAhorro']),
        totalDisponibleActivo: numeroNi(json['TotalDisponibleActivo']),
        adelantoProveedores: numeroNi(json['AdelantoProveedores']),
        incobrables: numeroNi(json['Incobrables']),
        totalCuentasXCobrar: numeroNi(json['TotalCuentasXCobrar']),
        totalInventario: numeroNi(json['TotalInventario']),
        totalActivosFijos: numeroNi(json['TotalActivosFijos']),
        totalActivos: numeroNi(json['TotalActivos']),
        proveedores: numeroNi(json['Proveedores']),
        adelantoClientes: numeroNi(json['AdelantoClientes']),
        proveedoresAdelantosOtros: numeroNi(json['ProveedoresAdelantosOtros']),
        creditosInstFinancieras: numeroNi(json['CreditosInstFinancieras']),
        prestamosAmigos: numeroNi(json['PrestamosAmigos']),
        totalInstFinancierasAmigosOtros:
            numeroNi(json['TotalInstFinancierasAmigosOtros']),
        totalPasivos: numeroNi(json['TotalPasivos']),
        patrimonio: numeroNi(json['Patrimonio']),
        pasivosMasPatrimonio: numeroNi(json['PasivosMasPatrimonio']),
        ventasContado: numeroNi(json['VentasContado']),
        recuperaciones: numeroNi(json['Recuperaciones']),
        totalIngresos: numeroNi(json['TotalIngresos']),
        costoVentaProduccionValor: numeroNi(json['CostoVentaProduccionValor']),
        costoVentaProduccion: numeroNi(json['CostoVentaProduccion']),
        gastosPersonalAlimentacion:
            numeroNi(json['GastosPersonalAlimentacion']),
        subContratos: numeroNi(json['SubContratos']),
        alquilerLocal: numeroNi(json['Alquilerlocal']),
        aguaElectricidad: numeroNi(json['AguaElectricidad']),
        combustible: numeroNi(json['Combustible']),
        transporte: numeroNi(json['Transporte']),
        pagoCuotaCredito: numeroNi(json['PagoCuotaCredito']),
        impuesto: numeroNi(json['Impuesto']),
        otros: numeroNi(json['Otros']),
        totalCostosOperativos: numeroNi(json['TotalCostosOperativos']),
        resultadoLiquido: numeroNi(json['ResultadoLiquido']),
        alimentacion: numeroNi(json['Alimentacion']),
        educacion: numeroNi(json['Educacion']),
        aguaElectricidadGas: numeroNi(json['AguaElectricidadGas']),
        alquilerFamiliar: numeroNi(json['AlquilerFamiliar']),
        aseoLimpieza: numeroNi(json['AseoLimpieza']),
        vestimentaCalzado: numeroNi(json['VestimentaCalzado']),
        transporteFamiliar: numeroNi(json['TransporteFamiliar']),
        otrosGastosImprevistos: numeroNi(json['OtrosGastosImprevistos']),
        pagoCreditosPrivados: numeroNi(json['PagoCreditosPrivados']),
        totalConsumoFamiliar: numeroNi(json['TotalConsumoFamiliar']),
        ingresosFueraNegocio: numeroNi(json['IngresosFueraNegocio']),
        saldoDisponibleUf: numeroNi(json['SaldoDisponibleUF']),
        destinoExcedentes: textoNi(json['DestinoExcedentes']),
        numeroLicencia: textoNi(json['NumeroLicencia']),
        nombreInstitucionLicencia: textoNi(json['NombreInstitucionLicencia']),
        fechaEmisionLicencia: fechaNi(json['FechaEmisionLicencia']),
        fechaVencimientoLicencia: fechaNi(json['FechaVencimientoLicencia']),
        ingresoAnual: numeroNi(json['IngresoAnual']),
        clientes: clientesAnalisisNi(json),
        proveedoresPrincipales: proveedoresAnalisisNi(json),
        referencias: referenciasAnalisisNi(json),
        cicloVentaMensual:
            CicloAnalisisDataNi.ventaMensual(json['CicloVentaMensual']),
        cicloVentaDiaria:
            CicloAnalisisDataNi.ventaDiaria(json['CicloVentaDiaria']),
        cicloDeComprasSemanales:
            CicloAnalisisDataNi.compraSemanal(json['CicloDeComprasSemanales']),
        nivelProduccion:
            filasNi(json['NivelProduccion'], NivelProduccionDataNi.fromJson),
        comprasProveedorArticulo: filasNi(
          json['ComprasProveedorArticulo'],
          CompraProveedorArticuloDataNi.fromJson,
        ),
        inventario:
            filasNi(json['Inventario'], InventarioAnalisisDataNi.fromJson),
        cuentasPorCobrar: filasNi(
          json['CuentasPorCobrar'],
          (fila) => NombreMontoDataNi.fromJson(fila, claveNombre: 'Cliente'),
        ),
        activos: filasNi(
          json['Activos'],
          (fila) =>
              NombreMontoDataNi.fromJson(fila, claveNombre: 'NombreActivo'),
        ),
      );
}
