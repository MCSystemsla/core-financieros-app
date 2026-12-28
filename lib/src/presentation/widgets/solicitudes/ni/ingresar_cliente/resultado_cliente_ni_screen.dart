import 'package:core_financiero_app/src/config/helpers/documento/documento_cliente_ni.dart';
import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:core_financiero_app/src/presentation/widgets/shared/v2_redesign/celebration_burst.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

/// Qué eligió el asesor en la pantalla de resultado de la búsqueda.
enum AccionResultadoClienteNi {
  /// Seguir al formulario de la solicitud.
  continuar,

  /// Buscar otra vez el mismo documento.
  reintentar,

  /// Volver a la pantalla del documento (también el botón atrás).
  cerrar,
}

/// Documento que se buscó. [tipo] y [pais] son opcionales porque represtamo
/// solo pide el número.
class DocumentoClienteNi {
  final String numero;
  final String? tipo;
  final String? pais;

  const DocumentoClienteNi({required this.numero, this.tipo, this.pais});

  String get resumen => [tipo, pais, numero]
      .where((p) => (p ?? '').trim().isNotEmpty)
      .join(' · ');
}

/// Resultado de buscar al cliente por su documento.
sealed class ResultadoClienteNi {
  final DocumentoClienteNi documento;
  const ResultadoClienteNi(this.documento);
}

class ClienteEncontradoNi extends ResultadoClienteNi {
  final String nombre;
  const ClienteEncontradoNi(
      {required this.nombre, required DocumentoClienteNi documento})
      : super(documento);
}

class SinConexionClienteNi extends ResultadoClienteNi {
  const SinConexionClienteNi({required DocumentoClienteNi documento})
      : super(documento);
}

class ClienteNoEncontradoNi extends ResultadoClienteNi {
  final String mensaje;
  const ClienteNoEncontradoNi(
      {required this.mensaje, required DocumentoClienteNi documento})
      : super(documento);
}

/// Abre la pantalla completa del [resultado] y devuelve lo que eligió el
/// asesor. Reemplaza los `awesome_dialog` del diseño anterior.
Future<AccionResultadoClienteNi> mostrarResultadoClienteNi(
  BuildContext context,
  ResultadoClienteNi resultado,
) async {
  final accion = await Navigator.of(context).push<AccionResultadoClienteNi>(
    MaterialPageRoute(
      builder: (_) => ResultadoClienteNiScreen(resultado: resultado),
    ),
  );
  return accion ?? AccionResultadoClienteNi.cerrar;
}

class ResultadoClienteNiScreen extends StatelessWidget {
  final ResultadoClienteNi resultado;

  const ResultadoClienteNiScreen({super.key, required this.resultado});

  @override
  Widget build(BuildContext context) {
    void elegir(AccionResultadoClienteNi accion) =>
        Navigator.of(context).pop(accion);

    final (Widget contenido, List<Widget> acciones) = switch (resultado) {
      ClienteEncontradoNi r => (
          _Encontrado(resultado: r),
          [
            _BotonPrincipal(
              texto: 'Crear solicitud',
              onPressed: () => elegir(AccionResultadoClienteNi.continuar),
            ),
            _BotonTexto(
              texto: 'Buscar otro cliente',
              onPressed: () => elegir(AccionResultadoClienteNi.cerrar),
            ),
          ],
        ),
      SinConexionClienteNi r => (
          _SinConexion(resultado: r),
          [
            _BotonPrincipal(
              texto: 'Seguir llenando la solicitud',
              onPressed: () => elegir(AccionResultadoClienteNi.continuar),
            ),
            _BotonSecundario(
              texto: 'Ya tengo señal, buscar de nuevo',
              icono: Icons.refresh_rounded,
              onPressed: () => elegir(AccionResultadoClienteNi.reintentar),
            ),
          ],
        ),
      ClienteNoEncontradoNi r => (
          _NoEncontrado(resultado: r),
          [
            _BotonPrincipal(
              texto: 'Corregir documento',
              icono: Icons.edit_outlined,
              iconoAlInicio: true,
              onPressed: () => elegir(AccionResultadoClienteNi.cerrar),
            ),
          ],
        ),
    };

    return Scaffold(
      backgroundColor: RedesignColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight - 40,
                        ),
                        child: Center(child: contenido),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (int i = 0; i < acciones.length; i++) ...[
                        if (i > 0) const Gap(8),
                        acciones[i],
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (resultado is ClienteEncontradoNi)
              const Positioned.fill(
                child: CelebrationBurst(origin: Alignment(0, -0.6)),
              ),
          ],
        ),
      ),
    );
  }
}

class _Encontrado extends StatelessWidget {
  final ClienteEncontradoNi resultado;
  const _Encontrado({required this.resultado});

  @override
  Widget build(BuildContext context) {
    final documento = resultado.documento;
    final tipo = [documento.tipo, documento.pais]
        .where((p) => (p ?? '').trim().isNotEmpty)
        .join(' · ');

    return Column(
      children: [
        _Circulo(
          fondo: RedesignColors.greenTint,
          child: Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
              color: RedesignColors.green,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              size: 40,
              color: Colors.white,
            ),
          ),
        ),
        const Gap(24),
        const _Titulo('¡Cliente encontrado!'),
        const Gap(8),
        const _Mensaje('Sus datos llegarán llenos al formulario.'),
        const Gap(24),
        _Tarjeta(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: RedesignColors.greenTint,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      inicialesNombre(resultado.nombre),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: RedesignColors.green,
                      ),
                    ),
                  ),
                  const Gap(12),
                  Expanded(
                    child: Text(
                      resultado.nombre,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: RedesignColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
              const Gap(12),
              const Divider(height: 1, color: RedesignColors.border),
              if (tipo.isNotEmpty) ...[
                const Gap(12),
                _Fila(etiqueta: 'Documento', valor: tipo),
              ],
              const Gap(12),
              _Fila(etiqueta: 'Número', valor: documento.numero),
            ],
          ),
        ),
      ],
    );
  }
}

class _SinConexion extends StatelessWidget {
  final SinConexionClienteNi resultado;
  const _SinConexion({required this.resultado});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: RedesignColors.amberTint,
            borderRadius: BorderRadius.circular(999),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.wifi_off_rounded,
                  size: 16, color: RedesignColors.amber),
              Gap(8),
              Text(
                'Estás sin internet',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: RedesignColors.amber,
                ),
              ),
            ],
          ),
        ),
        const Gap(24),
        SizedBox(
          width: 120,
          height: 120,
          child: Stack(
            children: [
              const _Circulo(
                tamano: 120,
                fondo: RedesignColors.greenTint,
                child: Icon(
                  Icons.phone_android_rounded,
                  size: 52,
                  color: RedesignColors.green,
                ),
              ),
              Positioned(
                right: 0,
                bottom: 4,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: RedesignColors.amberTint,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: RedesignColors.background,
                      width: 3,
                    ),
                  ),
                  child: const Icon(
                    Icons.wifi_off_rounded,
                    size: 17,
                    color: RedesignColors.amber,
                  ),
                ),
              ),
            ],
          ),
        ),
        const Gap(20),
        const _Titulo('Puedes seguir con la solicitud'),
        const Gap(8),
        const Text.rich(
          TextSpan(
            text: 'No hay internet para buscar al cliente, pero la solicitud ',
            children: [
              TextSpan(
                text: 'sí se puede llenar ahora',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: RedesignColors.ink,
                ),
              ),
              TextSpan(text: '.'),
            ],
          ),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            height: 1.45,
            color: RedesignColors.inkMuted,
          ),
        ),
        const Gap(20),
        _Tarjeta(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: RedesignColors.greenTint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.badge_outlined,
                  size: 18,
                  color: RedesignColors.green,
                ),
              ),
              const Gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Documento ya ingresado',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: RedesignColors.inkMuted,
                      ),
                    ),
                    const Gap(1),
                    Text(
                      resultado.documento.resumen,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: RedesignColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(8),
              const Icon(
                Icons.check_rounded,
                size: 20,
                color: RedesignColors.green,
              ),
            ],
          ),
        ),
        const Gap(12),
        const _Tarjeta(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(
            children: [
              _PasoOffline(
                icono: Icons.edit_outlined,
                titulo: 'Llénala completa ahora',
                detalle:
                    'Los datos del cliente no se cargan solos: escríbelos tú.',
              ),
              Divider(height: 1, color: RedesignColors.border),
              _PasoOffline(
                icono: Icons.phone_android_rounded,
                titulo: 'Queda guardada en este teléfono',
                detalle: 'No necesitas internet para terminarla.',
              ),
              Divider(height: 1, color: RedesignColors.border),
              _PasoOffline(
                icono: Icons.cloud_upload_outlined,
                titulo: 'Se envía cuando vuelva la señal',
                detalle: 'Sola, al entrar a Solicitudes con internet. '
                    'Hasta entonces el sistema no la ve.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PasoOffline extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String detalle;

  const _PasoOffline({
    required this.icono,
    required this.titulo,
    required this.detalle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
              color: RedesignColors.greenTint,
              shape: BoxShape.circle,
            ),
            child: Icon(icono, size: 15, color: RedesignColors.green),
          ),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                    color: RedesignColors.ink,
                  ),
                ),
                Text(
                  detalle,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: RedesignColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NoEncontrado extends StatelessWidget {
  final ClienteNoEncontradoNi resultado;
  const _NoEncontrado({required this.resultado});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const _Circulo(
          fondo: RedesignColors.redTint,
          child: Icon(
            Icons.person_search_outlined,
            size: 64,
            color: RedesignColors.red,
          ),
        ),
        const Gap(24),
        const _Titulo('No encontramos al cliente'),
        const Gap(8),
        const _Mensaje('Revisa que el documento esté bien escrito.'),
        const Gap(24),
        _Tarjeta(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Fila(
                etiqueta: 'Documento buscado',
                valor: resultado.documento.numero,
              ),
              if (resultado.mensaje.trim().isNotEmpty) ...[
                const Gap(12),
                const Divider(height: 1, color: RedesignColors.border),
                const Gap(12),
                const Text(
                  'RESPUESTA DEL SISTEMA',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6,
                    color: RedesignColors.inkMuted,
                  ),
                ),
                const Gap(4),
                Text(
                  resultado.mensaje,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: RedesignColors.ink,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Circulo extends StatelessWidget {
  final double tamano;
  final Color fondo;
  final Widget child;

  const _Circulo({
    this.tamano = 132,
    required this.fondo,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamano,
      height: tamano,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: fondo, shape: BoxShape.circle),
      child: child,
    );
  }
}

class _Titulo extends StatelessWidget {
  final String texto;
  const _Titulo(this.texto);

  @override
  Widget build(BuildContext context) {
    return Text(
      texto,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: 24,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        color: RedesignColors.ink,
      ),
    );
  }
}

class _Mensaje extends StatelessWidget {
  final String texto;
  const _Mensaje(this.texto);

  @override
  Widget build(BuildContext context) {
    return Text(
      texto,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: 15,
        height: 1.45,
        color: RedesignColors.inkMuted,
      ),
    );
  }
}

class _Tarjeta extends StatelessWidget {
  final EdgeInsetsGeometry padding;
  final Widget child;

  const _Tarjeta({required this.padding, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: RedesignColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: RedesignColors.border),
      ),
      child: child,
    );
  }
}

class _Fila extends StatelessWidget {
  final String etiqueta;
  final String valor;

  const _Fila({required this.etiqueta, required this.valor});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          etiqueta,
          style: const TextStyle(fontSize: 14, color: RedesignColors.inkMuted),
        ),
        const Gap(12),
        Expanded(
          child: Text(
            valor,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: RedesignColors.ink,
            ),
          ),
        ),
      ],
    );
  }
}

class _BotonPrincipal extends StatelessWidget {
  final String texto;
  final IconData icono;
  final bool iconoAlInicio;
  final VoidCallback onPressed;

  const _BotonPrincipal({
    required this.texto,
    required this.onPressed,
    this.icono = Icons.arrow_forward_rounded,
    this.iconoAlInicio = false,
  });

  @override
  Widget build(BuildContext context) {
    final icon = Icon(icono, size: 20);
    return SizedBox(
      height: 56,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: RedesignColors.green,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (iconoAlInicio) ...[icon, const Gap(8)],
            Flexible(
              child: Text(
                texto,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (!iconoAlInicio) ...[const Gap(8), icon],
          ],
        ),
      ),
    );
  }
}

class _BotonSecundario extends StatelessWidget {
  final String texto;
  final IconData icono;
  final VoidCallback onPressed;

  const _BotonSecundario({
    required this.texto,
    required this.icono,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icono, size: 18),
        label: Text(
          texto,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: RedesignColors.ink,
          backgroundColor: RedesignColors.surface,
          side: const BorderSide(color: RedesignColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}

class _BotonTexto extends StatelessWidget {
  final String texto;
  final VoidCallback onPressed;

  const _BotonTexto({required this.texto, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: RedesignColors.green,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Text(
          texto,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
