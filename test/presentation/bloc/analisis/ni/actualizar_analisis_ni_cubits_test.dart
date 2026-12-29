import 'package:core_financiero_app/src/config/local_storage/local_storage.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_filas_ni.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/actualizar_analisis_ni_request.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_asalariado_data_ni.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_menor_mil_data_ni.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_nueva_mayor_mil_data_ni.dart';
import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_represtamo_mayor_mil_data_ni.dart';
import 'package:core_financiero_app/src/domain/exceptions/app_exception.dart';
import 'package:core_financiero_app/src/domain/repository/analisis/ni/analisis_forms_repository_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_asalariado_ni/actualizar_analisis_asalariado_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_menor_mil_ni/actualizar_analisis_menor_mil_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_ni_comun.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_nueva_mayor_mil_ni/actualizar_analisis_nueva_mayor_mil_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_represtamo_mayor_mil_ni/actualizar_analisis_represtamo_mayor_mil_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/get_analisis_data_ni/get_analisis_data_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Repositorio falso: responde el `GET` con [data] y guarda el último body.
class _RepoFalso implements AnalisisFormsRepositoryNi {
  Map<String, dynamic> data = {};
  AppException? error;
  String? llamado;
  Map<String, dynamic>? body;

  Future<void> _patch(String nombre, Map<String, dynamic> json) async {
    if (error != null) throw error!;
    llamado = nombre;
    body = json;
  }

  @override
  Future<Map<String, dynamic>> getAnalisisData({
    required int numeroSolicitud,
    required String tipoSolicitud,
  }) async {
    if (error != null) throw error!;
    return data;
  }

  @override
  Future<void> actualizarAnalisisNuevaMenorMil({
    required ActualizarAnalisisMenorMilNiRequest request,
  }) =>
      _patch('nuevaMenorMil', request.toJson());

  @override
  Future<void> actualizarAnalisisReprestamoMenorMil({
    required ActualizarAnalisisMenorMilNiRequest request,
  }) =>
      _patch('represtamoMenorMil', request.toJson());

  @override
  Future<void> actualizarAnalisisNuevaMayorMil({
    required ActualizarAnalisisNuevaMayorMilNiRequest request,
  }) =>
      _patch('nuevaMayorMil', request.toJson());

  @override
  Future<void> actualizarAnalisisReprestamoMayorMil({
    required ActualizarAnalisisReprestamoMayorMilNiRequest request,
  }) =>
      _patch('represtamoMayorMil', request.toJson());

  @override
  Future<void> actualizarAnalisisAsalariado({
    required ActualizarAnalisisAsalariadoNiRequest request,
  }) =>
      _patch('asalariado', request.toJson());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

double _parametros(String nombre) => switch (nombre) {
      'RELACIONMAXRAZONCUOTACREDITONUEVO' => 50,
      'INCOBRABLESDECXCOBRAR' => 0.1,
      _ => 0,
    };

Map<String, dynamic> _referencias() => {
      'FechaVerificacion1': '2026-11-02T00:00:00.000Z',
      'NombreReferencia1': 'Ana Pérez',
      'AniosConocerReferido1': 5,
      'ParentescoReferenciaCodigo1': 'AMIGO',
      'objEmpleadoVerificaReferenciaID1': 12,
      'NombreReferencia2': 'Juan López',
    };

Map<String, dynamic> _ciclos({bool conIds = true}) => {
      'CicloVentaMensual': {
        'TotalVentasDiaria': 2400,
        if (conIds) 'IDs': {'ventaID': 101, 'valorizacionID': 102},
        'cicloVentas': [
          {'Mes': 'Enero', 'Venta': 1200, 'Valorizacion': 'B'},
          {'Mes': 'Febrero', 'Venta': 1200, 'Valorizacion': 'N'},
        ],
      },
      'CicloVentaDiaria': {
        'TotalVentasDiaria': 300,
        'IDs': {'ventaID': 201, 'valorizacionID': 202},
        'cicloVentas': [
          {'Dia': 'Lunes', 'Venta': 100, 'Valorizacion': 'B'},
          {'Dia': 'Martes', 'Venta': 50, 'Valorizacion': 'N'},
          {'Dia': 'Miercoles', 'Venta': 150, 'Valorizacion': 'M'},
        ],
      },
      'CicloDeComprasSemanales': {
        'TotalComprasMensualSemanal': 800,
        'IDs': {'compraID': 301, 'valorizacionID': 302},
        'cicloCompra': [
          {'Semana': 'Primera Semana', 'Compra': 800, 'Valorizacion': 'B'},
        ],
      },
    };

void main() {
  late _RepoFalso repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'database': 'MC_TG'});
    await LocalStorage.configurePrefs();
    repo = _RepoFalso();
  });

  group('GetAnalisisDataNiCubit', () {
    test('carga el análisis cuando la forma coincide', () async {
      repo.data = {'Caja': 10, 'InventarioTB': []};
      final cubit = GetAnalisisMenorMilDataNiCubit(repo);

      await cubit.cargar(numeroSolicitud: 4521, tipoSolicitud: 'NUEVAMENOR');

      expect(cubit.state.status, Status.done);
      expect(cubit.state.data!.caja, 10);
    });

    test('da error si el análisis es del otro rango de monto', () async {
      repo.data = {'CicloVentaMensual': {}, 'CostoDePersonal': []};
      final cubit = GetAnalisisMenorMilDataNiCubit(repo);

      await cubit.cargar(numeroSolicitud: 4521, tipoSolicitud: 'NUEVAMENOR');

      expect(cubit.state.status, Status.error);
      expect(cubit.state.errorMsg, analisisOtroRangoNiMsg);
      expect(cubit.state.data, isNull);
    });

    test('pasa el mensaje del backend en un error', () async {
      repo.error = AppException(optionalMsg: 'Solicitud sin análisis');
      final cubit = GetAnalisisAsalariadoDataNiCubit(repo);

      await cubit.cargar(numeroSolicitud: 1, tipoSolicitud: 'ASALARIADO');

      expect(cubit.state.status, Status.error);
      expect(cubit.state.errorMsg, 'Solicitud sin análisis');
    });
  });

  group('ActualizarAnalisisMenorMilNiCubit', () {
    AnalisisMenorMilDataNi data() => AnalisisMenorMilDataNi.fromJson({
          'Caja': 100,
          'Banco': 50,
          'ActivoFijo': 1000,
          'Proveedores': 200,
          'VentasContado': 3000,
          'Recuperaciones': 1000,
          'GastosOperativos': 500,
          'OtrosIngresos': 100,
          'GastosUnidadFamiliar': 600,
          'NumeroRUC': 'J0310000000000',
          'FechaEmisionRUC': '2025-01-15T00:00:00.000Z',
          'Cliente1': 'Cliente A',
          ..._referencias(),
          'InventarioTB': [
            {
              'ID': 7,
              'Cantidad': 2,
              'Articulo': 'Arroz',
              'CostoCompra': 80,
              'PrecioVenta': 100,
            },
          ],
        });

    test('cargarDatosIniciales conserva los ID y las referencias', () {
      final cubit = ActualizarAnalisisMenorMilNiCubit(
        repo,
        parametro: _parametros,
      )..cargarDatosIniciales(data(), numeroSolicitud: 4521);

      final s = cubit.state;
      expect(s.numeroSolicitud, 4521);
      expect(s.caja, 100);
      expect(s.numeroRuc, 'J0310000000000');
      expect(s.cliente1, 'Cliente A');
      expect(s.nombreReferencia1, 'Ana Pérez');
      expect(s.aniosConocerReferido1, 5);
      expect(s.objEmpleadoVerificaReferenciaId1, '12');
      expect(s.inventarioTb.single.id, 7);
    });

    test('enviar recalcula los totales y manda los ID', () async {
      final cubit = ActualizarAnalisisMenorMilNiCubit(
        repo,
        parametro: _parametros,
      )..cargarDatosIniciales(data(), numeroSolicitud: 4521);
      cubit.guardarInventario(const InventarioActualizarNi(
        cantidad: 1,
        articulo: 'Frijol',
        costoCompra: 60,
        precioVenta: 100,
      ));

      await cubit.enviar(esReprestamo: false);

      expect(cubit.state.status, Status.done);
      expect(repo.llamado, 'nuevaMenorMil');
      final b = repo.body!;
      expect(b['database'], 'MC_TG');
      expect(b['NumeroSolicitud'], 4521);
      expect((b['InventarioTB'] as List).map((f) => f['ID']), [7, 0]);
      // Inventario = 2×80 + 1×60.
      expect(b['Inventario'], 220);
      expect(b['TotalAC'], 370);
      expect(b['TotalActivo'], 1370);
      expect(b['TotalPasivo'], 200);
      expect(b['Capital'], 1170);
      expect(b['TotalIngresos'], 4000);
      expect(b['IngresoAnual'], 48000);
      // Promedio de 0.8 y 0.6.
      expect(b['CostoVentaPorcentaje'], 0.7);
      expect(b['CostoVenta'], closeTo(2800, 0.0001));
      expect(b['MargenBrutoNegocio'], closeTo(700, 0.0001));
      expect(b['DisponidadFamiliar'], closeTo(200, 0.0001));
      expect(b['DPPPorcentaje'], 50);
      expect(b['DPP'], closeTo(100, 0.0001));
      expect(b['FechaEmisionRUC'], '2025-01-15T00:00:00.000Z');
      expect(b['objEmpleadoVerificaReferenciaID1'], 12);
      expect(b.containsKey('NumeroMatricula'), isFalse);
    });

    test('represtamo usa su endpoint y no manda Inventario', () async {
      final cubit = ActualizarAnalisisMenorMilNiCubit(
        repo,
        parametro: _parametros,
      )..cargarDatosIniciales(data(), numeroSolicitud: 4521);

      await cubit.enviar(esReprestamo: true);

      expect(repo.llamado, 'represtamoMenorMil');
      expect(repo.body!.containsKey('Inventario'), isFalse);
      expect(repo.body!['InventarioTB'], hasLength(1));
    });

    test('solo se quitan las filas nuevas', () {
      final cubit = ActualizarAnalisisMenorMilNiCubit(
        repo,
        parametro: _parametros,
      )..cargarDatosIniciales(data(), numeroSolicitud: 4521);
      cubit.guardarInventario(const InventarioActualizarNi(
        cantidad: 1,
        articulo: 'Frijol',
        costoCompra: 60,
        precioVenta: 100,
      ));

      cubit.quitarInventario(0);
      expect(cubit.state.inventarioTb.map((f) => f.id), [7, 0]);

      cubit.quitarInventario(1);
      expect(cubit.state.inventarioTb.map((f) => f.id), [7]);
    });

    test('un error del backend queda en errorMsg', () async {
      repo.error = AppException(optionalMsg: 'Total inválido');
      final cubit = ActualizarAnalisisMenorMilNiCubit(
        repo,
        parametro: _parametros,
      )..cargarDatosIniciales(data(), numeroSolicitud: 4521);

      await cubit.enviar(esReprestamo: false);

      expect(cubit.state.status, Status.error);
      expect(cubit.state.errorMsg, 'Total inválido');
    });
  });

  group('ActualizarAnalisisAsalariadoNiCubit', () {
    test('carga y manda los totales recalculados', () async {
      final cubit = ActualizarAnalisisAsalariadoNiCubit(
        repo,
        parametro: _parametros,
      )..cargarDatosIniciales(
          AnalisisAsalariadoDataNi.fromJson({
            'Activo': 1000,
            'Vehiculo': 500,
            'CuentasXPagar': 300,
            'IngresoNetoSalario': 10000,
            'Alimentacion': 2000,
            'Educacion': 1000,
            'OtrosEgresos': 100,
            ..._referencias(),
          }),
          numeroSolicitud: 77,
        );

      expect(cubit.state.ingresoNetoSalario, 10000);
      expect(cubit.state.nombreReferencia1, 'Ana Pérez');

      await cubit.enviar();

      expect(repo.llamado, 'asalariado');
      final b = repo.body!;
      expect(b['NumeroSolicitud'], 77);
      expect(b['TotalActivo'], 1500);
      expect(b['TotalPasivo'], 300);
      expect(b['Patrimonio'], 1200);
      expect(b['TotalIngresos'], 10000);
      expect(b['Imprevistos'], 300);
      expect(b['TotalEgresos'], 3400);
      expect(b['Disponible'], 6600);
    });
  });

  group('ActualizarAnalisisNuevaMayorMilNiCubit', () {
    AnalisisNuevaMayorMilDataNi data({bool conIds = true}) =>
        AnalisisNuevaMayorMilDataNi.fromJson({
          'Caja': 100,
          'Alquilerlocal': 300,
          ..._referencias(),
          ..._ciclos(conIds: conIds),
          'CuentasPorCobrar': [
            {
              'ID': 12,
              'Nombre': 'María',
              'MontoCredito': 500,
              'AbonoCredito': 100,
              'FrecuenciaAbonoCodigo': 'MENSUAL',
            },
          ],
          'Activos': [
            {'ID': 19, 'NombreActivo': 'Horno', 'Monto': 5000},
          ],
          'Pasivos': [
            {'ID': 18, 'NombreProveedores': 'Proveedor Y', 'Monto': 200},
          ],
        });

    test('cargarDatosIniciales conserva los IDs de ciclos y filas', () {
      final cubit = ActualizarAnalisisNuevaMayorMilNiCubit(
        repo,
        parametro: _parametros,
      )..cargarDatosIniciales(data(), numeroSolicitud: 9);

      final s = cubit.state;
      expect(s.caja, 100);
      expect(s.alquilerlocal, 300);
      expect(s.cicloVentaMensual.idMontos, 101);
      expect(s.cicloDeComprasSemanales.idValorizacion, 302);
      expect(s.cuentasPorCobrar.single.id, 12);
      expect(s.activos.single.id, 19);
      expect(s.activos.single.claveNombre, claveActivosNi);
      expect(s.pasivos.single.claveNombre, clavePasivosNi);
    });

    test('actualizarPeriodo cambia el periodo y recalcula el total', () {
      final cubit = ActualizarAnalisisNuevaMayorMilNiCubit(
        repo,
        parametro: _parametros,
      )..cargarDatosIniciales(data(), numeroSolicitud: 9);

      cubit.actualizarPeriodo(
        TipoCicloNi.ventaMensual,
        periodo: 'Enero',
        monto: 1800,
        valorizacion: 'B',
      );

      final ciclo = cubit.state.cicloVentaMensual;
      expect(ciclo.total, 3000);
      expect(ciclo.periodos.first.monto, 1800);
      expect(ciclo.idMontos, 101);
    });

    test('enviar manda ciclos con IDs, filas y totales', () async {
      final cubit = ActualizarAnalisisNuevaMayorMilNiCubit(
        repo,
        parametro: _parametros,
      )..cargarDatosIniciales(data(), numeroSolicitud: 9);

      await cubit.enviar();

      expect(repo.llamado, 'nuevaMayorMil');
      final b = repo.body!;
      expect(b['CicloVentaMensual']['IDs'], {
        'ventaID': 101,
        'valorizacionID': 102,
      });
      expect((b['Activos'] as List).single['ID'], 19);
      expect((b['CuentasPorCobrar'] as List).single['ID'], 12);
      expect(b['TotalClientes'], 400);
      expect(b['Incobrables'], closeTo(40, 0.0001));
      expect(b['TotalAbono'], 100);
      expect(b['TotalActivosFijos'], 5000);
      expect(b['TotalProveedoresAdelantos'], 200);
      // Días: bueno 150, normal 50, malo 50.
      expect(b['DiasBuenosVenta'], 150);
      expect(b['DiasNormalesVenta'], 50);
      expect(b['DiasMalosVenta'], 50);
      // (2400/12 + 300×4) / 2 = 700; + 100 de abonos.
      expect(b['VentasContado'], 700);
      expect(b['TotalIngresos'], 800);
    });

    test('sin IDs de un ciclo no envía', () async {
      final cubit = ActualizarAnalisisNuevaMayorMilNiCubit(
        repo,
        parametro: _parametros,
      )..cargarDatosIniciales(data(conIds: false), numeroSolicitud: 9);

      await cubit.enviar();

      expect(cubit.state.status, Status.error);
      expect(cubit.state.errorMsg, cicloIncompletoNiMsg);
      expect(repo.llamado, isNull);
    });
  });

  group('ActualizarAnalisisReprestamoMayorMilNiCubit', () {
    test('carga y manda cuentas por cobrar como Cliente + Monto', () async {
      final cubit = ActualizarAnalisisReprestamoMayorMilNiCubit(
        repo,
        parametro: _parametros,
      )..cargarDatosIniciales(
          AnalisisReprestamoMayorMilDataNi.fromJson({
            'NumeroSolicitud': 33,
            'Caja': 100,
            'AdelantoProveedores': 100,
            'Proveedores': 50,
            'AdelantoClientes': 25,
            ..._referencias(),
            ..._ciclos(),
            'CuentasPorCobrar': [
              {'ID': 21, 'Cliente': 'Pedro', 'Monto': 400},
            ],
            'Inventario': [
              {
                'ID': 22,
                'Cantidad': 1,
                'Articulo': 'Harina',
                'CostoCompra': 50,
                'PrecioVenta': 100,
              },
            ],
          }),
          numeroSolicitud: 33,
        );

      expect(cubit.state.cuentasPorCobrar.single.id, 21);
      expect(cubit.state.inventario.single.id, 22);

      await cubit.enviar();

      expect(repo.llamado, 'represtamoMayorMil');
      final b = repo.body!;
      expect(b['NumeroSolicitud'], 33);
      expect((b['CuentasPorCobrar'] as List).single, {
        'ID': 21,
        'Cliente': 'Pedro',
        'Monto': 400,
      });
      expect((b['Inventario'] as List).single['ID'], 22);
      // (400 + 100) × 0.1.
      expect(b['Incobrables'], 50);
      expect(b['TotalCuentasXCobrar'], 450);
      expect(b['ProveedoresAdelantosOtros'], 75);
      expect(b['CostoVentaProduccionValor'], 0.5);
      expect(b['CicloDeComprasSemanales']['IDs'], {
        'compraID': 301,
        'valorizacionID': 302,
      });
    });
  });
}
