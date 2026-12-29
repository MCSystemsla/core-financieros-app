import 'dart:math' as math;

import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/config/local_storage/local_storage.dart';
import 'package:core_financiero_app/src/config/services/biometric/biometric_auth_service.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/presentation/bloc/biometric/biometric_cubit.dart';
import 'package:core_financiero_app/src/presentation/bloc/flavor/flavor_cubit.dart';
import 'package:core_financiero_app/src/utils/extensions/logo/logo_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';

/// Qué muestra la pantalla de bloqueo.
enum FaseBloqueo {
  /// El diálogo nativo está abierto (o por abrirse): sin botones.
  esperando,
  fallo,
  exito,
  bloqueado,
  bloqueadoPermanente,
  sinSeguridad,
}

FaseBloqueo faseBloqueoDe(BiometricState state) {
  if (state.isAuthenticated) return FaseBloqueo.exito;
  if (state.isAuthenticating) return FaseBloqueo.esperando;
  return switch (state.ultimoResultado) {
    null => FaseBloqueo.esperando,
    ResultadoDesbloqueo.exito => FaseBloqueo.exito,
    ResultadoDesbloqueo.fallo => FaseBloqueo.fallo,
    ResultadoDesbloqueo.bloqueado => FaseBloqueo.bloqueado,
    ResultadoDesbloqueo.bloqueadoPermanente => FaseBloqueo.bloqueadoPermanente,
    ResultadoDesbloqueo.sinSeguridad => FaseBloqueo.sinSeguridad,
  };
}

/// Pantalla de bloqueo del rediseño: logo, saludo, círculo con el ícono del
/// único método del teléfono (huella o PIN), título y subtítulo según
/// la fase, y las acciones al pie. Se usa detrás del diálogo nativo al entrar
/// al Home y en [BiometricNeedAuthScreen] cuando el intento falla.
class BiometricLockView extends StatelessWidget {
  final FaseBloqueo fase;
  final MetodoDesbloqueo metodo;

  /// Cambia en cada fallo para repetir la animación de temblor.
  final int intento;

  /// Segundos que faltan para poder reintentar en [FaseBloqueo.bloqueado].
  final int segundosRestantes;

  /// En [FaseBloqueo.sinSeguridad]: el teléfono ya tiene bloqueo y se está
  /// por abrir el diálogo nativo. Marca todos los pasos y pinta de verde.
  final bool bloqueoDetectado;

  /// En [FaseBloqueo.sinSeguridad]: el asesor tocó "Ya lo activé" pero el
  /// teléfono sigue sin bloqueo.
  final bool avisoSinBloqueo;
  final VoidCallback? onDesbloquear;
  final VoidCallback? onCerrarSesion;

  /// En [FaseBloqueo.sinSeguridad]: se está revisando si el teléfono ya
  /// tiene bloqueo.
  final bool verificandoBloqueo;

  /// Android pausa la huella 30 s tras varios intentos fallidos.
  static const segundosBloqueo = 30;

  // Pausas para que el asesor alcance a leer cada paso del proceso. Son de
  // lectura, no de animación: se respetan aunque las animaciones estén
  // apagadas.

  /// Mínimo que se muestra "Revisando tu teléfono…".
  static const pausaRevisando = Duration(milliseconds: 1200);

  /// Entre un paso y el siguiente cuando se marcan solos.
  static const pausaEntrePasos = Duration(milliseconds: 450);

  /// Desde "¡Bloqueo activado!" hasta abrir el diálogo nativo. Cubre la
  /// cascada de los 4 pasos (~1.8 s) y deja leer el título.
  static const pausaBloqueoDetectado = Duration(milliseconds: 3200);

  /// "¡Listo! Entrando a MiCrédito…" antes de pasar al Home.
  static const pausaExito = Duration(milliseconds: 1500);

  const BiometricLockView({
    super.key,
    required this.fase,
    required this.metodo,
    this.intento = 0,
    this.segundosRestantes = 0,
    this.bloqueoDetectado = false,
    this.avisoSinBloqueo = false,
    this.verificandoBloqueo = false,
    this.onDesbloquear,
    this.onCerrarSesion,
  });

  bool get _detectado => fase == FaseBloqueo.sinSeguridad && bloqueoDetectado;

  @override
  Widget build(BuildContext context) {
    final usuario = LocalStorage().currentUserName;
    final textos = _detectado
        ? const _TextosBloqueo(
            '¡Bloqueo activado!',
            'Ahora confirma que eres tú con el bloqueo de tu teléfono.',
            RedesignColors.green,
          )
        : _TextosBloqueo.de(fase, metodo);
    final logo = global<FlavorCubit>().state.flavor.toLogoExtension;
    final sinAnimaciones =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return Scaffold(
      backgroundColor: RedesignColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 20),
          child: Column(
            children: [
              Image(image: AssetImage(logo), width: 150),
              if (usuario.isNotEmpty) ...[
                const Gap(20),
                Text(
                  'Hola, $usuario',
                  style: const TextStyle(
                    fontSize: 15,
                    color: RedesignColors.inkMuted,
                  ),
                ),
              ],
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _CirculoMetodo(
                          fase: fase,
                          metodo: metodo,
                          intento: intento,
                          segundosRestantes: segundosRestantes,
                          bloqueoDetectado: _detectado,
                        ),
                        const Gap(28),
                        Semantics(
                          liveRegion: true,
                          child: AnimatedSwitcher(
                            duration: sinAnimaciones
                                ? Duration.zero
                                : const Duration(milliseconds: 280),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            transitionBuilder: (child, animacion) =>
                                FadeTransition(
                              opacity: animacion,
                              child: SlideTransition(
                                position: Tween(
                                  begin: const Offset(0, 0.12),
                                  end: Offset.zero,
                                ).animate(animacion),
                                child: child,
                              ),
                            ),
                            child: Column(
                              key: ValueKey(
                                  '${textos.titulo}|${textos.subtitulo}'),
                              children: [
                                Text(
                                  textos.titulo,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 25,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.4,
                                    color: textos.colorTitulo,
                                  ),
                                ),
                                const Gap(8),
                                ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 310),
                                  child: Text(
                                    textos.subtitulo,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      height: 1.45,
                                      color: RedesignColors.inkMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (fase == FaseBloqueo.sinSeguridad) ...[
                          const Gap(20),
                          _PasosConfigurarBloqueo(
                            intento: intento,
                            completado: _detectado,
                            aviso: avisoSinBloqueo && !_detectado,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 118,
                child: AnimatedSwitcher(
                  duration: sinAnimaciones
                      ? Duration.zero
                      : const Duration(milliseconds: 300),
                  transitionBuilder: (child, animacion) => FadeTransition(
                    opacity: animacion,
                    child: SlideTransition(
                      position: Tween(
                        begin: const Offset(0, 0.25),
                        end: Offset.zero,
                      ).animate(CurvedAnimation(
                        parent: animacion,
                        curve: Curves.easeOutCubic,
                      )),
                      child: child,
                    ),
                  ),
                  child: switch (fase) {
                    FaseBloqueo.exito =>
                      const _BarraEntrando(key: ValueKey('entrando')),
                    _ when _detectado =>
                      const _BarraEntrando(key: ValueKey('detectado')),
                    FaseBloqueo.esperando =>
                      const SizedBox.shrink(key: ValueKey('esperando')),
                    _ => _Acciones(
                        key: const ValueKey('acciones'),
                        textoBoton: _textoBoton,
                        onDesbloquear: _puedeReintentar ? onDesbloquear : null,
                        onCerrarSesion: onCerrarSesion,
                      ),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool get _revisando => fase == FaseBloqueo.sinSeguridad && verificandoBloqueo;

  bool get _puedeReintentar =>
      !_revisando && (fase != FaseBloqueo.bloqueado || segundosRestantes <= 0);

  String get _textoBoton {
    if (fase == FaseBloqueo.bloqueado && segundosRestantes > 0) {
      return 'Intenta de nuevo en $segundosRestantes s';
    }
    if (_revisando) return 'Revisando tu teléfono…';
    if (fase == FaseBloqueo.sinSeguridad) return 'Ya lo activé';
    return 'Intentar de nuevo';
  }
}

/// Cómo activar el bloqueo de pantalla en Android. Los nombres del menú
/// cambian según la marca, por eso se sugiere buscar "bloqueo de pantalla".
/// Es una lista que el asesor puede ir marcando con un toque; cuando la app
/// detecta el bloqueo ([completado]) se marcan todos en cascada.
class _PasosConfigurarBloqueo extends StatefulWidget {
  /// Cambia cada vez que el asesor toca "Ya lo activé" sin bloqueo: la
  /// tarjeta tiembla.
  final int intento;
  final bool completado;
  final bool aviso;

  const _PasosConfigurarBloqueo({
    required this.intento,
    required this.completado,
    required this.aviso,
  });

  static const pasos = [
    'Abre Ajustes en tu teléfono.',
    'Busca "Bloqueo de pantalla" (suele estar en Seguridad).',
    'Elige PIN, Patrón o Contraseña y, si quieres, agrega tu huella.',
    'Regresa a MiCrédito y toca "Ya lo activé".',
  ];

  @override
  State<_PasosConfigurarBloqueo> createState() =>
      _PasosConfigurarBloqueoState();
}

class _PasosConfigurarBloqueoState extends State<_PasosConfigurarBloqueo> {
  final Set<int> _hechos = {};

  @override
  void didUpdateWidget(covariant _PasosConfigurarBloqueo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.completado && !oldWidget.completado) _marcarTodosEnCascada();
  }

  Future<void> _marcarTodosEnCascada() async {
    for (var i = 0; i < _PasosConfigurarBloqueo.pasos.length; i++) {
      if (!mounted) return;
      if (_hechos.contains(i)) continue;
      await Future.delayed(BiometricLockView.pausaEntrePasos);
      if (!mounted) return;
      HapticFeedback.selectionClick();
      setState(() => _hechos.add(i));
    }
  }

  void _alternar(int i) {
    HapticFeedback.selectionClick();
    setState(() => _hechos.contains(i) ? _hechos.remove(i) : _hechos.add(i));
  }

  @override
  Widget build(BuildContext context) {
    final sinAnimaciones =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final total = _PasosConfigurarBloqueo.pasos.length;
    final duracion =
        sinAnimaciones ? Duration.zero : const Duration(milliseconds: 260);

    Widget tarjeta = AnimatedContainer(
      duration: duracion,
      constraints: const BoxConstraints(maxWidth: 340),
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
      decoration: BoxDecoration(
        color: RedesignColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: widget.completado
              ? RedesignColors.onlineDot
              : widget.aviso
                  ? RedesignColors.amber
                  : RedesignColors.border,
          width: widget.completado || widget.aviso ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Cómo activarlo',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: RedesignColors.ink,
                    ),
                  ),
                ),
                AnimatedSwitcher(
                  duration: duracion,
                  transitionBuilder: (child, animacion) =>
                      ScaleTransition(scale: animacion, child: child),
                  child: Text(
                    '${_hechos.length} de $total',
                    key: ValueKey(_hechos.length),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _hechos.length == total
                          ? RedesignColors.green
                          : RedesignColors.inkMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Gap(6),
          for (var i = 0; i < total; i++)
            _Entrada(
              indice: i,
              child: _PasoFila(
                numero: i + 1,
                texto: _PasosConfigurarBloqueo.pasos[i],
                hecho: _hechos.contains(i),
                onTap: widget.completado ? null : () => _alternar(i),
              ),
            ),
          AnimatedSize(
            duration: duracion,
            curve: Curves.easeOutCubic,
            child: widget.aviso
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(8, 6, 8, 2),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: RedesignColors.amberTint,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 18,
                            color: RedesignColors.amber,
                          ),
                          Gap(8),
                          Expanded(
                            child: Text(
                              'Aún no detectamos el bloqueo. Revisa los pasos '
                              'y vuelve a intentarlo.',
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.35,
                                color: RedesignColors.amber,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );

    if (!sinAnimaciones && widget.intento > 0) {
      tarjeta =
          _Temblor(key: ValueKey('pasos-${widget.intento}'), child: tarjeta);
    }
    return tarjeta;
  }
}

class _PasoFila extends StatelessWidget {
  final int numero;
  final String texto;
  final bool hecho;
  final VoidCallback? onTap;

  const _PasoFila({
    required this.numero,
    required this.texto,
    required this.hecho,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final sinAnimaciones =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final duracion =
        sinAnimaciones ? Duration.zero : const Duration(milliseconds: 260);

    return Semantics(
      checked: hecho,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedContainer(
                duration: duracion,
                curve: Curves.easeOutBack,
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color:
                      hecho ? RedesignColors.green : RedesignColors.amberTint,
                  shape: BoxShape.circle,
                ),
                child: AnimatedSwitcher(
                  duration: duracion,
                  transitionBuilder: (child, animacion) => ScaleTransition(
                    scale: CurvedAnimation(
                      parent: animacion,
                      curve: Curves.easeOutBack,
                    ),
                    child: child,
                  ),
                  child: hecho
                      ? const Icon(
                          Icons.check_rounded,
                          key: ValueKey('hecho'),
                          size: 16,
                          color: Colors.white,
                        )
                      : Text(
                          '$numero',
                          key: const ValueKey('numero'),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: RedesignColors.amber,
                          ),
                        ),
                ),
              ),
              const Gap(10),
              Expanded(
                child: AnimatedDefaultTextStyle(
                  duration: duracion,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: hecho ? RedesignColors.inkMuted : RedesignColors.ink,
                    decoration: hecho
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                    decorationColor: RedesignColors.inkMuted,
                  ),
                  child: Text(texto),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Aparece subiendo y aclarándose, escalonado por [indice].
class _Entrada extends StatelessWidget {
  final int indice;
  final Widget child;

  const _Entrada({required this.indice, required this.child});

  @override
  Widget build(BuildContext context) {
    final sinAnimaciones =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (sinAnimaciones) return child;

    const paso = 90;
    const base = 320;
    final total = base + paso * indice;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(paso * indice / total, 1, curve: Curves.easeOutCubic),
      builder: (_, t, child) => Opacity(
        opacity: t,
        child:
            Transform.translate(offset: Offset(0, 14 * (1 - t)), child: child),
      ),
      child: child,
    );
  }
}

class _TextosBloqueo {
  final String titulo;
  final String subtitulo;
  final Color colorTitulo;

  const _TextosBloqueo(this.titulo, this.subtitulo, this.colorTitulo);

  static _TextosBloqueo de(FaseBloqueo fase, MetodoDesbloqueo metodo) {
    return switch (fase) {
      FaseBloqueo.esperando => _TextosBloqueo(
          'Desbloquea MiCrédito',
          switch (metodo) {
            MetodoDesbloqueo.huella =>
              'Toca el sensor de huella para ver tu cartera y tus solicitudes.',
            MetodoDesbloqueo.pin =>
              'Ingresa el PIN, patrón o contraseña de tu teléfono.',
          },
          RedesignColors.ink,
        ),
      FaseBloqueo.fallo => switch (metodo) {
          MetodoDesbloqueo.huella => const _TextosBloqueo(
              'No se reconoció la huella',
              'Limpia el sensor y vuelve a intentarlo.',
              RedesignColors.red,
            ),
          MetodoDesbloqueo.pin => const _TextosBloqueo(
              'No se completó el desbloqueo',
              'Vuelve a intentarlo con el PIN de tu teléfono.',
              RedesignColors.red,
            ),
        },
      FaseBloqueo.exito => const _TextosBloqueo(
          '¡Listo!',
          'Entrando a MiCrédito…',
          RedesignColors.green,
        ),
      FaseBloqueo.bloqueado => const _TextosBloqueo(
          'Demasiados intentos',
          'Por seguridad, el teléfono pausó el desbloqueo unos segundos. '
              'Espera para volver a intentarlo.',
          RedesignColors.amber,
        ),
      FaseBloqueo.bloqueadoPermanente => const _TextosBloqueo(
          'Desbloqueo pausado',
          'Hubo demasiados intentos. Bloquea y desbloquea el teléfono con su '
              'PIN, patrón o contraseña, y vuelve a intentarlo.',
          RedesignColors.amber,
        ),
      FaseBloqueo.sinSeguridad => const _TextosBloqueo(
          'Activa el bloqueo de tu teléfono',
          'Tu teléfono no tiene PIN, patrón, contraseña ni huella. MiCrédito '
              'los usa para proteger la información de tus clientes, así que '
              'sin ellos no puede abrirse.',
          RedesignColors.amber,
        ),
    };
  }
}

class _CirculoMetodo extends StatelessWidget {
  final FaseBloqueo fase;
  final MetodoDesbloqueo metodo;
  final int intento;
  final int segundosRestantes;
  final bool bloqueoDetectado;

  const _CirculoMetodo({
    required this.fase,
    required this.metodo,
    required this.intento,
    required this.segundosRestantes,
    required this.bloqueoDetectado,
  });

  bool get _contando => fase == FaseBloqueo.bloqueado && segundosRestantes > 0;

  static const double _tam = 160;

  IconData get _iconoMetodo => switch (metodo) {
        MetodoDesbloqueo.huella => Icons.fingerprint_rounded,
        MetodoDesbloqueo.pin => Icons.pin_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final sinAnimaciones =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    final (fondo, borde, colorIcono, icono) = switch (fase) {
      _ when bloqueoDetectado => (
          RedesignColors.greenTint,
          RedesignColors.onlineDot,
          RedesignColors.green,
          Icons.lock_rounded,
        ),
      FaseBloqueo.esperando => (
          RedesignColors.greenTint,
          RedesignColors.onlineDot,
          RedesignColors.green,
          _iconoMetodo,
        ),
      FaseBloqueo.fallo => (
          RedesignColors.redTint,
          RedesignColors.red,
          RedesignColors.red,
          Icons.highlight_off_rounded,
        ),
      FaseBloqueo.exito => (
          RedesignColors.green,
          RedesignColors.green,
          Colors.white,
          Icons.check_rounded,
        ),
      FaseBloqueo.bloqueado ||
      FaseBloqueo.bloqueadoPermanente ||
      FaseBloqueo.sinSeguridad =>
        (
          RedesignColors.amberTint,
          const Color(0xffF0DDBF),
          RedesignColors.amber,
          switch (fase) {
            FaseBloqueo.bloqueado => Icons.timer_outlined,
            FaseBloqueo.sinSeguridad => Icons.phonelink_lock_rounded,
            _ => Icons.lock_outline_rounded,
          },
        ),
    };

    final duracion =
        sinAnimaciones ? Duration.zero : const Duration(milliseconds: 250);

    Widget contenido = Icon(icono, size: 76, color: colorIcono);
    if (_contando) {
      // Los segundos que faltan, cayendo uno a uno.
      contenido = AnimatedSwitcher(
        duration: duracion,
        transitionBuilder: (child, animacion) => FadeTransition(
          opacity: animacion,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, -0.35), end: Offset.zero)
                .animate(animacion),
            child: child,
          ),
        ),
        child: Text(
          '$segundosRestantes',
          key: ValueKey(segundosRestantes),
          style: const TextStyle(
            fontSize: 56,
            fontWeight: FontWeight.w700,
            letterSpacing: -1,
            color: RedesignColors.amber,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      );
    } else if (!sinAnimaciones &&
        !bloqueoDetectado &&
        (fase == FaseBloqueo.sinSeguridad ||
            fase == FaseBloqueo.bloqueadoPermanente)) {
      contenido = _Balanceo(child: contenido);
    }

    Widget circulo = AnimatedContainer(
      duration: duracion,
      width: _tam,
      height: _tam,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fondo,
        border: Border.all(color: borde, width: 2),
      ),
      child: AnimatedSwitcher(
        duration: duracion,
        transitionBuilder: (child, animacion) => ScaleTransition(
          scale: CurvedAnimation(parent: animacion, curve: Curves.easeOutBack),
          child: FadeTransition(opacity: animacion, child: child),
        ),
        child: KeyedSubtree(
          key: ValueKey('${icono.codePoint}-$_contando'),
          child: contenido,
        ),
      ),
    );

    if (!sinAnimaciones) {
      if (fase == FaseBloqueo.fallo ||
          (fase == FaseBloqueo.sinSeguridad && !bloqueoDetectado)) {
        circulo = _Temblor(key: ValueKey('temblor-$intento'), child: circulo);
      } else if (fase == FaseBloqueo.exito || bloqueoDetectado) {
        circulo = TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.6, end: 1),
          duration: const Duration(milliseconds: 350),
          curve: Curves.elasticOut,
          builder: (_, escala, child) =>
              Transform.scale(scale: escala, child: child),
          child: circulo,
        );
      }
    }

    return SizedBox(
      width: _tam * 1.4,
      height: _tam * 1.4,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (!sinAnimaciones &&
              (fase == FaseBloqueo.esperando || bloqueoDetectado))
            const _Pulso(tam: _tam),
          if (!sinAnimaciones &&
              !bloqueoDetectado &&
              (fase == FaseBloqueo.sinSeguridad ||
                  fase == FaseBloqueo.bloqueadoPermanente))
            const _Halo(tam: _tam, color: RedesignColors.amber),
          if (fase == FaseBloqueo.bloqueado)
            _AnilloCuentaAtras(
              tam: _tam + 18,
              progreso: segundosRestantes / BiometricLockView.segundosBloqueo,
              animar: !sinAnimaciones,
            ),
          ExcludeSemantics(child: circulo),
        ],
      ),
    );
  }
}

/// Halo que respira despacio alrededor del círculo (estados de espera del
/// asesor: algo que hacer en el teléfono).
class _Halo extends StatefulWidget {
  final double tam;
  final Color color;

  const _Halo({required this.tam, required this.color});

  @override
  State<_Halo> createState() => _HaloState();
}

class _HaloState extends State<_Halo> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_controller.value);
        final tam = widget.tam * (1.04 + 0.16 * t);
        return Container(
          width: tam,
          height: tam,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.color.withValues(alpha: 0.05 + 0.10 * (1 - t)),
          ),
        );
      },
    );
  }
}

/// Le da un empujoncito al ícono cada pocos segundos, para invitar a actuar.
class _Balanceo extends StatefulWidget {
  final Widget child;

  const _Balanceo({required this.child});

  @override
  State<_Balanceo> createState() => _BalanceoState();
}

class _BalanceoState extends State<_Balanceo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        // Solo se mueve en el primer 25 % del ciclo; el resto queda quieto.
        final t = _controller.value / 0.25;
        final angulo =
            t >= 1 ? 0.0 : math.sin(t * math.pi * 4) * 0.14 * (1 - t);
        return Transform.rotate(angle: angulo, child: child);
      },
    );
  }
}

/// Anillo ámbar que se vacía mientras corre la pausa de Android.
class _AnilloCuentaAtras extends StatelessWidget {
  final double tam;
  final double progreso;
  final bool animar;

  const _AnilloCuentaAtras({
    required this.tam,
    required this.progreso,
    required this.animar,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: progreso, end: progreso.clamp(0, 1)),
      duration: animar ? const Duration(seconds: 1) : Duration.zero,
      builder: (_, valor, __) => SizedBox(
        width: tam,
        height: tam,
        child: CircularProgressIndicator(
          value: valor,
          strokeWidth: 5,
          strokeCap: StrokeCap.round,
          color: RedesignColors.amber,
          backgroundColor: RedesignColors.amberTint,
        ),
      ),
    );
  }
}

/// Dos anillos verdes que crecen y se desvanecen mientras se espera.
class _Pulso extends StatefulWidget {
  final double tam;

  const _Pulso({required this.tam});

  @override
  State<_Pulso> createState() => _PulsoState();
}

class _PulsoState extends State<_Pulso> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Stack(
          alignment: Alignment.center,
          children: [
            for (final desfase in const [0.0, 0.5])
              _anillo((_controller.value + desfase) % 1),
          ],
        );
      },
    );
  }

  Widget _anillo(double t) {
    final tam = widget.tam * (1 + 0.35 * Curves.easeOut.transform(t));
    return Container(
      width: tam,
      height: tam,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: RedesignColors.onlineDot.withValues(alpha: 0.45 * (1 - t)),
      ),
    );
  }
}

class _Temblor extends StatelessWidget {
  final Widget child;

  const _Temblor({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 450),
      builder: (_, t, child) {
        final dx = math.sin(t * math.pi * 6) * 10 * (1 - t);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: child,
    );
  }
}

class _Acciones extends StatelessWidget {
  final String textoBoton;
  final VoidCallback? onDesbloquear;
  final VoidCallback? onCerrarSesion;

  const _Acciones({
    super.key,
    required this.textoBoton,
    required this.onDesbloquear,
    required this.onCerrarSesion,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Rebote(
          activo: onDesbloquear != null,
          child: SizedBox(
            height: 54,
            child: FilledButton(
              onPressed: onDesbloquear,
              style: FilledButton.styleFrom(
                backgroundColor: RedesignColors.green,
                foregroundColor: Colors.white,
                disabledBackgroundColor: RedesignColors.tagBackground,
                disabledForegroundColor: RedesignColors.inkMuted,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Text(textoBoton, key: ValueKey(textoBoton)),
              ),
            ),
          ),
        ),
        const Gap(10),
        if (onCerrarSesion != null)
          SizedBox(
            height: 48,
            child: TextButton.icon(
              onPressed: onCerrarSesion,
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('No soy yo · Cerrar sesión'),
              style: TextButton.styleFrom(
                foregroundColor: RedesignColors.inkMuted,
                textStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Se hunde un poco mientras el dedo está encima, y vuelve con rebote.
class _Rebote extends StatefulWidget {
  final bool activo;
  final Widget child;

  const _Rebote({required this.activo, required this.child});

  @override
  State<_Rebote> createState() => _ReboteState();
}

class _ReboteState extends State<_Rebote> {
  bool _presionado = false;

  void _presionar(bool valor) {
    if (!widget.activo || _presionado == valor) return;
    setState(() => _presionado = valor);
  }

  @override
  Widget build(BuildContext context) {
    final sinAnimaciones =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Listener(
      onPointerDown: (_) => _presionar(true),
      onPointerUp: (_) => _presionar(false),
      onPointerCancel: (_) => _presionar(false),
      child: AnimatedScale(
        scale: _presionado && !sinAnimaciones ? 0.96 : 1,
        duration: Duration(milliseconds: _presionado ? 90 : 320),
        curve: _presionado ? Curves.easeOut : Curves.elasticOut,
        child: widget.child,
      ),
    );
  }
}

class _BarraEntrando extends StatelessWidget {
  const _BarraEntrando({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.only(top: 24),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: const LinearProgressIndicator(
            minHeight: 6,
            color: RedesignColors.onlineDot,
            backgroundColor: RedesignColors.border,
          ),
        ),
      ),
    );
  }
}
