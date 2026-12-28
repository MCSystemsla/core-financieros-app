import 'package:core_financiero_app/src/datasource/solicitudes/ni/user_cedula/user_by_cedula_solicitud.dart';
import 'package:core_financiero_app/src/presentation/bloc/solicitudes/solicitud_represtamo/solicitud_represtamo_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/represtamo/represtamo_historial_credito.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/form_step_header_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/rediseno_solicitud_ni.dart';
import 'package:flutter/material.dart';
import 'package:core_financiero_app/src/datasource/image_asset/image_asset.dart';
import 'package:core_financiero_app/src/presentation/screens/solicitudes/cedula/add_cedula_photos_screen.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/navbar/navbar.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/represtamo/represtamo_form1.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/represtamo/represtamo_form2.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/represtamo/represtamo_form3.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/represtamo/represtamo_form4.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/represtamo/represtamo_form5.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Same order as the PageView children. The offline view
// (ReprestamoOfflineView) has the same steps. Only the NI redesign shows them;
// Costa Rica keeps the Navbar and the per-page MiCreditoProgress.
const represtamoNiSteps = [
  'Documento de identidad',
  'Datos del cliente',
  'Familiar empleado y PEPS',
  'Crédito solicitado',
  'Actividad económica',
  'Historial crediticio',
  'Sector y beneficiario',
];

class ReprestamoForm extends StatelessWidget {
  final PageController controller;
  final UserByCedulaSolicitud userByCedulaSolicitud;

  const ReprestamoForm({
    super.key,
    required this.controller,
    required this.userByCedulaSolicitud,
  });

  @override
  Widget build(BuildContext context) {
    final pages = _pages(context);
    if (usaRedisenoSolicitudNi()) {
      return ColoredBox(
        color: RedesignColors.background,
        child: SafeArea(
          child: Column(
            children: [
              FormStepHeaderWidget(
                title: 'Solicitud Represtamo',
                controller: controller,
                steps: represtamoNiSteps,
              ),
              Expanded(child: pages),
            ],
          ),
        ),
      );
    }
    return Column(
      children: [
        const Navbar(
          title: 'Crear nueva Solicitud Represtamo',
          imageUrl: ImageAsset.represtamoBg,
        ),
        Expanded(
          child: SafeArea(child: pages),
        ),
      ],
    );
  }

  Widget _pages(BuildContext context) {
    return PageView(
      physics: const NeverScrollableScrollPhysics(),
      controller: controller,
      children: [
        AddCedulaPhotosScreen(
          controller: controller,
          onCedulaFrontTaken: (imagePath) {
            context.read<SolicitudReprestamoCubit>().saveCedula(
                  cedulaFrontPath: imagePath,
                );
          },
          onCedulaBackTaken: (imagePath) {
            context.read<SolicitudReprestamoCubit>().saveCedula(
                  cedulaBackPath: imagePath,
                );
          },
        ),
        ReprestamoForm1(
          controller: controller,
          userByCedulaSolicitud: userByCedulaSolicitud,
        ),
        ReprestamoForm2(controller: controller),
        ReprestamoForm3(controller: controller),
        ReprestamoForm4(controller: controller),
        ReprestamoHistorialCredito(
          controller: controller,
        ),
        ReprestamoForm5(controller: controller),
      ],
    );
  }
}
