import 'dart:async';

import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/config/router/router.dart';
import 'package:core_financiero_app/src/config/services/biometric/biometric_auth_service.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/presentation/bloc/biometric/biometric_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/internet_connection/internet_connection_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/biometric/biometric_lock_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

/// Se abre cuando el desbloqueo al entrar al Home falla o se cancela. No se
/// puede cerrar con atrás: solo desbloqueando o cerrando sesión.
class BiometricNeedAuthScreen extends StatefulWidget {
  const BiometricNeedAuthScreen({super.key});

  @override
  State<BiometricNeedAuthScreen> createState() =>
      _BiometricNeedAuthScreenState();
}

class _BiometricNeedAuthScreenState extends State<BiometricNeedAuthScreen>
    with WidgetsBindingObserver {
  int _intento = 0;
  int _segundosRestantes = 0;
  Timer? _cuentaAtras;
  bool _cerrando = false;

  /// Sin bloqueo en el teléfono: ya se detectó que el asesor lo activó.
  bool _bloqueoDetectado = false;

  /// Sin bloqueo en el teléfono: tocó "Ya lo activé" y sigue sin bloqueo.
  bool _avisoSinBloqueo = false;
  bool _verificandoBloqueo = false;

  BiometricCubit get _cubit => global<BiometricCubit>();

  bool get _sinSeguridad =>
      faseBloqueoDe(_cubit.state) == FaseBloqueo.sinSeguridad;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (_cubit.state.ultimoResultado == ResultadoDesbloqueo.bloqueado) {
      _iniciarCuentaAtras();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cuentaAtras?.cancel();
    super.dispose();
  }

  /// Al volver de Ajustes se revisa solo si el asesor ya activó el bloqueo,
  /// sin que tenga que tocar "Ya lo activé".
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _sinSeguridad) {
      _verificarBloqueo(silencioso: true);
    }
  }

  /// Si el teléfono ya tiene bloqueo, marca los pasos, espera a que se vea la
  /// animación y abre el diálogo nativo. Si no, y no es [silencioso], avisa
  /// con temblor y vibración.
  Future<void> _verificarBloqueo({bool silencioso = false}) async {
    if (_verificandoBloqueo || _bloqueoDetectado) return;
    setState(() => _verificandoBloqueo = true);
    try {
      // La consulta tarda milisegundos: la pausa deja leer "Revisando tu
      // teléfono…" antes del resultado.
      final (tieneBloqueo, _) = await (
        _cubit.dispositivoTieneBloqueo(),
        Future.delayed(BiometricLockView.pausaRevisando),
      ).wait;
      if (!mounted || !_sinSeguridad) return;

      if (!tieneBloqueo) {
        if (silencioso) return;
        HapticFeedback.heavyImpact();
        setState(() {
          _intento++;
          _avisoSinBloqueo = true;
        });
        return;
      }

      HapticFeedback.mediumImpact();
      setState(() {
        _verificandoBloqueo = false;
        _bloqueoDetectado = true;
        _avisoSinBloqueo = false;
      });
      // Tiempo para ver los pasos marcarse y leer "¡Bloqueo activado!".
      await Future.delayed(BiometricLockView.pausaBloqueoDetectado);
      if (!mounted) return;
      await _cubit.authenticate(context);
    } finally {
      if (mounted && _verificandoBloqueo) {
        setState(() => _verificandoBloqueo = false);
      }
    }
  }

  void _desbloquear() {
    if (_sinSeguridad) {
      _verificarBloqueo();
      return;
    }
    _cubit.authenticate(context);
  }

  void _iniciarCuentaAtras() {
    _cuentaAtras?.cancel();
    setState(() => _segundosRestantes = BiometricLockView.segundosBloqueo);
    _cuentaAtras = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return timer.cancel();
      setState(() => _segundosRestantes--);
      if (_segundosRestantes <= 0) timer.cancel();
    });
  }

  Future<void> _onStateChanged(BiometricState state) async {
    if (state.isAuthenticated) {
      if (_cerrando) return;
      _cerrando = true;
      HapticFeedback.lightImpact();
      // Deja leer "¡Listo! Entrando a MiCrédito…" antes de cerrar.
      await Future.delayed(BiometricLockView.pausaExito);
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      return;
    }
    if (state.isAuthenticating) return;

    // Cualquier resultado nuevo cierra el paso "bloqueo detectado"; si vuelve
    // a salir sin seguridad, se empieza de cero.
    if (_bloqueoDetectado || _avisoSinBloqueo) {
      setState(() {
        _bloqueoDetectado = false;
        _avisoSinBloqueo = false;
      });
    }

    switch (state.ultimoResultado) {
      case ResultadoDesbloqueo.fallo:
        HapticFeedback.mediumImpact();
        setState(() => _intento++);
      case ResultadoDesbloqueo.bloqueado:
        HapticFeedback.mediumImpact();
        _iniciarCuentaAtras();
      default:
        break;
    }
  }

  Future<void> _cerrarSesion() async {
    final confirmado = await _confirmarCerrarSesion(context);
    if (confirmado != true || !mounted) return;
    global<BiometricCubit>().deactivateBiometricAuth();
    context.read<InternetConnectionCubit>().makeToOnlineMode();
    // `go` rehace la pila y quita esta pantalla, que se abrió con push.
    router.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BiometricCubit, BiometricState>(
      bloc: global<BiometricCubit>(),
      listenWhen: (previous, current) => previous != current,
      listener: (context, state) => _onStateChanged(state),
      builder: (context, state) {
        return PopScope(
          canPop: false,
          child: BiometricLockView(
            fase: faseBloqueoDe(state),
            metodo: state.metodo,
            intento: _intento,
            segundosRestantes: _segundosRestantes,
            bloqueoDetectado: _bloqueoDetectado,
            avisoSinBloqueo: _avisoSinBloqueo,
            verificandoBloqueo: _verificandoBloqueo,
            onDesbloquear: _desbloquear,
            onCerrarSesion: _cerrarSesion,
          ),
        );
      },
    );
  }
}

Future<bool?> _confirmarCerrarSesion(BuildContext context) {
  return showModalBottomSheet<bool>(
    context: context,
    backgroundColor: RedesignColors.surface,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: RedesignColors.redTint,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.logout_rounded,
                    color: RedesignColors.red,
                    size: 26,
                  ),
                ),
              ),
              const Gap(16),
              const Text(
                '¿Cerrar sesión?',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: RedesignColors.ink,
                ),
              ),
              const Gap(6),
              const Text(
                'Para volver a entrar necesitarás tu usuario, tu contraseña '
                'y conexión a internet.',
                style: TextStyle(
                  fontSize: 15,
                  height: 1.45,
                  color: RedesignColors.inkMuted,
                ),
              ),
              const Gap(24),
              SizedBox(
                height: 54,
                child: FilledButton(
                  onPressed: () => Navigator.pop(sheetContext, true),
                  style: FilledButton.styleFrom(
                    backgroundColor: RedesignColors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('Cerrar sesión'),
                ),
              ),
              const Gap(10),
              SizedBox(
                height: 54,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(sheetContext, false),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: RedesignColors.ink,
                    side: const BorderSide(color: RedesignColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('Cancelar'),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
