import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/solicitudes/solicitud_nueva_menor/solicitud_nueva_menor_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/envio_solicitud_ni.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SendingFormWidget extends StatefulWidget {
  final int solicitudId;
  const SendingFormWidget({super.key, required this.solicitudId});

  @override
  State<SendingFormWidget> createState() => _SendingFormWidgetState();
}

class _SendingFormWidgetState extends State<SendingFormWidget> {
  @override
  void initState() {
    super.initState();
    context.read<SolicitudNuevaMenorCubit>().createSolicitudNuevaMenor();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SolicitudNuevaMenorCubit, SolicitudNuevaMenorState>(
      listener: (context, state) {
        if (state.status == Status.done) {
          context
              .read<SolicitudNuevaMenorCubit>()
              .onFieldChanged(() => state.copyWith(
                    hasVerified: true,
                    isDone: true,
                  ));
          context.read<SolicitudNuevaMenorCubit>().sendCedulaImages(
                numeroSolicitud: int.tryParse(state.numeroSolicitud) ?? 0,
              );
        }
      },
      builder: (context, state) {
        return EnvioSolicitudNiView(
          tipoSolicitud: 'NUEVA MENOR',
          status: state.status,
          mensajeExito: state.onSuccessMsg,
          numeroSolicitud: state.numeroSolicitud,
          mensajeError: state.errorMsg,
          onReintentar: () => context
              .read<SolicitudNuevaMenorCubit>()
              .createSolicitudNuevaMenor(),
        );
      },
    );
  }
}
