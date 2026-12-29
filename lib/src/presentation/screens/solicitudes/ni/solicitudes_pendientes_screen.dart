// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/responses/asalariado_responses_local_db.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/responses/represtamo_responses_local_db.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/asalariado/solicitudes_asalariado_items.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/represtamo/solicitudes_pendientes_items.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/represtamo/solicitudes_represtamo_pendientes_items.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/solicitud_loading.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/screen_header_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/responses/responses_local_db.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/solicitudes_db_service.dart';
import 'package:core_financiero_app/src/presentation/bloc/solicitudes/solicitudes_offline/solicitudes_offline_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/error_state_view.dart';

class SolicitudesPendientesScreen extends StatelessWidget {
  const SolicitudesPendientesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (ctx) => SolicitudesOfflineCubit(
            global<ObjectBoxService>(),
          )
            ..deleteItemByDeterminateDay()
            ..getSolicitudesOffline(),
        ),
      ],
      child: Scaffold(
        backgroundColor: RedesignColors.background,
        body: SafeArea(
          child: Column(
            children: [
              ScreenHeaderWidget(
                title: 'Solicitudes pendientes',
                subtitle: 'Guardadas en este teléfono',
                onBack: () => Navigator.of(context).maybePop(),
              ),
              const Expanded(child: _SolicitudesPendientesBody()),
            ],
          ),
        ),
      ),
    );
  }
}

class _SolicitudesPendientesBody extends StatelessWidget {
  const _SolicitudesPendientesBody();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SolicitudesOfflineCubit, SolicitudesOfflineState>(
      builder: (context, state) {
        return switch (state) {
          OnSolicitudesOfflineSuccess() => SolicitudesCreditoView(
              solicitudesAsalariado: state.solicitudesAsalariado,
              solicitudesOffline: state.solicitudesOffline,
              solicitudesOfflineReprestamo: state.solicitudesOfflineReprestamo,
            ),
          OnSolicitudesOfflineError() => ErrorStateView(
              onPressed: () {
                context.read<SolicitudesOfflineCubit>().getSolicitudesOffline();
              },
              errorMsg: state.errorMsg,
              needToGoBack: true,
            ),
          OnSolicitudesOfflineLoading() => const SolicitudLoading(),
          _ => const SizedBox(),
        };
      },
    );
  }
}

class SolicitudesCreditoView extends StatelessWidget {
  final List<ResponseLocalDb> solicitudesOffline;
  final List<ReprestamoResponsesLocalDb> solicitudesOfflineReprestamo;
  final List<AsalariadoResponsesLocalDb> solicitudesAsalariado;

  const SolicitudesCreditoView({
    super.key,
    required this.solicitudesOffline,
    required this.solicitudesOfflineReprestamo,
    required this.solicitudesAsalariado,
  });

  @override
  Widget build(BuildContext context) {
    final controller = PageController();

    return PageView(
      controller: controller,
      children: [
        SolicitudesPendientesItems(
          solicitudesOfflinePending: solicitudesOffline
              .where(
                (element) => element.isDone == false,
              )
              .toList(),
          solicitudesOfflineDone: solicitudesOffline
              .where(
                (element) => element.isDone == true,
              )
              .toList(),
          controller: controller,
        ),
        SolicitudesAsalariadoPendientesItems(
          controller: controller,
          solicitudesAsalariadoInProgress: solicitudesAsalariado
              .where(
                (element) => element.isDone == false,
              )
              .toList(),
          solicitudesAsalariadoDone: solicitudesAsalariado
              .where(
                (element) => element.isDone == true,
              )
              .toList(),
        ),
        SolicitudesReprestamoPendientesItems(
          solicitudesReprestamoOfflinePending: solicitudesOfflineReprestamo
              .where(
                (element) => element.isDone == false,
              )
              .toList(),
          solicitudesReprestamoOfflineDone: solicitudesOfflineReprestamo
              .where(
                (element) => element.isDone == true,
              )
              .toList(),
          controller: controller,
        ),
      ],
    );
  }
}
