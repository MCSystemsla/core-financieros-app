part of 'comite_creditos_pendientes_cubit.dart';

class ComiteCreditosPendientesState extends Equatable {
  /// Carga del GET.
  final Status status;

  /// Upsert de la selección.
  final Status statusGuardar;
  final String errorMsg;
  final List<CreditoPendienteHn> creditos;

  /// `numeroCredito` de los créditos marcados.
  final Set<String> seleccionados;

  const ComiteCreditosPendientesState({
    this.status = Status.notStarted,
    this.statusGuardar = Status.notStarted,
    this.errorMsg = '',
    this.creditos = const [],
    this.seleccionados = const {},
  });

  bool estaSeleccionado(String numeroCredito) =>
      seleccionados.contains(numeroCredito);

  double get totalSeleccionado => creditos
      .where((c) => seleccionados.contains(c.numeroCredito))
      .fold(0.0, (sum, c) => sum + c.totalCancelar);

  int get cantidadSeleccionados =>
      creditos.where((c) => seleccionados.contains(c.numeroCredito)).length;

  /// `totalSeleccionado >= montoActa`: bloquea "Guardar y continuar".
  bool superaMonto(double montoActa) =>
      cantidadSeleccionados > 0 && totalSeleccionado >= montoActa;

  /// Créditos cuya selección difiere de `seleccionadoParaCancelar`.
  List<CreditoPendienteHn> get cambios => creditos
      .where((c) =>
          seleccionados.contains(c.numeroCredito) !=
          c.seleccionadoParaCancelar)
      .toList();

  @override
  List<Object> get props =>
      [status, statusGuardar, errorMsg, creditos, seleccionados];

  ComiteCreditosPendientesState copyWith({
    Status? status,
    Status? statusGuardar,
    String? errorMsg,
    List<CreditoPendienteHn>? creditos,
    Set<String>? seleccionados,
  }) {
    return ComiteCreditosPendientesState(
      status: status ?? this.status,
      statusGuardar: statusGuardar ?? this.statusGuardar,
      errorMsg: errorMsg ?? this.errorMsg,
      creditos: creditos ?? this.creditos,
      seleccionados: seleccionados ?? this.seleccionados,
    );
  }
}
