import 'package:core_financiero_app/src/datasource/comite/comite__approved_grupal_schema.dart';
import 'package:flutter_test/flutter_test.dart';

GrupalModificaActa _acta({
  num tasaInteresCorriente = 28.5,
  num tasaInteresMoratorio = 36.75,
  num seguroMemorialMensual = 45.75,
}) {
  return GrupalModificaActa(
    monto: 20000,
    montoSeguro: 150,
    porcentajeComision: 2.5,
    plazo: 12,
    sectorCodigo: 'COM',
    actividadCodigo: 'ROPA',
    fuenteFinanciamientoCodigo: 'PROPIO',
    tasaInteresCorriente: tasaInteresCorriente,
    tasaInteresMoratorio: tasaInteresMoratorio,
    monedaDesembolsoCodigo: 'HNL',
    tipoDesembolsoCodigo: 'EFE',
    promotorId: 7,
    esReestructurado: false,
    comisionFinanciada: false,
    cuotaNivelada: true,
    montoSinComision: 20000,
    periodoGracia: 0,
    esRetencion: false,
    seguroMemorialMensual: seguroMemorialMensual,
    usaConfiguracionCompartida: true,
    tipoCreditoNombre: 'Comercio',
    tipoProgramaCodigo: 'MUJER',
  );
}

void main() {
  group('GrupalModificaActa.toJson', () {
    test('conserva los decimales de las tasas y del seguro memorial', () {
      final json = _acta().toJson();

      expect(json['TasaInteresCorriente'], 28.5);
      expect(json['TasaInteresMoratorio'], 36.75);
      expect(json['SeguroMemorialMensual'], 45.75);
    });

    test('valores enteros siguen saliendo como enteros', () {
      final json = _acta(
        tasaInteresCorriente: 28,
        tasaInteresMoratorio: 36,
        seguroMemorialMensual: 45,
      ).toJson();

      expect(json['TasaInteresCorriente'], 28);
      expect(json['TasaInteresMoratorio'], 36);
      expect(json['SeguroMemorialMensual'], 45);
    });
  });

  group('ComiteGroupMember.toJson', () {
    test('lleva las tasas con decimales dentro de modificaActa', () {
      final member = ComiteGroupMember(
        numeroSolicitud: 20433,
        observacion: '',
        formaPagoCodigo: 'CUOTA',
        tipoSolicitudCodigo: 'NUEVAMENOR',
        productoCodigo: 'GRUPAL',
        modificaActa: _acta(),
        insertaAprobacion: GrupalInsertaAprobacion(
          periodicidadPrinicipalCodigo: 'MEN',
          periodicidadInteresCodigo: 'MEN',
          alVencimiento: false,
          fechaAprobacion: DateTime.utc(2026, 12, 21),
          aprobacionDigital: false,
          esRecalculado: false,
        ),
      );

      final acta = member.toJson()['modificaActa'] as Map<String, dynamic>;

      expect(acta['TasaInteresCorriente'], 28.5);
      expect(acta['TasaInteresMoratorio'], 36.75);
      expect(acta['SeguroMemorialMensual'], 45.75);
    });
  });
}
