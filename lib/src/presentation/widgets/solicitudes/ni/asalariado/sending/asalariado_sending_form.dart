import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/solicitudes_db_service.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/solicitudes/solicitud_asalariado/solicitud_asalariado_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/envio_solicitud_ni.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AsalariadoSendingForm extends StatefulWidget {
  final int solicitudId;
  const AsalariadoSendingForm({super.key, required this.solicitudId});

  @override
  State<AsalariadoSendingForm> createState() => _AsalariadoSendingFormState();
}

class _AsalariadoSendingFormState extends State<AsalariadoSendingForm> {
  final localDbProvider = global<ObjectBoxService>();

  @override
  initState() {
    super.initState();
    final imagesCedula = localDbProvider.getCedula(
      cedula: context.read<SolicitudAsalariadoCubit>().state.cedula,
      tipoSolicitud: 'ASALARIADO',
    );
    context.read<SolicitudAsalariadoCubit>().saveCedula(
          cedulaFrontPath: imagesCedula?.imageFrontCedula,
          cedulaBackPath: imagesCedula?.imageBackCedula,
        );
    context.read<SolicitudAsalariadoCubit>().createSolicitudAsalariado();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SolicitudAsalariadoCubit, SolicitudAsalariadoState>(
      listener: (context, state) {
        if (state.status == Status.done) {
          context.read<SolicitudAsalariadoCubit>().onFieldChanged(
                () => state.copyWith(
                  hasVerified: true,
                  isDone: true,
                ),
              );
          context.read<SolicitudAsalariadoCubit>().sendCedulaImages(
                numeroSolicitud: int.tryParse(state.numeroSolicitud) ?? 0,
              );
        }
      },
      builder: (context, state) {
        return EnvioSolicitudNiView(
          tipoSolicitud: 'ASALARIADO',
          status: state.status,
          mensajeExito: state.successMsg,
          numeroSolicitud: state.numeroSolicitud,
          mensajeError: state.errorMsg,
          onReintentar: () => context
              .read<SolicitudAsalariadoCubit>()
              .createSolicitudAsalariado(),
        );
      },
    );
  }
}
