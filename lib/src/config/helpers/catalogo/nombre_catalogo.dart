import 'package:core_financiero_app/src/presentation/widgets/shared/catalogo/catalogo_valor_nacionalidad.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';

/// Nombre del [codigo] en un catálogo local (`itemsDeCatalogo`).
///
/// Devuelve `null` si el código es `null`, vacío o no está en [items]. Sirve
/// para prellenar un dropdown con el nombre del catálogo, y para no prellenar
/// un código que el catálogo local no conoce.
String? nombreDeCodigo(List<Item> items, String? codigo) {
  final buscado = codigo?.trim() ?? '';
  if (buscado.isEmpty) return null;
  for (final item in items) {
    if (item.value?.toString() == buscado) return item.name;
  }
  return null;
}

/// Igual que [nombreDeCodigo], para los catálogos de ubicación
/// (`PAIS`, `DEP`, `MUN`, `ALD`) que devuelve `getNacionalidadPaises`.
String? nombreDeCodigoNacionalidad(
  List<ItemNacionalidad> items,
  String? codigo,
) {
  final buscado = codigo?.trim() ?? '';
  if (buscado.isEmpty) return null;
  for (final item in items) {
    if (item.valor == buscado) return item.nombre;
  }
  return null;
}
