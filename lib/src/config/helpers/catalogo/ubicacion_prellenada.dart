import 'package:core_financiero_app/src/config/helpers/catalogo/nombre_catalogo.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/catalogo/catalogo_valor_nacionalidad.dart';

/// Lee un catálogo de ubicación local (`PAIS`, `DEP`, `MUN`, `ALD`) filtrado
/// por [where]. En la app es `SolicitudesHnBoxService.getNacionalidadPaises`.
typedef CatalogoUbicacion = List<ItemNacionalidad> Function(
  String codigo,
  String where,
);

/// País, departamento, municipio y aldea ya validados contra el catálogo
/// local, con su nombre, listos para preseleccionar en un form.
class UbicacionPrellenada {
  /// Siempre tiene valor: el país de la respuesta, o `HN` si no viene o el
  /// catálogo no lo conoce.
  final ItemNacionalidad pais;
  final ItemNacionalidad? departamento;
  final ItemNacionalidad? municipio;
  final ItemNacionalidad? aldea;

  const UbicacionPrellenada({
    required this.pais,
    this.departamento,
    this.municipio,
    this.aldea,
  });
}

/// Resuelve la cascada País → Departamento → Municipio → Aldea.
///
/// Cada nivel solo se prellena si su código existe en el catálogo local,
/// filtrado por el nivel anterior. Si un nivel falta, los siguientes quedan
/// `null`: así nunca se preselecciona un municipio de otro departamento.
UbicacionPrellenada resolverUbicacionPrellenada({
  required String? pais,
  required String? departamento,
  required String? municipio,
  required String? aldea,
  required CatalogoUbicacion catalogo,
}) {
  final paises = catalogo('PAIS', '');
  var paisCodigo = (pais?.trim().isNotEmpty ?? false) ? pais!.trim() : 'HN';
  var paisNombre = nombreDeCodigoNacionalidad(paises, paisCodigo);
  if (paisNombre == null) {
    paisCodigo = 'HN';
    paisNombre = nombreDeCodigoNacionalidad(paises, 'HN') ?? 'Honduras';
  }

  final dep = _buscar(catalogo('DEP', paisCodigo), departamento);
  final mun =
      dep == null ? null : _buscar(catalogo('MUN', dep.valor), municipio);
  final ald = mun == null ? null : _buscar(catalogo('ALD', mun.valor), aldea);

  return UbicacionPrellenada(
    pais: ItemNacionalidad(
      id: 0,
      valor: paisCodigo,
      nombre: paisNombre,
      relacion: '',
    ),
    departamento: dep,
    municipio: mun,
    aldea: ald,
  );
}

ItemNacionalidad? _buscar(List<ItemNacionalidad> items, String? codigo) {
  final nombre = nombreDeCodigoNacionalidad(items, codigo);
  if (nombre == null) return null;
  return ItemNacionalidad(
    id: 0,
    valor: codigo!.trim(),
    nombre: nombre,
    relacion: '',
  );
}
