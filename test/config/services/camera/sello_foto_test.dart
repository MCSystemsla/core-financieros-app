import 'dart:io';

import 'package:core_financiero_app/src/config/services/camera/sello_foto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  group('SelloFoto.calcularPosicion', () {
    test('foto vertical: esquina inferior derecha, alto 2,4 % del ancho', () {
      final pos = SelloFoto.calcularPosicion(
        anchoFoto: 3000,
        altoFoto: 4000,
        anchoEtiqueta: 600,
        altoEtiqueta: 60,
      );
      expect(pos.alto, 72);
      expect(pos.ancho, 720);
      // margen = 45 px
      expect(pos.x, 3000 - 45 - 720);
      expect(pos.y, 4000 - 45 - 72);
    });

    test('recorte muy ancho (cédula): el alto se limita al 9 % de la foto', () {
      final pos = SelloFoto.calcularPosicion(
        anchoFoto: 2800,
        altoFoto: 500,
        anchoEtiqueta: 600,
        altoEtiqueta: 60,
      );
      expect(pos.alto, 45);
      expect(pos.ancho, 450);
      expect(pos.y + pos.alto, lessThanOrEqualTo(500));
    });

    test('foto diminuta: respeta el alto mínimo y cabe en el ancho', () {
      final pos = SelloFoto.calcularPosicion(
        anchoFoto: 100,
        altoFoto: 400,
        anchoEtiqueta: 600,
        altoEtiqueta: 60,
      );
      expect(pos.x, greaterThanOrEqualTo(0));
      expect(pos.x + pos.ancho, lessThanOrEqualTo(100));
      expect(pos.alto, greaterThan(0));
    });
  });

  group('SelloFoto.sellarImagen', () {
    test('solo cambia la esquina inferior derecha', () {
      final foto = img.Image(width: 400, height: 300)
        ..clear(img.ColorRgb8(255, 255, 255));
      final etiqueta = img.Image(width: 200, height: 20, numChannels: 4)
        ..clear(img.ColorRgba8(0, 0, 0, 255));

      SelloFoto.sellarImagen(foto, etiqueta);

      final pos = SelloFoto.calcularPosicion(
        anchoFoto: 400,
        altoFoto: 300,
        anchoEtiqueta: 200,
        altoEtiqueta: 20,
      );
      final dentro =
          foto.getPixel(pos.x + pos.ancho ~/ 2, pos.y + pos.alto ~/ 2);
      expect(dentro.r, 0);
      final esquinaOpuesta = foto.getPixel(5, 5);
      expect(esquinaOpuesta.r, 255);
      final centro = foto.getPixel(200, 150);
      expect(centro.r, 255);
    });

    test('etiqueta semitransparente se mezcla con la foto', () {
      final foto = img.Image(width: 400, height: 300)
        ..clear(img.ColorRgb8(200, 200, 200));
      final etiqueta = img.Image(width: 200, height: 20, numChannels: 4)
        ..clear(img.ColorRgba8(0, 0, 0, 128));

      SelloFoto.sellarImagen(foto, etiqueta);

      final pos = SelloFoto.calcularPosicion(
        anchoFoto: 400,
        altoFoto: 300,
        anchoEtiqueta: 200,
        altoEtiqueta: 20,
      );
      final p = foto.getPixel(pos.x + pos.ancho ~/ 2, pos.y + pos.alto ~/ 2);
      expect(p.r, inInclusiveRange(80, 120));
    });
  });

  group('SelloFoto.aplicar', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    test('sella un JPG en disco y conserva sus medidas', () async {
      final dir = await Directory.systemTemp.createTemp('sello_foto_test');
      addTearDown(() => dir.delete(recursive: true));
      final path = '${dir.path}/foto.jpg';
      final original = img.Image(width: 1200, height: 1600)
        ..clear(img.ColorRgb8(255, 255, 255));
      File(path).writeAsBytesSync(img.encodeJpg(original));

      final ok = await SelloFoto.aplicar(path);

      expect(ok, isTrue);
      final sellada = img.decodeJpg(File(path).readAsBytesSync())!;
      expect(sellada.width, 1200);
      expect(sellada.height, 1600);
      int minimoEn(int x0, int y0, int x1, int y1) {
        var minimo = 255;
        for (var y = y0; y < y1; y++) {
          for (var x = x0; x < x1; x++) {
            final r = sellada.getPixel(x, y).r.toInt();
            if (r < minimo) minimo = r;
          }
        }
        return minimo;
      }

      // La pastilla oscurece la esquina inferior derecha...
      expect(minimoEn(600, 1500, 1200, 1600), lessThan(200));
      // ...y no toca el resto de la foto.
      expect(minimoEn(0, 0, 1200, 1400), greaterThan(245));
    });

    test('archivo inválido: devuelve false y no lo toca', () async {
      final dir = await Directory.systemTemp.createTemp('sello_foto_test');
      addTearDown(() => dir.delete(recursive: true));
      final path = '${dir.path}/roto.jpg';
      File(path).writeAsStringSync('no es una imagen');

      final ok = await SelloFoto.aplicar(path);

      expect(ok, isFalse);
      expect(File(path).readAsStringSync(), 'no es una imagen');
    });
  });
}
