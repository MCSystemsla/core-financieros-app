import 'dart:async';

import 'package:core_financiero_app/src/datasource/supervisiones/ni/create_supervision_ni_requests.dart';
import 'package:core_financiero_app/src/datasource/supervisiones/ni/supervision_data_ni.dart';
import 'package:core_financiero_app/src/datasource/supervisiones/ni/supervision_estado_ni.dart';
import 'package:core_financiero_app/src/datasource/supervisiones/ni/supervision_montos_ni.dart';
import 'package:core_financiero_app/src/domain/exceptions/app_exception.dart';
import 'package:core_financiero_app/src/domain/repository/supervisiones/ni/supervisiones_repository_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/supervisiones/ni/crear_supervision_ni/crear_supervision_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/supervisiones/ni/supervision_data_ni/supervision_data_ni_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

class _RepoFalso implements SupervisionesRepositoryNi {
  AppException? error;
  Completer<String>? pendiente;
  int envios = 0;
  SupervisionDataNiResponse data =
      const SupervisionDataNiResponse(data: [], nombreCoordinador: '');

  Future<String> _post() async {
    envios++;
    if (error != null) throw error!;
    if (pendiente != null) return pendiente!.future;
    return 'creada';
  }

  @override
  Future<String> createSupervisionCoordinador(
    CreateSupervisionCoordinadorNi request,
  ) =>
      _post();

  @override
  Future<String> createSupervisionRegional(
    CreateSupervisionCoordinadorNi request,
  ) =>
      _post();

  @override
  Future<String> createSupervisionCredito(CreateSupervisionCreditoNi request) =>
      _post();

  @override
  Future<String> createSupervisionRiesgo(CreateSupervisionRiesgoNi request) =>
      _post();

  @override
  Future<SupervisionDataNiResponse> getDataSolicitud({
    int? numeroSolicitud,
    String? cedulaIdentidad,
  }) async {
    if (error != null) throw error!;
    return data;
  }

  @override
  Future<SupervisionEstadoNi> getEstado({
    required int numeroSolicitud,
    required String tipoSolicitud,
  }) =>
      throw UnimplementedError();

  @override
  Future<SupervisionMontosNi> getMontosAnalisis({
    required int numeroSolicitud,
  }) =>
      throw UnimplementedError();
}

const _riesgo = CreateSupervisionRiesgoNi(
  numeroSolicitud: 1,
  tipoSolicitud: 'ASAL',
  conclusiones: 'c',
  observaciones: 'o',
);

void main() {
  late _RepoFalso repo;

  setUp(() => repo = _RepoFalso());

  group('CrearSupervisionNiCubit', () {
    test('éxito guarda el message y el tipo', () async {
      final cubit = CrearSupervisionNiCubit(repo);

      await cubit.crearRiesgo(_riesgo);

      expect(cubit.state.status, Status.done);
      expect(cubit.state.message, 'creada');
      expect(cubit.state.tipo, TipoSupervisionNi.riesgo);
      await cubit.close();
    });

    test('error deja el mensaje del backend', () async {
      repo.error = AppException(optionalMsg: 'Ya existe');
      final cubit = CrearSupervisionNiCubit(repo);

      await cubit.crearRiesgo(_riesgo);

      expect(cubit.state.status, Status.error);
      expect(cubit.state.errorMsg, 'Ya existe');
      await cubit.close();
    });

    test('ignora un segundo envío mientras el primero sigue', () async {
      repo.pendiente = Completer<String>();
      final cubit = CrearSupervisionNiCubit(repo);

      final primero = cubit.crearRiesgo(_riesgo);
      await cubit.crearRiesgo(_riesgo);
      repo.pendiente!.complete('creada');
      await primero;

      expect(repo.envios, 1);
      expect(cubit.state.status, Status.done);
      await cubit.close();
    });
  });

  group('SupervisionDataNiCubit', () {
    test('expone la primera solicitud y el coordinador', () async {
      repo.data = const SupervisionDataNiResponse(
        nombreCoordinador: 'Ana',
        data: [
          SupervisionDataNi(
            numeroSolicitud: '10',
            nombreCliente: 'Juan',
            destino: 'd',
            codEstadoSol: 'AUT',
          ),
        ],
      );
      final cubit = SupervisionDataNiCubit(repo);

      await cubit.buscar(numeroSolicitud: 10);

      expect(cubit.state.status, Status.done);
      expect(cubit.state.solicitud?.numero, 10);
      expect(cubit.state.nombreCoordinador, 'Ana');
      await cubit.close();
    });
  });

  group('tipoSolicitudSupervisionNi', () {
    test('normaliza a los códigos de los POST', () {
      expect(tipoSolicitudSupervisionNi('ASALARIADO'), 'ASAL');
      expect(tipoSolicitudSupervisionNi('asal'), 'ASAL');
      expect(tipoSolicitudSupervisionNi('Nueva Menor'), 'NUEVAMENOR');
      expect(tipoSolicitudSupervisionNi('REPRESTAMO'), 'REPRESTAMO');
      expect(tipoSolicitudSupervisionNi('GRUPAL'), isNull);
      expect(tipoSolicitudSupervisionNi(null), isNull);
    });
  });
}
