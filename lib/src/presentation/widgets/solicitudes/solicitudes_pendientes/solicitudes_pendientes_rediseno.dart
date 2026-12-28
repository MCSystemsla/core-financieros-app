import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/datasource/image_asset/image_asset.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';

/// Pestañas "En progreso" / "Finalizados" de las listas de solicitudes
/// pendientes (HN y NI), con el estilo del rediseño 2026.
///
/// Debe vivir dentro de un `DefaultTabController` de 2 pestañas, igual que
/// el `TabBar` al que reemplaza.
class SolicitudesPendientesTabBar extends StatelessWidget {
  const SolicitudesPendientesTabBar({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: TabBar(
        isScrollable: false,
        labelColor: RedesignColors.green,
        unselectedLabelColor: RedesignColors.inkSubtle,
        indicatorColor: RedesignColors.green,
        indicatorWeight: 3,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: RedesignColors.border,
        labelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        unselectedLabelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
        tabs: [
          Tab(
            icon: Icon(Icons.hourglass_bottom_rounded, size: 22),
            text: 'En progreso',
          ),
          Tab(
            icon: Icon(Icons.check_circle_outline_rounded, size: 22),
            text: 'Finalizados',
          ),
        ],
      ),
    );
  }
}

/// Estado vacío de una pestaña de solicitudes pendientes.
class SolicitudesPendientesVacio extends StatelessWidget {
  final String mensaje;
  const SolicitudesPendientesVacio({super.key, required this.mensaje});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(ImageAsset.noDataBg, height: 140),
            const Gap(20),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: RedesignColors.inkMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
