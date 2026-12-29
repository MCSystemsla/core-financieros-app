// ignore_for_file: public_member_api_docs, sort_constructors_first
part of 'biometric_cubit.dart';

class BiometricState extends Equatable {
  final bool isAuthenticated;
  final bool isBiometricAvailable;

  /// Único método que se le pide al asesor (huella o PIN).
  final MetodoDesbloqueo metodo;

  /// Hay un diálogo nativo abierto esperando al asesor.
  final bool isAuthenticating;

  /// Resultado del último intento; `null` antes del primero.
  final ResultadoDesbloqueo? ultimoResultado;

  const BiometricState({
    this.isAuthenticated = false,
    this.isBiometricAvailable = false,
    this.metodo = MetodoDesbloqueo.huella,
    this.isAuthenticating = false,
    this.ultimoResultado,
  });

  @override
  List<Object?> get props => [
        isAuthenticated,
        isBiometricAvailable,
        metodo,
        isAuthenticating,
        ultimoResultado,
      ];

  BiometricState copyWith({
    bool? isAuthenticated,
    bool? isBiometricAvailable,
    MetodoDesbloqueo? metodo,
    bool? isAuthenticating,
    ResultadoDesbloqueo? ultimoResultado,
  }) {
    return BiometricState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isBiometricAvailable: isBiometricAvailable ?? this.isBiometricAvailable,
      metodo: metodo ?? this.metodo,
      isAuthenticating: isAuthenticating ?? this.isAuthenticating,
      ultimoResultado: ultimoResultado ?? this.ultimoResultado,
    );
  }
}

final class BiometricInitial extends BiometricState {}
