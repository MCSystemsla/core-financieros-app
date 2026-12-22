import 'package:core_financiero_app/src/datasource/comite/comite_credito_cancelar_request.dart';
import 'package:core_financiero_app/src/datasource/comite/comite_creditos_pendientes_response.dart';
import 'package:core_financiero_app/src/domain/exceptions/app_exception.dart';
import 'package:core_financiero_app/src/domain/repository/comite/hn/comite_repository_hn.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/comite/comite_creditos_pendientes/comite_creditos_pendientes_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

CreditoPendienteHn _credito(
  String numero, {
  double total = 1000,
  bool seleccionado = false,
}) {
  return CreditoPendienteHn(
    sucursal: 'CATACAMAS',
    sucursalSiglas: 'CT',
    nombreBaseDatos: 'MC_CT',
    numeroCredito: numero,
    totalCapital: total,
    totalIntereses: 0,
    totalMora: 0,
    totalSeguro: 0,
    totalCancelar: total,
    seleccionadoParaCancelar: seleccionado,
  );
}

class _RepositorioFalso implements ComiteRepositoryHN {
  List<CreditoPendienteHn> creditos = [];
  Object? errorUpsert;
  final List<List<CreditoCancelarRequest>> upserts = [];

  @override
  Future<ComiteCreditosPendientesResponse> obtenerCreditosPendientes({
    required String cedula,
  }) async =>
      ComiteCreditosPendientesResponse(data: creditos);

  @override
  Future<void> upsertCreditosCancelar({
    required List<CreditoCancelarRequest> data,
  }) async {
    upserts.add(data);
    if (errorUpsert != null) throw errorUpsert!;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

void main() {
  late _RepositorioFalso repo;
  late ComiteCreditosPendientesCubit cubit;

  setUp(() {
    repo = _RepositorioFalso();
    cubit = ComiteCreditosPendientesCubit(repo);
  });

  tearDown(() => cubit.close());

  test('la selección inicial sale de SeleccionadoParaCancelar', () async {
    repo.creditos = [
      _credito('A', seleccionado: true),
      _credito('B'),
    ];
    await cubit.cargar(cedula: '1503199001027');

    expect(cubit.state.status, Status.done);
    expect(cubit.state.seleccionados, {'A'});
  });

  test('alternar marca y desmarca, y el total sigue la selección', () async {
    repo.creditos = [
      _credito('A', total: 15727.80),
      _credito('B', total: 500),
    ];
    await cubit.cargar(cedula: 'x');

    cubit.alternar('A');
    expect(cubit.state.totalSeleccionado, closeTo(15727.80, 0.001));
    expect(cubit.state.cantidadSeleccionados, 1);

    cubit.alternar('B');
    expect(cubit.state.totalSeleccionado, closeTo(16227.80, 0.001));
    expect(cubit.state.cantidadSeleccionados, 2);

    cubit.alternar('A');
    expect(cubit.state.totalSeleccionado, 500);
    expect(cubit.state.seleccionados, {'B'});
  });

  group('cambios', () {
    test('sin cambios es una lista vacía', () async {
      repo.creditos = [_credito('A', seleccionado: true), _credito('B')];
      await cubit.cargar(cedula: 'x');

      expect(cubit.state.cambios, isEmpty);
    });

    test('marcar uno nuevo y desmarcar uno registrado', () async {
      repo.creditos = [_credito('A', seleccionado: true), _credito('B')];
      await cubit.cargar(cedula: 'x');

      cubit.alternar('A');
      cubit.alternar('B');

      expect(
        cubit.state.cambios.map((c) => c.numeroCredito),
        unorderedEquals(['A', 'B']),
      );
    });
  });

  group('superaMonto', () {
    setUp(() async {
      repo.creditos = [_credito('A', total: 20000)];
      await cubit.cargar(cedula: 'x');
      cubit.alternar('A');
    });

    test('menor que el monto no bloquea', () {
      expect(cubit.state.superaMonto(20000.01), isFalse);
    });

    test('igual al monto bloquea', () {
      expect(cubit.state.superaMonto(20000), isTrue);
    });

    test('mayor que el monto bloquea', () {
      expect(cubit.state.superaMonto(15000), isTrue);
    });

    test('sin seleccionados no bloquea', () {
      cubit.alternar('A');
      expect(cubit.state.superaMonto(0), isFalse);
    });
  });

  group('guardar', () {
    test('sin cambios no llama al upsert y termina en done', () async {
      repo.creditos = [_credito('A', seleccionado: true)];
      await cubit.cargar(cedula: 'x');

      await cubit.guardar(numeroSolicitud: 391);

      expect(repo.upserts, isEmpty);
      expect(cubit.state.statusGuardar, Status.done);
    });

    test('manda solo los cambios con su Activo', () async {
      repo.creditos = [
        _credito('A', seleccionado: true),
        _credito('B'),
        _credito('C'),
      ];
      await cubit.cargar(cedula: 'x');
      cubit.alternar('A');
      cubit.alternar('B');

      await cubit.guardar(numeroSolicitud: 391);

      final enviados = {
        for (final r in repo.upserts.single) r.numeroCredito: r,
      };
      expect(enviados.keys, unorderedEquals(['A', 'B']));
      expect(enviados['A']!.activo, isFalse);
      expect(enviados['B']!.activo, isTrue);
      expect(enviados['B']!.numeroSolicitud, 391);
      expect(cubit.state.statusGuardar, Status.done);
    });

    test('un error conserva la selección y deja el mensaje', () async {
      repo.creditos = [_credito('A')];
      repo.errorUpsert = AppException(optionalMsg: 'Error del backend');
      await cubit.cargar(cedula: 'x');
      cubit.alternar('A');

      await cubit.guardar(numeroSolicitud: 391);

      expect(cubit.state.statusGuardar, Status.error);
      expect(cubit.state.errorMsg, 'Error del backend');
      expect(cubit.state.seleccionados, {'A'});
    });
  });
}
