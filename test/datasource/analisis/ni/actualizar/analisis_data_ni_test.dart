import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_asalariado_data_ni.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_data_ni_parse.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_menor_mil_data_ni.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_nueva_mayor_mil_data_ni.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_represtamo_mayor_mil_data_ni.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _referencias() => {
      'FechaVerificacion1': '2026-11-02T00:00:00.000Z',
      'NombreReferencia1': 'Ana Pérez',
      'CedulaReferencia1': '0010101900000A',
      'AniosConocerReferido1': '5',
      'ParentescoReferenciaCodigo1': 'AMIGO',
      'ParentescoReferenciaNombre1': 'Amigo',
      'objEmpleadoVerificaReferenciaID1': 12,
      'NombreEmpleadoVerifica1': ' Luis  Gómez ',
      'NombreReferencia2': 'Juan López',
      'ParentescoReferenciaCodigo2': 'VECINO',
      'objEmpleadoVerificaReferenciaID2': '13',
    };

Map<String, dynamic> _ciclos() => {
      'CicloVentaMensual': {
        'TotalVentasDiaria': '12,500.50',
        'IDs': {'ventaID': 101, 'valorizacionID': 102},
        'cicloVentas': [
          {'Mes': 'Enero', 'Venta': 1000, 'Valorizacion': 'B'},
          {'Mes': 'Febrero', 'Venta': 900, 'Valorizacion': null},
        ],
      },
      'CicloVentaDiaria': {
        'TotalVentasDiaria': 300,
        'IDs': {'ventaID': 201, 'valorizacionID': 202},
        'cicloVentas': [
          {'Dia': 'Lunes', 'Venta': 50, 'Valorizacion': 'N'},
        ],
      },
      'CicloDeComprasSemanales': {
        'TotalComprasMensualSemanal': 800,
        'IDs': {'compraID': 301, 'valorizacionID': 302},
        'cicloCompra': [
          {'Semana': 'Primera Semana', 'Compra': 200, 'Valorizacion': 'M'},
        ],
      },
    };

void main() {
  group('lectura tolerante', () {
    test('números como string, con comas, vacíos y nulos', () {
      expect(numeroNi('1,234.50'), 1234.5);
      expect(numeroNi(7), 7);
      expect(numeroNi(''), isNull);
      expect(numeroNi(null), isNull);
      expect(numeroNi('abc'), isNull);
      expect(enteroNi('12'), 12);
      expect(enteroNi(12.0), 12);
    });

    test('booleanos de columnas bit', () {
      expect(booleanoNi(true), isTrue);
      expect(booleanoNi(1), isTrue);
      expect(booleanoNi('0'), isFalse);
      expect(booleanoNi(null), isNull);
    });

    test('filas ausentes, nulas o mal formadas son una lista vacía', () {
      Map<String, dynamic> id(Map<String, dynamic> j) => j;
      expect(filasNi(null, id), isEmpty);
      expect(filasNi('x', id), isEmpty);
      expect(filasNi([1, {'ID': 1}], id), hasLength(1));
    });
  });

  group('detectarFormaAnalisisNi', () {
    test('reconoce las 4 formas', () {
      expect(
        detectarFormaAnalisisNi({'InventarioTB': []}),
        FormaAnalisisDataNi.menorMil,
      );
      expect(
        detectarFormaAnalisisNi({'IngresoNetoSalario': 1}),
        FormaAnalisisDataNi.asalariado,
      );
      expect(
        detectarFormaAnalisisNi({
          'CicloVentaMensual': {},
          'CostoDePersonal': [],
        }),
        FormaAnalisisDataNi.nuevaMayorMil,
      );
      expect(
        detectarFormaAnalisisNi({'CicloVentaMensual': {}}),
        FormaAnalisisDataNi.represtamoMayorMil,
      );
    });

    test('null o forma desconocida', () {
      expect(detectarFormaAnalisisNi(null), FormaAnalisisDataNi.desconocida);
      expect(detectarFormaAnalisisNi({}), FormaAnalisisDataNi.desconocida);
    });
  });

  group('AnalisisMenorMilDataNi', () {
    test('conserva el ID del análisis y de cada fila de InventarioTB', () {
      final data = AnalisisMenorMilDataNi.fromJson({
        'ID': 55,
        'Caja': '1,500.25',
        'TotalActivo': 9000,
        'NumeroRUC': 'J0310000000000',
        'FechaEmisionRUC': '2025-01-15T00:00:00.000Z',
        'Cliente1': 'Cliente A',
        'Proveedor3': 'Proveedor C',
        ..._referencias(),
        'InventarioTB': [
          {
            'ID': 7,
            'Cantidad': 3,
            'Articulo': 'Arroz',
            'CostoCompra': '10.5',
            'PrecioVenta': 12,
            'CostoVentaPorcentaje': 87.5,
            'Total': 31.5,
          },
          {'ID': '8', 'Articulo': 'Frijol'},
        ],
      });

      expect(data.id, 55);
      expect(data.caja, 1500.25);
      expect(data.totalActivo, 9000);
      expect(data.numeroRuc, 'J0310000000000');
      expect(data.fechaEmisionRuc, DateTime.utc(2025, 1, 15));
      expect(data.clientes, ['Cliente A', null, null]);
      expect(data.proveedoresPrincipales, [null, null, 'Proveedor C']);
      expect(data.inventarioTb.map((f) => f.id), [7, 8]);
      expect(data.inventarioTb.first.costoCompra, 10.5);
      expect(data.inventarioTb.last.cantidad, isNull);
    });

    test('lee las dos referencias', () {
      final data = AnalisisMenorMilDataNi.fromJson(_referencias());

      expect(data.referencias, hasLength(2));
      final r1 = data.referencias.first;
      expect(r1.numero, 1);
      expect(r1.nombre, 'Ana Pérez');
      expect(r1.aniosConocer, 5);
      expect(r1.parentescoCodigo, 'AMIGO');
      expect(r1.empleadoVerificaId, 12);
      expect(r1.nombreEmpleadoVerifica, 'Luis  Gómez');
      expect(r1.fechaVerificacion, DateTime.utc(2026, 11, 2));
      expect(data.referencias.last.empleadoVerificaId, 13);
    });

    test('sin InventarioTB queda una lista vacía', () {
      final data = AnalisisMenorMilDataNi.fromJson({'InventarioTB': null});
      expect(data.inventarioTb, isEmpty);
      expect(data.id, isNull);
    });
  });

  group('AnalisisAsalariadoDataNi', () {
    test('lee los campos y las referencias', () {
      final data = AnalisisAsalariadoDataNi.fromJson({
        'ID': 9,
        'NumeroSolicitud': 4521,
        'IngresoNetoSalario': '18,000',
        'PrestamoBancoCP': 1200,
        'PrestamoBancoLP': null,
        'Disponible': 4500.75,
        ..._referencias(),
      });

      expect(data.id, 9);
      expect(data.numeroSolicitud, 4521);
      expect(data.ingresoNetoSalario, 18000);
      expect(data.prestamoBancoCp, 1200);
      expect(data.prestamoBancoLp, isNull);
      expect(data.disponible, 4500.75);
      expect(data.referencias.first.nombre, 'Ana Pérez');
    });
  });

  group('AnalisisNuevaMayorMilDataNi', () {
    test('conserva los IDs de los ciclos y de cada fila hija', () {
      final data = AnalisisNuevaMayorMilDataNi.fromJson({
        'Caja': 100,
        'Alquilerlocal': 300,
        'SaldoDisponibleUF': '2,000',
        ..._referencias(),
        ..._ciclos(),
        'NivelProduccion': [
          {
            'ID': 11,
            'ArticuloProduccion': 'Pan',
            'objFrecuenciaProduccionID': 4,
            'FrecuenciaProduccionCodigo': 'DIARIO',
          },
        ],
        'CuentasPorCobrar': [
          {'ID': 12, 'Nombre': 'María', 'TotalMensualCredito': 400},
        ],
        'ComprasProveedorArticulo': [
          {
            'ID': 13,
            'FrecuenciaCompraContadoCodigo': 'SEMANAL',
            'MontoCompraCredito': '150',
          },
        ],
        'CostoDePersonal': [
          {'ID': 14, 'NumEmpleado': '2', 'Permanente': true, 'Temporal': 0},
        ],
        'IngresosFamilaresFueraNegocio': [
          {
            'ID': 15,
            'FuenteOtrosIngresosFamiliar': 'Remesa',
            'IngresosFamiliaresFueraNegocio': 500,
          },
        ],
        'OtrosCreditos': [
          {'ID': 16, 'NombreOtrosCreditos': 'Banco X', 'Monto': 1000},
        ],
        'Inventario': [
          {'ID': 17, 'Articulo': 'Harina'},
        ],
        'Pasivos': [
          {'ID': 18, 'NombreProveedores': 'Proveedor Y', 'Monto': 200},
        ],
        'Activos': [
          {'ID': 19, 'NombreActivo': 'Horno', 'Monto': '5,000'},
        ],
      });

      expect(data.caja, 100);
      expect(data.alquilerLocal, 300);
      expect(data.saldoDisponibleUf, 2000);
      expect(data.referencias, hasLength(2));

      final mensual = data.cicloVentaMensual!;
      expect(mensual.total, 12500.5);
      expect(mensual.idMontos, 101);
      expect(mensual.idValorizacion, 102);
      expect(mensual.periodos.first.periodo, 'Enero');
      expect(mensual.periodos.first.monto, 1000);
      expect(mensual.periodos.first.valorizacion, 'B');
      expect(mensual.periodos.last.valorizacion, isNull);

      expect(data.cicloVentaDiaria!.idMontos, 201);
      expect(data.cicloVentaDiaria!.periodos.single.periodo, 'Lunes');
      expect(data.cicloDeComprasSemanales!.total, 800);
      expect(data.cicloDeComprasSemanales!.idMontos, 301);
      expect(data.cicloDeComprasSemanales!.idValorizacion, 302);
      expect(
        data.cicloDeComprasSemanales!.periodos.single.periodo,
        'Primera Semana',
      );

      expect(data.nivelProduccion.single.id, 11);
      expect(data.nivelProduccion.single.frecuenciaProduccionId, 4);
      expect(data.cuentasPorCobrar.single.id, 12);
      expect(data.comprasProveedorArticulo.single.montoCompraCredito, 150);
      expect(data.costoDePersonal.single.permanente, isTrue);
      expect(data.costoDePersonal.single.temporal, isFalse);
      expect(data.ingresosFamiliaresFueraNegocio.single.fuente, 'Remesa');
      expect(data.otrosCreditos.single.nombre, 'Banco X');
      expect(data.inventario.single.id, 17);
      expect(data.pasivos.single.nombre, 'Proveedor Y');
      expect(data.activos.single.monto, 5000);
    });

    test('sin ciclos ni filas', () {
      final data = AnalisisNuevaMayorMilDataNi.fromJson({});
      expect(data.cicloVentaMensual, isNull);
      expect(data.cicloDeComprasSemanales, isNull);
      expect(data.activos, isEmpty);
      expect(data.costoDePersonal, isEmpty);
    });

    test('ciclo sin IDs deja los IDs en null', () {
      final data = AnalisisNuevaMayorMilDataNi.fromJson({
        'CicloVentaMensual': {'TotalVentasDiaria': 1, 'cicloVentas': []},
      });
      expect(data.cicloVentaMensual!.idMontos, isNull);
      expect(data.cicloVentaMensual!.idValorizacion, isNull);
    });
  });

  group('AnalisisReprestamoMayorMilDataNi', () {
    test('conserva los IDs de los ciclos y de cada fila hija', () {
      final data = AnalisisReprestamoMayorMilDataNi.fromJson({
        'NumeroSolicitud': '4600',
        'AguaElectricidad': 80,
        'DestinoExcedentes': 'Ahorro',
        ..._referencias(),
        ..._ciclos(),
        'NivelProduccion': [
          {'ID': 21},
        ],
        'ComprasProveedorArticulo': [
          {'ID': 22},
        ],
        'Inventario': [
          {'ID': 23},
        ],
        'CuentasPorCobrar': [
          {'ID': 24, 'Cliente': 'Pedro', 'Monto': 75},
        ],
        'Activos': [
          {'ID': 25, 'NombreActivo': 'Moto', 'Monto': 900},
        ],
      });

      expect(data.numeroSolicitud, 4600);
      expect(data.aguaElectricidad, 80);
      expect(data.destinoExcedentes, 'Ahorro');
      expect(data.cicloVentaMensual!.idMontos, 101);
      expect(data.cicloVentaDiaria!.idValorizacion, 202);
      expect(data.cicloDeComprasSemanales!.idMontos, 301);
      expect(data.nivelProduccion.single.id, 21);
      expect(data.comprasProveedorArticulo.single.id, 22);
      expect(data.inventario.single.id, 23);
      expect(data.cuentasPorCobrar.single.nombre, 'Pedro');
      expect(data.cuentasPorCobrar.single.id, 24);
      expect(data.activos.single.nombre, 'Moto');
    });
  });
}
