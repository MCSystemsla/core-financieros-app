import 'dart:async';

import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/config/local_storage/local_storage.dart';
import 'package:core_financiero_app/src/datasource/analisis/hn/local_db/services/analisis_box_service_hn.dart';
import 'package:core_financiero_app/src/datasource/flavor/flavor.dart';
import 'package:core_financiero_app/src/datasource/local_db/solicitudes_pendientes.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/hn/solicitudes/asalariado/local_db/solicitudes_hn_box_service.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/solicitudes_db_service.dart';
import 'package:isar/isar.dart';
import 'package:logger/logger.dart';

/// Lo que el asesor tiene guardado en el teléfono y todavía no llegó al
/// backend. Solo cuenta lo que tiene una marca fiable de "no enviado":
///
/// - Solicitudes offline terminadas. HN: nueva y asalariado con `isDone` y sin
///   `numeroSolicitud` (represtamo HN no tiene cómo saberlo). NI/CR: las tres
///   con `isDone && !hasVerified`.
/// - Fiadores pendientes (HN o NI/CR) y borradores de plan de inversión (HN y
///   NI) del asesor actual. Se ignoran los de solicitudes sin número
///   (`numeroSolicitud < 0`): no se pueden enviar hasta vincularlos.
/// - Formularios Kiva firmados que el backend no recibió (NI/CR), uno por
///   solicitud.
///
/// Análisis, imágenes y ubicación quedan fuera: no tienen marca de enviado.
class PendientesTelefono {
  const PendientesTelefono({
    this.solicitudes = 0,
    this.fiadoresPorSolicitud = const {},
    this.planesInversion = const [],
    this.kiva = 0,
  });

  static const vacio = PendientesTelefono();

  final int solicitudes;

  /// Número de solicitud → fiadores pendientes de esa solicitud.
  final Map<int, int> fiadoresPorSolicitud;

  /// Números de solicitud con un borrador de plan de inversión.
  final List<int> planesInversion;

  final int kiva;

  int get fiadores => fiadoresPorSolicitud.values.fold(0, (a, b) => a + b);

  int get total => solicitudes + fiadores + planesInversion.length + kiva;

  bool get hayPendientes => total > 0;

  /// Cuenta lo pendiente del asesor actual para [flavor]. Nunca lanza: si una
  /// fuente falla, se cuenta como 0 y se registra en el log.
  static Future<PendientesTelefono> contar(Flavor flavor) async {
    final userId = LocalStorage().userId;
    final esHn = flavor == Flavor.honduras;

    final solicitudes = contarSolicitudes(flavor);
    final fiadores = _seguro(
      () => esHn ? _fiadoresHn(userId) : _fiadoresNi(userId),
      porDefecto: const <int, int>{},
    );
    final planes = _seguro(
      () => switch (flavor) {
        Flavor.honduras || Flavor.nicaragua => _planesInversion(userId),
        _ => const <int>[],
      },
      porDefecto: const <int>[],
    );
    final kiva = esHn ? 0 : await _kiva();

    return PendientesTelefono(
      solicitudes: solicitudes,
      fiadoresPorSolicitud: fiadores,
      planesInversion: planes,
      kiva: kiva,
    );
  }

  /// Solo las solicitudes offline terminadas y sin enviar (mismo criterio que
  /// [solicitudes]). Nunca lanza.
  static int contarSolicitudes(Flavor flavor) => _seguro(
        () => flavor == Flavor.honduras ? _solicitudesHn() : _solicitudesNi(),
        porDefecto: 0,
      );

  /// Eventos que pueden cambiar el conteo (cualquier cambio en las tablas que
  /// se cuentan). Pueden llegar muchos seguidos: conviene agruparlos.
  static List<Stream<void>> cambios(Flavor flavor) {
    final analisis = global<AnalisisBoxServiceHn>();
    final esHn = flavor == Flavor.honduras;
    final streams = <Stream<void>>[];
    if (esHn) {
      final hn = global<SolicitudesHnBoxService>();
      streams
        ..add(hn.solicitudesNuevaMenorBox.query().watch())
        ..add(hn.solicitudesAsalariadoBox.query().watch())
        ..add(analisis.analisisFiadorHnLocalDbBox.query().watch());
    } else {
      final ni = global<ObjectBoxService>();
      streams
        ..add(ni.solicitudesResponsesBox.query().watch())
        ..add(ni.solicitudesAsalariadoResponsesBox.query().watch())
        ..add(ni.solicitudesReprestamoResponsesBox.query().watch())
        ..add(analisis.analisisFiadorNiLocalDbBox.query().watch());
      final isar = Isar.getInstance();
      if (isar != null) streams.add(isar.solicitudesPendientes.watchLazy());
    }
    if (flavor == Flavor.honduras || flavor == Flavor.nicaragua) {
      streams.add(analisis.analisisPlanInversionHnLocalDbBox.query().watch());
    }
    return streams;
  }

  static int _solicitudesHn() {
    final hn = global<SolicitudesHnBoxService>();
    bool pendiente(bool isDone, String? numero) =>
        isDone && (numero ?? '').trim().isEmpty;
    final nuevas = hn
        .getSolicitudesNueva()
        .where((s) => pendiente(s.isDone, s.numeroSolicitud))
        .length;
    final asalariados = hn
        .getSolicitudesAsalariado()
        .where((s) => pendiente(s.isDone, s.numeroSolicitud))
        .length;
    return nuevas + asalariados;
  }

  static int _solicitudesNi() =>
      global<ObjectBoxService>().sendSolicitudesWhenIsDone().length;

  static Map<int, int> _fiadoresHn(String userId) => _agrupar(
        global<AnalisisBoxServiceHn>()
            .analisisFiadorHnLocalDbBox
            .getAll()
            .where((f) => f.userId == userId)
            .map((f) => f.numeroSolicitud),
      );

  static Map<int, int> _fiadoresNi(String userId) => _agrupar(
        global<AnalisisBoxServiceHn>()
            .analisisFiadorNiLocalDbBox
            .getAll()
            .where((f) => f.userId == userId)
            .map((f) => f.numeroSolicitud),
      );

  static List<int> _planesInversion(String userId) =>
      global<AnalisisBoxServiceHn>()
          .analisisPlanInversionHnLocalDbBox
          .getAll()
          .where((p) => p.userId == userId && p.numeroSolicitud >= 0)
          .map((p) => p.numeroSolicitud)
          .toSet()
          .toList()
        ..sort();

  static Map<int, int> _agrupar(Iterable<int> numeros) {
    final porSolicitud = <int, int>{};
    for (final numero in numeros) {
      if (numero < 0) continue;
      porSolicitud[numero] = (porSolicitud[numero] ?? 0) + 1;
    }
    return porSolicitud;
  }

  static Future<int> _kiva() async {
    try {
      final isar = Isar.getInstance();
      if (isar == null) return 0;
      final filas = await isar.solicitudesPendientes
          .filter()
          .isSendedEqualTo(true)
          .and()
          .formSendedEqualTo(false)
          .findAll();
      // Puede haber más de una fila por solicitud (la sincronización guarda
      // una nueva); se cuenta una por `solicitudId`.
      final ids = <String>{};
      var sinId = 0;
      for (final fila in filas) {
        final id = fila.solicitudId;
        if (id == null || id.isEmpty) {
          sinId++;
        } else {
          ids.add(id);
        }
      }
      return ids.length + sinId;
    } catch (e) {
      Logger().e('PendientesTelefono: error al contar Kiva: $e');
      return 0;
    }
  }

  static T _seguro<T>(T Function() leer, {required T porDefecto}) {
    try {
      return leer();
    } catch (e) {
      Logger().e('PendientesTelefono: error al contar: $e');
      return porDefecto;
    }
  }
}
