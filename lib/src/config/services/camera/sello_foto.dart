import 'dart:developer';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:image/image.dart' as img;

/// Sello discreto "Creado desde aplicación móvil" grabado en la esquina
/// inferior derecha de una foto tomada en la app.
///
/// La etiqueta (pastilla oscura semitransparente + texto blanco) se dibuja una
/// vez con Flutter, porque las fuentes de mapa de bits de `image` no traen
/// letras con tilde. Luego la foto se decodifica, se sella y se vuelve a
/// codificar en un isolate. Las medidas son relativas a la foto, así que el
/// sello se ve igual con cualquier cámara.
class SelloFoto {
  SelloFoto._();

  static const texto = 'Creado desde aplicación móvil MCSytems';

  /// Alto de la pastilla, como fracción del ancho de la foto.
  static const proporcionAlto = 0.024;

  /// Separación de los bordes derecho e inferior, como fracción del ancho.
  static const proporcionMargen = 0.015;

  /// La pastilla nunca ocupa más que esta fracción del alto de la foto
  /// (recortes muy anchos, como el de la cédula).
  static const maximoAltoRelativo = 0.09;

  /// Alto mínimo de la pastilla, en píxeles, para que el texto se lea.
  static const altoMinimo = 14;

  static Uint8List? _etiquetaPng;

  /// Sella el JPG de [path] en el mismo archivo. Devuelve `false` (y deja el
  /// archivo como estaba) si algo falla: el sello nunca bloquea una foto.
  static Future<bool> aplicar(String path) async {
    try {
      final etiqueta = _etiquetaPng ??= await _dibujarEtiqueta();
      return await compute(
        _aplicarEnArchivo,
        (path: path, etiquetaPng: etiqueta),
      );
    } catch (e) {
      log('No se pudo aplicar el sello a la foto: $e');
      return false;
    }
  }

  /// Dibuja la etiqueta en alta resolución; luego se reduce al tamaño final.
  static Future<Uint8List> _dibujarEtiqueta() async {
    const fontSize = 40.0;
    const padH = 18.0;
    const padV = 8.0;
    final painter = TextPainter(
      text: const TextSpan(
        text: texto,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w500,
          color: Color(0xE0FFFFFF),
          letterSpacing: 0.4,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final ancho = (painter.width + padH * 2).ceilToDouble();
    final alto = (painter.height + padV * 2).ceilToDouble();
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, ancho, alto),
        Radius.circular(alto * 0.28),
      ),
      ui.Paint()..color = const Color(0x47000000),
    );
    painter.paint(canvas, const Offset(padH, padV));
    final imagen =
        await recorder.endRecording().toImage(ancho.toInt(), alto.toInt());
    try {
      final datos = await imagen.toByteData(format: ui.ImageByteFormat.png);
      if (datos == null) throw StateError('Etiqueta vacía');
      return datos.buffer.asUint8List();
    } finally {
      imagen.dispose();
      painter.dispose();
    }
  }

  /// Posición y tamaño de la etiqueta en una foto de [anchoFoto]×[altoFoto],
  /// para una etiqueta original de [anchoEtiqueta]×[altoEtiqueta].
  @visibleForTesting
  static ({int x, int y, int ancho, int alto}) calcularPosicion({
    required int anchoFoto,
    required int altoFoto,
    required int anchoEtiqueta,
    required int altoEtiqueta,
  }) {
    final maximo = (altoFoto * maximoAltoRelativo).floor();
    var alto = math.max(
      altoMinimo,
      math.min((anchoFoto * proporcionAlto).round(), maximo),
    );
    var ancho = (anchoEtiqueta * alto / altoEtiqueta).round();
    final margen = (anchoFoto * proporcionMargen).round();
    final anchoDisponible = anchoFoto - margen * 2;
    if (ancho > anchoDisponible && anchoDisponible > 0) {
      ancho = anchoDisponible;
      alto = math.max(1, (altoEtiqueta * ancho / anchoEtiqueta).round());
    }
    return (
      x: math.max(0, anchoFoto - margen - ancho),
      y: math.max(0, altoFoto - margen - alto),
      ancho: ancho,
      alto: alto,
    );
  }

  /// Pega [etiqueta] sobre [foto], escalada y ubicada según
  /// [calcularPosicion]. Modifica y devuelve [foto].
  @visibleForTesting
  static img.Image sellarImagen(img.Image foto, img.Image etiqueta) {
    final pos = calcularPosicion(
      anchoFoto: foto.width,
      altoFoto: foto.height,
      anchoEtiqueta: etiqueta.width,
      altoEtiqueta: etiqueta.height,
    );
    final escalada = img.copyResize(
      etiqueta,
      width: pos.ancho,
      height: pos.alto,
      interpolation: img.Interpolation.average,
    );
    return img.compositeImage(foto, escalada, dstX: pos.x, dstY: pos.y);
  }
}

bool _aplicarEnArchivo(({String path, Uint8List etiquetaPng}) args) {
  final archivo = File(args.path);
  final foto = img.decodeImage(archivo.readAsBytesSync());
  final etiqueta = img.decodePng(args.etiquetaPng);
  if (foto == null || etiqueta == null) return false;
  final sellada = SelloFoto.sellarImagen(foto, etiqueta);
  archivo.writeAsBytesSync(img.encodeJpg(sellada, quality: 90));
  return true;
}
