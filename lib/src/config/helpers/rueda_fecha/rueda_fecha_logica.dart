/// Pure logic behind `showRuedaFechaSheet`: what to show for each kind of
/// date question (title, quick chips, badge, info line and summary).
///
/// It never adds a business rule. Whether a date can be chosen depends only on
/// the `firstDate`, `lastDate` and `selectableDayPredicate` the caller passes,
/// exactly as with `showDatePicker`; everything else is informative.
library;

/// Kind of date question. It only changes texts and quick chips.
enum TipoFecha {
  generica,
  nacimiento,
  pasada,
  futura,
  desembolso,
  primerPago,
  emision,
  vencimiento,
}

/// Visual tone of a badge or info line.
enum TonoFecha { ok, info, error }

class ChipFecha {
  final String label;
  final DateTime fecha;
  const ChipFecha(this.label, this.fecha);
}

class TextoFecha {
  final String texto;
  final TonoFecha tono;
  const TextoFecha(this.texto, this.tono);
}

class FilaResumenFecha {
  final String label;
  final String valor;
  const FilaResumenFecha(this.label, this.valor);
}

/// Why the selected date cannot be used, or null when it can.
enum MotivoFechaInvalida { fueraDeRango, diaNoDisponible }

class RuedaFechaLogica {
  static const meses = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];
  static const mesesCortos = [
    'Ene',
    'Feb',
    'Mar',
    'Abr',
    'May',
    'Jun',
    'Jul',
    'Ago',
    'Sep',
    'Oct',
    'Nov',
    'Dic',
  ];
  static const dias = [
    'lunes',
    'martes',
    'miércoles',
    'jueves',
    'viernes',
    'sábado',
    'domingo',
  ];

  final DateTime primera;
  final DateTime ultima;
  final DateTime hoy;
  final TipoFecha tipo;
  final bool Function(DateTime)? diaSeleccionable;
  final DateTime? fechaReferencia;

  RuedaFechaLogica({
    required DateTime firstDate,
    required DateTime lastDate,
    required DateTime now,
    TipoFecha? tipo,
    this.diaSeleccionable,
    DateTime? fechaReferencia,
  })  : primera = soloFecha(firstDate),
        ultima = soloFecha(lastDate),
        hoy = soloFecha(now),
        fechaReferencia =
            fechaReferencia == null ? null : soloFecha(fechaReferencia),
        tipo = tipo ??
            inferirTipo(
              firstDate: firstDate,
              lastDate: lastDate,
              now: now,
            );

  static DateTime soloFecha(DateTime f) => DateTime(f.year, f.month, f.day);

  static int diasDelMes(int anio, int mes) => DateTime(anio, mes + 1, 0).day;

  /// Guesses the kind of question from the range when the caller does not say.
  static TipoFecha inferirTipo({
    required DateTime firstDate,
    required DateTime lastDate,
    required DateTime now,
  }) {
    final hoy = soloFecha(now);
    final primera = soloFecha(firstDate);
    final ultima = soloFecha(lastDate);
    if (ultima.isBefore(DateTime(hoy.year - 10, hoy.month, hoy.day))) {
      return TipoFecha.nacimiento;
    }
    if (!ultima.isAfter(hoy)) return TipoFecha.pasada;
    if (!primera.isBefore(hoy)) return TipoFecha.futura;
    return TipoFecha.generica;
  }

  /// Initial date: the caller's (or today), kept inside the range.
  DateTime fechaInicial(DateTime? initialDate) {
    final f = soloFecha(initialDate ?? hoy);
    if (f.isBefore(primera)) return primera;
    if (f.isAfter(ultima)) return ultima;
    return f;
  }

  bool enRango(DateTime f) {
    final d = soloFecha(f);
    return !d.isBefore(primera) && !d.isAfter(ultima);
  }

  MotivoFechaInvalida? motivoInvalida(DateTime f) {
    if (!enRango(f)) return MotivoFechaInvalida.fueraDeRango;
    if (diaSeleccionable != null && !diaSeleccionable!(soloFecha(f))) {
      return MotivoFechaInvalida.diaNoDisponible;
    }
    return null;
  }

  bool esValida(DateTime f) => motivoInvalida(f) == null;

  bool anioDisponible(int anio) =>
      anio >= primera.year && anio <= ultima.year;

  bool mesDisponible(int anio, int mes) {
    final inicio = DateTime(anio, mes, 1);
    final fin = DateTime(anio, mes, diasDelMes(anio, mes));
    return !fin.isBefore(primera) && !inicio.isAfter(ultima);
  }

  bool diaDisponible(int anio, int mes, int dia) =>
      esValida(DateTime(anio, mes, dia));

  String get titulo => switch (tipo) {
        TipoFecha.nacimiento => 'Fecha de nacimiento',
        TipoFecha.desembolso => 'Fecha de desembolso',
        TipoFecha.primerPago => 'Fecha de primer pago',
        TipoFecha.emision => 'Fecha de emisión',
        TipoFecha.vencimiento => 'Fecha de vencimiento',
        _ => 'Selecciona la fecha',
      };

  /// Quick chips for the kind of question. Only valid dates are offered.
  List<ChipFecha> get chips {
    final base = fechaReferencia ?? hoy;
    final candidatos = switch (tipo) {
      TipoFecha.pasada => [
          ChipFecha('Hoy', hoy),
          ChipFecha('Ayer', _sumarDias(hoy, -1)),
          ChipFecha('Anteayer', _sumarDias(hoy, -2)),
        ],
      TipoFecha.futura || TipoFecha.desembolso => [
          ChipFecha('Hoy', hoy),
          ChipFecha('Mañana', _sumarDias(hoy, 1)),
          ChipFecha('Próximo lunes', _proximoLunes(hoy)),
        ],
      TipoFecha.primerPago => [
          ChipFecha('+15 días', _sumarDias(base, 15)),
          ChipFecha('+1 mes', _sumarMeses(base, 1)),
          ChipFecha('+2 meses', _sumarMeses(base, 2)),
        ],
      _ => const <ChipFecha>[],
    };
    return candidatos.where((c) => esValida(c.fecha)).toList();
  }

  /// Badge next to the title.
  TextoFecha badge(DateTime f) {
    final d = soloFecha(f);
    final motivo = motivoInvalida(d);
    if (motivo != null) {
      return TextoFecha(
        motivo == MotivoFechaInvalida.diaNoDisponible
            ? 'No disponible'
            : 'Fuera de rango',
        TonoFecha.error,
      );
    }
    switch (tipo) {
      case TipoFecha.nacimiento:
        return TextoFecha(_plural(edad(d, hoy).anios, 'año', 'años'),
            TonoFecha.ok);
      case TipoFecha.vencimiento:
        return d.isBefore(hoy)
            ? const TextoFecha('Vencido', TonoFecha.error)
            : const TextoFecha('Vigente', TonoFecha.ok);
      case TipoFecha.primerPago:
        if (fechaReferencia != null) {
          final n = d.difference(fechaReferencia!).inDays;
          return TextoFecha(
            n >= 0
                ? '${_plural(n, 'día', 'días')} después'
                : '${_plural(-n, 'día', 'días')} antes',
            TonoFecha.ok,
          );
        }
        return TextoFecha(distanciaDesdeHoy(d), TonoFecha.ok);
      default:
        return TextoFecha(distanciaDesdeHoy(d), TonoFecha.ok);
    }
  }

  /// Line under the wheels: why the date cannot be used, or the allowed range.
  TextoFecha info(DateTime f) {
    final motivo = motivoInvalida(f);
    if (motivo == MotivoFechaInvalida.diaNoDisponible) {
      return const TextoFecha('Este día no está disponible', TonoFecha.error);
    }
    if (motivo == MotivoFechaInvalida.fueraDeRango) {
      return TextoFecha('Fuera del rango: ${rangoTexto()}', TonoFecha.error);
    }
    return TextoFecha(rangoTexto(), TonoFecha.info);
  }

  /// Allowed range, in words. For birth dates it is shown as ages.
  String rangoTexto() {
    // Ranges such as DateTime(1930)…DateTime(2101) only mean "any date".
    final abiertoAtras = primera.year <= 1950;
    final abiertoAdelante = ultima.year >= 2100;
    if (tipo == TipoFecha.nacimiento && !ultima.isAfter(hoy)) {
      final min = edad(ultima, hoy).anios;
      final max = edad(primera, hoy).anios;
      return primera.year <= 1930
          ? 'Edad mínima: $min años'
          : 'Edad permitida: $min a $max años';
    }
    if (ultima == hoy && primera.isBefore(hoy)) {
      return 'Solo fechas de hoy hacia atrás';
    }
    if (primera == hoy && ultima.isAfter(hoy)) {
      return 'Desde hoy en adelante';
    }
    if (abiertoAtras && abiertoAdelante) return 'Cualquier fecha';
    if (abiertoAdelante) return 'Desde el ${corto(primera)}';
    if (abiertoAtras) return 'Hasta el ${corto(ultima)}';
    return 'Del ${corto(primera)} al ${corto(ultima)}';
  }

  List<FilaResumenFecha> resumen(DateTime f) {
    final d = soloFecha(f);
    final filas = [FilaResumenFecha('Fecha', largoConDia(d))];
    switch (tipo) {
      case TipoFecha.nacimiento:
        final e = edad(d, hoy);
        if (!d.isAfter(hoy)) {
          filas.add(FilaResumenFecha(
            'Edad',
            '${_plural(e.anios, 'año', 'años')}, '
                '${_plural(e.meses, 'mes', 'meses')}',
          ));
        }
      case TipoFecha.primerPago:
        if (fechaReferencia != null) {
          filas.add(FilaResumenFecha('Desembolso', corto(fechaReferencia!)));
        }
      case TipoFecha.vencimiento:
        if (!d.isBefore(hoy)) {
          final e = edad(hoy, d);
          filas.add(FilaResumenFecha(
            'Vence en',
            '${_plural(e.anios, 'año', 'años')}, '
                '${_plural(e.meses, 'mes', 'meses')}',
          ));
        }
      default:
        break;
    }
    return filas;
  }

  /// "Hoy", "Ayer", "Hace 5 días", "En 3 días", "Hace 2 años"…
  String distanciaDesdeHoy(DateTime f) {
    final d = soloFecha(f);
    final n = d.difference(hoy).inDays;
    if (n == 0) return 'Hoy';
    if (n == -1) return 'Ayer';
    if (n == 1) return 'Mañana';
    final abs = n.abs();
    final String cantidad;
    if (abs < 60) {
      cantidad = _plural(abs, 'día', 'días');
    } else {
      final e = n < 0 ? edad(d, hoy) : edad(hoy, d);
      cantidad = e.anios > 0
          ? _plural(e.anios, 'año', 'años')
          : _plural(e.meses, 'mes', 'meses');
    }
    return n < 0 ? 'Hace $cantidad' : 'En $cantidad';
  }

  /// Whole years and months from [desde] to [hasta].
  static ({int anios, int meses}) edad(DateTime desde, DateTime hasta) {
    var total = (hasta.year - desde.year) * 12 + (hasta.month - desde.month);
    if (hasta.day < desde.day) total -= 1;
    if (total < 0) total = 0;
    return (anios: total ~/ 12, meses: total % 12);
  }

  static String corto(DateTime f) =>
      '${f.day} ${mesesCortos[f.month - 1].toLowerCase()} ${f.year}';

  static String largoConDia(DateTime f) {
    final dia = dias[f.weekday - 1];
    return '${dia[0].toUpperCase()}${dia.substring(1)}, '
        '${f.day} de ${meses[f.month - 1]} de ${f.year}';
  }

  static DateTime _sumarDias(DateTime f, int n) =>
      DateTime(f.year, f.month, f.day + n);

  static DateTime _sumarMeses(DateTime f, int n) {
    final ultimoDia = diasDelMes(f.year, f.month + n);
    return DateTime(f.year, f.month + n, f.day > ultimoDia ? ultimoDia : f.day);
  }

  static DateTime _proximoLunes(DateTime f) {
    final faltan = (DateTime.monday - f.weekday + 7) % 7;
    return _sumarDias(f, faltan == 0 ? 7 : faltan);
  }

  static String _plural(int n, String singular, String plural) =>
      '$n ${n == 1 ? singular : plural}';
}
