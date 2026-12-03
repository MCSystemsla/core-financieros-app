import 'package:core_financiero_app/src/config/helpers/rueda_fecha/rueda_fecha_logica.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

export 'package:core_financiero_app/src/config/helpers/rueda_fecha/rueda_fecha_logica.dart'
    show TipoFecha;

/// Redesign 2026 date picker: a bottom sheet with day / month / year wheels.
///
/// Drop-in replacement for `showDatePicker`: same `context`, `initialDate`,
/// `firstDate`, `lastDate` and `selectableDayPredicate`, and it returns the
/// chosen date (no time) or `null` when cancelled. The range and the predicate
/// are the only rules that block a date, so the caller's business logic stays
/// where it is. `locale` and `keyboardType` are accepted so existing calls keep
/// compiling, and ignored.
///
/// [tipo] only changes texts and quick chips (see `RuedaFechaLogica`); when it
/// is null it is guessed from the range. [titulo] overrides the title.
/// [fechaReferencia] is the disbursement date for [TipoFecha.primerPago].
Future<DateTime?> showRuedaFechaSheet({
  required BuildContext context,
  DateTime? initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  SelectableDayPredicate? selectableDayPredicate,
  TipoFecha? tipo,
  String? titulo,
  DateTime? fechaReferencia,
  Locale? locale,
  TextInputType? keyboardType,
}) {
  final logica = RuedaFechaLogica(
    firstDate: firstDate,
    lastDate: lastDate,
    now: DateTime.now(),
    tipo: tipo,
    diaSeleccionable: selectableDayPredicate,
    fechaReferencia: fechaReferencia,
  );
  return showModalBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: RedesignColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => RuedaFechaSheet(
      logica: logica,
      inicial: logica.fechaInicial(initialDate),
      titulo: titulo ?? logica.titulo,
    ),
  );
}

class RuedaFechaSheet extends StatefulWidget {
  final RuedaFechaLogica logica;
  final DateTime inicial;
  final String titulo;

  const RuedaFechaSheet({
    super.key,
    required this.logica,
    required this.inicial,
    required this.titulo,
  });

  @override
  State<RuedaFechaSheet> createState() => _RuedaFechaSheetState();
}

class _RuedaFechaSheetState extends State<RuedaFechaSheet> {
  static const _alturaFila = 44.0;
  static const _filasVisibles = 5;

  late int _anio = widget.inicial.year;
  late int _mes = widget.inicial.month;
  late int _dia = widget.inicial.day;

  late final _anioController = FixedExtentScrollController(
    initialItem: _anio - widget.logica.primera.year,
  );
  late final _mesController = FixedExtentScrollController(
    initialItem: _mes - 1,
  );
  late final _diaController = FixedExtentScrollController(
    initialItem: _dia - 1,
  );

  RuedaFechaLogica get _logica => widget.logica;
  DateTime get _fecha => DateTime(_anio, _mes, _dia);
  int get _diasDelMes => RuedaFechaLogica.diasDelMes(_anio, _mes);

  @override
  void dispose() {
    _anioController.dispose();
    _mesController.dispose();
    _diaController.dispose();
    super.dispose();
  }

  void _ajustarDia() {
    final max = _diasDelMes;
    if (_dia <= max) return;
    _dia = max;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_diaController.hasClients) return;
      _diaController.jumpToItem(_dia - 1);
    });
  }

  void _irA(DateTime f) {
    setState(() {
      _anio = f.year;
      _mes = f.month;
      _dia = f.day;
    });
    const duracion = Duration(milliseconds: 280);
    const curva = Curves.easeOutCubic;
    _anioController.animateToItem(_anio - _logica.primera.year,
        duration: duracion, curve: curva);
    _mesController.animateToItem(_mes - 1, duration: duracion, curve: curva);
    _diaController.animateToItem(_dia - 1, duration: duracion, curve: curva);
  }

  @override
  Widget build(BuildContext context) {
    final fecha = _fecha;
    final valida = _logica.esValida(fecha);
    final badge = _logica.badge(fecha);
    final info = _logica.info(fecha);
    final chips = _logica.chips;
    final resumen = _logica.resumen(fecha);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: RedesignColors.border,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  widget.titulo,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: RedesignColors.ink,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              _Pastilla(texto: badge.texto, tono: badge.tono),
            ],
          ),
          if (chips.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final chip in chips)
                  _ChipFecha(
                    label: chip.label,
                    activo: RuedaFechaLogica.soloFecha(chip.fecha) == fecha,
                    onTap: () => _irA(chip.fecha),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          _ruedas(valida),
          const SizedBox(height: 14),
          _LineaInfo(texto: info.texto, tono: info.tono),
          const SizedBox(height: 14),
          _Resumen(filas: resumen),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: RedesignColors.ink,
                      side: const BorderSide(color: RedesignColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: const Text('Cancelar'),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 52,
                  child: FilledButton(
                    onPressed:
                        valida ? () => Navigator.of(context).pop(fecha) : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: RedesignColors.green,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: RedesignColors.border,
                      disabledForegroundColor: RedesignColors.inkMuted,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: const Text('Usar fecha'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _ruedas(bool valida) {
    final anios = _logica.ultima.year - _logica.primera.year + 1;
    return Column(
      children: [
        const Row(
          children: [
            Expanded(child: _TituloColumna('Día')),
            SizedBox(width: 8),
            Expanded(child: _TituloColumna('Mes')),
            SizedBox(width: 8),
            Expanded(child: _TituloColumna('Año')),
          ],
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: _alturaFila * _filasVisibles,
          child: Stack(
            children: [
              Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: _alturaFila,
                  decoration: BoxDecoration(
                    color: valida
                        ? RedesignColors.greenTint
                        : RedesignColors.redTint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: _Rueda(
                      controller: _diaController,
                      cantidad: _diasDelMes,
                      seleccionado: _dia - 1,
                      texto: (i) => '${i + 1}'.padLeft(2, '0'),
                      disponible: (i) =>
                          _logica.diaDisponible(_anio, _mes, i + 1),
                      onCambio: (i) => setState(() => _dia = i + 1),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _Rueda(
                      controller: _mesController,
                      cantidad: 12,
                      seleccionado: _mes - 1,
                      texto: (i) => RuedaFechaLogica.mesesCortos[i],
                      disponible: (i) => _logica.mesDisponible(_anio, i + 1),
                      onCambio: (i) => setState(() {
                        _mes = i + 1;
                        _ajustarDia();
                      }),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _Rueda(
                      controller: _anioController,
                      cantidad: anios,
                      seleccionado: _anio - _logica.primera.year,
                      texto: (i) => '${_logica.primera.year + i}',
                      disponible: (_) => true,
                      onCambio: (i) => setState(() {
                        _anio = _logica.primera.year + i;
                        _ajustarDia();
                      }),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Rueda extends StatelessWidget {
  final FixedExtentScrollController controller;
  final int cantidad;
  final int seleccionado;
  final String Function(int) texto;
  final bool Function(int) disponible;
  final ValueChanged<int> onCambio;

  const _Rueda({
    required this.controller,
    required this.cantidad,
    required this.seleccionado,
    required this.texto,
    required this.disponible,
    required this.onCambio,
  });

  @override
  Widget build(BuildContext context) {
    return ListWheelScrollView.useDelegate(
      controller: controller,
      itemExtent: _RuedaFechaSheetState._alturaFila,
      physics: const FixedExtentScrollPhysics(),
      diameterRatio: 1.8,
      perspective: 0.003,
      overAndUnderCenterOpacity: 0.6,
      onSelectedItemChanged: (i) {
        HapticFeedback.selectionClick();
        onCambio(i);
      },
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: cantidad,
        builder: (context, i) {
          final activo = i == seleccionado;
          final ok = disponible(i);
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => controller.animateToItem(
              i,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
            ),
            child: Center(
              child: Text(
                texto(i),
                style: TextStyle(
                  fontSize: activo ? 20 : 16,
                  fontWeight: activo ? FontWeight.w700 : FontWeight.w500,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: !ok
                      ? (activo ? RedesignColors.red : RedesignColors.chevron)
                      : (activo ? RedesignColors.green : RedesignColors.ink),
                  decoration: ok ? null : TextDecoration.lineThrough,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TituloColumna extends StatelessWidget {
  final String texto;
  const _TituloColumna(this.texto);

  @override
  Widget build(BuildContext context) {
    return Text(
      texto.toUpperCase(),
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
        color: RedesignColors.inkMuted,
      ),
    );
  }
}

class _ChipFecha extends StatelessWidget {
  final String label;
  final bool activo;
  final VoidCallback onTap;

  const _ChipFecha({
    required this.label,
    required this.activo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: activo ? RedesignColors.greenTint : RedesignColors.surface,
      shape: StadiumBorder(
        side: BorderSide(
          color: activo ? RedesignColors.green : RedesignColors.border,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: activo ? RedesignColors.green : RedesignColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}

({Color fondo, Color texto}) _colores(TonoFecha tono) => switch (tono) {
      TonoFecha.ok => (
          fondo: RedesignColors.greenTint,
          texto: RedesignColors.green
        ),
      TonoFecha.error => (
          fondo: RedesignColors.redTint,
          texto: RedesignColors.red
        ),
      TonoFecha.info => (
          fondo: RedesignColors.background,
          texto: RedesignColors.inkMuted
        ),
    };

class _Pastilla extends StatelessWidget {
  final String texto;
  final TonoFecha tono;
  const _Pastilla({required this.texto, required this.tono});

  @override
  Widget build(BuildContext context) {
    final c = _colores(tono);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: c.fondo,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        texto,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: c.texto,
        ),
      ),
    );
  }
}

class _LineaInfo extends StatelessWidget {
  final String texto;
  final TonoFecha tono;
  const _LineaInfo({required this.texto, required this.tono});

  @override
  Widget build(BuildContext context) {
    final c = _colores(tono);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: c.fondo,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            tono == TonoFecha.error
                ? Icons.error_outline_rounded
                : Icons.info_outline_rounded,
            size: 18,
            color: c.texto,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              texto,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: c.texto,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Resumen extends StatelessWidget {
  final List<FilaResumenFecha> filas;
  const _Resumen({required this.filas});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: RedesignColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          for (var i = 0; i < filas.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                border: i == filas.length - 1
                    ? null
                    : const Border(
                        bottom: BorderSide(color: RedesignColors.tagBackground),
                      ),
              ),
              child: Row(
                children: [
                  Text(
                    filas[i].label,
                    style: const TextStyle(
                      fontSize: 13,
                      color: RedesignColors.inkMuted,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      filas[i].valor,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: RedesignColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
