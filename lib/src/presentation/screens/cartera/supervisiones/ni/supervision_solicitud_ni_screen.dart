import 'package:core_financiero_app/src/config/helpers/supervisiones/supervision_ni_formulario.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/datasource/supervisiones/ni/supervision_data_ni.dart';
import 'package:core_financiero_app/src/datasource/supervisiones/ni/supervision_estado_ni.dart';
import 'package:core_financiero_app/src/domain/repository/supervisiones/ni/supervisiones_repository_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/auth/branch_team/branchteam_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/supervisiones/ni/supervision_estado_ni/supervision_estado_ni_cubit.dart';
import 'package:core_financiero_app/src/presentation/screens/cartera/supervisiones/ni/supervision_coordinador_ni_screen.dart';
import 'package:core_financiero_app/src/presentation/screens/cartera/supervisiones/ni/supervision_credito_ni_screen.dart';
import 'package:core_financiero_app/src/presentation/screens/cartera/supervisiones/ni/supervision_riesgo_ni_screen.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/card_tag_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/screen_header_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/supervisiones/ni/supervision_ni_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

/// Solicitud encontrada y selector del tipo de supervisión (NI).
///
/// Cada tipo refleja `GET estado`: ya registrada (el `POST` daría `409`) o
/// requiere análisis (todas menos crédito) quedan deshabilitadas. Si el tipo
/// de solicitud no se reconoce, no se puede registrar ninguna.
class SupervisionSolicitudNiScreen extends StatelessWidget {
  final SupervisionDataNi data;
  final String nombreCoordinador;

  const SupervisionSolicitudNiScreen({
    super.key,
    required this.data,
    required this.nombreCoordinador,
  });

  @override
  Widget build(BuildContext context) {
    final numero = data.numero;
    final tipo = data.tipoSolicitudCodigo;
    return BlocProvider(
      create: (_) {
        final cubit = SupervisionEstadoNiCubit(SupervisionesRepositoryNiImpl());
        if (numero != null && tipo != null) {
          cubit.cargar(numeroSolicitud: numero, tipoSolicitud: tipo);
        }
        return cubit;
      },
      child: Scaffold(
        backgroundColor: RedesignColors.background,
        body: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 28),
            children: [
              ScreenHeaderWidget(
                title: 'Supervisión',
                subtitle: 'Elige el tipo de supervisión que vas a registrar.',
                onBack: () => Navigator.pop(context),
              ),
              const Gap(20),
              ClienteSupervisionNiHeader(data: data),
              const Gap(24),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'TIPO DE SUPERVISIÓN',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                    color: RedesignColors.inkMuted,
                  ),
                ),
              ),
              const Gap(10),
              if (numero == null || tipo == null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: AvisoSupervisionNi(
                    icono: Icons.error_outline_rounded,
                    color: RedesignColors.red,
                    fondo: RedesignColors.redTint,
                    texto: numero == null
                        ? 'El número de solicitud "${data.numeroSolicitud}" no es válido. No se puede registrar una supervisión.'
                        : 'No se reconoce el tipo de solicitud "${data.tipoSolicitud ?? 'sin tipo'}". No se puede registrar una supervisión; repórtalo a soporte.',
                  ),
                )
              else
                _TiposSupervision(
                  data: data,
                  nombreCoordinador: nombreCoordinador,
                  numero: numero,
                  tipoSolicitud: tipo,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TiposSupervision extends StatelessWidget {
  final SupervisionDataNi data;
  final String nombreCoordinador;
  final int numero;
  final String tipoSolicitud;

  const _TiposSupervision({
    required this.data,
    required this.nombreCoordinador,
    required this.numero,
    required this.tipoSolicitud,
  });

  Future<void> _abrir(BuildContext context, TipoSupervisionNi tipo) async {
    final pantalla = switch (tipo) {
      TipoSupervisionNi.coordinador ||
      TipoSupervisionNi.regional =>
        SupervisionCoordinadorNiScreen(
          data: data,
          nombreCoordinador: nombreCoordinador,
          numeroSolicitud: numero,
          tipoSolicitud: tipoSolicitud,
          esRegional: tipo == TipoSupervisionNi.regional,
        ),
      TipoSupervisionNi.credito => SupervisionCreditoNiScreen(
          data: data,
          nombreCoordinador: nombreCoordinador,
          numeroSolicitud: numero,
          tipoSolicitud: tipoSolicitud,
        ),
      TipoSupervisionNi.riesgo => SupervisionRiesgoNiScreen(
          data: data,
          nombreCoordinador: nombreCoordinador,
          numeroSolicitud: numero,
          tipoSolicitud: tipoSolicitud,
        ),
    };
    final cubit = context.read<SupervisionEstadoNiCubit>();
    final enviada = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => pantalla),
    );
    if (enviada == true && !cubit.isClosed) {
      cubit.cargar(numeroSolicitud: numero, tipoSolicitud: tipoSolicitud);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SupervisionEstadoNiCubit, SupervisionEstadoNiState>(
      builder: (context, state) {
        final estado = state.estado;
        if (state.status == Status.error) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AvisoSupervisionNi(
                  icono: Icons.cloud_off_rounded,
                  texto:
                      'No se pudo consultar qué supervisiones tiene la solicitud.\n${state.errorMsg}',
                ),
                const Gap(8),
                TextButton.icon(
                  onPressed: () =>
                      context.read<SupervisionEstadoNiCubit>().cargar(
                            numeroSolicitud: numero,
                            tipoSolicitud: tipoSolicitud,
                          ),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }
        if (estado == null) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!estado.tieneAnalisis) ...[
                const AvisoSupervisionNi(
                  texto:
                      'La solicitud no tiene análisis. Solo se puede registrar la supervisión de crédito.',
                ),
                const Gap(12),
              ],
              for (final tipo in TipoSupervisionNi.values) ...[
                _TipoSupervisionTile(
                  tipo: tipo,
                  nivel: estado.nivel(tipo),
                  disponibilidad: disponibilidadSupervisionNi(estado, tipo),
                  onTap: () => _abrir(context, tipo),
                ),
                const Gap(10),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _TipoSupervisionTile extends StatelessWidget {
  final TipoSupervisionNi tipo;
  final NivelSupervisionNi? nivel;
  final DisponibilidadSupervisionNi disponibilidad;
  final VoidCallback onTap;

  const _TipoSupervisionTile({
    required this.tipo,
    required this.nivel,
    required this.disponibilidad,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final (icono, color, fondo, titulo) = switch (tipo) {
      TipoSupervisionNi.coordinador => (
          Icons.manage_accounts_outlined,
          RedesignColors.indigo,
          RedesignColors.indigoTint,
          'Coordinador',
        ),
      TipoSupervisionNi.regional => (
          Icons.public,
          RedesignColors.green,
          RedesignColors.greenTint,
          'Regional',
        ),
      TipoSupervisionNi.credito => (
          Icons.request_quote_outlined,
          RedesignColors.amber,
          RedesignColors.amberTint,
          'Crédito',
        ),
      TipoSupervisionNi.riesgo => (
          Icons.shield_outlined,
          RedesignColors.red,
          RedesignColors.redTint,
          'Riesgo',
        ),
    };
    final habilitado = disponibilidad == DisponibilidadSupervisionNi.disponible;
    final subtitulo = switch (disponibilidad) {
      DisponibilidadSupervisionNi.yaRegistrada =>
        'Ya tiene una supervisión de este tipo',
      DisponibilidadSupervisionNi.requiereAnalisis =>
        'Necesita el análisis de la solicitud',
      DisponibilidadSupervisionNi.disponible =>
        tipo == TipoSupervisionNi.credito
            ? 'No requiere análisis previo'
            : 'Registrar supervisión ${titulo.toLowerCase()}',
    };
    final tag = switch (disponibilidad) {
      DisponibilidadSupervisionNi.yaRegistrada => const CardTagWidget(
          label: 'Ya registrada',
          color: RedesignColors.green,
          background: RedesignColors.greenTint,
        ),
      DisponibilidadSupervisionNi.requiereAnalisis => const CardTagWidget(
          label: 'Requiere análisis',
          color: RedesignColors.amber,
          background: RedesignColors.amberTint,
        ),
      DisponibilidadSupervisionNi.disponible => nivel?.requerida == true
          ? const CardTagWidget(
              label: 'Requerida',
              color: RedesignColors.indigo,
              background: RedesignColors.indigoTint,
            )
          : null,
    };

    return Opacity(
      opacity: habilitado ? 1 : 0.6,
      child: Material(
        color: RedesignColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: RedesignColors.border),
        ),
        child: InkWell(
          onTap: habilitado ? onTap : null,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  height: 44,
                  width: 44,
                  decoration: BoxDecoration(
                    color: fondo,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icono, color: color, size: 22),
                ),
                const Gap(12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titulo,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: RedesignColors.ink,
                        ),
                      ),
                      const Gap(2),
                      Text(
                        subtitulo,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: RedesignColors.inkMuted,
                        ),
                      ),
                      if (tag != null) ...[const Gap(6), tag],
                    ],
                  ),
                ),
                Icon(
                  habilitado
                      ? Icons.chevron_right_rounded
                      : Icons.lock_outline_rounded,
                  color: RedesignColors.inkMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
