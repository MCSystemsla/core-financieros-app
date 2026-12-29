/// Carpeta de primer nivel dentro de la carpeta pública
/// `Core_Financiero_App` donde se deja la copia visible de cada foto.
///
/// - [kiva]: `Kiva/<numero>/<ts>.jpg` (fotos y firmas de Kiva).
/// - [solicitudes]: `Solicitudes/<ts>.jpg` (cédulas y hoja de firma HN; se
///   toman antes de que la solicitud tenga número).
/// - [analisis]: `Analisis/<numero>_<ts>.jpg` (imágenes de negocio y otros
///   archivos HN). Un número negativo (solicitud sin número) se escribe
///   `sin-numero-<id>`.
enum CarpetaPublicaFoto { kiva, solicitudes, analisis }

/// Rutas de la carpeta pública. Lógica pura, sin acceso a disco.
class RutaCarpetaPublica {
  static const raiz = '/storage/emulated/0/Core_Financiero_App';

  /// Directorio donde se guarda la copia pública.
  static String directorio(
    CarpetaPublicaFoto carpeta, {
    String numero = '',
  }) {
    return switch (carpeta) {
      CarpetaPublicaFoto.kiva =>
        '$raiz/Kiva/${numero.trim().isEmpty ? 'sin-numero' : numero.trim()}',
      CarpetaPublicaFoto.solicitudes => '$raiz/Solicitudes',
      CarpetaPublicaFoto.analisis => '$raiz/Analisis',
    };
  }

  /// Nombre del archivo dentro de [directorio].
  static String nombreArchivo(
    CarpetaPublicaFoto carpeta, {
    required int marcaTiempo,
    String numero = '',
    String extension = 'jpg',
  }) {
    if (carpeta != CarpetaPublicaFoto.analisis) {
      return '$marcaTiempo.$extension';
    }
    final etiqueta = etiquetaNumero(numero);
    return etiqueta.isEmpty
        ? '$marcaTiempo.$extension'
        : '${etiqueta}_$marcaTiempo.$extension';
  }

  /// `1234` → `1234`; `-5` → `sin-numero-5`; vacío → vacío.
  static String etiquetaNumero(String numero) {
    final limpio = numero.trim();
    if (limpio.startsWith('-')) return 'sin-numero-${limpio.substring(1)}';
    return limpio;
  }
}
