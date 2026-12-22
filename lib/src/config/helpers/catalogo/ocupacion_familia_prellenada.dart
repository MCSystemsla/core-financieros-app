import 'package:core_financiero_app/src/config/helpers/catalogo/nombre_catalogo.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/hn/user_by_document/ahorro_cliente_hn.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/catalogo/catalogo_valor_nacionalidad.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';

/// Estados civiles que muestran la sección del cónyuge en los forms HN.
const estadosCivilesConPareja = {'UNI', 'CAS'};

/// Profesión, ocupación, estado civil, personas a cargo y cónyuge
/// (nueva menor form4, asalariado form3/form4) que se prellenan desde
/// `ahorro.personaNatural` del autocompletado V2.
///
/// Un campo `null` no se prellena: el form deja su valor de siempre.
class OcupacionFamiliaPrellenada {
  final Item? profesion;
  final Item? ocupacion;
  final Item? estadoCivil;

  /// `CantidadDependientes`; `null` si no cabe en el campo (2 dígitos).
  final int? personasACargo;

  /// `null` si [estadoCivil] no se prellenó o no es `UNI`/`CAS`.
  final ConyugePrellenado? conyuge;

  const OcupacionFamiliaPrellenada({
    this.profesion,
    this.ocupacion,
    this.estadoCivil,
    this.personasACargo,
    this.conyuge,
  });
}

/// Datos del cónyuge desde `personaNatural.conyugue`.
class ConyugePrellenado {
  /// `nombre1` + `nombre2` (nueva menor, "Nombres del Cónyuge").
  final String? nombres;

  /// `apellido1` + `apellido2` (nueva menor, "Apellidos del Cónyuge").
  final String? apellidos;

  /// [nombres] + [apellidos] (asalariado, "Nombre del Cónyuge").
  final String? nombreCompleto;

  /// `TipoDocumento` validado contra `TIPODOCUMENTOPERSONA`.
  final Item? tipoDocumento;
  final String? documento;

  /// `nacionalidadConyugueCodigo` validado contra `PAIS`.
  final ItemNacionalidad? nacionalidad;

  /// Primer número de `TelConyugue` (solo asalariado).
  final String? telefono;
  final String? actividadDescripcion;

  const ConyugePrellenado({
    this.nombres,
    this.apellidos,
    this.nombreCompleto,
    this.tipoDocumento,
    this.documento,
    this.nacionalidad,
    this.telefono,
    this.actividadDescripcion,
  });
}

/// Saca de [persona] lo que conocen los catálogos locales.
///
/// Un código que no está en su catálogo no se prellena. El cónyuge solo se
/// prellena si el estado civil prellenado es `UNI` o `CAS`.
OcupacionFamiliaPrellenada resolverOcupacionFamiliaPrellenada({
  required AhorroPersonaNaturalHn? persona,
  required List<Item> profesiones,
  required List<Item> ocupaciones,
  required List<Item> estadosCiviles,
  required List<Item> tiposDocumento,
  required List<ItemNacionalidad> paises,
}) {
  if (persona == null) return const OcupacionFamiliaPrellenada();

  final estadoCivil = _item(estadosCiviles, persona.estadoCivil);
  final conPareja = estadoCivil != null &&
      estadosCivilesConPareja.contains(estadoCivil.value);
  final c = persona.conyugue;

  ConyugePrellenado? conyuge;
  if (conPareja && c != null) {
    final nombres = _unir([c.nombre1, c.nombre2]);
    final apellidos = _unir([c.apellido1, c.apellido2]);
    final nacionalidadNombre =
        nombreDeCodigoNacionalidad(paises, c.nacionalidadCodigo);
    conyuge = ConyugePrellenado(
      nombres: nombres,
      apellidos: apellidos,
      nombreCompleto: _unir([nombres, apellidos]),
      tipoDocumento: _item(tiposDocumento, c.tipoDocumento),
      documento: _texto(c.documento),
      nacionalidad: nacionalidadNombre == null
          ? null
          : ItemNacionalidad(
              id: 0,
              valor: c.nacionalidadCodigo!.trim(),
              nombre: nacionalidadNombre,
              relacion: '',
            ),
      telefono: c.telConyugue.isEmpty
          ? null
          : _texto(c.telConyugue.first.numero),
      actividadDescripcion: _texto(c.actividadDescripcion),
    );
  }

  final dependientes = persona.cantidadDependientes;

  return OcupacionFamiliaPrellenada(
    profesion: _item(profesiones, persona.profesion),
    ocupacion: _item(ocupaciones, persona.ocupacion),
    estadoCivil: estadoCivil,
    personasACargo: dependientes == null || dependientes < 0 || dependientes > 99
        ? null
        : dependientes,
    conyuge: conyuge,
  );
}

/// `Item(name: nombre del catálogo, value: código)`, o `null` si el código
/// no está en [items].
Item? _item(List<Item> items, String? codigo) {
  final nombre = nombreDeCodigo(items, codigo);
  if (nombre == null) return null;
  return Item(name: nombre, value: codigo!.trim());
}

/// Une las partes no vacías con un espacio, o `null` si no queda ninguna.
String? _unir(List<String?> partes) {
  final limpias = partes.map(_texto).whereType<String>();
  return limpias.isEmpty ? null : limpias.join(' ');
}

/// El texto sin espacios alrededor, o `null` si queda vacío.
String? _texto(String? value) {
  final limpio = value?.trim() ?? '';
  return limpio.isEmpty ? null : limpio;
}
