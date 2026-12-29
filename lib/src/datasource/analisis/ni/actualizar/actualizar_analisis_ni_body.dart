/// Utilidades para armar los bodies de los `PATCH` de actualización de
/// análisis de Nicaragua (`/cartera/analisis/...`).
library;

/// Campos que nunca van en un `PATCH`: la auditoría la inyecta el backend
/// (`AddUserDataInterceptor` + `AddUserIpInterceptor`).
const camposAuditoriaNi = <String>{
  'UsuarioCreacion',
  'MaquinaCreacion',
  'UsuarioModificacion',
  'MaquinaModificacion',
};

/// Columnas de las dos referencias verificadas, comunes a los 5 tipos.
const camposReferenciasNi = <String>{
  'FechaVerificacion1',
  'NombreReferencia1',
  'CedulaReferencia1',
  'DireccionReferencia1',
  'TelefonoReferencia1',
  'LugarTrabajoReferencia1',
  'AniosConocerReferido1',
  'ParentescoReferenciaCodigo1',
  'ResultadoVerificacion1',
  'objEmpleadoVerificaReferenciaID1',
  'FechaVerificacion2',
  'NombreReferencia2',
  'CedulaReferencia2',
  'DireccionReferencia2',
  'TelefonoReferencia2',
  'LugarTrabajoReferencia2',
  'AniosConocerReferido2',
  'ParentescoReferenciaCodigo2',
  'ResultadoVerificacion2',
  'objEmpleadoVerificaReferenciaID2',
};

/// Clientes y proveedores principales, comunes a los 4 tipos de negocio.
const camposClientesProveedoresNi = <String>{
  'Cliente1',
  'Cliente2',
  'Cliente3',
  'Proveedor1',
  'Proveedor2',
  'Proveedor3',
};

/// Deja solo los campos de [permitidos] (los del `update.schema.ts` de cada
/// tipo), sin auditoría, y quita `null` y textos vacíos: los opcionales del
/// backend son `string().min(1).optional()`, que rechaza `''`. Las fechas van
/// en ISO-8601 UTC, como pide `z.string().datetime()`.
Map<String, dynamic> camposPatchNi(
  Map<String, dynamic> campos,
  Set<String> permitidos,
) {
  final resultado = <String, dynamic>{};
  campos.forEach((clave, valor) {
    if (!permitidos.contains(clave)) return;
    if (camposAuditoriaNi.contains(clave)) return;
    if (valor == null) return;
    if (valor is String && valor.trim().isEmpty) return;
    resultado[clave] = valor is DateTime ? fechaPatchNi(valor) : valor;
  });
  return resultado;
}

String fechaPatchNi(DateTime fecha) => fecha.toUtc().toIso8601String();

/// Centavos de [valor] redondeando a 2 decimales con medio hacia arriba, igual
/// que `new Decimal(value).toDecimalPlaces(2)` del backend. Trabaja sobre la
/// representación decimal más corta del número (la misma que usa `Decimal`),
/// así que no arrastra errores de punto flotante (p. ej. `1.005` → `101`).
int centavosNi(num valor) {
  if (valor < 0) return -centavosNi(-valor);
  var texto = valor.toString();
  if (texto.contains('e') || texto.contains('E')) {
    texto = valor.toStringAsFixed(6);
  }
  final partes = texto.split('.');
  final entero = int.parse(partes[0]);
  final fraccion = (partes.length > 1 ? partes[1] : '').padRight(3, '0');
  var centavos = entero * 100 + int.parse(fraccion.substring(0, 2));
  if (int.parse(fraccion[2]) >= 5) centavos += 1;
  return centavos;
}

/// [valor] redondeado a 2 decimales como lo hace el backend.
double redondearNi(num valor) => centavosNi(valor) / 100;
