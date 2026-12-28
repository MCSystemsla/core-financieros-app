import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/responses/responses_local_db.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/slide_pageview_view.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/solicitudes_pendientes/solicitudes_pendientes_rediseno.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/solicitudes_pendientes/ni/solicitudes_pendientes_widget.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class SolicitudesPendientesItems extends StatelessWidget {
  final PageController controller;
  final List<ResponseLocalDb> solicitudesOfflinePending;
  final List<ResponseLocalDb> solicitudesOfflineDone;
  const SolicitudesPendientesItems({
    super.key,
    required this.solicitudesOfflinePending,
    required this.solicitudesOfflineDone,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const Gap(16),
          SlidePageviewView(
            controller: controller,
            title: 'Solicitudes Nuevas',
          ),
          const Gap(12),
          const SolicitudesPendientesTabBar(),
          Expanded(
            child: TabBarView(
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _SolicitudesPendientesWidget(
                  solicitudesOffline: solicitudesOfflinePending,
                ),
                _SolicitudesEnviadasWidget(
                  solicitudesOffline: solicitudesOfflineDone,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SolicitudesEnviadasWidget extends StatelessWidget {
  final List<ResponseLocalDb> solicitudesOffline;

  const _SolicitudesEnviadasWidget({
    required this.solicitudesOffline,
  });

  @override
  Widget build(BuildContext context) {
    if (solicitudesOffline.isEmpty) {
      return const SolicitudesPendientesVacio(
          mensaje: 'No hay solicitudes finalizadas');
    }
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      shrinkWrap: true,
      padding: const EdgeInsets.only(top: 10, bottom: 24),
      itemCount: solicitudesOffline.length,
      itemBuilder: (BuildContext context, int index) {
        return SolciitudesEnviadasNiWidget(
          solicitud: solicitudesOffline[index],
        );
      },
    );
  }
}

class _SolicitudesPendientesWidget extends StatelessWidget {
  final List<ResponseLocalDb> solicitudesOffline;
  const _SolicitudesPendientesWidget({
    required this.solicitudesOffline,
  });

  @override
  Widget build(BuildContext context) {
    if (solicitudesOffline.isEmpty) {
      return const SolicitudesPendientesVacio(
          mensaje: 'No hay solicitudes pendientes');
    }
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      shrinkWrap: true,
      padding: const EdgeInsets.only(top: 10, bottom: 24),
      itemCount: solicitudesOffline.length,
      itemBuilder: (BuildContext context, int index) {
        return SolicitudesPendientesNIWidget(
          solicitud: solicitudesOffline[index],
        );
      },
    );
  }
}
