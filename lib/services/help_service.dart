export '../tools/assistente_ajuda_service.dart'
    show PonteAssistenteAjudaService, PonteAssistenteMensagem;
import '../tools/assistente_ajuda_service.dart';
import '../tools/recuperacao_empresarial_api_service.dart';
import 'ai_engine_service.dart';
import 'entitlements_and_billing_service.dart';
import 'media_player_service.dart';

/// Ponte de Ajuda Inteligente + Gemini Live Conversacional para OMNI Recuperação (PJ e PF).
/// Aplica o controle anti-abuso exclusivamente nas chamadas sob demanda do Modo Ao Vivo (Gemini Live),
/// mantendo o guia mapeado e o fluxo PJ/PF 100% livres.
class OmniRecHelpService {
  OmniRecHelpService._();
  static final OmniRecHelpService instance = OmniRecHelpService._();

  PonteAssistenteAjudaService get engine => PonteAssistenteAjudaService.instance;

  bool liveModeActive = false;

  Future<PonteAssistenteMensagem> askLiveConversation({
    required RecuperacaoEmpresarialApiService api,
    required String prompt,
    required String routeId,
    required String screenTitle,
    bool autoSpeak = true,
  }) async {
    final isOwner = api.isOwnerAdmin;
    final quota = await OmniRecEntitlementsAndBillingService.instance
        .checkLiveAiQuota(isOwnerAdmin: isOwner);

    if (!quota.allowed) {
      final msg = PonteAssistenteMensagem(
        id: 'live_quota_${DateTime.now().millisecondsSinceEpoch}',
        isUser: false,
        texto: quota.reason,
        estagio: 'cota_live_atingida',
      );
      engine.history.add(msg);
      if (autoSpeak) {
        await OmniRecMediaPlayerService.instance.speakText(quota.reason);
      }
      return msg;
    }

    final cleanPrompt = prompt.trim();
    if (cleanPrompt.isEmpty) {
      return PonteAssistenteMensagem(
        id: 'live_empty_${DateTime.now().millisecondsSinceEpoch}',
        isUser: false,
        texto: 'Pode falar ou enviar sua dúvida sobre esta etapa para eu responder ao vivo.',
        estagio: 'live_prompt',
      );
    }

    final userMsg = PonteAssistenteMensagem(
      id: 'u_live_${DateTime.now().millisecondsSinceEpoch}',
      isUser: true,
      texto: cleanPrompt,
      estagio: 'live_audio',
    );
    engine.history.add(userMsg);

    final recentHistory = engine.history
        .where((m) => m.texto.trim().isNotEmpty)
        .toList()
        .reversed
        .take(8)
        .toList()
        .reversed
        .map((m) => {
              'role': m.isUser ? 'user' : 'assistant',
              'text': m.texto,
            })
        .toList();

    final res = await OmniRecAiEngineService.instance.perguntarLive(
      pergunta: cleanPrompt,
      routeId: routeId,
      screenTitle: screenTitle,
      historico: recentHistory,
      tipoPessoa: api.empresa.tipoPessoa,
      countryCode: api.empresa.paisCodigo,
    );

    if (res['sucesso'] == true) {
      await OmniRecEntitlementsAndBillingService.instance
          .consumeLiveAiTurn(isOwnerAdmin: isOwner);
      final data = res['data'] is Map
          ? Map<String, dynamic>.from(res['data'] as Map)
          : res;
      final answerText = (data['resposta'] ??
              res['resposta'] ??
              'Pronto! Estou acompanhando seu atendimento ao vivo.')
          .toString()
          .trim();
      final actionName = (data['acao'] ?? '').toString().trim();
      final botMsg = PonteAssistenteMensagem(
        id: 'b_live_${DateTime.now().millisecondsSinceEpoch}',
        isUser: false,
        texto: answerText,
        acao: actionName.isNotEmpty && actionName != 'null' ? actionName : null,
        parametros: data['parametros'] is Map
            ? Map<String, dynamic>.from(data['parametros'] as Map)
            : const {},
        requerConfirmacao: data['requer_confirmacao'] == true,
        estagio: 'gemini_live',
      );
      engine.history.add(botMsg);
      if (autoSpeak && answerText.isNotEmpty) {
        await engine.speakText(api, answerText);
      }
      return botMsg;
    }

    engine.history.removeWhere((m) => m.id == userMsg.id);
    return engine.ask(api, cleanPrompt);
  }
}
