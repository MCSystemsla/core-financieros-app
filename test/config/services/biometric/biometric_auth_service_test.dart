import 'package:core_financiero_app/src/config/services/biometric/biometric_auth_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/error_codes.dart' as auth_error;
import 'package:local_auth/local_auth.dart';

void main() {
  group('metodoParaBiometrias', () {
    MetodoDesbloqueo metodo(bool puede, List<BiometricType> tipos) =>
        BiometricAuthService.metodoParaBiometrias(
          puedeUsarBiometria: puede,
          biometrias: tipos,
        );

    test('huella registrada pide solo huella', () {
      expect(metodo(true, [BiometricType.fingerprint]), MetodoDesbloqueo.huella);
      expect(
        metodo(true, [BiometricType.strong, BiometricType.weak]),
        MetodoDesbloqueo.huella,
      );
    });

    test('sin biometría fuerte pide solo PIN', () {
      expect(metodo(false, [BiometricType.fingerprint]), MetodoDesbloqueo.pin);
      expect(metodo(true, []), MetodoDesbloqueo.pin);
      expect(metodo(true, [BiometricType.weak]), MetodoDesbloqueo.pin);
    });
  });

  group('resultadoParaError', () {
    test('mapea los códigos de local_auth', () {
      expect(
        BiometricAuthService.resultadoParaError(auth_error.lockedOut),
        ResultadoDesbloqueo.bloqueado,
      );
      expect(
        BiometricAuthService.resultadoParaError(
            auth_error.permanentlyLockedOut),
        ResultadoDesbloqueo.bloqueadoPermanente,
      );
      expect(
        BiometricAuthService.resultadoParaError(auth_error.passcodeNotSet),
        ResultadoDesbloqueo.sinSeguridad,
      );
      expect(
        BiometricAuthService.resultadoParaError('otro'),
        ResultadoDesbloqueo.fallo,
      );
    });

    test('sin bloqueo en el teléfono, solo cuando se pide PIN', () {
      for (final code in [auth_error.notAvailable, auth_error.notEnrolled]) {
        expect(
          BiometricAuthService.resultadoParaError(
            code,
            metodo: MetodoDesbloqueo.pin,
          ),
          ResultadoDesbloqueo.sinSeguridad,
        );
        expect(
          BiometricAuthService.resultadoParaError(
            code,
            metodo: MetodoDesbloqueo.huella,
          ),
          ResultadoDesbloqueo.fallo,
        );
      }
    });
  });
}
