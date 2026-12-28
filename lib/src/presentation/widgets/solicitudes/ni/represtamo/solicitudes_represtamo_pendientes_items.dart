import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/responses/represtamo_responses_local_db.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/slide_pageview_view.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/solicitudes_pendientes/solicitudes_pendientes_rediseno.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/solicitudes_pendientes/ni/solicitudes_pendientes_widget.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class SolicitudesReprestamoPendientesItems extends StatelessWidget {
  final PageController controller;
  final List<ReprestamoResponsesLocalDb> solicitudesReprestamoOfflinePending;
  final List<ReprestamoResponsesLocalDb> solicitudesReprestamoOfflineDone;
  const SolicitudesReprestamoPendientesItems({
    super.key,
    required this.solicitudesReprestamoOfflinePending,
    required this.solicitudesReprestamoOfflineDone,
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
            title: 'Solicitudes Represtamo',
          ),
          const Gap(12),
          const SolicitudesPendientesTabBar(),
          Expanded(
            child: TabBarView(
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _SolicitudesPendientesWidget(
                  solicitudesReprestamoOffline:
                      solicitudesReprestamoOfflinePending,
                ),
                _SolicitudesEnviadasWidget(
                  solicitudesReprestamoOffline:
                      solicitudesReprestamoOfflineDone,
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
  final List<ReprestamoResponsesLocalDb> solicitudesReprestamoOffline;
  const _SolicitudesEnviadasWidget({
    required this.solicitudesReprestamoOffline,
  });

  @override
  Widget build(BuildContext context) {
    if (solicitudesReprestamoOffline.isEmpty) {
      return const SolicitudesPendientesVacio(
          mensaje: 'No hay solicitudes finalizadas');
    }
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      shrinkWrap: true,
      padding: const EdgeInsets.only(top: 10, bottom: 24),
      itemCount: solicitudesReprestamoOffline.length,
      itemBuilder: (_, int index) {
        return SolicitudesReprestamoPendientesWidget(
          solicitud: solicitudesReprestamoOffline[index],
        );
      },
    );
  }
}

class _SolicitudesPendientesWidget extends StatelessWidget {
  final List<ReprestamoResponsesLocalDb> solicitudesReprestamoOffline;
  const _SolicitudesPendientesWidget({
    required this.solicitudesReprestamoOffline,
  });

  @override
  Widget build(BuildContext context) {
    if (solicitudesReprestamoOffline.isEmpty) {
      return const SolicitudesPendientesVacio(
          mensaje: 'No hay solicitudes pendientes');
    }
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      shrinkWrap: true,
      padding: const EdgeInsets.only(top: 10, bottom: 24),
      itemCount: solicitudesReprestamoOffline.length,
      itemBuilder: (_, int index) {
        return SolicitudesReprestamoPendientesWidget(
          solicitud: solicitudesReprestamoOffline[index],
        );
      },
    );
  }
}
