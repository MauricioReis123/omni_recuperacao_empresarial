import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/compilance_service.dart';
import '../services/entitlements_and_billing_service.dart';
import '../services/help_service.dart';
import '../theme/omni_theme.dart';
import '../tools/assistente_ajuda_service.dart';
import '../tools/recuperacao_empresarial_api_service.dart';

/// Botão flutuante plugável do Assistente de Ajuda Inteligente do Ponte Flutter.
/// Fica 100% oculto quando desativado no Painel WP Admin deste aplicativo.
class PonteAssistenteTriggerButton extends StatelessWidget {
  const PonteAssistenteTriggerButton({super.key});

  @override
  Widget build(BuildContext context) {
    final enabled = context.select<RecuperacaoEmpresarialApiService, bool>(
      (api) => api.helpAssistantEnabled,
    );
    if (!enabled) {
      return const SizedBox.shrink();
    }

    return FloatingActionButton.extended(
      heroTag: 'omni_ponte_assistente_ajuda_fab',
      backgroundColor: OmniTheme.neonPrimary,
      foregroundColor: OmniTheme.darkBg,
      elevation: 6,
      onPressed: () => showPonteAssistenteModal(context),
      icon: const Icon(Icons.support_agent_rounded, size: 20),
      label: const Text(
        'Ajuda IA',
        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
      ),
    );
  }
}

Future<void> showPonteAssistenteModal(BuildContext context) async {
  final api = context.read<RecuperacaoEmpresarialApiService>();
  if (!api.helpAssistantEnabled) return;

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => const _PonteAssistenteModalBody(),
  );
}

class _PonteAssistenteModalBody extends StatefulWidget {
  const _PonteAssistenteModalBody();

  @override
  State<_PonteAssistenteModalBody> createState() =>
      _PonteAssistenteModalBodyState();
}

class _PonteAssistenteModalBodyState extends State<_PonteAssistenteModalBody> {
  final TextEditingController _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  bool _sending = false;
  bool _liveMode = false;
  int _remainingLiveTurns = 8;
  final PonteAssistenteAjudaService _svc = PonteAssistenteAjudaService.instance;

  @override
  void initState() {
    super.initState();
    _liveMode = OmniRecHelpService.instance.liveModeActive;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final api = context.read<RecuperacaoEmpresarialApiService>();
      if (!api.helpAssistantEnabled) {
        Navigator.of(context).pop();
        return;
      }
      final q = await OmniRecEntitlementsAndBillingService.instance
          .checkLiveAiQuota(isOwnerAdmin: api.isOwnerAdmin);
      if (mounted) {
        setState(() => _remainingLiveTurns = q.remainingTurns);
      }
      if (_svc.history.isEmpty) {
        setState(() {
          _svc.history.add(
            PonteAssistenteMensagem(
              id: 'welcome-ponte',
              isUser: false,
              texto: PonteAssistenteAjudaService.greetingPhrase,
              estagio: 'saudacao',
            ),
          );
        });
      }
      await _svc.speakGreetingIfNeeded(api);
    });
  }

  @override
  void dispose() {
    unawaited(_svc.stopVoice());
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _toggleLiveMode() async {
    final api = context.read<RecuperacaoEmpresarialApiService>();
    final next = !_liveMode;
    OmniRecHelpService.instance.liveModeActive = next;
    final q = await OmniRecEntitlementsAndBillingService.instance
        .checkLiveAiQuota(isOwnerAdmin: api.isOwnerAdmin);
    if (!mounted) return;
    setState(() {
      _liveMode = next;
      _remainingLiveTurns = q.remainingTurns;
    });
    if (next && api.helpVoiceEnabled) {
      await _svc.speakText(
        api,
        'Modo interativo ao vivo ativado. Pode perguntar sobre qualquer etapa PJ ou PF.',
      );
    } else if (!next) {
      await _svc.stopVoice();
    }
  }

  Future<void> _openResourcesDialog() async {
    final api = context.read<RecuperacaoEmpresarialApiService>();
    final uid = (api.usuarioAtual?['id'] ?? api.empresa.id).toString();
    final email = (api.usuarioAtual?['email'] ?? api.empresa.email).toString();
    await OmniRecCompilanceService.instance.showInteractiveUpgradeSheet(
      context,
      usuarioId: uid,
      email: email,
      countryCode: api.empresa.paisCodigo,
    );
  }

  Future<void> _sendQuestion([String? overrideText]) async {
    final text = (overrideText ?? _inputCtrl.text).trim();
    if (text.isEmpty || _sending) return;

    final api = context.read<RecuperacaoEmpresarialApiService>();
    if (!api.helpAssistantEnabled) return;

    if (overrideText == null) _inputCtrl.clear();
    setState(() => _sending = true);
    _scrollToBottom();

    final PonteAssistenteMensagem reply;
    if (_liveMode) {
      reply = await OmniRecHelpService.instance.askLiveConversation(
        api: api,
        prompt: text,
        routeId: 'etapa_${api.etapaAtual + 1}',
        screenTitle: 'Etapa ${api.etapaAtual + 1} (${api.empresa.tipoPessoa})',
        autoSpeak: api.helpVoiceEnabled,
      );
      final q = await OmniRecEntitlementsAndBillingService.instance
          .checkLiveAiQuota(isOwnerAdmin: api.isOwnerAdmin);
      if (mounted) {
        setState(() => _remainingLiveTurns = q.remainingTurns);
      }
    } else {
      reply = await _svc.ask(api, text);
    }

    if (!mounted) return;
    setState(() => _sending = false);
    _scrollToBottom();

    if (reply.acao != null &&
        reply.acao!.isNotEmpty &&
        !reply.requerConfirmacao &&
        api.helpAutoexecEnabled) {
      await _runAction(reply, confirmed: true);
    }
  }

  Future<void> _runAction(
    PonteAssistenteMensagem msg, {
    required bool confirmed,
  }) async {
    if (msg.acao == null || msg.acao!.isEmpty) return;
    final api = context.read<RecuperacaoEmpresarialApiService>();

    final feedback = await _svc.executeAction(
      api,
      msg.acao!,
      msg.parametros,
    );

    if (!mounted) return;
    final idx = _svc.history.indexWhere((m) => m.id == msg.id);
    if (idx != -1) {
      setState(() {
        _svc.history[idx] = _svc.history[idx].copyWith(
          acaoExecutada: true,
          requerConfirmacao: false,
        );
      });
    }
    if (feedback.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(feedback),
          backgroundColor: OmniTheme.darkSurface,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final api = context.watch<RecuperacaoEmpresarialApiService>();
    if (!api.helpAssistantEnabled) {
      return const SizedBox.shrink();
    }

    final voiceActive = api.helpVoiceEnabled;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      margin: EdgeInsets.only(bottom: bottomInset),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.84,
      ),
      decoration: const BoxDecoration(
        color: OmniTheme.cardBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        border: Border(
          top: BorderSide(color: OmniTheme.neonPrimary, width: 1.4),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 10, 10),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: OmniTheme.neonPrimary.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.support_agent_rounded,
                      color: OmniTheme.neonPrimary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Assistente Inteligente & Autoexecução',
                          style: OmniTheme.heading(
                            fontSize: 13.5,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          _liveMode
                              ? (api.isOwnerAdmin
                                  ? 'Modo Ao Vivo ativo · Admin sem limites'
                                  : 'Modo Ao Vivo ativo · $_remainingLiveTurns turno(s) hoje')
                              : 'Etapa ${api.etapaAtual + 1} · Perfil ${api.empresa.tipoPessoa}${api.helpAutoexecEnabled ? ' · Autoexecução Ativa' : ''}',
                          style: OmniTheme.mono(
                            fontSize: 10,
                            color: OmniTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _toggleLiveMode,
                    style: TextButton.styleFrom(
                      backgroundColor: _liveMode
                          ? OmniTheme.neonPrimary
                          : OmniTheme.inputBg,
                      foregroundColor:
                          _liveMode ? OmniTheme.darkBg : OmniTheme.neonPrimary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                    ),
                    icon: Icon(
                      _liveMode ? Icons.graphic_eq : Icons.mic_none_rounded,
                      size: 15,
                    ),
                    label: Text(
                      _liveMode ? 'Ao Vivo ON' : 'Ao Vivo',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Recursos & Planos Opcionais',
                    onPressed: _openResourcesDialog,
                    icon: const Icon(Icons.auto_awesome_outlined, color: OmniTheme.neonPrimary, size: 19),
                  ),
                  if (voiceActive)
                    IconButton(
                      tooltip: 'Parar fala',
                      icon: const Icon(
                        Icons.stop_circle_outlined,
                        color: OmniTheme.textSecondary,
                      ),
                      onPressed: _svc.stopVoice,
                    ),
                  IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      color: OmniTheme.textSecondary,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: OmniTheme.slateBorder),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  _suggestionChip('Como funciona esta etapa?'),
                  const SizedBox(width: 8),
                  _suggestionChip('Mudar para Pessoa Física (PF)'),
                  const SizedBox(width: 8),
                  _suggestionChip('Abrir Gestão de Crise'),
                  const SizedBox(width: 8),
                  _suggestionChip('Sincronizar andamentos agora'),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: _scrollCtrl,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                itemCount: _svc.history.length + (_sending ? 1 : 0),
                itemBuilder: (_, idx) {
                  if (_sending && idx == _svc.history.length) {
                    return const Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.all(10),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: OmniTheme.neonPrimary,
                              ),
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Analisando solicitação...',
                              style: TextStyle(
                                color: OmniTheme.textMuted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  return _buildBubble(_svc.history[idx], voiceActive);
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              decoration: const BoxDecoration(
                color: OmniTheme.deepestBg,
                border: Border(top: BorderSide(color: OmniTheme.slateBorder)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputCtrl,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendQuestion(),
                      style: OmniTheme.body(fontSize: 13, color: Colors.white),
                      decoration: InputDecoration(
                        hintText: _liveMode
                            ? 'Converse ao vivo sobre sua demanda PJ ou PF...'
                            : 'Pergunte uma dúvida ou peça para executar uma ação...',
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: OmniTheme.neonPrimary,
                      foregroundColor: OmniTheme.darkBg,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                    onPressed: _sending ? null : () => _sendQuestion(),
                    child: const Icon(Icons.send_rounded, size: 18),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _suggestionChip(String text) {
    return ActionChip(
      backgroundColor: OmniTheme.inputBg,
      side: const BorderSide(color: OmniTheme.slateBorder),
      label: Text(
        text,
        style: OmniTheme.body(fontSize: 11.5, color: OmniTheme.textSecondary),
      ),
      onPressed: () => _sendQuestion(text),
    );
  }

  Widget _buildBubble(PonteAssistenteMensagem msg, bool voiceActive) {
    final api = context.read<RecuperacaoEmpresarialApiService>();
    final isUser = msg.isUser;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        constraints: const BoxConstraints(maxWidth: 460),
        decoration: BoxDecoration(
          color: isUser
              ? OmniTheme.neonPrimary.withOpacity(0.16)
              : OmniTheme.inputBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isUser
                ? OmniTheme.neonPrimary.withOpacity(0.55)
                : OmniTheme.slateBorder,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    msg.texto,
                    style: OmniTheme.body(
                      fontSize: 12.5,
                      color: Colors.white,
                      height: 1.4,
                    ),
                  ),
                ),
                if (!isUser && voiceActive) ...[
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: () => _svc.speakText(api, msg.texto),
                    borderRadius: BorderRadius.circular(8),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(
                        Icons.volume_up_rounded,
                        size: 18,
                        color: OmniTheme.neonPrimary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            if (!isUser && msg.estagio == 'cota_live_atingida') ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _openResourcesDialog,
                icon: const Icon(Icons.bolt_rounded, size: 15),
                label: const Text(
                  'Ampliar turnos ao vivo',
                  style: TextStyle(fontSize: 11),
                ),
              ),
            ],
            if (!isUser && msg.dadosFaltantes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Faltam: ${msg.dadosFaltantes.join(', ')}',
                style: OmniTheme.mono(fontSize: 11, color: OmniTheme.amber),
              ),
            ],
            if (!isUser &&
                msg.acao != null &&
                msg.acao!.isNotEmpty &&
                msg.requerConfirmacao &&
                !msg.acaoExecutada) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: OmniTheme.emerald,
                      foregroundColor: OmniTheme.darkBg,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                    ),
                    onPressed: () => _runAction(msg, confirmed: true),
                    icon: const Icon(Icons.check_rounded, size: 15),
                    label: const Text(
                      'Confirmar e Executar',
                      style:
                          TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () {
                      final idx = _svc.history.indexWhere((m) => m.id == msg.id);
                      if (idx != -1) {
                        setState(() {
                          _svc.history[idx] = _svc.history[idx].copyWith(
                            requerConfirmacao: false,
                          );
                        });
                      }
                    },
                    child: const Text(
                      'Cancelar',
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                ],
              ),
            ],
            if (!isUser && msg.acaoExecutada) ...[
              const SizedBox(height: 6),
              Text(
                '✓ Ação executada',
                style: OmniTheme.mono(fontSize: 10.5, color: OmniTheme.emerald),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
