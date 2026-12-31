import 'package:core_financiero_app/global_locator.dart';
import 'package:core_financiero_app/src/api/api_repository.dart';
import 'package:core_financiero_app/src/api/endpoint.dart';
import 'package:core_financiero_app/src/config/local_storage/local_storage.dart';
import 'package:core_financiero_app/src/datasource/flavor/flavor.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/catalogo/catalogo_local_db.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/ni/local_db/solicitudes_db_service.dart';
import 'package:core_financiero_app/src/datasource/supervisiones/ni/supervision_data_ni.dart';
import 'package:core_financiero_app/src/presentation/bloc/flavor/flavor_cubit.dart';
import 'package:core_financiero_app/src/presentation/screens/cartera/supervisiones/ni/supervision_credito_ni_screen.dart';
import 'package:core_financiero_app/src/presentation/bloc/internet_connection/internet_connection_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ApiFalsa implements APIRepository {
  final llamadas = <Endpoint>[];

  @override
  Future<Map<String, dynamic>> request({
    required Endpoint endpoint,
    bool needToValidateToken = true,
  }) async {
    llamadas.add(endpoint);
    return {'statusCode': 201, 'ok': true, 'message': 'creada'};
  }
}

/// Catálogo con el producto de la solicitud.
class _DbFalsa implements ObjectBoxService {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      switch (invocation.memberName) {
        #getCatalogoProductos => [
            CatalogoLocalDb(
              valor: 'P01',
              nombre: 'COMERCIO',
              type: 'PRODUCTO',
              interes: 3,
            ),
          ],
        _ => super.noSuchMethod(invocation),
      };
}

void main() {
  testWidgets('crédito envía el monto y el plazo modificados', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'database': 'MC_TG'});
    await LocalStorage.configurePrefs();
    global = GetIt.asNewInstance();
    addTearDown(() => global.reset());
    final api = _ApiFalsa();
    global
      ..registerSingleton<APIRepository>(api)
      ..registerSingleton<ObjectBoxService>(_DbFalsa())
      ..registerSingleton<FlavorCubit>(
        FlavorCubit()..setFlavor(Flavor.nicaragua),
      );

    await tester.pumpWidget(BlocProvider(
      create: (_) => InternetConnectionCubit(),
      child: MaterialApp(
        home: SupervisionCreditoNiScreen(
          data: SupervisionDataNi.fromJson(const {
            'NumeroSolicitud': '21237',
            'NombreCliente': 'ANA LOPEZ',
            'Monto': 500,
            'PlazoSolicitud': 6,
            'Producto': 'P01',
          }),
          nombreCoordinador: 'LUIS',
          numeroSolicitud: 21237,
          tipoSolicitud: 'NUEVAMENOR',
        ),
      ),
    ));
    await tester.pumpAndSettle();
    Future<void> tocar(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    Future<void> siguiente() async {
      await tester.tap(find.text('Siguiente').hitTestable());
      await tester.pumpAndSettle();
    }

    await siguiente();
    await tocar(find.text('Buenas'));
    await tocar(find.text('Bueno'));
    await siguiente();
    final preguntas = find.text('Sí').evaluate().length;
    for (var i = 0; i < preguntas; i++) {
      await tocar(find.text('Sí').at(i));
    }
    await siguiente();

    Finder campo(String valor) => find.widgetWithText(TextFormField, valor);

    await tester.enterText(find.byType(TextFormField).first, 'COMPRA');
    await tocar(campo('500.00'));
    await tocar(find.text('Limpiar'));
    for (final d in ['1', '2', '0', '0']) {
      await tocar(find.widgetWithText(TextButton, d));
    }
    await tocar(find.text('Usar monto'));
    await tester.enterText(campo('6'), '13');
    await tester.tap(find.text('Enviar supervisión'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    final body = api.llamadas.single.body;
    expect(body['Monto'], 1200);
    expect(body['Plazo'], 13);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
