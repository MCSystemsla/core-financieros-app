import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:core_financiero_app/src/config/helpers/class_validator/class_validator.dart';
import 'package:core_financiero_app/src/config/helpers/select_date/select_date_helper.dart';
import 'package:core_financiero_app/src/config/helpers/snackbar/custom_snackbar.dart';
import 'package:core_financiero_app/src/config/helpers/uppercase_text/uppercase_text_formatter.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/catalogo_frecuencia_pago/catalogo_frecuencia_pago.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/comite/hn/grupal/comite_grupal_resumen_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/forms/outline_textfield_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/pop_up/custom_alert_dialog.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custom_outline_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/buttons/custon_elevated_button.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/catalogo_frecuencia_pago_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/fuentes_financiamientos_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/search_dropdown_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/tipos_credito_dropdown.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/error/on_error_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/loading/modern_loading_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/card_tag_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/info_row_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/section_block_widget.dart';
import 'package:core_financiero_app/src/utils/extensions/catalogo_type/catalogo_type.dart';
import 'package:core_financiero_app/src/utils/extensions/date/date_extension.dart';
import 'package:core_financiero_app/src/utils/extensions/string/string_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../bloc/comite/comite_solicitudes_grupales/comite_solicitudes_grupales_cubit.dart';
import '../../../bloc/comite/v2_comite_configuration_grupal/v2_comite_configuration_grupal_cubit.dart';
import '../../../bloc/comite/v2_comite_solicitudes_grupales/v2_comite_solicitudes_grupales_cubit.dart';

/// Bloque "Configuración compartida" del comité grupal HN (SPEC 17): resumen
/// (producto, tipo de crédito, plazo, fecha de primer pago) y botón "Editar"
/// que despliega el formulario en el mismo bloque.
class ComiteGrupalEditSharedData extends StatefulWidget {
  const ComiteGrupalEditSharedData({super.key});

  @override
  State<ComiteGrupalEditSharedData> createState() =>
      _ComiteGrupalEditSharedDataState();
}

class _ComiteGrupalEditSharedDataState extends State<ComiteGrupalEditSharedData>
    with AutomaticKeepAliveClientMixin {
  final formKey = GlobalKey<FormState>();
  bool _editando = false;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final actasIntegrantesCubit =
        context.read<ComiteSolicitudesGrupalesCubit>();

    return BlocConsumer<V2ComiteConfigurationGrupalCubit,
        V2ComiteConfigurationGrupalState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == Status.done) {
          // Los verificados con la configuración compartida se hicieron con
          // los datos anteriores: hay que volver a verificarlos.
          final quitados = context
              .read<V2ComiteSolicitudesGrupalesCubit>()
              .quitarVerificadosCompartidos();
          CustomAlertDialog(
            context: context,
            title: 'Datos de configuración creados exitosamente',
            onDone: () => context.pop(),
          ).showDialog(context, dialogType: DialogType.success);
          if (quitados > 0) {
            showV2CustomSnackbar(
              context,
              title: 'Verificaciones quitadas',
              type: SnackbarType.warning,
              message: quitados == 1
                  ? 'Se quitó 1 verificación. Vuelve a verificar ese integrante.'
                  : 'Se quitaron $quitados verificaciones. Vuelve a verificar esos integrantes.',
            );
          }
        }
        if (state.status == Status.error) {
          CustomAlertDialog(
            context: context,
            title: state.errorMsg,
            onDone: () => context.pop(),
          ).showDialog(context, dialogType: DialogType.warning);
        }
      },
      builder: (context, state) {
        return switch (state.getConfigurationStatus) {
          Status.inProgress => const ComiteGrupalSurfaceCard(
              child: Padding(
                padding: EdgeInsets.only(bottom: 18),
                child: ModernLoadingWidget(
                  message: 'Cargando configuración compartida...',
                ),
              ),
            ),
          Status.error => ComiteGrupalSurfaceCard(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: OnErrorWidget(
                  errorMsg: state.errorMsg,
                  onPressed: () {
                    context
                        .read<V2ComiteConfigurationGrupalCubit>()
                        .getConfigurationGrupal(
                          cicloGrupoId: actasIntegrantesCubit
                              .state.data.first.cicloGrupoId,
                        );
                  },
                ),
              ),
            ),
          Status.done => ComiteGrupalSurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionBlockWidget(
                    label: 'CONFIGURACIÓN COMPARTIDA',
                    children: [
                      if (state.hayCambiosSinGuardar)
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: CardTagWidget(
                            label: 'Cambios sin guardar',
                            color: RedesignColors.amber,
                            background: RedesignColors.amberTint,
                          ),
                        ),
                      InfoRowWidget(
                        icon: Icons.inventory_2_outlined,
                        color: RedesignColors.indigo,
                        background: RedesignColors.indigoTint,
                        label: 'Producto',
                        value: state.productoNombre,
                      ),
                      InfoRowWidget(
                        icon: Icons.category_outlined,
                        color: RedesignColors.purple,
                        background: RedesignColors.purpleTint,
                        label: 'Tipo de crédito',
                        value: state.tipoCreditoNombre,
                      ),
                      InfoRowWidget(
                        icon: Icons.schedule_outlined,
                        color: RedesignColors.teal,
                        background: RedesignColors.tealTint,
                        label: 'Plazo',
                        value: state.plazo > 0
                            ? '${state.plazo} ${state.plazo == 1 ? 'mes' : 'meses'}'
                            : '',
                      ),
                      InfoRowWidget(
                        icon: Icons.calendar_today_outlined,
                        color: RedesignColors.green,
                        background: RedesignColors.greenTint,
                        label: 'Fecha de primer pago',
                        value: DateTime.tryParse(state.fechaPrimerPago)
                                ?.selectorFormat() ??
                            '',
                      ),
                      CustomOutLineButton(
                        text: _editando ? 'Ocultar edición' : 'Editar',
                        icon: Icon(
                          _editando
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.edit_outlined,
                          size: 18,
                          color: RedesignColors.ink,
                        ),
                        color: RedesignColors.border,
                        textColor: RedesignColors.ink,
                        borderRadius: 12,
                        onPressed: () =>
                            setState(() => _editando = !_editando),
                      ),
                    ],
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    alignment: Alignment.topCenter,
                    child: _editando
                        ? _formulario(context, state)
                        : const SizedBox(width: double.infinity),
                  ),
                ],
              ),
            ),
          _ => const SizedBox.shrink(),
        };
      },
    );
  }

  /// Formulario de la configuración compartida. Mismos campos, validaciones
  /// y orden que antes de SPEC 17. Los `OutlineTextfieldWidget` traen 20 px de
  /// padding horizontal; los dropdowns traen 5 y se envuelven en [_Dropdown].
  Widget _formulario(
    BuildContext context,
    V2ComiteConfigurationGrupalState state,
  ) {
    final cubit = context.read<V2ComiteConfigurationGrupalCubit>();
    final actasIntegrantesCubit =
        context.read<ComiteSolicitudesGrupalesCubit>();

    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Divider(height: 1, color: RedesignColors.border),
          const _SubtituloFormulario('DATOS DEL CRÉDITO'),
          _Dropdown(
            child: SearchDropdownWidget(
              selectedItem: Item(
                name: state.productoNombre,
                value: state.productoCodigo,
              ),
              validator: (value) => ClassValidator.validateRequired(
                value?.value.toString(),
              ),
              codigo: 'PRODUCTO',
              onChanged: (item) {
                if (item == null) return;
                cubit.onFieldChanged(
                  () => state.copyWith(
                    productoCodigo: item.value,
                    // El resumen del bloque muestra el nombre del producto.
                    productoNombre: item.name,
                  ),
                );
              },
              title: 'Producto',
            ),
          ),
          OutlineTextfieldWidget(
            initialValue: state.plazo.toString().toNullIfEmptyOrZero(),
            title: 'Plazo en meses',
            validator: (value) => ClassValidator.validateRequired(value),
            icon: const Icon(
              Icons.schedule_outlined,
              color: RedesignColors.teal,
            ),
            textInputType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            onChange: (value) {
              final newValue = toNumericString(value);

              cubit.onFieldChanged(
                () => state.copyWith(
                  plazo: int.tryParse(newValue) ?? 0,
                ),
              );
            },
          ),
          const Gap(20),
          OutlineTextfieldWidget(
            initialValue:
                state.periodoGracia.toString().toNullIfEmptyOrZero(),
            readOnly: true,
            title: 'Periodo de gracia',
            textInputType: TextInputType.number,
            icon: const Icon(
              Icons.schedule_outlined,
              color: RedesignColors.teal,
            ),
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            onChange: (value) {
              final newValue = toNumericString(value);

              cubit.onFieldChanged(
                () => state.copyWith(
                  periodoGracia: int.tryParse(newValue) ?? 0,
                ),
              );
            },
          ),
          const Gap(20),
          _Dropdown(
            child: FuentesFinanciamientosDropdown(
              isRequired: true,
              selectedItem: Item(
                name: state.fuenteFinanciamientoNombre,
                value: state.fuenteFinanciamientoCodigo,
              ),
              onChanged: (item) {
                if (item == null) return;
                cubit.onFieldChanged(
                  () => cubit.state.copyWith(
                    fuenteFinanciamientoCodigo: item.value,
                  ),
                );
              },
              validator: (value) =>
                  ClassValidator.validateRequired(value?.value),
            ),
          ),
          const Gap(20),
          OutlineTextfieldWidget(
            hintText: DateTime.tryParse(state.fechaPrimerPago)
                ?.selectorFormat(),
            title: 'Fecha de primer pago',
            validator: (value) =>
                ClassValidator.validateRequired(state.fechaPrimerPago),
            onTap: () async {
              final date = await pickDate(
                context,
                tipo: TipoFecha.primerPago,
              );
              if (date == null) return;
              cubit.onFieldChanged(
                () => state.copyWith(
                  fechaPrimerPago: date.toUtc().toIso8601String(),
                ),
              );
            },
            readOnly: true,
            icon: const Icon(
              Icons.calendar_today_outlined,
              color: RedesignColors.teal,
            ),
            inputFormatters: [
              UpperCaseTextFormatter(),
            ],
            onChange: (value) {},
          ),
          const Gap(8),
          const _SubtituloFormulario('PARÁMETROS'),
          _Dropdown(
            child: SearchDropdownWidget(
              selectedItem: Item(
                name: state.monedaNombre,
                value: state.monedaCodigo,
              ),
              isRequired: true,
              codigo: 'MONEDA',
              enabled: true,
              title: 'Moneda de desembolso',
              validator: (value) =>
                  ClassValidator.validateRequired(value?.value),
              onChanged: (item) {
                if (item == null) return;
                cubit.onFieldChanged(
                  () => state.copyWith(
                    monedaCodigo: item.value,
                  ),
                );
              },
            ),
          ),
          const Gap(12),
          _Dropdown(
            child: SearchDropdownWidget(
              selectedItem: Item(
                name: state.tipoDesembolsoNombre,
                value: state.tipoDesembolsoCodigo,
              ),
              isRequired: true,
              codigo: CatalogoType.tipoDesembolsos.codigo,
              validator: (value) =>
                  ClassValidator.validateRequired(value?.value),
              enabled: true,
              title: 'Tipo Desembolso',
              onChanged: (item) {
                if (item == null) return;
                cubit.onFieldChanged(
                  () => state.copyWith(
                    tipoDesembolsoCodigo: item.value,
                  ),
                );
              },
            ),
          ),
          const Gap(12),
          _Dropdown(
            child: CatalogoFrecuenciaPagoDropdown(
              selectedItem: CatalogoFrecuenciaItem(
                valor: state.formaDePagoCodigo,
                nombre: state.formaDePagoNombre,
                meses: '',
              ),
              isRequired: true,
              title: 'Forma de pago',
              validator: (value) =>
                  ClassValidator.validateRequired(value?.valor),
              onChanged: (value) {
                if (value == null) return;
                cubit.onFieldChanged(
                  () => state.copyWith(
                    formaDePagoCodigo: value.valor,
                  ),
                );
              },
            ),
          ),
          const Gap(12),
          _Dropdown(
            child: CatalogoFrecuenciaPagoDropdown(
              selectedItem: CatalogoFrecuenciaItem(
                valor: state.periodicidadPrincipalCodigo,
                nombre: state.periodicidadPrincipalNombre,
                meses: '',
              ),
              isRequired: true,
              title: 'Periodicidad principal',
              validator: (value) =>
                  ClassValidator.validateRequired(value?.valor),
              onChanged: (value) {
                if (value == null) return;
                cubit.onFieldChanged(
                  () => state.copyWith(
                    periodicidadPrincipalCodigo: value.valor,
                  ),
                );
              },
            ),
          ),
          const Gap(12),
          _Dropdown(
            child: CatalogoFrecuenciaPagoDropdown(
              selectedItem: CatalogoFrecuenciaItem(
                valor: state.periodicidadInteresCodigo,
                nombre: state.periodicidadInteresNombre,
                meses: '',
              ),
              isRequired: true,
              onChanged: (item) {
                if (item == null) return;
                cubit.onFieldChanged(
                  () => state.copyWith(
                    periodicidadInteresCodigo: item.valor,
                  ),
                );
              },
              title: 'Periodicidad interes',
              validator: (value) =>
                  ClassValidator.validateRequired(value?.valor),
            ),
          ),
          const Gap(12),
          _Dropdown(
            child: TiposCreditoDropdown(
              selectedItem: Item(
                name: state.tipoCreditoNombre,
                value: state.tipoCreditoNombre,
              ),
              isRequired: true,
              validator: (value) =>
                  ClassValidator.validateRequired(value?.value.toString()),
              onChanged: (item) {
                if (item == null) return;
                cubit.onFieldChanged(
                  () => state.copyWith(
                    tipoCreditoNombre: item.name,
                  ),
                );
              },
            ),
          ),
          const Gap(12),
          _Dropdown(
            child: SearchDropdownWidget(
              selectedItem: Item(
                name: state.tipoProgramaNombre,
                value: state.tipoProgramaCodigo,
              ),
              isRequired: true,
              codigo: CatalogoType.programa.codigo,
              validator: (value) =>
                  ClassValidator.validateRequired(value?.value),
              title: 'Programa',
              onChanged: (item) {
                if (item == null) return;
                cubit.onFieldChanged(
                  () => state.copyWith(
                    tipoProgramaCodigo: item.value,
                  ),
                );
              },
            ),
          ),
          const Gap(12),
          OutlineTextfieldWidget(
            initialValue: state.observacion,
            title: 'Observaciones',
            icon: const Icon(
              Icons.comment,
              color: RedesignColors.teal,
            ),
            inputFormatters: [
              UpperCaseTextFormatter(),
            ],
            onChange: (value) {
              cubit.onFieldChanged(
                () => state.copyWith(
                  observacion: value,
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            child: CustomElevatedButton(
              color: RedesignColors.indigo,
              text: state.status == Status.inProgress
                  ? 'Enviando...'
                  : 'Guardar configuración',
              icon: const Icon(
                Icons.save_outlined,
                color: RedesignColors.surface,
              ),
              enabled: state.status != Status.inProgress,
              onPressed: () {
                if (!formKey.currentState!.validate()) return;

                cubit.crearConfigurationGrupal(
                  cicloGrupoId:
                      actasIntegrantesCubit.state.data.first.cicloGrupoId,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}

/// Subtítulo de grupo de campos dentro del formulario, con el estilo de las
/// etiquetas de `SectionBlockWidget`.
class _SubtituloFormulario extends StatelessWidget {
  final String texto;
  const _SubtituloFormulario(this.texto);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
      child: Text(
        texto,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.1,
          color: RedesignColors.inkMuted,
        ),
      ),
    );
  }
}

/// Alinea los dropdowns (5 px de padding propio) con los
/// `OutlineTextfieldWidget` (20 px).
class _Dropdown extends StatelessWidget {
  final Widget child;
  const _Dropdown({required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: child,
    );
  }
}
