import 'package:core_financiero_app/src/config/helpers/catalogo/nombre_catalogo.dart';
import 'package:core_financiero_app/src/config/helpers/catalogo/ubicacion_prellenada.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/hn/user_by_document/ahorro_cliente_hn.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';

/// Negocio (form3 y parte de form4 de nueva menor HN) que se prellena desde
/// `ahorro.personaNatural.personaNaturalNegocio` del autocompletado V2.
///
/// Un campo `null` no se prellena: el form deja su valor de siempre.
class NegocioPrellenado {
  final String? nombre;
  final String? puesto;

  /// `AniosEstarNegocio`; `null` si no cabe en el campo (2 dígitos).
  final int? aniosOperacion;

  /// Primer número de `TelefonoNegocio`.
  final String? telefono;

  /// `direccionNegocio.TipoPropiedad` validado contra `TIPOVIVIENDA`.
  final Item? condicion;

  /// Cascada de `direccionNegocio`; `null` si no vino dirección.
  final UbicacionPrellenada? ubicacion;
  final String? caserio;
  final String? direccion;
  final String? barrio;

  /// `IngresoNeto` redondeado: el campo no acepta decimales.
  final int? ingresosNetos;
  final int? aniosExperiencia;

  const NegocioPrellenado({
    this.nombre,
    this.puesto,
    this.aniosOperacion,
    this.telefono,
    this.condicion,
    this.ubicacion,
    this.caserio,
    this.direccion,
    this.barrio,
    this.ingresosNetos,
    this.aniosExperiencia,
  });
}

/// Saca de [negocio] lo que conoce el catálogo local.
///
/// [tiposVivienda] es el catálogo `TIPOVIVIENDA` y [catalogo] lee
/// `PAIS`/`DEP`/`MUN`/`ALD`. Con [negocio] `null` todo queda `null`.
NegocioPrellenado resolverNegocioPrellenado({
  required AhorroNegocioHn? negocio,
  required List<Item> tiposVivienda,
  required CatalogoUbicacion catalogo,
}) {
  if (negocio == null) return const NegocioPrellenado();

  final dir = negocio.direccionNegocio;
  final condicionNombre = nombreDeCodigo(tiposVivienda, dir?.tipoPropiedad);
  final telefonos = negocio.telefonoNegocio;

  return NegocioPrellenado(
    nombre: _texto(negocio.nombreNegocio),
    puesto: _texto(negocio.puesto),
    aniosOperacion: _dosDigitos(negocio.aniosEstarNegocio),
    telefono: telefonos.isEmpty ? null : _texto(telefonos.first.numero),
    condicion: condicionNombre == null
        ? null
        : Item(name: condicionNombre, value: dir!.tipoPropiedad!.trim()),
    ubicacion: dir == null
        ? null
        : resolverUbicacionPrellenada(
            pais: dir.pais,
            departamento: dir.departamento,
            municipio: dir.municipio,
            aldea: dir.aldea,
            catalogo: catalogo,
          ),
    caserio: _texto(dir?.caserio),
    direccion: _texto(dir?.direccion),
    barrio: _texto(dir?.barrio),
    ingresosNetos: negocio.ingresoNeto?.round(),
    aniosExperiencia: negocio.aniosExperiencia,
  );
}

/// El valor si cabe en un campo de 2 dígitos (0–99), o `null`.
int? _dosDigitos(int? value) =>
    value == null || value < 0 || value > 99 ? null : value;

/// El texto sin espacios alrededor, o `null` si queda vacío.
String? _texto(String? value) {
  final limpio = value?.trim() ?? '';
  return limpio.isEmpty ? null : limpio;
}
