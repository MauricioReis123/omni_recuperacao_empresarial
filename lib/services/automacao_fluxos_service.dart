import '../tools/backends_service.dart';
import '../tools/ponte_sincronizacao_service.dart';

/// Automação de descarga offline e sincronização bidirecional de protocolos na Ponte.
class OmniRecAutomacaoFluxosService {
  OmniRecAutomacaoFluxosService._();
  static final OmniRecAutomacaoFluxosService instance =
      OmniRecAutomacaoFluxosService._();

  Future<Map<String, dynamic>> executarCicloSincronizacao() async {
    final flushed = await OmniBackendUniversal.descarregarOutbox();
    final casos = await PonteSincronizacaoService.buscarCasosDaPonte();
    return {
      'sucesso': true,
      'itens_descarregados': flushed,
      'casos_sincronizados': casos.length,
    };
  }
}
