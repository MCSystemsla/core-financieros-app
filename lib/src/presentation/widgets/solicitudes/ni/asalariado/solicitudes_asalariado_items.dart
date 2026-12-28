import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/responses/asalariado_responses_local_db.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/slide_pageview_view.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/solicitudes_pendientes/solicitudes_pendientes_rediseno.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/solicitudes_pendientes/ni/solicitudes_pendientes_widget.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class SolicitudesAsalariadoPendientesItems extends StatelessWidget {
  final PageController controller;
  final List<AsalariadoResponsesLocalDb> solicitudesAsalariadoInProgress;
  final List<AsalariadoResponsesLocalDb> solicitudesAsalariadoDone;

  const SolicitudesAsalariadoPendientesItems({
    super.key,
    required this.controller,
    required this.solicitudesAsalariadoInProgress,
    required this.solicitudesAsalariadoDone,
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
            title: 'Solicitudes Asalariado',
          ),
          const Gap(12),
          const SolicitudesPendientesTabBar(),
          Expanded(
            child: TabBarView(
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _SolicitudesPendientesWidget(
                  solicitudesAsalariado: solicitudesAsalariadoInProgress,
                ),
                _SolicitudesEnviadasWidget(
                  solicitudesAsalariado: solicitudesAsalariadoDone,
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class _SolicitudesEnviadasWidget extends StatelessWidget {
  final List<AsalariadoResponsesLocalDb> solicitudesAsalariado;

  const _SolicitudesEnviadasWidget({
    required this.solicitudesAsalariado,
  });

  @override
  Widget build(BuildContext context) {
    if (solicitudesAsalariado.isEmpty) {
      return const SolicitudesPendientesVacio(
          mensaje: 'No hay solicitudes finalizadas');
    }
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      shrinkWrap: true,
      padding: const EdgeInsets.only(top: 10, bottom: 24),
      itemCount: solicitudesAsalariado.length,
      itemBuilder: (BuildContext context, int index) {
        return SolicitudesEnviadasAsalariadoWidget(
          solicitud: solicitudesAsalariado[index],
        );
      },
    );
  }
}

class _SolicitudesPendientesWidget extends StatelessWidget {
  final List<AsalariadoResponsesLocalDb> solicitudesAsalariado;
  const _SolicitudesPendientesWidget({
    required this.solicitudesAsalariado,
  });

  @override
  Widget build(BuildContext context) {
    if (solicitudesAsalariado.isEmpty) {
      return const SolicitudesPendientesVacio(
          mensaje: 'No hay solicitudes pendientes');
    }
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      shrinkWrap: true,
      padding: const EdgeInsets.only(top: 10, bottom: 24),
      itemCount: solicitudesAsalariado.length,
      itemBuilder: (_, int index) {
        return SolicitudesAsalariadoPendientesWidget(
          solicitud: solicitudesAsalariado[index],
        );
      },
    );
  }
}
