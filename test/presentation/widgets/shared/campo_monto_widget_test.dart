import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/datasource/flavor/flavor.dart';
import 'package:core_financiero_app/src/presentation/bloc/flavor/flavor_cubit.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/campo_monto_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

void main() {
  setUpAll(() => global = GetIt.asNewInstance());
  tearDown(() => global.reset());

  Future<List<String>> montar(
    WidgetTester tester, {
    Flavor flavor = Flavor.honduras,
    bool decimales = false,
    LimitesMonto Function()? limites,
  }) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    global.registerSingleton<FlavorCubit>(FlavorCubit()..setFlavor(flavor));
    final cambios = <String>[];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: CampoMontoWidget(
          title: 'Monto',
          decimales: decimales,
          limites: limites,
          monedaCodigo: () => 'CORDOBA',
          onChange: cambios.add,
        ),
      ),
    ));
    await tester.tap(find.byType(TextFormField));
    await tester.pumpAndSettle();
    return cambios;
  }

  Future<void> tocar(WidgetTester tester, String texto) async {
    final boton = find.text(texto);
    await tester.ensureVisible(boton);
    await tester.tap(boton);
    await tester.pumpAndSettle();
  }

  for (final flavor in [Flavor.honduras, Flavor.nicaragua]) {
    testWidgets('writes the amount in the field (${flavor.name})',
        (tester) async {
      final cambios = await montar(tester, flavor: flavor);
      expect(find.text('.'), findsNothing);
      await tocar(tester, '5');
      await tocar(tester, '000');
      await tocar(tester, 'Usar monto');
      expect(cambios, ['5,000']);
      expect(find.text('5,000'), findsOneWidget);
    });
  }

  testWidgets('decimal field shows the point key', (tester) async {
    final cambios = await montar(tester, decimales: true);
    expect(find.text('000'), findsNothing);
    await tocar(tester, '7');
    await tocar(tester, '.');
    await tocar(tester, '5');
    await tocar(tester, 'Usar monto');
    expect(cambios, ['7.50']);
  });

  testWidgets('cancel leaves the field as it was', (tester) async {
    final cambios = await montar(tester);
    await tocar(tester, '5');
    await tocar(tester, 'Cancelar');
    expect(cambios, isEmpty);
  });

  testWidgets('cannot apply an amount above the product limit', (tester) async {
    final cambios = await montar(
      tester,
      limites: () => (minimo: 100, maximo: 1000),
    );
    await tocar(tester, '+5,000');
    expect(find.text('El máximo del producto es L 1,000'), findsOneWidget);
    await tocar(tester, 'Usar monto');
    expect(cambios, isEmpty);
    expect(find.text('Cancelar'), findsOneWidget);
  });
}
