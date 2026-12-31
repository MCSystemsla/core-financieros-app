import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/datasource/flavor/flavor.dart';
import 'package:core_financiero_app/src/presentation/bloc/flavor/flavor_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/campo_monto_widget.dart';
import 'package:core_financiero_app/src/presentation/widgets/solicitudes/ni/rediseno/campo_texto_solicitud_ni.dart';
import 'package:core_financiero_app/src/presentation/widgets/supervisiones/ni/supervision_ni_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

void main() {
  setUpAll(() => global = GetIt.asNewInstance());
  tearDown(() => global.reset());

  Future<void> montar(
    WidgetTester tester, {
    String plazo = '12',
    ValueChanged<bool>? onSiguiente,
  }) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    global.registerSingleton<FlavorCubit>(
      FlavorCubit()..setFlavor(Flavor.nicaragua),
    );
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: PasoSupervisionNi(
          onSiguiente: onSiguiente ?? (_) {},
          children: [
            CampoMontoWidget(
              title: 'Monto',
              initialValue: '1,000.00',
              decimales: true,
              onChange: (_) {},
            ),
            CampoTextoSolicitudNi(
              title: 'Plazo en meses',
              initialValue: plazo,
              validator: (v) => '${v ?? ''}'.isEmpty ? 'Falta el plazo' : null,
              onChange: (_) {},
            ),
            const SizedBox(height: 3000),
          ],
        ),
      ),
    ));
  }

  Future<void> desplazar(WidgetTester tester, double dy) async {
    tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .jumpTo(dy);
    await tester.pumpAndSettle();
  }

  testWidgets('keeps the edited monto and plazo after scrolling away',
      (tester) async {
    await montar(tester);
    await tester.tap(find.byType(TextFormField).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('+500'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Usar monto'));
    await tester.tap(find.text('Usar monto'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, '24');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    expect(find.text('1,500.00'), findsOneWidget);

    await desplazar(tester, 2500);
    await desplazar(tester, 0);

    expect(find.text('1,500.00'), findsOneWidget);
    expect(find.text('24'), findsOneWidget);
  });

  testWidgets('validates the fields that are off screen', (tester) async {
    final resultados = <bool>[];
    await montar(tester, plazo: '', onSiguiente: resultados.add);
    await desplazar(tester, 2500);
    await tester.tap(find.text('Siguiente'));
    await tester.pumpAndSettle();
    expect(resultados, [false]);
  });
}
