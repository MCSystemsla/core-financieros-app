import 'package:core_financiero_app/src/config/helpers/supervisiones/supervision_ni_formulario.dart';
import 'package:core_financiero_app/src/datasource/supervisiones/ni/supervision_estado_ni.dart';
import 'package:core_financiero_app/src/config/local_storage/local_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

SupervisionEstadoNi _estado({
  bool tieneAnalisis = true,
  Set<TipoSupervisionNi> existen = const {},
}) =>
    SupervisionEstadoNi(
      esCallCenter: false,
      tieneAnalisis: tieneAnalisis,
      niveles: [
        for (final t in TipoSupervisionNi.values)
          NivelSupervisionNi(
            tipo: t,
            nivel: t.index + 1,
            requerida: true,
            existe: existen.contains(t),
          ),
      ],
    );

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({'database': 'MC_TG'});
    await LocalStorage.configurePrefs();
  });

  group('disponibilidadSupervisionNi', () {
    test('ya registrada gana sobre todo lo demás', () {
      final estado = _estado(
        tieneAnalisis: false,
        existen: {TipoSupervisionNi.credito},
      );
      expect(
        disponibilidadSupervisionNi(estado, TipoSupervisionNi.credito),
        DisponibilidadSupervisionNi.yaRegistrada,
      );
    });

    test('sin análisis solo crédito queda disponible', () {
      final estado = _estado(tieneAnalisis: false);
      expect(
        disponibilidadSupervisionNi(estado, TipoSupervisionNi.credito),
        DisponibilidadSupervisionNi.disponible,
      );
      for (final t in [
        TipoSupervisionNi.coordinador,
        TipoSupervisionNi.regional,
        TipoSupervisionNi.riesgo,
      ]) {
        expect(
          disponibilidadSupervisionNi(estado, t),
          DisponibilidadSupervisionNi.requiereAnalisis,
        );
      }
    });

    test('con análisis y sin supervisiones, todas disponibles', () {
      final estado = _estado();
      for (final t in TipoSupervisionNi.values) {
        expect(
          disponibilidadSupervisionNi(estado, t),
          DisponibilidadSupervisionNi.disponible,
        );
      }
    });
  });

  group('productoDeSolicitudNi', () {
    const catalogo = [('P01', 'MICRO CREDITO'), ('P02', 'AGRO')];

    String? buscar(String? p) => productoDeSolicitudNi(
          p,
          catalogo,
          valor: (e) => e.$1,
          nombre: (e) => e.$2,
        )?.$1;

    test('busca por código y luego por nombre, sin mayúsculas', () {
      expect(buscar('p02'), 'P02');
      expect(buscar(' micro credito '), 'P01');
      expect(buscar('OTRO'), isNull);
      expect(buscar(null), isNull);
    });
  });

  group('BorradorCoordinadorNi.toRequest', () {
    BorradorCoordinadorNi completo() => BorradorCoordinadorNi()
      ..buroCredito = CalificacionNi.regular
      ..referenciaComunidad1 = CalificacionNi.bueno
      ..referenciaComunidad2 = CalificacionNi.malo
      ..vivienda = ViviendaNi.familiar
      ..conocimientoNegocio = CalificacionNi.bueno
      ..nivelVentasAcorde = SiNoNaNi.na
      ..costoVentaAdecuado = SiNoNaNi.si
      ..realidadCliente = SiNoNaNi.no
      ..razonCuota = SiNoNaNi.si
      ..razonCuotaMonto = 0
      ..razonEndeudamiento = SiNoNaNi.na
      ..garantiaRevisada = SiNoNaNi.si
      ..fiadorRevisado = SiNoNaNi.no
      ..nombreRefComunidad1 = 'ANA'
      ..monto = 1200.5
      ..plazo = 10
      ..productoCodigo = 'P01'
      ..frecuenciaCodigo = 'MEN';

    test('mapea cada opción a su bandera del body', () {
      final body = completo()
          .toRequest(numeroSolicitud: 7, tipoSolicitud: 'ASAL')
          .toJson();

      expect(body['BuroCreditoRegular'], isTrue);
      expect(body['BuroCreditoBueno'], isFalse);
      expect(body['ReferenciaComunidadBuena'], isTrue);
      expect(body['ReferenciaComunidadMala2'], isTrue);
      expect(body['TipoViviendaFamiliar'], isTrue);
      expect(body['ConocimientoNegocioAlto'], isTrue);
      expect(body['NivelVentasAcordeNA'], isTrue);
      expect(body['CostoVentaAdecuadoSI'], isTrue);
      expect(body['RealidadClienteNO'], isTrue);
      expect(body['RazonCuotaMonto'], 0);
      expect(body['FiadorRevisadoNO'], isTrue);
      expect(body['NombreRefComunidad1'], 'ANA');
      expect(body.containsKey('DireccionRefComunidad1'), isFalse);
      expect(body['Monto'], 1200.5);
      expect(body['TipoSolicitud'], 'ASAL');
    });

    test('sin razón cuota digitada no arma el body', () {
      final b = completo()..razonCuotaMonto = null;
      expect(
        () => b.toRequest(numeroSolicitud: 7, tipoSolicitud: 'ASAL'),
        throwsStateError,
      );
    });

    test('tieneDatos ignora los valores precargados de la propuesta', () {
      final b = BorradorCoordinadorNi()
        ..monto = 100
        ..plazo = 3
        ..tiempoNegocio = '2 años';
      expect(b.tieneDatos, isFalse);
      b.garantiaRevisada = SiNoNaNi.si;
      expect(b.tieneDatos, isTrue);
    });
  });

  test('BorradorCreditoNi arma el body y exige la observación', () {
    final b = BorradorCreditoNi()
      ..referenciaComunidad = CalificacionNi.malo
      ..buroCredito = CalificacionNi.bueno
      ..razonCuota = true
      ..documentos = false
      ..monto = 900
      ..plazo = 6
      ..tasa = 3.5
      ..productoCodigo = 'P02';

    expect(
      () => b.toRequest(numeroSolicitud: 1, tipoSolicitud: 'NUEVAMENOR'),
      throwsStateError,
    );

    b.planInversionObservacion = 'Compra de mercadería';
    final body =
        b.toRequest(numeroSolicitud: 1, tipoSolicitud: 'NUEVAMENOR').toJson();
    expect(body['ReferenciaComunidadMala'], isTrue);
    expect(body['ReferenciaComunidadBuena'], isFalse);
    expect(body['BuroCreditoBueno'], isTrue);
    expect(body['RazonCuota'], isTrue);
    expect(body['Tasa'], 3.5);
  });

  test('BorradorRiesgoNi exige conclusiones y observaciones', () {
    final b = BorradorRiesgoNi()
      ..pic = true
      ..conclusiones = 'ok';
    expect(
      () => b.toRequest(numeroSolicitud: 1, tipoSolicitud: 'REPRESTAMO'),
      throwsStateError,
    );
    b.observaciones = 'sin observaciones';
    final body =
        b.toRequest(numeroSolicitud: 1, tipoSolicitud: 'REPRESTAMO').toJson();
    expect(body['PIC'], isTrue);
    expect(body['CentralesRiesgo'], isFalse);
  });
}
