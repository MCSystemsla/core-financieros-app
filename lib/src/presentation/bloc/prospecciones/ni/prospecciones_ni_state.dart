part of 'prospecciones_ni_cubit.dart';

class ProspeccionesNiState extends Equatable {
  final List<Prospecto> prospectos;

  /// Estado de la carga de la página 1.
  final Status status;

  /// Error de la carga de la página 1.
  final String errorMsg;

  /// Última página cargada.
  final int pagina;
  final int registrosTotales;
  final bool hasMore;
  final bool isLoadingMore;

  /// Falló la última página siguiente: se muestra "Reintentar" al pie.
  final bool loadMoreError;

  const ProspeccionesNiState({
    this.prospectos = const [],
    this.status = Status.notStarted,
    this.errorMsg = '',
    this.pagina = 1,
    this.registrosTotales = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.loadMoreError = false,
  });

  ProspeccionesNiState copyWith({
    List<Prospecto>? prospectos,
    Status? status,
    String? errorMsg,
    int? pagina,
    int? registrosTotales,
    bool? hasMore,
    bool? isLoadingMore,
    bool? loadMoreError,
  }) {
    return ProspeccionesNiState(
      prospectos: prospectos ?? this.prospectos,
      status: status ?? this.status,
      errorMsg: errorMsg ?? this.errorMsg,
      pagina: pagina ?? this.pagina,
      registrosTotales: registrosTotales ?? this.registrosTotales,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError: loadMoreError ?? this.loadMoreError,
    );
  }

  @override
  List<Object> get props => [
        prospectos,
        status,
        errorMsg,
        pagina,
        registrosTotales,
        hasMore,
        isLoadingMore,
        loadMoreError,
      ];
}
