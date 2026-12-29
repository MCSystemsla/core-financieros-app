import 'package:local_auth/error_codes.dart' as auth_error;
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:flutter/services.dart';
import 'package:logger/logger.dart';

/// Método con el que el teléfono desbloquea la app (solo Android). Siempre es
/// uno solo: si el teléfono tiene biometría registrada se pide solo eso; si
/// no, solo el PIN, patrón o contraseña del teléfono.
enum MetodoDesbloqueo { huella, pin }

/// Resultado de un intento de desbloqueo.
enum ResultadoDesbloqueo {
  exito,

  /// El asesor canceló, o la huella/rostro no se reconoció.
  fallo,

  /// Demasiados intentos: la biometría se habilita sola en unos segundos.
  bloqueado,

  /// Demasiados intentos: el teléfono pide desbloquearse con su PIN.
  bloqueadoPermanente,

  /// El teléfono no tiene ni biometría ni PIN configurado.
  sinSeguridad,
}

class BiometricAuthService {
  final LocalAuthentication _auth = LocalAuthentication();
  final Logger _logger = Logger();
  bool? _cachedAvailability;
  MetodoDesbloqueo? _cachedMetodo;

  Future<bool> isBiometricAvailable() async {
    try {
      return await _auth.canCheckBiometrics;
    } on PlatformException catch (e) {
      _logger.e('Error verificando biometría: ${e.message}');
      return false;
    }
  }

  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } on PlatformException catch (e) {
      _logger.e('Error obteniendo biometría disponible: ${e.message}');
      return [];
    }
  }

  void invalidateAvailabilityCache() {
    _cachedAvailability = null;
    _cachedMetodo = null;
  }

  /// Método que se le pedirá al asesor. `strong` (Android no dice cuál
  /// biometría es) cuenta como huella; `weak` sola no basta.
  Future<MetodoDesbloqueo> metodoDisponible() async {
    final cached = _cachedMetodo;
    if (cached != null) return cached;

    final metodo = metodoParaBiometrias(
      puedeUsarBiometria: await isBiometricAvailable(),
      biometrias: await getAvailableBiometrics(),
    );
    _cachedMetodo = metodo;
    return metodo;
  }

  static MetodoDesbloqueo metodoParaBiometrias({
    required bool puedeUsarBiometria,
    required List<BiometricType> biometrias,
  }) {
    if (!puedeUsarBiometria) return MetodoDesbloqueo.pin;
    final tieneHuella = biometrias.contains(BiometricType.fingerprint) ||
        biometrias.contains(BiometricType.strong);
    return tieneHuella ? MetodoDesbloqueo.huella : MetodoDesbloqueo.pin;
  }

  Future<bool> haveBiometricAvailable() async {
    final cached = _cachedAvailability;
    if (cached != null) return cached;

    final result = await metodoDisponible() != MetodoDesbloqueo.pin;
    _logger.d('Biometría disponible: $result (${_cachedMetodo?.name})');
    _cachedAvailability = result;

    return result;
  }

  Future<ResultadoDesbloqueo> authenticate({
    String reason = 'Confirma tu identidad para abrir MiCrédito',
  }) async {
    // Sin PIN, patrón, contraseña ni biometría, Android no puede mostrar el
    // diálogo (responde NotAvailable). Se detecta antes para explicarle al
    // asesor qué configurar, y se olvida el método por si lo configura.
    if (!await dispositivoTieneBloqueo()) {
      invalidateAvailabilityCache();
      return ResultadoDesbloqueo.sinSeguridad;
    }

    final metodo = await metodoDisponible();
    final biometricOnly = metodo != MetodoDesbloqueo.pin;
    try {
      final isAuth = await _auth
          .authenticate(
        localizedReason: reason,
        authMessages: const [
          AndroidAuthMessages(
            signInTitle: 'MiCrédito',
            biometricHint: 'Toca el sensor de huella',
            biometricNotRecognized: 'No se reconoció. Intenta de nuevo.',
            biometricSuccess: 'Listo',
            cancelButton: 'Cancelar',
          ),
        ],
        options: AuthenticationOptions(
          stickyAuth: false,
          biometricOnly: biometricOnly,
          sensitiveTransaction: true,
          useErrorDialogs: true,
        ),
      )
          .timeout(
        const Duration(seconds: 90),
        onTimeout: () {
          _logger.e('Timeout esperando la autenticación biométrica');

          return false;
        },
      );

      _logger.i('Estado de auth $isAuth');
      return isAuth ? ResultadoDesbloqueo.exito : ResultadoDesbloqueo.fallo;
    } on PlatformException catch (e) {
      _logger.e('Error en autenticación: ${e.code} ${e.message}');
      final resultado = resultadoParaError(e.code, metodo: metodo);
      if (resultado == ResultadoDesbloqueo.sinSeguridad) {
        invalidateAvailabilityCache();
      }
      return resultado;
    }
  }

  /// `isDeviceSupported` en Android es "tiene bloqueo de pantalla seguro o
  /// biometría". Si la consulta falla se asume que sí, para no bloquear al
  /// asesor por un error de la consulta.
  Future<bool> dispositivoTieneBloqueo() async {
    try {
      return await _auth.isDeviceSupported();
    } on PlatformException catch (e) {
      _logger.e('Error verificando el bloqueo del teléfono: ${e.message}');
      return true;
    }
  }

  /// Con [MetodoDesbloqueo.pin], `NotAvailable` y `NotEnrolled` también
  /// significan que el teléfono no tiene bloqueo configurado.
  static ResultadoDesbloqueo resultadoParaError(
    String code, {
    MetodoDesbloqueo metodo = MetodoDesbloqueo.huella,
  }) {
    return switch (code) {
      auth_error.lockedOut => ResultadoDesbloqueo.bloqueado,
      auth_error.permanentlyLockedOut =>
        ResultadoDesbloqueo.bloqueadoPermanente,
      auth_error.passcodeNotSet => ResultadoDesbloqueo.sinSeguridad,
      auth_error.notAvailable ||
      auth_error.notEnrolled when metodo == MetodoDesbloqueo.pin =>
        ResultadoDesbloqueo.sinSeguridad,
      _ => ResultadoDesbloqueo.fallo,
    };
  }
}
