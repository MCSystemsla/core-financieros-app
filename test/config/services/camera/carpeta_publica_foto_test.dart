import 'package:core_financiero_app/src/config/services/camera/carpeta_publica_foto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const raiz = RutaCarpetaPublica.raiz;

  group('RutaCarpetaPublica.directorio', () {
    test('Kiva usa una subcarpeta por número', () {
      expect(
        RutaCarpetaPublica.directorio(CarpetaPublicaFoto.kiva, numero: '123'),
        '$raiz/Kiva/123',
      );
    });

    test('Kiva sin número no usa el texto por defecto antiguo', () {
      expect(
        RutaCarpetaPublica.directorio(CarpetaPublicaFoto.kiva),
        '$raiz/Kiva/sin-numero',
      );
    });

    test('Solicitudes y Analisis son planas', () {
      expect(
        RutaCarpetaPublica.directorio(
          CarpetaPublicaFoto.solicitudes,
          numero: '0',
        ),
        '$raiz/Solicitudes',
      );
      expect(
        RutaCarpetaPublica.directorio(
          CarpetaPublicaFoto.analisis,
          numero: '55',
        ),
        '$raiz/Analisis',
      );
    });
  });

  group('RutaCarpetaPublica.nombreArchivo', () {
    test('Analisis lleva el número en el nombre', () {
      expect(
        RutaCarpetaPublica.nombreArchivo(
          CarpetaPublicaFoto.analisis,
          numero: '55',
          marcaTiempo: 1000,
        ),
        '55_1000.jpg',
      );
    });

    test('Analisis con número negativo usa sin-numero', () {
      expect(
        RutaCarpetaPublica.nombreArchivo(
          CarpetaPublicaFoto.analisis,
          numero: '-5',
          marcaTiempo: 1000,
        ),
        'sin-numero-5_1000.jpg',
      );
    });

    test('Kiva y Solicitudes solo usan la marca de tiempo', () {
      expect(
        RutaCarpetaPublica.nombreArchivo(
          CarpetaPublicaFoto.kiva,
          numero: '55',
          marcaTiempo: 1000,
        ),
        '1000.jpg',
      );
      expect(
        RutaCarpetaPublica.nombreArchivo(
          CarpetaPublicaFoto.solicitudes,
          marcaTiempo: 1000,
        ),
        '1000.jpg',
      );
    });
  });
}
