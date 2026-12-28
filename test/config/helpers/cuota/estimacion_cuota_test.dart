import 'package:core_financiero_app/src/config/helpers/cuota/estimacion_cuota.dart';
import 'package:core_financiero_app/src/presentation/bloc/solicitudes/calculo_cuota/calculo_cuota_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final desembolso = DateTime(2027, 1, 4);
  final primerPago = DateTime(2027, 2, 3); // 30 días

  EstimacionCuota? estimar({
    double? monto = 1200,
    int? plazo = 12,
    double? frecuencia = 1,
    DateTime? fechaDesembolso,
    DateTime? fechaPrimerPago,
    double? tasa = 2,
    bool sinDesembolso = false,
    bool sinPrimerPago = false,
  }) =>
      estimarPrimeraCuota(
        monto: monto,
        plazoMeses: plazo,
        frecuenciaMeses: frecuencia,
        fechaDesembolso: sinDesembolso ? null : (fechaDesembolso ?? desembolso),
        fechaPrimerPago: sinPrimerPago ? null : (fechaPrimerPago ?? primerPago),
        tasaInteresMensual: tasa,
      );

  test('capital parejo más interés de los días al primer pago', () {
    final r = estimar()!;
    expect(r.cantidadCuotas, 12);
    // 1200 / 12 = 100 de capital; 1200 * 2 % * 30 / 30 = 24 de interés.
    expect(r.montoPrimeraCuota, closeTo(124, 1e-9));
  });

  test('frecuencia trimestral reduce la cantidad de cuotas', () {
    final r = estimar(frecuencia: 3)!;
    expect(r.cantidadCuotas, 4);
    expect(r.montoPrimeraCuota, closeTo(300 + 24, 1e-9));
  });

  test('da lo mismo que CalculoCuotaCubit', () {
    final cubit = CalculoCuotaCubit()
      ..calcularCantidadCuotas(
        plazoSolicitud: 18,
        frecuenciaPago: '0.5',
        fechaPrimeraCuota: DateTime(2027, 1, 20),
        fechaDesembolso: desembolso,
        saldoPrincipal: 25000,
        tasaInteresMensual: 3.5,
      );
    final r = estimar(
      monto: 25000,
      plazo: 18,
      frecuencia: 0.5,
      fechaPrimerPago: DateTime(2027, 1, 20),
      tasa: 3.5,
    )!;
    expect(r.cantidadCuotas, cubit.state.cantidadCuotas);
    expect(r.montoPrimeraCuota, closeTo(cubit.state.montoPrimeraCuota, 1e-9));
    cubit.close();
  });

  group('devuelve null', () {
    test('si falta un dato', () {
      expect(estimar(monto: null), isNull);
      expect(estimar(plazo: null), isNull);
      expect(estimar(frecuencia: null), isNull);
      expect(estimar(tasa: null), isNull);
      expect(estimar(sinDesembolso: true), isNull);
      expect(estimar(sinPrimerPago: true), isNull);
    });

    test('con monto o frecuencia en cero', () {
      expect(estimar(monto: 0), isNull);
      expect(estimar(frecuencia: 0), isNull);
    });

    test('si el plazo no alcanza para una cuota', () {
      expect(estimar(plazo: 2, frecuencia: 3), isNull);
    });
  });
}
