import 'package:core_financiero_app/src/datasource/prospecciones/ni/crear_prospecto_request.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CrearProspectoRequest.toJson', () {
    test('con todos los campos manda las 11 llaves con trim', () {
      const request = CrearProspectoRequest(
        nombre: '  Juan Pérez López ',
        cedula: '0010101900001a',
        celular: ' 88887777',
        telefono: '22223333 ',
        direccion: ' De la iglesia 2c al sur ',
        barrio: 'Centro',
        municipioCodigo: '361',
        sucursal: 'MC_ES',
        estadoCodigo: 'REG',
        origen: 'PROSPECCION',
        observacion: ' Interesado en crédito para negocio ',
      );

      expect(request.toJson(), {
        'Nombre': 'Juan Pérez López',
        'Cedula': '0010101900001A',
        'Celular': '88887777',
        'MunicipioCodigo': '361',
        'Sucursal': 'MC_ES',
        'EstadoCodigo': 'REG',
        'Origen': 'PROSPECCION',
        'Telefono': '22223333',
        'Direccion': 'De la iglesia 2c al sur',
        'Barrio': 'Centro',
        'Observacion': 'Interesado en crédito para negocio',
      });
    });

    test('omite los opcionales vacíos o con solo espacios', () {
      const request = CrearProspectoRequest(
        nombre: 'Juan',
        cedula: '0010101900001A',
        celular: '88887777',
        telefono: '   ',
        municipioCodigo: '361',
        sucursal: 'MC_ES',
        estadoCodigo: 'REG',
        origen: 'PROSPECCION',
      );

      final json = request.toJson();

      expect(json.keys, [
        'Nombre',
        'Cedula',
        'Celular',
        'MunicipioCodigo',
        'Sucursal',
        'EstadoCodigo',
        'Origen',
      ]);
      expect(json.containsKey('Telefono'), isFalse);
      expect(json.containsKey('Direccion'), isFalse);
      expect(json.containsKey('Barrio'), isFalse);
      expect(json.containsKey('Observacion'), isFalse);
    });

    test('no manda database ni código de departamento', () {
      const request = CrearProspectoRequest(
        nombre: 'Juan',
        cedula: '0010101900001A',
        celular: '88887777',
        municipioCodigo: '361',
        sucursal: 'MC_ES',
        estadoCodigo: 'REG',
        origen: 'PROSPECCION',
      );

      final json = request.toJson();

      expect(json.containsKey('database'), isFalse);
      expect(json.containsKey('DepartamentoCodigo'), isFalse);
    });
  });
}
