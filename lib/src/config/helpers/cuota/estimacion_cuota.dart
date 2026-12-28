/// Resultado de [estimarPrimeraCuota].
class EstimacionCuota {
  final int cantidadCuotas;
  final double montoPrimeraCuota;

  const EstimacionCuota({
    required this.cantidadCuotas,
    required this.montoPrimeraCuota,
  });
}

/// Estima la primera cuota con la misma fórmula que
/// `CalculoCuotaCubit.calcularCantidadCuotas`: capital parejo entre las
/// cuotas más el interés de los días entre el desembolso y el primer pago.
///
/// Devuelve `null` mientras falte un dato o los datos no permitan calcular
/// (monto en cero, frecuencia en cero, menos de una cuota), para que la
/// pantalla muestre "completa los datos" en vez de un número sin sentido.
EstimacionCuota? estimarPrimeraCuota({
  required double? monto,
  required int? plazoMeses,
  required double? frecuenciaMeses,
  required DateTime? fechaDesembolso,
  required DateTime? fechaPrimerPago,
  required double? tasaInteresMensual,
}) {
  if (monto == null ||
      plazoMeses == null ||
      frecuenciaMeses == null ||
      fechaDesembolso == null ||
      fechaPrimerPago == null ||
      tasaInteresMensual == null) {
    return null;
  }
  if (monto <= 0 || frecuenciaMeses <= 0) return null;

  final cantidadCuotas = (plazoMeses / frecuenciaMeses).floor();
  if (cantidadCuotas < 1) return null;

  final dias = fechaPrimerPago.difference(fechaDesembolso).inDays;
  final interes = (monto * (tasaInteresMensual / 100) * dias) / 30;
  final capital = monto / cantidadCuotas;

  return EstimacionCuota(
    cantidadCuotas: cantidadCuotas,
    montoPrimeraCuota: capital + interes,
  );
}
