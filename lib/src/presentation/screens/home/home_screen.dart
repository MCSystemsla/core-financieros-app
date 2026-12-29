import 'package:animate_do/animate_do.dart';
import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/config/helpers/catalogo_sync/catalogo_sync.dart';
import 'package:core_financiero_app/src/config/helpers/orientacion/orientacion_pantalla.dart';
import 'package:core_financiero_app/src/datasource/flavor/flavor.dart';
import 'package:core_financiero_app/src/domain/repository/kiva/responses/responses_repository.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/presentation/bloc/biometric/biometric_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/biometric/biometric_lock_view.dart';
import 'package:core_financiero_app/src/presentation/bloc/device_storage/device_storage_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/flavor/flavor_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/internet_connection/internet_connection_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/kiva/no_images_kivas_on_history/no_images_kivas_on_history_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/home/home_banner_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/home/home_items_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/home/low_storage_warning/low_storage_warning_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/home/navidad/nevada_navidena_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/home/pendientes_telefono/pendientes_telefono_aviso.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/recordatorio_analisis_offline/recordatorio_analisis_offline.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/alert/no_images_kivas_on_history_alert.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dialogs/download_catalogos_dialog_hn.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dialogs/downsloading_catalogos_widget.dart';
import 'package:dismissible_page/dismissible_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isChecking = true;
  bool _shouldSync = false;

  /// Ya estaba desbloqueado al montar el Home (p. ej. al volver con `go('/')`):
  /// no hay diálogo nativo, así que no se muestra la pantalla de bloqueo.
  final bool _yaDesbloqueado = global<BiometricCubit>().state.isAuthenticated;

  @override
  void initState() {
    super.initState();
    _checkRequirements();
  }

  Future<void> _checkRequirements() async {
    final bioCubit = global<BiometricCubit>();
    final connection = context.read<InternetConnectionCubit>().state;

    bool isAuthenticated = bioCubit.state.isAuthenticated;
    if (!isAuthenticated) {
      try {
        isAuthenticated = await bioCubit.authenticate(context);
      } catch (_) {
        isAuthenticated = false;
      }
      // Deja leer "¡Listo! Entrando a MiCrédito…" en la pantalla de bloqueo.
      if (isAuthenticated) await Future.delayed(BiometricLockView.pausaExito);
    }

    if (!mounted) return;

    final needsSync = isAuthenticated && CatalogoSync.needToSync();

    setState(() {
      _shouldSync = needsSync &&
          connection.connectionStatus == ConnectionStatus.connected;
      _isChecking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final flavor = global<FlavorCubit>().state.flavor;

    if (_isChecking && _yaDesbloqueado) {
      return const Scaffold(backgroundColor: RedesignColors.background);
    }
    if (_isChecking) {
      // Fondo del diálogo nativo de desbloqueo: la misma pantalla de bloqueo
      // que se ve si el intento falla, sin botones.
      return BlocBuilder<BiometricCubit, BiometricState>(
        bloc: global<BiometricCubit>(),
        builder: (context, state) => BiometricLockView(
          fase:
              state.isAuthenticated ? FaseBloqueo.exito : FaseBloqueo.esperando,
          metodo: state.metodo,
        ),
      );
    }
    if (_shouldSync) {
      return saveCatalogoByFlavor(
        context,
        flavor: flavor,
        onDownloadComplete: () {
          setState(() {
            _shouldSync = false;
            _isChecking = false;
          });
        },
      );
    }
    return BlocBuilder<BiometricCubit, BiometricState>(
      bloc: global<BiometricCubit>(),
      builder: (context, state) {
        return BlocBuilder<DeviceStorageCubit, DeviceStorageState>(
          builder: (context, state) {
            return switch (state.isStorageFull) {
              // StorageDeviceStatus.full => _HomeScreenView(),
              StorageDeviceStatus.full => LowStorageWarning(
                  freeStorage: state.freeStorage,
                  totalStorage: state.totalStorage / 1000,
                  usedStoragePercent: state.usedStoragePercent,
                ),
              StorageDeviceStatus.available => _HomeScreenView(),
              StorageDeviceStatus.userGetContinue => _HomeScreenView(),
              _ => const SizedBox(),
            };
          },
        );
      },
    );
  }
}

class _HomeScreenView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final flavor = global<FlavorCubit>().state.flavor;
    final isConnected = context.read<InternetConnectionCubit>().state;

    return PopScope(
      canPop: false,
      child: BlocProvider(
        create: (ctx) => NoImagesKivasOnHistoryCubit(
          ResponsesRepositoryImpl(),
        )..getNoImagesKivasOnHistory(),
        child: Scaffold(
          floatingActionButton:
              isConnected.connectionStatus == ConnectionStatus.connected
                  ? SlideInUp(
                      child: FloatingActionButton.extended(
                        label: const Row(
                          children: [
                            Icon(Icons.sync_rounded),
                            Gap(6),
                            Text('Sincronizar'),
                          ],
                        ),
                        onPressed: () {
                          // La pantalla de sincronización no está adaptada a
                          // landscape.
                          OrientacionPantalla.abrirEnPortrait(
                            () => context.pushTransparentRoute(
                              saveCatalogoByFlavor(
                                context,
                                flavor: flavor,
                                onDownloadComplete: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const HomeScreen(),
                                    ),
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    )
                  : const SizedBox.shrink(),
          body: BlocBuilder<NoImagesKivasOnHistoryCubit,
              NoImagesKivasOnHistoryState>(
            builder: (context, state) {
              return switch (state) {
                OnNoImagesKivasOnHistoryHaveRequestPending() =>
                  NoImagesKivasOnHistoryAlert(
                    solicitudesKivaPending: state.data.data!.length,
                  ),
                _ => const _HomeContenido(),
              };
            },
          ),
        ),
      ),
    );
  }
}

/// Ancho del banner como panel lateral en landscape.
const _bannerLateralWidth = 300.0;

/// Banner + módulos. Es lo único del Home que permite landscape: la carga, la
/// sincronización, el aviso de almacenamiento y la alerta de Kivas sin
/// imágenes siguen en portrait.
class _HomeContenido extends StatefulWidget {
  const _HomeContenido();

  @override
  State<_HomeContenido> createState() => _HomeContenidoState();
}

class _HomeContenidoState extends State<_HomeContenido>
    with PermiteLandscapeMixin {
  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    return Stack(
      children: [
        FadeIn(
          child: isLandscape
              // Landscape: banner como panel a la izquierda y los módulos a
              // la derecha con su propio scroll.
              ? const Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: _bannerLateralWidth,
                      child: HomeBannerWidget(lateral: true),
                    ),
                    Expanded(
                      child: SafeArea(
                        left: false,
                        child: Column(
                          children: [
                            PendientesTelefonoAviso(),
                            RecordatorioAnalisisOfflineCard(),
                            Expanded(child: HomeItemsWidget()),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
              : const Column(
                  children: [
                    HomeBannerWidget(),
                    PendientesTelefonoAviso(),
                    RecordatorioAnalisisOfflineCard(),
                    Expanded(
                      child: HomeItemsWidget(),
                    ),
                  ],
                ),
        ),
        const Positioned.fill(child: NevadaNavidenaWidget()),
      ],
    );
  }
}

Widget saveCatalogoByFlavor(
  BuildContext context, {
  required Flavor flavor,
  required VoidCallback onDownloadComplete,
}) {
  return switch (flavor) {
    Flavor.nicaragua => DownsloadingCatalogosWidget(
        onDownloadComplete: onDownloadComplete,
      ),
    Flavor.costaRica => DownsloadingCatalogosWidget(
        onDownloadComplete: onDownloadComplete,
      ),
    Flavor.honduras => DownloadCatalogosDialogHn(
        onDownloadComplete: onDownloadComplete,
      ),
    _ => throw Exception('No se reconoce el flavor: $flavor'),
  };
}
