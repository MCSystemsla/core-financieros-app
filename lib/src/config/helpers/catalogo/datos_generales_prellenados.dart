import 'package:core_financiero_app/src/config/helpers/catalogo/nombre_catalogo.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/hn/user_by_document/ahorro_cliente_hn.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/catalogo/catalogo_valor_nacionalidad.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/dropdown/jlux_dropdown.dart';

/// Datos generales (form1 de nueva menor y asalariado HN) que se prellenan
/// desde el objeto `ahorro` del autocompletado V2.
///
/// Un campo `null` no se prellena: el form deja su valor de siempre (vacío,
/// o `HN` en los países).
class DatosGeneralesPrellenados {
  final String? correo;
  final String? celular;
  final String? telefono;
  final String? rtn;
  final int? cantidadHijos;
  final Item? escolaridad;
  final ItemNacionalidad? paisEmisor;
  final ItemNacionalidad? paisNacimiento;
  final ItemNacionalidad? nacionalidad1;
  final ItemNacionalidad? nacionalidad2;
  final ItemNacionalidad? nacionalidad3;

  const DatosGeneralesPrellenados({
    this.correo,
    this.celular,
    this.telefono,
    this.rtn,
    this.cantidadHijos,
    this.escolaridad,
    this.paisEmisor,
    this.paisNacimiento,
    this.nacionalidad1,
    this.nacionalidad2,
    this.nacionalidad3,
  });
}

/// Saca de [ahorro] los datos generales que conoce el catálogo local.
///
/// [paises] es el catálogo `PAIS` y [escolaridades] el catálogo
/// `ESCOLARIDAD`. Un código que no está en su catálogo no se prellena.
/// Teléfono y celular son el primero de cada lista.
DatosGeneralesPrellenados resolverDatosGeneralesPrellenados({
  required AhorroClienteHn? ahorro,
  required List<ItemNacionalidad> paises,
  required List<Item> escolaridades,
}) {
  final cliente = ahorro?.cliente;
  final persona = ahorro?.personaNatural;

  ItemNacionalidad? pais(String? codigo) {
    final nombre = nombreDeCodigoNacionalidad(paises, codigo);
    if (nombre == null) return null;
    return ItemNacionalidad(
      id: 0,
      valor: codigo!.trim(),
      nombre: nombre,
      relacion: '',
    );
  }

  final escolaridadNombre = nombreDeCodigo(escolaridades, persona?.escolaridad);

  return DatosGeneralesPrellenados(
    correo: _texto(cliente?.correoElectronico),
    celular: _numeroTelefono(persona?.primerCelular),
    telefono: _numeroTelefono(persona?.primerTelefono),
    rtn: _texto(cliente?.rtn),
    cantidadHijos: persona?.cantidadHijos,
    escolaridad: escolaridadNombre == null
        ? null
        : Item(name: escolaridadNombre, value: persona!.escolaridad!.trim()),
    paisEmisor: pais(cliente?.paisEmisorDocumento),
    paisNacimiento: pais(persona?.paisNacimiento),
    nacionalidad1: pais(persona?.nacionalidad1),
    nacionalidad2: pais(persona?.nacionalidad2),
    nacionalidad3: pais(persona?.nacionalidad3),
  );
}

/// Datos del domicilio (form2 de nueva menor y asalariado HN) que se
/// prellenan desde `ahorro.personaNatural.direccionCasa`.
///
/// País, departamento, municipio, aldea y dirección no van aquí: salen de los
/// campos de primer nivel de la respuesta (`resolverUbicacionPrellenada`).
class DomicilioPrellenado {
  final String? barrio;
  final String? caserio;
  final Item? condicionVivienda;
  final int? anosResidir;
  final int? personasACargo;

  const DomicilioPrellenado({
    this.barrio,
    this.caserio,
    this.condicionVivienda,
    this.anosResidir,
    this.personasACargo,
  });
}

/// Saca de [ahorro] el domicilio que conoce el catálogo local.
///
/// [tiposVivienda] es el catálogo `TIPOVIVIENDA`; `TipoPropiedad` que no está
/// en él no se prellena. `personasACargo` es `CantidadDependientes`.
DomicilioPrellenado resolverDomicilioPrellenado({
  required AhorroClienteHn? ahorro,
  required List<Item> tiposVivienda,
}) {
  final persona = ahorro?.personaNatural;
  final casa = persona?.direccionCasa;
  final condicionNombre = nombreDeCodigo(tiposVivienda, casa?.tipoPropiedad);

  return DomicilioPrellenado(
    barrio: _texto(casa?.barrio),
    caserio: _texto(casa?.caserio),
    condicionVivienda: condicionNombre == null
        ? null
        : Item(name: condicionNombre, value: casa!.tipoPropiedad!.trim()),
    anosResidir: casa?.anosResidir,
    personasACargo: persona?.cantidadDependientes,
  );
}

/// El texto sin espacios alrededor, o `null` si queda vacío.
String? _texto(String? value) {
  final limpio = value?.trim() ?? '';
  return limpio.isEmpty ? null : limpio;
}

/// Solo los dígitos del número. Ahorros los guarda con guiones o espacios
/// (`9999-9999`) y el backend rechaza cualquier carácter no numérico. El
/// campo solo limpia en `onChange`, que no corre con el valor inicial.
String? _numeroTelefono(String? value) =>
    _texto(value?.replaceAll(RegExp(r'\D'), ''));
