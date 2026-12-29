import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_data_ni_comun.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_data_ni_parse.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_mayor_mil_filas_ni.dart';

/// `data` del `GET data-by-number` para nueva menor, mayor a mil
/// (`ScrAnalisisSolicitudNuevaMayorMil` y sus tablas hijas). La fila principal
/// no trae `ID` ni `NumeroSolicitud`; las hijas sí traen el `ID` de cada fila.
class AnalisisNuevaMayorMilDataNi {
  // Consumo familiar e ingresos fuera del negocio.
  final num? totalIngresosFueraNegocio;
  final num? alimentacionFam;
  final num? educacionFam;
  final num? aguaFam;
  final num? alquilerFam;
  final num? aseoLimpiezaFam;
  final num? vestimentaCalzadoFam;
  final num? transporteFam;
  final num? otrosGastosFam;
  final num? pagoCreditosFam;
  final num? totalConsumoFamiliar;

  // Constancias y licencias.
  final String? numeroLicencia;
  final String? nombreInstitucionLicencia;
  final DateTime? fechaEmisionLicencia;
  final DateTime? fechaVencimientoLicencia;
  final num? ingresoAnual;
  final List<String?> clientes;
  final List<String?> proveedoresPrincipales;

  // Ciclos y totales de ventas y compras.
  final num? semanasBuenas;
  final num? semanasNormales;
  final num? semanasMalas;
  final num? totalComprasMensuales;
  final num? totalVentasSegunCompras;
  final num? totalCostoPersonal;
  final num? totalUltimaCompra;
  final num? diasBuenosVenta;
  final num? diasNormalesVenta;
  final num? diasMalosVenta;
  final num? totalVentasDiarias;
  final num? totalVentasMensuales;
  final num? totalAbono;
  final num? totalVentasMensualSegunNumClientes;
  final num? totalVentasSegunNivelProduccion;
  final num? porcentajeProdAltaRotacion;
  final num? valorAltaRotacion;
  final num? porcentajeProdBajaRotacion;
  final num? valorBajaRotacion;

  // Balance general.
  final num? caja;
  final num? reservas;
  final num? cuentasAhorro;
  final num? totalDisponibleActivo;
  final num? incobrables;
  final num? totalClientes;
  final num? adelantoProveedores;
  final num? totalCuentasXCobrar;
  final num? totalInventario;
  final num? totalActivosCorrientes;
  final num? totalActivosFijos;
  final num? totalActivos;
  final num? totalProveedoresAdelantos;
  final num? totalCreditosInstAmigos;
  final num? totalPasivos;
  final num? patrimonio;
  final num? pasivosMasPatrimonio;

  // Estado de resultado.
  final num? ventasContado;
  final num? recuperaciones;
  final num? totalIngresos;
  final num? costoVentaProduccion;
  final num? utilidadBruta;
  final num? gastosPersonalAlimentacion;
  final num? subContratos;
  final num? alquilerLocal;
  final num? agua;
  final num? combustible;
  final num? transporte;
  final num? pagoCuotaCredito;
  final num? impuesto;
  final num? otros;
  final num? totalCostosOperativos;
  final num? resultadoLiquido;
  final num? consumoFamiliar;
  final num? ingresosFueraNegocio;
  final num? saldoDisponibleUf;
  final num? costoVentaPorcentaje;

  final List<ReferenciaAnalisisDataNi> referencias;

  // Filas hijas.
  final CicloAnalisisDataNi? cicloVentaMensual;
  final CicloAnalisisDataNi? cicloVentaDiaria;
  final CicloAnalisisDataNi? cicloDeComprasSemanales;
  final List<NivelProduccionDataNi> nivelProduccion;
  final List<ClienteCreditoDataNi> cuentasPorCobrar;
  final List<CompraProveedorArticuloDataNi> comprasProveedorArticulo;
  final List<CostoPersonalDataNi> costoDePersonal;
  final List<IngresoFamiliarDataNi> ingresosFamiliaresFueraNegocio;
  final List<NombreMontoDataNi> otrosCreditos;
  final List<InventarioAnalisisDataNi> inventario;
  final List<NombreMontoDataNi> pasivos;
  final List<NombreMontoDataNi> activos;

  const AnalisisNuevaMayorMilDataNi({
    this.totalIngresosFueraNegocio,
    this.alimentacionFam,
    this.educacionFam,
    this.aguaFam,
    this.alquilerFam,
    this.aseoLimpiezaFam,
    this.vestimentaCalzadoFam,
    this.transporteFam,
    this.otrosGastosFam,
    this.pagoCreditosFam,
    this.totalConsumoFamiliar,
    this.numeroLicencia,
    this.nombreInstitucionLicencia,
    this.fechaEmisionLicencia,
    this.fechaVencimientoLicencia,
    this.ingresoAnual,
    this.clientes = const [],
    this.proveedoresPrincipales = const [],
    this.semanasBuenas,
    this.semanasNormales,
    this.semanasMalas,
    this.totalComprasMensuales,
    this.totalVentasSegunCompras,
    this.totalCostoPersonal,
    this.totalUltimaCompra,
    this.diasBuenosVenta,
    this.diasNormalesVenta,
    this.diasMalosVenta,
    this.totalVentasDiarias,
    this.totalVentasMensuales,
    this.totalAbono,
    this.totalVentasMensualSegunNumClientes,
    this.totalVentasSegunNivelProduccion,
    this.porcentajeProdAltaRotacion,
    this.valorAltaRotacion,
    this.porcentajeProdBajaRotacion,
    this.valorBajaRotacion,
    this.caja,
    this.reservas,
    this.cuentasAhorro,
    this.totalDisponibleActivo,
    this.incobrables,
    this.totalClientes,
    this.adelantoProveedores,
    this.totalCuentasXCobrar,
    this.totalInventario,
    this.totalActivosCorrientes,
    this.totalActivosFijos,
    this.totalActivos,
    this.totalProveedoresAdelantos,
    this.totalCreditosInstAmigos,
    this.totalPasivos,
    this.patrimonio,
    this.pasivosMasPatrimonio,
    this.ventasContado,
    this.recuperaciones,
    this.totalIngresos,
    this.costoVentaProduccion,
    this.utilidadBruta,
    this.gastosPersonalAlimentacion,
    this.subContratos,
    this.alquilerLocal,
    this.agua,
    this.combustible,
    this.transporte,
    this.pagoCuotaCredito,
    this.impuesto,
    this.otros,
    this.totalCostosOperativos,
    this.resultadoLiquido,
    this.consumoFamiliar,
    this.ingresosFueraNegocio,
    this.saldoDisponibleUf,
    this.costoVentaPorcentaje,
    this.referencias = const [],
    this.cicloVentaMensual,
    this.cicloVentaDiaria,
    this.cicloDeComprasSemanales,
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

  factory AnalisisNuevaMayorMilDataNi.fromJson(Map<String, dynamic> json) =>
      AnalisisNuevaMayorMilDataNi(
        totalIngresosFueraNegocio: numeroNi(json['TotalIngresosFueraNegocio']),
        alimentacionFam: numeroNi(json['AlimentacionFam']),
        educacionFam: numeroNi(json['EducacionFam']),
        aguaFam: numeroNi(json['AguaFam']),
        alquilerFam: numeroNi(json['AlquilerFam']),
        aseoLimpiezaFam: numeroNi(json['AseoLimpiezaFam']),
        vestimentaCalzadoFam: numeroNi(json['VestimentaCalzadoFam']),
        transporteFam: numeroNi(json['TransporteFam']),
        otrosGastosFam: numeroNi(json['OtrosGastosFam']),
        pagoCreditosFam: numeroNi(json['PagoCreditosFam']),
        totalConsumoFamiliar: numeroNi(json['TotalConsumoFamiliar']),
        numeroLicencia: textoNi(json['NumeroLicencia']),
        nombreInstitucionLicencia: textoNi(json['NombreInstitucionLicencia']),
        fechaEmisionLicencia: fechaNi(json['FechaEmisionLicencia']),
        fechaVencimientoLicencia: fechaNi(json['FechaVencimientoLicencia']),
        ingresoAnual: numeroNi(json['IngresoAnual']),
        clientes: clientesAnalisisNi(json),
        proveedoresPrincipales: proveedoresAnalisisNi(json),
        semanasBuenas: numeroNi(json['SemanasBuenas']),
        semanasNormales: numeroNi(json['SemanasNormales']),
        semanasMalas: numeroNi(json['SemanasMalas']),
        totalComprasMensuales: numeroNi(json['TotalComprasMensuales']),
        totalVentasSegunCompras: numeroNi(json['TotalVentasSegunCompras']),
        totalCostoPersonal: numeroNi(json['TotalCostoPersonal']),
        totalUltimaCompra: numeroNi(json['TotalUltimaCompra']),
        diasBuenosVenta: numeroNi(json['DiasBuenosVenta']),
        diasNormalesVenta: numeroNi(json['DiasNormalesVenta']),
        diasMalosVenta: numeroNi(json['DiasMalosVenta']),
        totalVentasDiarias: numeroNi(json['TotalVentasDiarias']),
        totalVentasMensuales: numeroNi(json['TotalVentasMensuales']),
        totalAbono: numeroNi(json['TotalAbono']),
        totalVentasMensualSegunNumClientes:
            numeroNi(json['TotalVentasMensualSegunNumClientes']),
        totalVentasSegunNivelProduccion:
            numeroNi(json['TotalVentasSegunNivelProduccion']),
        porcentajeProdAltaRotacion:
            numeroNi(json['PorcentajeProdAltaRotacion']),
        valorAltaRotacion: numeroNi(json['ValorAltaRotacion']),
        porcentajeProdBajaRotacion:
            numeroNi(json['PorcentajeProdBajaRotacion']),
        valorBajaRotacion: numeroNi(json['ValorBajaRotacion']),
        caja: numeroNi(json['Caja']),
        reservas: numeroNi(json['Reservas']),
        cuentasAhorro: numeroNi(json['CuentasAhorro']),
        totalDisponibleActivo: numeroNi(json['TotalDisponibleActivo']),
        incobrables: numeroNi(json['Incobrables']),
        totalClientes: numeroNi(json['TotalClientes']),
        adelantoProveedores: numeroNi(json['AdelantoProveedores']),
        totalCuentasXCobrar: numeroNi(json['TotalCuentasXCobrar']),
        totalInventario: numeroNi(json['TotalInventario']),
        totalActivosCorrientes: numeroNi(json['TotalActivosCorrientes']),
        totalActivosFijos: numeroNi(json['TotalActivosFijos']),
        totalActivos: numeroNi(json['TotalActivos']),
        totalProveedoresAdelantos: numeroNi(json['TotalProveedoresAdelantos']),
        totalCreditosInstAmigos: numeroNi(json['TotalCreditosInstAmigos']),
        totalPasivos: numeroNi(json['TotalPasivos']),
        patrimonio: numeroNi(json['Patrimonio']),
        pasivosMasPatrimonio: numeroNi(json['PasivosMasPatrimonio']),
        ventasContado: numeroNi(json['VentasContado']),
        recuperaciones: numeroNi(json['Recuperaciones']),
        totalIngresos: numeroNi(json['TotalIngresos']),
        costoVentaProduccion: numeroNi(json['CostoVentaProduccion']),
        utilidadBruta: numeroNi(json['UtilidadBruta']),
        gastosPersonalAlimentacion:
            numeroNi(json['GastosPersonalAlimentacion']),
        subContratos: numeroNi(json['SubContratos']),
        alquilerLocal: numeroNi(json['Alquilerlocal']),
        agua: numeroNi(json['Agua']),
        combustible: numeroNi(json['Combustible']),
        transporte: numeroNi(json['Transporte']),
        pagoCuotaCredito: numeroNi(json['PagoCuotaCredito']),
        impuesto: numeroNi(json['Impuesto']),
        otros: numeroNi(json['Otros']),
        totalCostosOperativos: numeroNi(json['TotalCostosOperativos']),
        resultadoLiquido: numeroNi(json['ResultadoLiquido']),
        consumoFamiliar: numeroNi(json['ConsumoFamiliar']),
        ingresosFueraNegocio: numeroNi(json['IngresosFueraNegocio']),
        saldoDisponibleUf: numeroNi(json['SaldoDisponibleUF']),
        costoVentaPorcentaje: numeroNi(json['CostoVentaPorcentaje']),
        referencias: referenciasAnalisisNi(json),
        cicloVentaMensual:
            CicloAnalisisDataNi.ventaMensual(json['CicloVentaMensual']),
        cicloVentaDiaria:
            CicloAnalisisDataNi.ventaDiaria(json['CicloVentaDiaria']),
        cicloDeComprasSemanales:
            CicloAnalisisDataNi.compraSemanal(json['CicloDeComprasSemanales']),
        nivelProduccion:
            filasNi(json['NivelProduccion'], NivelProduccionDataNi.fromJson),
        cuentasPorCobrar:
            filasNi(json['CuentasPorCobrar'], ClienteCreditoDataNi.fromJson),
        comprasProveedorArticulo: filasNi(
          json['ComprasProveedorArticulo'],
          CompraProveedorArticuloDataNi.fromJson,
        ),
        costoDePersonal:
            filasNi(json['CostoDePersonal'], CostoPersonalDataNi.fromJson),
        ingresosFamiliaresFueraNegocio: filasNi(
          json['IngresosFamilaresFueraNegocio'],
          IngresoFamiliarDataNi.fromJson,
        ),
        otrosCreditos: filasNi(
          json['OtrosCreditos'],
          (fila) => NombreMontoDataNi.fromJson(
            fila,
            claveNombre: 'NombreOtrosCreditos',
          ),
        ),
        inventario:
            filasNi(json['Inventario'], InventarioAnalisisDataNi.fromJson),
        pasivos: filasNi(
          json['Pasivos'],
          (fila) => NombreMontoDataNi.fromJson(
            fila,
            claveNombre: 'NombreProveedores',
          ),
        ),
        activos: filasNi(
          json['Activos'],
          (fila) =>
              NombreMontoDataNi.fromJson(fila, claveNombre: 'NombreActivo'),
        ),
      );
}
