import '../tools/backends_service.dart';

/// Consolidador de métricas operacionais, precificação híbrida e repasses Escrow.
class OmniRecRelatoriosMetricasService {
  OmniRecRelatoriosMetricasService._();
  static final OmniRecRelatoriosMetricasService instance =
      OmniRecRelatoriosMetricasService._();

  Future<Map<String, dynamic>> carregarMetricas() {
    return OmniBackendUniversal.executar(
      targetMethod: 'ponte_metricas_resumo',
      arguments: const {},
    );
  }
}
