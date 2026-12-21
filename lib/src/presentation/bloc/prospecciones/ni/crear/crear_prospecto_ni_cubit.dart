import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:core_financiero_app/src/config/local_storage/local_storage.dart';
import 'package:core_financiero_app/src/datasource/prospecciones/ni/crear_prospecto_request.dart';
import 'package:core_financiero_app/src/datasource/prospecciones/ni/prospecciones_catalogos.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/catalogo/catalogo_valor.dart';
import 'package:core_financiero_app/src/domain/exceptions/app_exception.dart';
import 'package:core_financiero_app/src/domain/repository/prospecciones/ni/prospecciones_repository_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:equatable/equatable.dart';

part 'crear_prospecto_ni_state.dart';

/// Formulario de crear prospecto (Nicaragua, SPEC 13). Lo provee
/// `CrearProspectoNiScreen`, que se lo pasa a la pantalla de envío.
class CrearProspectoNiCubit extends Cubit<CrearProspectoNiState> {
  final ProspeccionesRepositoryNi _prospeccionesRepository;

  CrearProspectoNiCubit(this._prospeccionesRepository)
      : super(const CrearProspectoNiState());

  /// Estado que se manda en el body mientras `ESTADOPROSPECCION` está
  /// deshabilitado (ver `cargarCatalogos`).
  static const String estadoPorDefecto = 'REG';

  /// Pide los orígenes. Si falla, el form muestra el error y "Reintentar".
  ///
  /// Temporal: la llamada a `ESTADOPROSPECCION` (`getEstadosProspeccion`)
  /// está comentada y el body manda `estadoPorDefecto`. El campo Estado del
  /// form también está oculto. Para reactivarlo, descomentar ambos.
  Future<void> cargarCatalogos() async {
    if (state.catalogosStatus == Status.inProgress) return;
    emit(
        state.copyWith(catalogosStatus: Status.inProgress, catalogosError: ''));

    try {
      final catalogos = await _prospeccionesRepository.getCatalogos();
      if (isClosed) return;

      emit(state.copyWith(
        catalogosStatus: Status.done,
        origenes: catalogos.origenes,
      ));
    } catch (e) {
      _emitErrorCatalogos(_mensaje(e));
    }

    // try {
    //   final (catalogos, estados) = await (
    //     _prospeccionesRepository.getCatalogos(),
    //     _prospeccionesRepository.getEstadosProspeccion(),
    //   ).wait;
    //   if (isClosed) return;
    //
    //   if (estados.data.isEmpty) {
    //     _emitErrorCatalogos('No se encontraron estados de prospección.');
    //     return;
    //   }
    //
    //   emit(state.copyWith(
    //     catalogosStatus: Status.done,
    //     origenes: catalogos.origenes,
    //     estados: estados.data,
    //   ));
    // } on ParallelWaitError<(ProspeccionesCatalogos?, CatalogoValor?),
    //     (AsyncError?, AsyncError?)> catch (e) {
    //   final error = e.errors.$1?.error ?? e.errors.$2?.error;
    //   _emitErrorCatalogos(_mensaje(error));
    // } catch (e) {
    //   _emitErrorCatalogos(_mensaje(e));
    // }
  }

  void onFieldChanged(CrearProspectoNiState Function() cb) {
    emit(cb());
  }

  /// Arma el body y llama `POST /prospecciones`. No hace nada si ya hay un
  /// envío en curso (evita crear dos prospectos con un doble toque).
  Future<void> enviar() async {
    if (state.envioStatus == Status.inProgress) return;
    emit(state.copyWith(
      envioStatus: Status.inProgress,
      envioError: '',
      idCreado: '',
    ));

    final request = CrearProspectoRequest(
      nombre: state.nombre,
      cedula: state.cedula,
      celular: state.celular,
      telefono: state.telefono,
      direccion: state.direccion,
      barrio: state.barrio,
      municipioCodigo: state.municipioCodigo,
      sucursal: LocalStorage().database,
      // Temporal: `ESTADOPROSPECCION` deshabilitado, ver `cargarCatalogos`.
      // estadoCodigo: state.estadoCodigo,
      estadoCodigo: estadoPorDefecto,
      origen: state.origen,
      observacion: state.observacion,
    );

    try {
      final id = await _prospeccionesRepository.crearProspecto(request);
      if (isClosed) return;
      emit(state.copyWith(envioStatus: Status.done, idCreado: id));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(envioStatus: Status.error, envioError: _mensaje(e)));
    }
  }

  void _emitErrorCatalogos(String errorMsg) {
    if (isClosed) return;
    emit(state.copyWith(
      catalogosStatus: Status.error,
      catalogosError: errorMsg,
    ));
  }

  String _mensaje(Object? error) {
    if (error is AppException) return error.optionalMsg;
    return 'Ocurrió un error inesperado. Intenta de nuevo.';
  }
}
