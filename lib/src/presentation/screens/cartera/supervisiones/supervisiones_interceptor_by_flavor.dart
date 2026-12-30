import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/datasource/flavor/flavor.dart';
import 'package:core_financiero_app/src/presentation/bloc/flavor/flavor_cubit.dart';
import 'package:core_financiero_app/src/presentation/screens/cartera/analisis_solicitudes/hn/supervisiones/select_tipo_supervision_hn_screen.dart';
import 'package:core_financiero_app/src/presentation/screens/cartera/supervisiones/ni/supervisiones_ni_screen.dart';
import 'package:flutter/material.dart';

/// Abre la pantalla de Supervisiones del país activo. Costa Rica no tiene
/// supervisiones (no reutiliza la de Nicaragua).
class SupervisionesInterceptorByFlavor extends StatelessWidget {
  const SupervisionesInterceptorByFlavor({super.key});

  /// Si el país tiene el módulo de supervisiones.
  static bool disponible(Flavor flavor) =>
      flavor == Flavor.honduras || flavor == Flavor.nicaragua;

  @override
  Widget build(BuildContext context) {
    final flavor = global<FlavorCubit>().state.flavor;
    return switch (flavor) {
      Flavor.honduras => const SelectTipoSupervisionHnScreen(),
      Flavor.nicaragua => const SupervisionesNiScreen(),
      _ => const SizedBox(),
    };
  }
}
