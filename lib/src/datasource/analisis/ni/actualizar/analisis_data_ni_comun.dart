import 'package:core_financiero_app/src/datasource/analisis/ni/actualizar/analisis_data_ni_parse.dart';

/// Una de las dos referencias verificadas que traen los 5 tipos de análisis
/// NI. `numero` es 1 o 2 (sufijo de las columnas, p. ej. `NombreReferencia1`).
class ReferenciaAnalisisDataNi {
  final int numero;
  final DateTime? fechaVerificacion;
  final String? nombre;
  final String? cedula;
  final String? direccion;
  final String? telefono;
  final String? lugarTrabajo;
  final int? aniosConocer;
  final String? parentescoCodigo;
  final String? parentescoNombre;
  final String? resultadoVerificacion;
  final int? empleadoVerificaId;
  final String? nombreEmpleadoVerifica;

  const ReferenciaAnalisisDataNi({
    required this.numero,
    this.fechaVerificacion,
    this.nombre,
    this.cedula,
    this.direccion,
    this.telefono,
    this.lugarTrabajo,
    this.aniosConocer,
    this.parentescoCodigo,
    this.parentescoNombre,
    this.resultadoVerificacion,
    this.empleadoVerificaId,
    this.nombreEmpleadoVerifica,
  });

  factory ReferenciaAnalisisDataNi.fromJson(
    Map<String, dynamic> json,
    int numero,
  ) =>
      ReferenciaAnalisisDataNi(
        numero: numero,
        fechaVerificacion: fechaNi(json['FechaVerificacion$numero']),
        nombre: textoNi(json['NombreReferencia$numero']),
        cedula: textoNi(json['CedulaReferencia$numero']),
        direccion: textoNi(json['DireccionReferencia$numero']),
        telefono: textoNi(json['TelefonoReferencia$numero']),
        lugarTrabajo: textoNi(json['LugarTrabajoReferencia$numero']),
        aniosConocer: enteroNi(json['AniosConocerReferido$numero']),
        parentescoCodigo: textoNi(json['ParentescoReferenciaCodigo$numero']),
        parentescoNombre: textoNi(json['ParentescoReferenciaNombre$numero']),
        resultadoVerificacion: textoNi(json['ResultadoVerificacion$numero']),
        empleadoVerificaId:
            enteroNi(json['objEmpleadoVerificaReferenciaID$numero']),
        nombreEmpleadoVerifica:
            textoNi(json['NombreEmpleadoVerifica$numero'])?.trim(),
      );
}

/// Las dos referencias (`...1` y `...2`) de un análisis.
List<ReferenciaAnalisisDataNi> referenciasAnalisisNi(
  Map<String, dynamic> json,
) =>
    [
      ReferenciaAnalisisDataNi.fromJson(json, 1),
      ReferenciaAnalisisDataNi.fromJson(json, 2),
    ];

/// Clientes y proveedores principales (`Cliente1..3`, `Proveedor1..3`).
List<String?> clientesAnalisisNi(Map<String, dynamic> json) =>
    [for (var i = 1; i <= 3; i++) textoNi(json['Cliente$i'])];

List<String?> proveedoresAnalisisNi(Map<String, dynamic> json) =>
    [for (var i = 1; i <= 3; i++) textoNi(json['Proveedor$i'])];

/// Fila de `ScrAnalisisInventario`. En menor a mil llega en `InventarioTB`;
/// en mayor a mil, en `Inventario`.
class InventarioAnalisisDataNi {
  final int? id;
  final num? cantidad;
  final String? articulo;
  final num? costoCompra;
  final num? precioVenta;
  final num? costoVentaPorcentaje;
  final num? total;

  const InventarioAnalisisDataNi({
    this.id,
    this.cantidad,
    this.articulo,
    this.costoCompra,
    this.precioVenta,
    this.costoVentaPorcentaje,
    this.total,
  });

  factory InventarioAnalisisDataNi.fromJson(Map<String, dynamic> json) =>
      InventarioAnalisisDataNi(
        id: enteroNi(json['ID']),
        cantidad: numeroNi(json['Cantidad']),
        articulo: textoNi(json['Articulo']),
        costoCompra: numeroNi(json['CostoCompra']),
        precioVenta: numeroNi(json['PrecioVenta']),
        costoVentaPorcentaje: numeroNi(json['CostoVentaPorcentaje']),
        total: numeroNi(json['Total']),
      );
}

/// Fila con `ID`, un nombre y un monto: activos fijos (`NombreActivo`),
/// proveedores/pasivos (`NombreProveedores`), otros créditos
/// (`NombreOtrosCreditos`) y cuentas por cobrar de represtamo (`Cliente`).
class NombreMontoDataNi {
  final int? id;
  final String? nombre;
  final num? monto;

  const NombreMontoDataNi({this.id, this.nombre, this.monto});

  factory NombreMontoDataNi.fromJson(
    Map<String, dynamic> json, {
    required String claveNombre,
  }) =>
      NombreMontoDataNi(
        id: enteroNi(json['ID']),
        nombre: textoNi(json[claveNombre]),
        monto: numeroNi(json['Monto']),
      );
}
