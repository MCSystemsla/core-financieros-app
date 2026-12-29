import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_filas_ni.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_ni_body.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_ni_request.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_data_ni_comun.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_mayor_mil_filas_ni.dart';
import 'package:flutter_test/flutter_test.dart';

const _auditoria = {
  'UsuarioCreacion': 'u',
  'MaquinaCreacion': 'm',
  'UsuarioModificacion': 'u',
  'MaquinaModificacion': 'm',
};

const _eliminadosNi = {
  'Salud': 100,
  'NombreReferencia3': 'X',
  'PermisoOperacionNumero': '1',
};

CicloActualizarNi _ciclo(TipoCicloNi tipo, int idMontos) => CicloActualizarNi(
      tipo: tipo,
      total: 900,
      idMontos: idMontos,
      idValorizacion: idMontos + 1,
      periodos: const [
        PeriodoActualizarNi(periodo: 'P1', monto: 100, valorizacion: 'B'),
      ],
    );

void _sinAuditoriaNiEliminados(Map<String, dynamic> json) {
  for (final clave in {..._auditoria.keys, ..._eliminadosNi.keys}) {
    expect(json.containsKey(clave), isFalse, reason: clave);
  }
}

void main() {
  group('redondeo como Decimal del backend', () {
    test('medio hacia arriba sin errores de punto flotante', () {
      expect(centavosNi(1.005), 101);
      expect(centavosNi(2.675), 268);
      expect(centavosNi(10), 1000);
      expect(centavosNi(0.1), 10);
      expect(centavosNi(1.004), 100);
      expect(centavosNi(-1.005), -101);
      expect(redondearNi(12.345), 12.35);
    });
  });

  group('camposPatchNi', () {
    test('filtra por permitidos, quita auditoría, null y vacíos', () {
      final json = camposPatchNi(
        {
          'Caja': 10,
          'NumeroRUC': '',
          'NombreInstitucionRUC': '   ',
          'Cliente1': null,
          'Cliente2': 'B',
          'Desconocido': 1,
          ..._auditoria,
        },
        {'Caja', 'NumeroRUC', 'NombreInstitucionRUC', 'Cliente1', 'Cliente2',
          ..._auditoria.keys},
      );
      expect(json, {'Caja': 10, 'Cliente2': 'B'});
    });

    test('las fechas van en ISO-8601 UTC', () {
      final json = camposPatchNi(
        {'FechaVerificacion1': DateTime.utc(2026, 11, 2)},
        camposReferenciasNi,
      );
      expect(json['FechaVerificacion1'], '2026-11-02T00:00:00.000Z');
    });
  });

  group('InventarioActualizarNi', () {
    test('calcula Total y CostoVentaPorcentaje como el backend', () {
      const fila = InventarioActualizarNi(
        id: 7,
        cantidad: 3,
        articulo: 'Arroz',
        costoCompra: 10.5,
        precioVenta: 12,
      );
      expect(fila.toJson(), {
        'ID': 7,
        'Cantidad': 3,
        'Articulo': 'Arroz',
        'CostoCompra': 10.5,
        'PrecioVenta': 12.0,
        'CostoVentaPorcentaje': 0.88,
        'Total': 31.5,
      });
    });

    test('una fila nueva va con ID 0', () {
      const fila = InventarioActualizarNi(
        cantidad: 1,
        articulo: 'X',
        costoCompra: 1,
        precioVenta: 2,
      );
      expect(fila.toJson()['ID'], 0);
    });

    test('Total exacto con decimales que en double darían error', () {
      const fila = InventarioActualizarNi(
        cantidad: 3,
        articulo: 'X',
        costoCompra: 0.1,
        precioVenta: 0.3,
      );
      expect(fila.total, 0.3);
      expect(fila.costoVentaPorcentaje, 0.33);
    });

    test('precio de venta 0 no divide entre cero', () {
      const fila = InventarioActualizarNi(
        cantidad: 1,
        articulo: 'X',
        costoCompra: 5,
        precioVenta: 0,
      );
      expect(fila.costoVentaPorcentaje, 0);
    });

    test('desde conserva el ID leído del GET', () {
      final fila = InventarioActualizarNi.desde(
        const InventarioAnalisisDataNi(
          id: 44,
          cantidad: 2,
          articulo: 'A',
          costoCompra: 3,
          precioVenta: 4,
        ),
      );
      expect(fila.id, 44);
      expect(fila.toJson()['Total'], 6.0);
    });
  });

  group('ActualizarAnalisisMenorMilNiRequest', () {
    Map<String, dynamic> campos() => {
          'Caja': 100,
          'Inventario': 500,
          'NombreReferencia1': 'Ana',
          'FechaVerificacion1': DateTime.utc(2026, 1, 2),
          'NumeroRUC': '',
          ..._auditoria,
          ..._eliminadosNi,
        };

    test('nueva: database, número, InventarioTB con ID y campos limpios', () {
      final json = ActualizarAnalisisMenorMilNiRequest(
        database: 'SUC01',
        numeroSolicitud: 4521,
        esReprestamo: false,
        campos: campos(),
        inventarioTb: const [
          InventarioActualizarNi(
            id: 7,
            cantidad: 1,
            articulo: 'A',
            costoCompra: 1,
            precioVenta: 2,
          ),
          InventarioActualizarNi(
            cantidad: 1,
            articulo: 'B',
            costoCompra: 1,
            precioVenta: 2,
          ),
        ],
      ).toJson();

      expect(json['database'], 'SUC01');
      expect(json['NumeroSolicitud'], 4521);
      expect(json['Caja'], 100);
      expect(json['Inventario'], 500);
      expect(json['FechaVerificacion1'], '2026-01-02T00:00:00.000Z');
      expect(json.containsKey('NumeroRUC'), isFalse);
      expect(
        (json['InventarioTB'] as List).map((f) => f['ID']),
        [7, 0],
      );
      _sinAuditoriaNiEliminados(json);
    });

    test('represtamo no envía el campo simple Inventario', () {
      final json = ActualizarAnalisisMenorMilNiRequest(
        database: 'SUC01',
        numeroSolicitud: 1,
        esReprestamo: true,
        campos: campos(),
      ).toJson();

      expect(json.containsKey('Inventario'), isFalse);
      expect(json['InventarioTB'], isEmpty);
      expect(json['Caja'], 100);
      _sinAuditoriaNiEliminados(json);
    });
  });

  group('ActualizarAnalisisAsalariadoNiRequest', () {
    test('mismos campos que el POST, sin auditoría', () {
      final json = const ActualizarAnalisisAsalariadoNiRequest(
        database: 'SUC01',
        numeroSolicitud: 9,
        campos: {
          'IngresoNetoSalario': 18000,
          'Disponible': 4500.75,
          'Caja': 1,
          ..._auditoria,
          ..._eliminadosNi,
        },
      ).toJson();

      expect(json, {
        'IngresoNetoSalario': 18000,
        'Disponible': 4500.75,
        'database': 'SUC01',
        'NumeroSolicitud': 9,
      });
    });
  });

  group('ciclos', () {
    test('venta mensual y diaria van con ventaID y valorizacionID', () {
      final mensual = _ciclo(TipoCicloNi.ventaMensual, 101).toJson();
      expect(mensual['TotalVentasDiaria'], 900);
      expect(mensual['IDs'], {'ventaID': 101, 'valorizacionID': 102});
      expect(mensual['cicloVentas'], [
        {'Mes': 'P1', 'Venta': 100, 'Valorizacion': 'B'},
      ]);

      final diaria = _ciclo(TipoCicloNi.ventaDiaria, 201).toJson();
      expect(diaria['IDs'], {'ventaID': 201, 'valorizacionID': 202});
      expect((diaria['cicloVentas'] as List).single['Dia'], 'P1');
    });

    test('compras usa compraID, SemanaDelMes y CantidadCompra', () {
      final compras = _ciclo(TipoCicloNi.compraSemanal, 301).toJson();
      expect(compras['TotalComprasMensualSemanal'], 900);
      expect(compras['IDs'], {'compraID': 301, 'valorizacionID': 302});
      expect(compras['cicloCompra'], [
        {'SemanaDelMes': 'P1', 'CantidadCompra': 100, 'Valorizacion': 'B'},
      ]);
    });

    test('desde conserva los IDs leídos del GET', () {
      final ciclo = CicloActualizarNi.desde(
        const CicloAnalisisDataNi(
          total: 5,
          idMontos: 11,
          idValorizacion: 12,
          periodos: [
            PeriodoCicloDataNi(
              periodo: 'Primera Semana',
              monto: 5,
              valorizacion: 'N',
            ),
          ],
        ),
        TipoCicloNi.compraSemanal,
      ).toJson();
      expect(ciclo['IDs'], {'compraID': 11, 'valorizacionID': 12});
      expect(
        (ciclo['cicloCompra'] as List).single['SemanaDelMes'],
        'Primera Semana',
      );
    });
  });

  group('filas de mayor a mil', () {
    test('totales calculados como los valida el backend', () {
      expect(
        const NivelProduccionActualizarNi(
          id: 1,
          articuloProduccion: 'Pan',
          frecuenciaProduccionCodigo: 'DIARIO',
          cantidadProduccion: 10,
          precioVentaUnidad: 2.5,
        ).toJson(),
        {
          'ID': 1,
          'ArticuloProduccion': 'Pan',
          'FrecuenciaProduccionCodigo': 'DIARIO',
          'CantidadProduccion': 10.0,
          'PrecioVentaUnidad': 2.5,
          'TotalMensualProduccion': 25.0,
        },
      );
      expect(
        const ClienteCreditoActualizarNi(
          nombre: 'María',
          montoCredito: 500,
          abonoCredito: 100,
          frecuenciaAbonoCodigo: 'MENSUAL',
        ).toJson()['TotalMensualCredito'],
        400,
      );
      expect(
        const CompraProveedorActualizarNi(
          proveedorArticulo: 'X',
          frecuenciaCompraContadoCodigo: 'SEMANAL',
          montoCompraContado: 100,
          frecuenciaCompraCreditoCodigo: 'MENSUAL',
          montoCompraCredito: 50,
        ).toJson()['TotalCompraMensual'],
        150,
      );
    });

    test('costo de personal usa los nombres del PATCH', () {
      final json = CostoPersonalActualizarNi.desde(
        const CostoPersonalDataNi(
          id: 14,
          numEmpleado: '2',
          lugarProceso: 'Taller',
          permanente: true,
          temporal: false,
          formaPago: 'Quincenal',
          salarioMensual: 8000,
        ),
      ).toJson();
      expect(json, {
        'ID': 14,
        'NumeroEmpleado': '2',
        'LugarProceso': 'Taller',
        'Permanente': true,
        'Temporal': false,
        'FormaDePago': 'Quincenal',
        'SalarioMensual': 8000,
      });
    });

    test('nombre y monto usa la columna indicada', () {
      expect(
        const NombreMontoActualizarNi(
          id: 24,
          claveNombre: 'Cliente',
          nombre: 'Pedro',
          monto: 75,
        ).toJson(),
        {'ID': 24, 'Cliente': 'Pedro', 'Monto': 75},
      );
      expect(
        const IngresoFamiliarActualizarNi(id: 15, fuente: 'Remesa', monto: 500)
            .toJson(),
        {
          'ID': 15,
          'FuenteOtrosIngresosFamiliar': 'Remesa',
          'IngresosFamiliaresFueraNegocio': 500,
        },
      );
    });
  });

  group('ActualizarAnalisisNuevaMayorMilNiRequest', () {
    test('ciclos con IDs, arrays con ID y campos limpios', () {
      final json = ActualizarAnalisisNuevaMayorMilNiRequest(
        database: 'SUC01',
        numeroSolicitud: 4600,
        campos: {
          'Caja': 10,
          'Alquilerlocal': 300,
          'AguaElectricidad': 1,
          ..._auditoria,
          ..._eliminadosNi,
        },
        cicloVentaMensual: _ciclo(TipoCicloNi.ventaMensual, 101),
        cicloVentaDiaria: _ciclo(TipoCicloNi.ventaDiaria, 201),
        cicloDeComprasSemanales: _ciclo(TipoCicloNi.compraSemanal, 301),
        activos: const [
          NombreMontoActualizarNi(
            id: 19,
            claveNombre: 'NombreActivo',
            nombre: 'Horno',
            monto: 5000,
          ),
        ],
        pasivos: const [
          NombreMontoActualizarNi(
            claveNombre: 'NombreProveedores',
            nombre: 'Prov',
            monto: 10,
          ),
        ],
      ).toJson();

      expect(json['database'], 'SUC01');
      expect(json['NumeroSolicitud'], 4600);
      expect(json['Caja'], 10);
      expect(json['Alquilerlocal'], 300);
      expect(json.containsKey('AguaElectricidad'), isFalse);
      expect(json['CicloVentaMensual']['IDs']['ventaID'], 101);
      expect(json['CicloVentaDiaria']['IDs']['ventaID'], 201);
      expect(json['CicloDeComprasSemanales']['IDs']['compraID'], 301);
      expect(json['Activos'], [
        {'ID': 19, 'NombreActivo': 'Horno', 'Monto': 5000},
      ]);
      expect((json['Pasivos'] as List).single['ID'], 0);
      for (final clave in [
        'NivelProduccion',
        'CuentasPorCobrar',
        'ComprasProveedorArticulo',
        'CostoDePersonal',
        'IngresosFamilaresFueraNegocio',
        'OtrosCreditos',
        'Inventario',
      ]) {
        expect(json[clave], isEmpty, reason: clave);
      }
      _sinAuditoriaNiEliminados(json);
    });
  });

  group('ActualizarAnalisisReprestamoMayorMilNiRequest', () {
    test('ciclos con IDs, cuentas por cobrar con Cliente y campos limpios', () {
      final json = ActualizarAnalisisReprestamoMayorMilNiRequest(
        database: 'SUC01',
        numeroSolicitud: 4700,
        campos: {
          'AguaElectricidad': 80,
          'DestinoExcedentes': 'Ahorro',
          'NumeroRUC': 'J031',
          'Alquilerlocal': 5,
          'AguaFam': 1,
          ..._auditoria,
          ..._eliminadosNi,
        },
        cicloVentaMensual: _ciclo(TipoCicloNi.ventaMensual, 101),
        cicloVentaDiaria: _ciclo(TipoCicloNi.ventaDiaria, 201),
        cicloDeComprasSemanales: _ciclo(TipoCicloNi.compraSemanal, 301),
        cuentasPorCobrar: const [
          NombreMontoActualizarNi(
            id: 24,
            claveNombre: 'Cliente',
            nombre: 'Pedro',
            monto: 75,
          ),
        ],
      ).toJson();

      expect(json['NumeroSolicitud'], 4700);
      expect(json['AguaElectricidad'], 80);
      expect(json['DestinoExcedentes'], 'Ahorro');
      expect(json['NumeroRUC'], 'J031');
      expect(json['Alquilerlocal'], 5);
      expect(json.containsKey('AguaFam'), isFalse);
      expect(json['CicloDeComprasSemanales']['IDs']['valorizacionID'], 302);
      expect(json['CuentasPorCobrar'], [
        {'ID': 24, 'Cliente': 'Pedro', 'Monto': 75},
      ]);
      expect(json.containsKey('CostoDePersonal'), isFalse);
      expect(json.containsKey('Pasivos'), isFalse);
      _sinAuditoriaNiEliminados(json);
    });
  });
}
