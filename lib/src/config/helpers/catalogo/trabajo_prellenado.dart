import 'package:core_financiero_app/src/config/helpers/catalogo/ubicacion_prellenada.dart';
import 'package:core_financiero_app/src/datasource/solicitudes/hn/user_by_document/ahorro_cliente_hn.dart';

/// Trabajo (form3 de asalariado HN) que se prellena desde
/// `ahorro.personaNatural.personaNaturalTrabajo` del autocompletado V2.
///
/// Un campo `null` no se prellena: el form deja su valor de siempre.
class TrabajoPrellenado {
  /// `Empresa`: va en "Nombre del Trabajo".
  final String? empresa;

  /// `Puesto`: va en "Cargo".
  final String? puesto;

  /// `IngresoNeto` redondeado: el campo no acepta decimales.
  final int? salarioNeto;

  /// `AniosEstarTrabajo`; `null` si no cabe en el campo (2 dígitos).
  final int? tiempoLaborar;

  /// Primer número de `Celular`.
  final String? telefono;

  /// Cascada de `direccionTrabajo`; `null` si no vino dirección.
  final UbicacionPrellenada? ubicacion;
  final String? caserio;
  final String? direccion;
  final String? barrio;

  const TrabajoPrellenado({
    this.empresa,
    this.puesto,
    this.salarioNeto,
    this.tiempoLaborar,
    this.telefono,
    this.ubicacion,
    this.caserio,
    this.direccion,
    this.barrio,
  });
}

/// Saca de [trabajo] lo que conoce el catálogo local.
///
/// [catalogo] lee `PAIS`/`DEP`/`MUN`/`ALD`. Con [trabajo] `null` (sin trabajo
/// llega `{}`) todo queda `null`.
TrabajoPrellenado resolverTrabajoPrellenado({
  required AhorroTrabajoHn? trabajo,
  required CatalogoUbicacion catalogo,
}) {
  if (trabajo == null) return const TrabajoPrellenado();

  final dir = trabajo.direccionTrabajo;
  final celulares = trabajo.celular;

  return TrabajoPrellenado(
    empresa: _texto(trabajo.empresa),
    puesto: _texto(trabajo.puesto),
    salarioNeto: trabajo.ingresoNeto?.round(),
    tiempoLaborar: _dosDigitos(trabajo.aniosEstarTrabajo),
    telefono: celulares.isEmpty ? null : _texto(celulares.first.numero),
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
