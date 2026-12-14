import 'package:core_financiero_app/src/config/helpers/rueda_fecha/rueda_fecha_logica.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Thursday, December 3, 2026.
  final hoy = DateTime(2026, 12, 3, 15, 30);

  RuedaFechaLogica logica({
    required DateTime first,
    required DateTime last,
    TipoFecha? tipo,
    bool Function(DateTime)? predicado,
    DateTime? referencia,
  }) =>
      RuedaFechaLogica(
        firstDate: first,
        lastDate: last,
        now: hoy,
        tipo: tipo,
        diaSeleccionable: predicado,
        fechaReferencia: referencia,
      );

  group('inferirTipo', () {
    test('range ending today is a past date', () {
      expect(logica(first: DateTime(2000), last: hoy).tipo, TipoFecha.pasada);
    });

    test('range starting today is a future date', () {
      expect(
        logica(first: hoy, last: DateTime(2101)).tipo,
        TipoFecha.futura,
      );
    });

    test('range ending years ago is a birth date', () {
      expect(
        logica(first: DateTime(1956), last: DateTime(2008, 12, 3)).tipo,
        TipoFecha.nacimiento,
      );
    });

    test('open range is generic', () {
      expect(
        logica(first: DateTime(1930), last: DateTime(2101)).tipo,
        TipoFecha.generica,
      );
    });

    test('explicit tipo wins', () {
      expect(
        logica(first: hoy, last: DateTime(2101), tipo: TipoFecha.desembolso)
            .tipo,
        TipoFecha.desembolso,
      );
    });
  });

  group('validity only follows the caller rules', () {
    test('dates outside firstDate/lastDate are invalid', () {
      final l = logica(first: DateTime(2000), last: hoy);
      expect(l.esValida(DateTime(2026, 12, 3)), isTrue);
      expect(l.motivoInvalida(DateTime(2026, 12, 4)),
          MotivoFechaInvalida.fueraDeRango);
      expect(l.motivoInvalida(DateTime(1999, 12, 31)),
          MotivoFechaInvalida.fueraDeRango);
    });

    test('selectableDayPredicate blocks days', () {
      final l = logica(
        first: hoy,
        last: DateTime(2101),
        predicado: (d) => d.weekday != DateTime.sunday,
      );
      expect(l.motivoInvalida(DateTime(2026, 12, 6)),
          MotivoFechaInvalida.diaNoDisponible);
      expect(l.esValida(DateTime(2026, 12, 7)), isTrue);
    });

    test('a Sunday is valid when there is no predicate', () {
      final l = logica(first: hoy, last: DateTime(2101));
      expect(l.esValida(DateTime(2026, 12, 6)), isTrue);
    });

    test('initial date is clamped into the range', () {
      final l = logica(first: hoy, last: DateTime(2101));
      expect(l.fechaInicial(DateTime(2020, 1, 1)), DateTime(2026, 12, 3));
      expect(l.fechaInicial(null), DateTime(2026, 12, 3));
    });

    test('month is available when any of its days is in range', () {
      final l = logica(first: DateTime(2026, 11, 30), last: hoy);
      expect(l.mesDisponible(2026, 11), isTrue);
      expect(l.mesDisponible(2026, 10), isFalse);
      expect(l.mesDisponible(2026, 12), isTrue);
    });
  });

  group('chips', () {
    test('past dates offer today, yesterday and the day before', () {
      final chips = logica(first: DateTime(2000), last: hoy).chips;
      expect(chips.map((c) => c.label), ['Hoy', 'Ayer', 'Anteayer']);
    });

    test('chips that break the predicate are hidden', () {
      final chips = logica(
        first: hoy,
        last: DateTime(2101),
        tipo: TipoFecha.desembolso,
        predicado: (d) => d.weekday != DateTime.friday,
      ).chips;
      // Tomorrow is Friday, December 4.
      expect(chips.map((c) => c.label), ['Hoy', 'Próximo lunes']);
      expect(chips.last.fecha, DateTime(2026, 12, 7));
    });

    test('first payment chips count from the disbursement', () {
      final chips = logica(
        first: hoy,
        last: DateTime(2101),
        tipo: TipoFecha.primerPago,
        referencia: DateTime(2027, 1, 31),
      ).chips;
      expect(chips.map((c) => c.fecha), [
        DateTime(2027, 2, 15),
        DateTime(2027, 2, 28),
        DateTime(2027, 3, 31),
      ]);
    });
  });

  group('texts', () {
    test('birth date shows age and allowed ages', () {
      final l = logica(
        first: DateTime(1955, 12, 4),
        last: DateTime(2008, 12, 3),
        tipo: TipoFecha.nacimiento,
      );
      expect(l.badge(DateTime(1990, 3, 14)).texto, '36 años');
      expect(l.rangoTexto(), 'Edad permitida: 18 a 70 años');
    });

    test('expiry date is current or expired', () {
      final l = logica(
        first: DateTime(1930),
        last: DateTime(2101),
        tipo: TipoFecha.vencimiento,
      );
      expect(l.badge(DateTime(2030)).texto, 'Vigente');
      expect(l.badge(DateTime(2026, 12, 2)).tono, TonoFecha.error);
    });

    test('distance from today', () {
      final l = logica(first: DateTime(2000), last: DateTime(2101));
      expect(l.distanciaDesdeHoy(hoy), 'Hoy');
      expect(l.distanciaDesdeHoy(DateTime(2026, 12, 2)), 'Ayer');
      expect(l.distanciaDesdeHoy(DateTime(2026, 11, 23)), 'Hace 10 días');
      expect(l.distanciaDesdeHoy(DateTime(2026, 12, 13)), 'En 10 días');
      expect(l.distanciaDesdeHoy(DateTime(2024, 6, 1)), 'Hace 2 años');
    });

    test('range texts', () {
      expect(logica(first: DateTime(2000), last: hoy).rangoTexto(),
          'Solo fechas de hoy hacia atrás');
      expect(logica(first: hoy, last: DateTime(2101)).rangoTexto(),
          'Desde hoy en adelante');
      expect(logica(first: DateTime(1930), last: DateTime(2101)).rangoTexto(),
          'Cualquier fecha');
    });

    test('out of range info is an error', () {
      final info =
          logica(first: DateTime(2000), last: hoy).info(DateTime(2027));
      expect(info.tono, TonoFecha.error);
    });
  });
}
