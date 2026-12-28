import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/solicitudes_db_service.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/solicitudes/solicitud_represtamo/solicitud_represtamo_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/envio_solicitud_ni.dart';
import 'package:core_financiero_app/src/utils/extensions/string/string_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ReprestamoSendingWidget extends StatefulWidget {
  final int solicitudId;

  const ReprestamoSendingWidget({
    super.key,
    required this.solicitudId,
  });

  @override
  State<ReprestamoSendingWidget> createState() =>
      _ReprestamoSendingWidgetState();
}

class _ReprestamoSendingWidgetState extends State<ReprestamoSendingWidget> {
  final localDbProvider = global<ObjectBoxService>();

  @override
  void initState() {
    super.initState();
    final imagesCedula = localDbProvider.getCedula(
      cedula: context.read<SolicitudReprestamoCubit>().state.cedula,
      tipoSolicitud: 'REPRESTAMO',
    );
    context.read<SolicitudReprestamoCubit>().saveCedula(
          cedulaFrontPath: imagesCedula?.imageFrontCedula,
          cedulaBackPath: imagesCedula?.imageBackCedula,
        );

    context.read<SolicitudReprestamoCubit>().createSolicitudReprestamo();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SolicitudReprestamoCubit, SolicitudReprestamoState>(
      listener: (context, state) {
        if (state.status == Status.done) {
          context.read<SolicitudReprestamoCubit>().onFieldChanged(
                () => state.copyWith(
                  hasVerified: true,
                  isDone: true,
                ),
              );
          context.read<SolicitudReprestamoCubit>().sendCedulaImages(
                numeroSolicitud: int.tryParse(state.numeroSolicitud) ?? 0,
              );
        }
      },
      builder: (context, state) {
        return EnvioSolicitudNiView(
          tipoSolicitud: 'REPRÉSTAMO',
          status: state.status,
          mensajeExito: state.successMsg,
          numeroSolicitud: state.numeroSolicitud,
          mensajeError: state.errorMsg.capitalizeAll,
          onReintentar: () => context
              .read<SolicitudReprestamoCubit>()
              .createSolicitudReprestamo(),
        );
      },
    );
  }
}
