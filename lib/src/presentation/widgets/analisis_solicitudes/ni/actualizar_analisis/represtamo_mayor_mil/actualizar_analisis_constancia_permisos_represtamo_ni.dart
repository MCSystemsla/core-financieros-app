import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/rueda_fecha_sheet.dart';
import 'package:core_financiero_app/src/config/helpers/class_validator/class_validator.dart';
import 'package:core_financiero_app/src/config/helpers/uppercase_text/uppercase_text_formatter.dart';
import 'package:core_financiero_app/src/presentation/bloc/analisis/ni/actualizar_analisis_represtamo_mayor_mil_ni/actualizar_analisis_represtamo_mayor_mil_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/lang/lang_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/forms/outline_textfield_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custon_elevated_button.dart';
import 'package:core_financiero_app/src/utils/extensions/date/date_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class ActualizarAnalisisConstanciaPermisosReprestamoNI extends StatefulWidget {
  final PageController pageController;
  const ActualizarAnalisisConstanciaPermisosReprestamoNI({
    super.key,
    required this.pageController,
  });

  @override
  State<ActualizarAnalisisConstanciaPermisosReprestamoNI> createState() =>
      _AnalisisConstanciaPermisosReprestamoHNState();
}

class _AnalisisConstanciaPermisosReprestamoHNState
    extends State<ActualizarAnalisisConstanciaPermisosReprestamoNI> {
  DateTime? fechaEmisionLicencia;
  DateTime? fechaVencimientoLicencia;
  final formKey = GlobalKey<FormState>();
  @override
  void initState() {
    super.initState();
    final cubit = context.read<ActualizarAnalisisReprestamoMayorMilNiCubit>();
    // Al reabrir un borrador, mostrar las fechas guardadas.
    fechaEmisionLicencia =
        DateTime.tryParse(cubit.state.fechaEmisionLicencia)?.toLocal();
    fechaVencimientoLicencia =
        DateTime.tryParse(cubit.state.fechaVencimientoLicencia)?.toLocal();
  }

  Future<void> selectDateFechaEmisionLicencia(BuildContext context) async {
    final cubit = context.read<ActualizarAnalisisReprestamoMayorMilNiCubit>();

    final DateTime? picked = await showRuedaFechaSheet(
      tipo: TipoFecha.emision,
      titulo: 'Emisión de la licencia',
      context: context,
      initialDate: fechaEmisionLicencia,
      lastDate: DateTime.now(),
      firstDate: DateTime(2000),
      locale: Locale(context.read<LangCubit>().state.currentLang.languageCode),
    );
    if (picked != null && picked != fechaEmisionLicencia) {
      fechaEmisionLicencia = picked;
      cubit.onFieldChanged(
        () => cubit.state.copyWith(
          fechaEmisionLicencia: fechaEmisionLicencia!.toUtc().toIso8601String(),
        ),
      );
      setState(() {});
    }
  }

  Future<void> selectDateFechaVencimientoLicencia(BuildContext context) async {
    final cubit = context.read<ActualizarAnalisisReprestamoMayorMilNiCubit>();

    final DateTime? picked = await showRuedaFechaSheet(
      tipo: TipoFecha.vencimiento,
      titulo: 'Vencimiento de la licencia',
      context: context,
      initialDate: fechaVencimientoLicencia,
      lastDate: DateTime(2101),
      firstDate: DateTime.now(),
      locale: Locale(context.read<LangCubit>().state.currentLang.languageCode),
    );
    if (picked != null && picked != fechaVencimientoLicencia) {
      fechaVencimientoLicencia = picked;
      cubit.onFieldChanged(
        () => cubit.state.copyWith(
          fechaVencimientoLicencia:
              fechaVencimientoLicencia!.toUtc().toIso8601String(),
        ),
      );
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ActualizarAnalisisReprestamoMayorMilNiCubit>();
    return BlocBuilder<ActualizarAnalisisReprestamoMayorMilNiCubit,
        ActualizarAnalisisReprestamoMayorMilNiState>(
      builder: (context, state) {
        return Form(
          key: formKey,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Gap(20),
                Container(
                  margin: const EdgeInsets.all(18),
                  child: Text(
                    'Licencia',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                const Gap(20),
                OutlineTextfieldWidget(
                  initialValue: state.numeroLicencia,
                  validator: (value) => ClassValidator.validateRequired(value),
                  title: 'Número de licencia',
                  icon: const Icon(Icons.business),
                  textInputType: TextInputType.number,
                  onChange: (value) {
                    cubit.onFieldChanged(
                      () => state.copyWith(
                        numeroLicencia: value,
                      ),
                    );
                  },
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                ),
                const Gap(20),
                OutlineTextfieldWidget(
                  initialValue: state.nombreInstitucionLicencia,
                  validator: (value) => ClassValidator.validateRequired(value),
                  title: 'Nombre de institución',
                  icon: const Icon(Icons.business),
                  inputFormatters: [UpperCaseTextFormatter()],
                  onChange: (value) {
                    cubit.onFieldChanged(
                      () => state.copyWith(
                        nombreInstitucionLicencia: value,
                      ),
                    );
                  },
                ),
                const Gap(20),
                OutlineTextfieldWidget(
                  onTap: () => selectDateFechaEmisionLicencia(context),
                  hintText: fechaEmisionLicencia?.selectorFormat() ?? '',
                  validator: (value) => ClassValidator.validateRequired(
                      fechaEmisionLicencia?.selectorFormat()),
                  title: 'Fecha de emisión de licencia',
                  icon: const Icon(Icons.calendar_month),
                  readOnly: true,
                ),
                const Gap(20),
                OutlineTextfieldWidget(
                  onTap: () => selectDateFechaVencimientoLicencia(context),
                  hintText: fechaVencimientoLicencia?.selectorFormat() ?? '',
                  title: 'Fecha de vencimiento de licencia',
                  validator: (value) => ClassValidator.validateRequired(
                      fechaVencimientoLicencia?.selectorFormat()),
                  icon: const Icon(Icons.calendar_month),
                  readOnly: true,
                ),
                const Gap(20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      CustomElevatedButton(
                        onPressed: () {
                          if (!formKey.currentState!.validate()) return;
                          widget.pageController.nextPage(
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeInOut,
                          );
                        },
                        text: 'Siguiente',
                        color: Colors.green,
                      ),
                      const Gap(10),
                      CustomElevatedButton(
                        onPressed: () {
                          widget.pageController.previousPage(
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeInOut,
                          );
                        },
                        text: 'Anterior',
                        color: Colors.red,
                      ),
                    ],
                  ),
                ),
                const Gap(20),
              ],
            ),
          ),
        );
      },
    );
  }
}
