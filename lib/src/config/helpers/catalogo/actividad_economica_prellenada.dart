import 'package:core_financiero_app/src/presentation/widgets/shared/search/sheet_search_dropdown.dart';

/// Una actividad económica (form8 de nueva menor y asalariado HN) que se
/// prellena desde el negocio o el trabajo de `ahorro`.
class ActividadEconomicaPrellenada {
  /// El item del catálogo CNBS local, con su nombre y `esAPNFD`; `null` si el
  /// código no vino o no está en el catálogo.
  final ActiivdadCNBS? actividad;

  /// Solo tiene valor si [actividad] se prellenó: el campo de descripción
  /// aparece cuando hay código.
  final String? descripcion;

  const ActividadEconomicaPrellenada({this.actividad, this.descripcion});
}

/// Resuelve las actividades 1, 2 y 3. Siempre devuelve 3 elementos.
///
/// [codigos] y [descripciones] son `ActividadEconomica1..3` y
/// `ActividadEconomicaDescripcion1..3`; si traen menos de 3, faltan como
/// `null`. [catalogo] es `SolicitudesHnBoxService.catalogoActividadCnbsBox`.
List<ActividadEconomicaPrellenada> resolverActividadesEconomicasPrellenadas({
  required List<String?> codigos,
  required List<String?> descripciones,
  required List<ActiivdadCNBS> catalogo,
}) {
  return List.generate(3, (i) {
    final codigo = _texto(i < codigos.length ? codigos[i] : null);
    if (codigo == null) return const ActividadEconomicaPrellenada();

    final actividad =
        catalogo.where((e) => e.valor.trim() == codigo).firstOrNull;
    if (actividad == null) return const ActividadEconomicaPrellenada();

    return ActividadEconomicaPrellenada(
      actividad: actividad,
      descripcion: _texto(i < descripciones.length ? descripciones[i] : null),
    );
  });
}

/// El texto sin espacios alrededor, o `null` si queda vacío.
String? _texto(String? value) {
  final limpio = value?.trim() ?? '';
  return limpio.isEmpty ? null : limpio;
}
