import 'package:core_financiero_app/src/datasource/comite/comite__approved_grupal_schema.dart';
import 'package:core_financiero_app/src/domain/repository/comite/hn/comite_repository_hn.dart';
import 'package:core_financiero_app/src/presentation/bloc/comite/v2_comite_solicitudes_grupales/v2_comite_solicitudes_grupales_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

/// Estas pruebas no tocan la red: cualquier llamada al repositorio falla.
class _RepositorioSinRed implements ComiteRepositoryHN {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

ComiteGroupMember _member(
  int numeroSolicitud, {
  num monto = 10000,
  bool compartida = true,
}) {
  return ComiteGroupMember(
    numeroSolicitud: numeroSolicitud,
    observacion: '',
    formaPagoCodigo: 'CUOTA',
    tipoSolicitudCodigo: 'NUEVAMENOR',
    productoCodigo: 'GRUPAL',
    modificaActa: GrupalModificaActa(
      monto: monto,
      montoSeguro: 0,
      porcentajeComision: 0,
      plazo: 12,
      sectorCodigo: 'COM',
      actividadCodigo: 'ROPA',
      fuenteFinanciamientoCodigo: 'PROPIO',
      tasaInteresCorriente: 28.5,
      tasaInteresMoratorio: 36,
      monedaDesembolsoCodigo: 'HNL',
      tipoDesembolsoCodigo: 'EFE',
      promotorId: 1,
      esReestructurado: false,
      comisionFinanciada: false,
      cuotaNivelada: true,
      montoSinComision: monto,
      periodoGracia: 0,
      esRetencion: false,
      seguroMemorialMensual: 0,
      usaConfiguracionCompartida: compartida,
      tipoCreditoNombre: 'Comercio',
      tipoProgramaCodigo: 'MUJER',
    ),
    insertaAprobacion: GrupalInsertaAprobacion(
      periodicidadPrinicipalCodigo: 'MEN',
      periodicidadInteresCodigo: 'MEN',
      alVencimiento: false,
      fechaAprobacion: DateTime.utc(2026, 12, 21),
      aprobacionDigital: false,
      esRecalculado: false,
    ),
  );
}

void main() {
  late V2ComiteSolicitudesGrupalesCubit cubit;

  setUp(() {
    cubit = V2ComiteSolicitudesGrupalesCubit(_RepositorioSinRed());
  });

  tearDown(() => cubit.close());

  group('upsertMember', () {
    test('agrega un integrante nuevo y devuelve false', () {
      final reemplazo = cubit.upsertMember(_member(1));

      expect(reemplazo, isFalse);
      expect(cubit.state.totalVerificados, 1);
      expect(cubit.state.estaVerificado(1), isTrue);
      expect(cubit.state.estaVerificado(2), isFalse);
    });

    test('re-verificar reemplaza sin duplicar y devuelve true', () {
      cubit.upsertMember(_member(1, monto: 10000));
      cubit.upsertMember(_member(2));

      final reemplazo = cubit.upsertMember(_member(1, monto: 15000));

      expect(reemplazo, isTrue);
      expect(cubit.state.totalVerificados, 2);
      final miembro =
          cubit.state.groupMembers.firstWhere((m) => m.numeroSolicitud == 1);
      expect(miembro.modificaActa.monto, 15000);
      // Conserva el orden original.
      expect(cubit.state.groupMembers.first.numeroSolicitud, 1);
    });
  });

  group('quitarVerificadosCompartidos', () {
    test('quita los compartidos, conserva los individuales y devuelve cuántos',
        () {
      cubit.upsertMember(_member(1, compartida: true));
      cubit.upsertMember(_member(2, compartida: false));
      cubit.upsertMember(_member(3, compartida: true));

      final quitados = cubit.quitarVerificadosCompartidos();

      expect(quitados, 2);
      expect(cubit.state.totalVerificados, 1);
      expect(cubit.state.estaVerificado(2), isTrue);
    });

    test('sin compartidos devuelve 0 y no cambia la lista', () {
      cubit.upsertMember(_member(1, compartida: false));

      expect(cubit.quitarVerificadosCompartidos(), 0);
      expect(cubit.state.totalVerificados, 1);
    });
  });

  test('limpiarVerificados deja la lista vacía', () {
    cubit.upsertMember(_member(1));
    cubit.upsertMember(_member(2));

    cubit.limpiarVerificados();

    expect(cubit.state.totalVerificados, 0);
  });

  group('todosVerificados', () {
    test('con 0 integrantes es false', () {
      expect(cubit.state.todosVerificados(0), isFalse);
    });

    test('parcial es false', () {
      cubit.upsertMember(_member(1));
      cubit.upsertMember(_member(2));

      expect(cubit.state.todosVerificados(3), isFalse);
    });

    test('completo es true', () {
      cubit.upsertMember(_member(1));
      cubit.upsertMember(_member(2));
      cubit.upsertMember(_member(3));

      expect(cubit.state.todosVerificados(3), isTrue);
    });
  });
}
