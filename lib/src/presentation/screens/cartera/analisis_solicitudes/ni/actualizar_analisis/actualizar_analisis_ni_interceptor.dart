import 'package:core_financiero_app/src/presentation/screens/cartera/analisis_solicitudes/analisis_solicitudes_interceptor_type.dart';
import 'package:core_financiero_app/src/presentation/screens/cartera/analisis_solicitudes/ni/actualizar_analisis/actualizar_analisis_asalariado_ni_screen.dart';
import 'package:core_financiero_app/src/presentation/screens/cartera/analisis_solicitudes/ni/actualizar_analisis/actualizar_analisis_menor_mil_ni_screen.dart';
import 'package:core_financiero_app/src/presentation/screens/cartera/analisis_solicitudes/ni/actualizar_analisis/actualizar_analisis_ni_shell.dart';
import 'package:core_financiero_app/src/presentation/screens/cartera/analisis_solicitudes/ni/actualizar_analisis/actualizar_analisis_nueva_mayor_mil_ni_screen.dart';
import 'package:core_financiero_app/src/presentation/screens/cartera/analisis_solicitudes/ni/actualizar_analisis/actualizar_analisis_represtamo_mayor_mil_ni_screen.dart';
import 'package:flutter/material.dart';

/// `TipoSolicitud` que espera `GET .../analisis/data-by-number` para cada
/// tipo de análisis NI. Grupal no aplica en NI.
String tipoSolicitudDataNi(AnalisisSolicitudesInterceptorType type) =>
    switch (type) {
      AnalisisSolicitudesInterceptorType.nueva ||
      AnalisisSolicitudesInterceptorType.nuevaMayorAMil =>
        'NUEVAMENOR',
      AnalisisSolicitudesInterceptorType.represtamo ||
      AnalisisSolicitudesInterceptorType.represtamoMayorAMil =>
        'REPRESTAMO',
      AnalisisSolicitudesInterceptorType.asalariado => 'ASALARIADO',
      AnalisisSolicitudesInterceptorType.grupal => '',
    };

/// Abre la pantalla de actualizar análisis NI de cada tipo, con el mismo
/// `switch` que `AnalisisSolicitudesInterceptor`: represtamo menor a mil
/// usa la pantalla de menor a mil, y grupal no aplica.
class ActualizarAnalisisNiInterceptor extends StatelessWidget {
  /// Nombre de la ruta con la que el sheet abre el flujo; la pantalla de envío
  /// lo usa para volver a la lista.
  static const routeName = 'actualizar-analisis-ni';

  /// Ruta del flujo. Hace `pop(true)` cuando el análisis se actualizó, para
  /// que quien la abrió refresque la lista.
  static Route<bool> route({
    required AnalisisSolicitudesInterceptorType type,
    required int numeroSolicitud,
    required String title,
    required String subtitle,
    required String description,
    required int index,
  }) =>
      MaterialPageRoute<bool>(
        settings: const RouteSettings(name: routeName),
        builder: (_) => ActualizarAnalisisNiInterceptor(
          type: type,
          numeroSolicitud: numeroSolicitud,
          title: title,
          subtitle: subtitle,
          description: description,
          index: index,
        ),
      );

  /// Cierra el formulario y el envío, y vuelve a la lista con `true`.
  static void volverALista(BuildContext context) {
    final navigator = Navigator.of(context);
    var hayRuta = false;
    navigator.popUntil((route) {
      hayRuta = route.settings.name == routeName;
      return hayRuta || route.isFirst;
    });
    if (hayRuta) navigator.pop(true);
  }

  final AnalisisSolicitudesInterceptorType type;
  final int numeroSolicitud;
  final String title;
  final String subtitle;
  final String description;
  final int index;

  const ActualizarAnalisisNiInterceptor({
    super.key,
    required this.type,
    required this.numeroSolicitud,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final solicitud = SolicitudActualizarNi(
      numeroSolicitud: numeroSolicitud,
      tipoSolicitud: tipoSolicitudDataNi(type),
      title: title,
      subtitle: subtitle,
      description: description,
      index: index,
    );
    return switch (type) {
      AnalisisSolicitudesInterceptorType.nueva ||
      AnalisisSolicitudesInterceptorType.represtamo =>
        ActualizarAnalisisMenorMilNiScreen(
          solicitud: solicitud,
          tipoSolicitudType: type,
        ),
      AnalisisSolicitudesInterceptorType.nuevaMayorAMil =>
        ActualizarAnalisisNuevaMayorMilNiScreen(solicitud: solicitud),
      AnalisisSolicitudesInterceptorType.represtamoMayorAMil =>
        ActualizarAnalisisReprestamoMayorMilNiScreen(solicitud: solicitud),
      AnalisisSolicitudesInterceptorType.asalariado =>
        ActualizarAnalisisAsalariadoNiScreen(solicitud: solicitud),
      AnalisisSolicitudesInterceptorType.grupal => const Text('grupal'),
    };
  }
}
