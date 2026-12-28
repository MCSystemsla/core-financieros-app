import 'dart:async';

import 'package:core_financiero_app/src/config/local_storage/local_storage.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

/// Muestra [PrimerIngresoDialog] si nadie ha iniciado sesión en este teléfono
/// (no hay `currentUserName` en [LocalStorage]). Solo una vez por proceso de
/// la app, para que rotar la pantalla o volver al login no lo repita.
Future<void> mostrarPrimerIngresoDialogSiAplica(BuildContext context) async {
  if (PrimerIngresoDialog._mostrado) return;
  if (LocalStorage().currentUserName.isNotEmpty) return;
  PrimerIngresoDialog._mostrado = true;
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const PrimerIngresoDialog(),
  );
}

/// Recuerda al asesor que inicie sesión con conexión antes de salir a campo,
/// para dejar listos su usuario y los catálogos y poder usar el modo offline.
/// "Entendido" se habilita tras unos segundos para que el aviso se lea.
class PrimerIngresoDialog extends StatefulWidget {
  const PrimerIngresoDialog({super.key});

  static bool _mostrado = false;

  /// Segundos antes de poder cerrar el aviso.
  static const segundosEspera = 4;

  @override
  State<PrimerIngresoDialog> createState() => _PrimerIngresoDialogState();
}

class _PrimerIngresoDialogState extends State<PrimerIngresoDialog> {
  int _restantes = PrimerIngresoDialog.segundosEspera;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() => _restantes--);
      if (_restantes <= 0) timer.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final puedeCerrar = _restantes <= 0;
    return PopScope(
      canPop: puedeCerrar,
      child: Dialog(
        backgroundColor: RedesignColors.surface,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(
                      color: RedesignColors.amberTint,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.landscape_outlined,
                      size: 32,
                      color: RedesignColors.amber,
                    ),
                  ),
                ),
                const Gap(16),
                const Text(
                  'Antes de salir a campo',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.2,
                    color: RedesignColors.ink,
                  ),
                ),
                const Gap(8),
                const Text(
                  'En zonas rurales casi nunca hay señal. Para poder trabajar '
                  'sin internet, primero tienes que iniciar sesión aquí, con '
                  'conexión.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    height: 20 / 14,
                    color: RedesignColors.inkMuted,
                  ),
                ),
                const Gap(18),
                const _Paso(
                  numero: 1,
                  texto: 'Inicia sesión ahora, mientras tienes internet.',
                ),
                const Gap(10),
                const _Paso(
                  numero: 2,
                  texto: 'Deja que se descarguen tus catálogos.',
                ),
                const Gap(10),
                const _Paso(
                  numero: 3,
                  texto: 'En campo, entra con el modo offline.',
                ),
                const Gap(22),
                SizedBox(
                  height: 48,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: RedesignColors.green,
                      disabledBackgroundColor: RedesignColors.tagBackground,
                      disabledForegroundColor: RedesignColors.inkSubtle,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed:
                        puedeCerrar ? () => Navigator.of(context).pop() : null,
                    child: Text(
                      puedeCerrar ? 'Entendido' : 'Entendido ($_restantes)',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Paso extends StatelessWidget {
  const _Paso({required this.numero, required this.texto});

  final int numero;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: RedesignColors.greenTint,
            shape: BoxShape.circle,
          ),
          child: Text(
            '$numero',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: RedesignColors.green,
            ),
          ),
        ),
        const Gap(12),
        Expanded(
          child: Text(
            texto,
            style: const TextStyle(
              fontSize: 14,
              height: 19 / 14,
              color: RedesignColors.ink,
            ),
          ),
        ),
      ],
    );
  }
}
