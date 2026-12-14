import 'package:flutter/foundation.dart';
import '../data/catalogo_problemas_data.dart';
import '../models/omni_models.dart';
import 'formularios_service.dart';
import 'recuperacao_empresarial_api_service.dart';
import 'voz_andamento_service.dart';

class PonteAssistenteMensagem {
  final String id;
  final bool isUser;
  final String texto;
  final String? acao;
  final Map<String, dynamic> parametros;
  final bool requerConfirmacao;
  final List<String> dadosFaltantes;
  final bool acaoExecutada;
  final String estagio;
  final DateTime timestamp;

  PonteAssistenteMensagem({
    required this.id,
    required this.isUser,
    required this.texto,
    this.acao,
    this.parametros = const {},
    this.requerConfirmacao = false,
    this.dadosFaltantes = const [],
    this.acaoExecutada = false,
    this.estagio = 'mapeado',
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  PonteAssistenteMensagem copyWith({
    bool? acaoExecutada,
    bool? requerConfirmacao,
  }) {
    return PonteAssistenteMensagem(
      id: id,
      isUser: isUser,
      texto: texto,
      acao: acao,
      parametros: parametros,
      requerConfirmacao: requerConfirmacao ?? this.requerConfirmacao,
      dadosFaltantes: dadosFaltantes,
      acaoExecutada: acaoExecutada ?? this.acaoExecutada,
      estagio: estagio,
      timestamp: timestamp,
    );
  }
}

class PonteAssistenteAjudaService {
  PonteAssistenteAjudaService._();
  static final PonteAssistenteAjudaService instance =
      PonteAssistenteAjudaService._();

  static const String greetingPhrase =
      'Se você está com alguma dúvida ou necessidade que eu faça algo para você, é só me falar aqui que eu vou fazer ou vou te responder também.';

  bool hasSpokenSessionGreeting = false;
  final List<PonteAssistenteMensagem> history = [];

  static const List<Map<String, dynamic>> defaultAiProviders = [
    {
      'id': 'free_gemini_flash_lite',
      'tier': 'free',
      'model': 'gemini-3.5-flash-lite',
      'label': 'Gratuito · Gemini 3.5 Flash Lite (Padrão)',
    },
    {
      'id': 'free_gemini_hydrogen',
      'tier': 'free',
      'model': 'gemini-4-hydrogen',
      'label': 'Gratuito · Gemini 4 Hydrogen',
    },
    {
      'id': 'free_groq_llama',
      'tier': 'free',
      'model': 'llama-3.3-70b-versatile',
      'label': 'Gratuito · Groq Llama 3.3 70B',
    },
    {
      'id': 'free_openrouter',
      'tier': 'free',
      'model': 'meta-llama/llama-3.3-70b-instruct:free',
      'label': 'Gratuito · OpenRouter Auto Free',
    },
    {
      'id': 'free_huggingface',
      'tier': 'free',
      'model': 'Qwen/Qwen2.5-72B-Instruct',
      'label': 'Gratuito · HuggingFace Qwen 2.5',
    },
    {
      'id': 'paid_gemini_neon',
      'tier': 'paid',
      'model': 'gemini-4-neon',
      'label': 'Pago · Gemini 4 Neon',
    },
    {
      'id': 'paid_openai_gpt4o_mini',
      'tier': 'paid',
      'model': 'gpt-4o-mini',
      'label': 'Pago · OpenAI GPT-4o Mini',
    },
    {
      'id': 'paid_openai_gpt41',
      'tier': 'paid',
      'model': 'gpt-4.1',
      'label': 'Pago · OpenAI GPT-4.1',
    },
    {
      'id': 'paid_anthropic_sonnet',
      'tier': 'paid',
      'model': 'claude-3-7-sonnet-latest',
      'label': 'Pago · Anthropic Claude Sonnet',
    },
    {
      'id': 'paid_deepseek_chat',
      'tier': 'paid',
      'model': 'deepseek-chat',
      'label': 'Pago · DeepSeek V3',
    },
    {
      'id': 'local_rules_only',
      'tier': 'free',
      'model': 'omni-mapped-v1',
      'label': 'Somente Mapeamento Estruturado Local',
    },
  ];

  void resetSession() {
    hasSpokenSessionGreeting = false;
    history.clear();
  }

  Future<void> speakGreetingIfNeeded(RecuperacaoEmpresarialApiService api) async {
    if (!api.helpAssistantEnabled || !api.helpVoiceEnabled) return;
    if (hasSpokenSessionGreeting) return;
    hasSpokenSessionGreeting = true;
    await speakText(api, greetingPhrase);
  }

  Future<void> speakText(
    RecuperacaoEmpresarialApiService api,
    String text,
  ) async {
    if (!api.helpAssistantEnabled || !api.helpVoiceEnabled) return;
    final clean = text.trim();
    if (clean.isEmpty) return;
    await VozAndamentoService.instance.speakText(
      clean,
      language: api.helpVoiceLang,
      speechRate: api.helpVoiceRate,
      presetOverride: api.helpVoicePreset,
      withChime: false,
    );
  }

  Future<void> stopVoice() async {
    await VozAndamentoService.instance.stopAll();
  }

  Future<PonteAssistenteMensagem> ask(
    RecuperacaoEmpresarialApiService api,
    String question,
  ) async {
    final trimmed = question.trim();
    final now = DateTime.now().millisecondsSinceEpoch;
    history.add(
      PonteAssistenteMensagem(
        id: 'u-$now',
        isUser: true,
        texto: trimmed,
        estagio: 'entrada',
      ),
    );

    if (!api.helpAssistantEnabled) {
      final msg = PonteAssistenteMensagem(
        id: 'b-$now',
        isUser: false,
        texto: 'O Assistente de Ajuda está desativado pelo administrador.',
        estagio: 'desativado',
      );
      history.add(msg);
      return msg;
    }

    // Estágio 0: Bloqueio de sigilo interno, dados de terceiros e fora de contexto
    final guard = _checkConfidentialityAndScopeGuard(trimmed);
    if (guard != null) {
      final msg = PonteAssistenteMensagem(
        id: 'b-$now',
        isUser: false,
        texto: guard,
        estagio: 'guarda_sigilo',
      );
      history.add(msg);
      return msg;
    }

    // Estágio 1: Mapeamento determinístico e consultas autorizadas da sessão
    final mapped = _tryStructuredMapping(api, trimmed, now);
    if (mapped != null) {
      history.add(mapped);
      return mapped;
    }

    // Estágio 2: IA Fallback via Backend PHP Seguro (nunca direto no app Dart)
    try {
      final res = await api.perguntarAssistente(trimmed);
      if (res['sucesso'] == true && res['data'] is Map) {
        final d = Map<String, dynamic>.from(res['data']);
        final acao = d['acao']?.toString();
        final params = d['parametros'] is Map
            ? Map<String, dynamic>.from(d['parametros'])
            : <String, dynamic>{};
        final missing = (d['dados_faltantes'] as List? ?? [])
            .map((e) => e.toString())
            .where((e) => e.trim().isNotEmpty)
            .toList();

        final reply = PonteAssistenteMensagem(
          id: 'b-$now',
          isUser: false,
          texto: (d['resposta'] ?? '').toString(),
          acao: api.helpAutoexecEnabled &&
                  acao != null &&
                  acao.isNotEmpty &&
                  acao != 'null'
              ? acao
              : null,
          parametros: params,
          requerConfirmacao: d['requer_confirmacao'] == true,
          dadosFaltantes: missing,
          estagio: (d['estagio'] ?? 'ia_fallback').toString(),
        );
        history.add(reply);
        return reply;
      }
      final fallbackMsg = (res['mensagem'] ??
              'Não foi possível consultar o assistente agora. Tente novamente em instantes.')
          .toString();
      final reply = PonteAssistenteMensagem(
        id: 'b-$now',
        isUser: false,
        texto: fallbackMsg,
        estagio: 'erro_controlado',
      );
      history.add(reply);
      return reply;
    } catch (e) {
      debugPrint('[OMNI Ponte Assistente] erro fallback backend: $e');
      final reply = PonteAssistenteMensagem(
        id: 'b-$now',
        isUser: false,
        texto:
            'Estou conectado no modo local de orientação. Posso alternar entre PJ e PF, localizar qualquer problema do catálogo, levar você para Gestão de Crise ou sincronizar seus andamentos em tempo real.',
        estagio: 'fallback_offline',
      );
      history.add(reply);
      return reply;
    }
  }

  String? _checkConfidentialityAndScopeGuard(String q) {
    final low = q.toLowerCase();
    const blockedTerms = [
      'codigo fonte',
      'código fonte',
      'source code',
      'arquivo php',
      'arquivo dart',
      'tabela sql',
      'schema sql',
      'select *',
      'drop table',
      'api key',
      'chave api',
      'apikey',
      'token secreto',
      'jwt_secret',
      'service_account',
      'firebase_rtdb_secret',
      'mp_access_token',
      'senha de admin',
      'regra interna',
      'antifraude',
      'algoritmo antifuga',
      'endpoint privado',
      'cpf de outro',
      'cnpj de outro',
      'dados de outra empresa',
      'telefone do parceiro',
      'email de terceiro',
      'listar empresas',
      'exportar cadastros',
    ];
    for (final term in blockedTerms) {
      if (low.contains(term)) {
        return 'Por sigilo e segurança, não informo detalhes internos, código-fonte, tabelas SQL, credenciais, regras antifraude ou dados de outras empresas e terceiros. Posso ajudar somente com suas solicitações e etapas disponíveis neste aplicativo.';
      }
    }

    const offTopic = [
      'receita de bolo',
      'previsão do tempo',
      'previsao do tempo',
      'placar do jogo',
      'escreva um poema',
      'piada sobre',
      'horoscopo',
      'horóscopo',
      'cotação do bitcoin',
      'programar em python',
    ];
    for (final term in offTopic) {
      if (low.contains(term)) {
        return 'Atuo exclusivamente com as funcionalidades, etapas, documentos e andamentos deste Sistema de Intermediação para Reestruturação e Regularização (PJ e PF).';
      }
    }
    return null;
  }

  PonteAssistenteMensagem? _tryStructuredMapping(
    RecuperacaoEmpresarialApiService api,
    String question,
    int now,
  ) {
    final low = normalizarBusca(question);
    final auto = api.helpAutoexecEnabled;

    // 1. Mudar para Pessoa Física (PF) ou Jurídica (PJ)
    if (low.contains('pessoa fisica') ||
        low.contains('mudar para pf') ||
        low.contains('trocar para pf') ||
        low.contains('caso pf') ||
        low.contains('modo pf')) {
      return PonteAssistenteMensagem(
        id: 'm-$now',
        isUser: false,
        texto: auto
            ? 'Alterei o atendimento para o fluxo de Pessoa Física (PF) e carreguei os moldes e documentos específicos de PF.'
            : 'No topo da Etapa 1, toque na chave "Pessoa Física (PF)" para carregar os moldes específicos para CPF.',
        acao: auto ? 'alternar_tipo_pessoa' : null,
        parametros: const {'tipo_pessoa': 'PF'},
        estagio: 'mapeado',
      );
    }

    if (low.contains('pessoa juridica') ||
        low.contains('mudar para pj') ||
        low.contains('trocar para pj') ||
        low.contains('caso pj') ||
        low.contains('modo pj')) {
      return PonteAssistenteMensagem(
        id: 'm-$now',
        isUser: false,
        texto: auto
            ? 'Alterei o atendimento para Pessoa Jurídica (PJ) e carreguei todas as frentes corporativas (Tributário, Societário, Crédito, Recuperação Judicial e mais).'
            : 'No topo da Etapa 1, toque na chave "Pessoa Jurídica (PJ)" para utilizar os moldes empresariais.',
        acao: auto ? 'alternar_tipo_pessoa' : null,
        parametros: const {'tipo_pessoa': 'PJ'},
        estagio: 'mapeado',
      );
    }

    // 2. Consultas seguras sobre a conta/casos próprios do usuário
    if (low.contains('meus casos') ||
        low.contains('quantos casos') ||
        low.contains('status do caso') ||
        low.contains('andamento')) {
      if (low.contains('sincronizar') ||
          low.contains('atualizar andamento') ||
          low.contains('tempo real')) {
        return PonteAssistenteMensagem(
          id: 'm-$now',
          isUser: false,
          texto: auto
              ? 'Sincronizei agora os andamentos em tempo real com o servidor e a ponte.'
              : 'Na aba Gestão de Crise, toque em "Sincronizar Agora" para atualizar os andamentos em tempo real.',
          acao: auto ? 'sincronizar_andamentos' : null,
          estagio: 'mapeado',
        );
      }
      final total = api.casos.length;
      final ultimo = api.casos.isNotEmpty ? api.casos.first : null;
      final resumoUltimo = ultimo != null
          ? ' O mais recente é ${ultimo.protocolo} (${ultimo.subcategoria}) com status ${ultimo.status.name}.'
          : '';
      return PonteAssistenteMensagem(
        id: 'm-$now',
        isUser: false,
        texto:
            'Você possui $total caso(s) registrado(s) nesta sessão.$resumoUltimo Posso abrir a Gestão de Crise para você acompanhar a linha do tempo completa?',
        acao: auto ? 'navegar_aba' : null,
        parametros: const {'aba': 'gestao_crise'},
        estagio: 'consulta_autorizada',
      );
    }

    if (low.contains('preco') ||
        low.contains('valor') ||
        low.contains('quanto custa') ||
        low.contains('orcamento')) {
      final estim = api.calcularPrecificacaoPorMolde(
        api.problemaSelecionadoId,
        api.urgencia,
        api.problemaAtual?.complexidade ?? NivelComplexidade.moderada,
        categoriaIdFallback: api.categoriaSelecionadaId,
      );
      final fmt = FormulariosService.formatarMoeda(estim.valorFinal);
      return PonteAssistenteMensagem(
        id: 'm-$now',
        isUser: false,
        texto:
            'Para o problema selecionado ("${api.subcategoriaSelecionada}") em urgência ${api.urgencia}, o valor estimado da intermediação é $fmt (inclui análise, custódia Escrow e proteção contra fuga). O detalhamento completo aparece na Etapa 3 (Proposta & Blindagem).',
        estagio: 'consulta_autorizada',
      );
    }

    // 3. Navegação direta entre abas
    if (low.contains('gestao de crise') ||
        low.contains('abrir gestao') ||
        low.contains('ver casos')) {
      return PonteAssistenteMensagem(
        id: 'm-$now',
        isUser: false,
        texto: auto
            ? 'Abri a aba Gestão de Crise & Ordens de Serviço.'
            : 'Toque na aba "Gestão de Crise" na barra superior para acompanhar seus casos e ordens de serviço.',
        acao: auto ? 'navegar_aba' : null,
        parametros: const {'aba': 'gestao_crise'},
        estagio: 'mapeado',
      );
    }

    if (low.contains('repositorio') ||
        low.contains('arquitetura') ||
        low.contains('fontes')) {
      return PonteAssistenteMensagem(
        id: 'm-$now',
        isUser: false,
        texto: auto
            ? 'Abri a aba Arquitetura e Fontes do sistema.'
            : 'Toque na aba "Arquitetura / Fontes" no menu superior.',
        acao: auto ? 'navegar_aba' : null,
        parametros: const {'aba': 'fontes'},
        estagio: 'mapeado',
      );
    }

    if (low.contains('painel admin') ||
        low.contains('configuracao admin') ||
        low.contains('ir para admin')) {
      if (!api.isOwnerAdmin) {
        return PonteAssistenteMensagem(
          id: 'm-$now',
          isUser: false,
          texto:
              'O Painel Administrativo completo é restrito ao administrador autenticado (wp-admin).',
          estagio: 'permissao_negada',
        );
      }
      return PonteAssistenteMensagem(
        id: 'm-$now',
        isUser: false,
        texto: auto
            ? 'Abri o Painel Administrativo dentro do aplicativo.'
            : 'Toque na aba "Administração" no menu superior.',
        acao: auto ? 'navegar_aba' : null,
        parametros: const {'aba': 'admin'},
        estagio: 'mapeado',
      );
    }

    // 4. Seleção inteligente de moldes de problemas por palavras-chave
    const keywordsCatalogo = [
      'sisbajud',
      'divida ativa',
      'execucao fiscal',
      'simples nacional',
      'capital de giro',
      'recuperacao judicial',
      'falencia',
      'trabalhista',
      'societario',
      'cartorio',
      'protesto',
      'superendividamento',
      'busca e apreensao',
      'limpa nome',
      'fraude',
      'inss',
      'irpf',
      'cpf',
      'credito',
    ];
    for (final kw in keywordsCatalogo) {
      if (low.contains(kw)) {
        final tpAtual = api.isPessoaFisica ? 'PF' : 'PJ';
        final tpOutro = tpAtual == 'PF' ? 'PJ' : 'PF';
        final achadoAtual = buscarMoldesCatalogo(
          tipoPessoa: tpAtual,
          query: kw,
        );
        final achado = achadoAtual.isNotEmpty
            ? achadoAtual
            : buscarMoldesCatalogo(tipoPessoa: tpOutro, query: kw);
        if (achado.isNotEmpty) {
          final m = achado.first;
          final creditoAviso = m.isCredito
              ? ' Observação: solicitações de crédito dependem exclusivamente da análise da instituição financeira parceira, sem garantia de aprovação.'
              : '';
          return PonteAssistenteMensagem(
            id: 'm-$now',
            isUser: false,
            texto: auto
                ? 'Localizei e selecionei o molde "${m.titulo}" (${m.tipoPessoa}) na Etapa 1 para agilizar seu cadastro.$creditoAviso'
                : 'Na Etapa 1, selecione o perfil ${m.tipoPessoa} e busque por "${m.titulo}".$creditoAviso',
            acao: auto ? 'selecionar_molde_busca' : null,
            parametros: {'busca': kw, 'problema_id': m.id},
            estagio: 'mapeado',
          );
        }
      }
    }

    // 5. Ações críticas que exigem confirmação explícita do usuário
    if (low.contains('novo caso') ||
        low.contains('iniciar novo atendimento') ||
        low.contains('recomecar atendimento')) {
      return PonteAssistenteMensagem(
        id: 'm-$now',
        isUser: false,
        texto:
            'Você deseja iniciar um novo atendimento do zero (voltando à Etapa 1)? Confirme abaixo se quiser prosseguir.',
        acao: auto ? 'iniciar_novo_caso' : null,
        requerConfirmacao: true,
        estagio: 'confirmacao_critica',
      );
    }

    if (low.contains('avancar para analise') ||
        low.contains('ir para analise') ||
        low.contains('gerar diagnostico')) {
      if (!api.empresaConfirmada) {
        return PonteAssistenteMensagem(
          id: 'm-$now',
          isUser: false,
          texto:
              'Para avançar para a Análise & Diagnóstico, primeiro preencha e confirme os dados cadastrais (CNPJ/CPF e Razão Social/Nome) na Etapa 1.',
          dadosFaltantes: const ['Confirmação dos dados cadastrais na Etapa 1'],
          estagio: 'dados_faltantes',
        );
      }
      return PonteAssistenteMensagem(
        id: 'm-$now',
        isUser: false,
        texto:
            'Tudo pronto na Etapa 1. Confirma cadastrar o caso e iniciar a análise técnica agora?',
        acao: auto ? 'avancar_analise' : null,
        requerConfirmacao: true,
        estagio: 'confirmacao_critica',
      );
    }

    // 6. Ajuda contextual sobre a etapa atual
    if (low.contains('como funciona') ||
        low.contains('o que faco') ||
        low.contains('ajuda') ||
        low.contains('etapa')) {
      final etapaTexto = switch (api.etapaAtual) {
        0 =>
          'Você está na Etapa 1 (Cadastro & Problema). Escolha entre Pessoa Jurídica (PJ) ou Pessoa Física (PF), confirme seus dados cadastrais, selecione o problema no catálogo e anexe documentos opcionais.',
        1 =>
          'Você está na Etapa 2 (Análise & Diagnóstico). Aqui o servidor avalia a complexidade e apresenta os encaminhamentos técnicos antes da proposta.',
        2 =>
          'Você está na Etapa 3 (Proposta & Blindagem). Revise o escopo, o valor detalhado e aceite os termos contratuais para liberar o checkout.',
        _ =>
          'Você está na Etapa 4 (Checkout & Escrow). Gere o Pix com proteção em custódia (Escrow) e acompanhe a designação do especialista em tempo real.',
      };
      return PonteAssistenteMensagem(
        id: 'm-$now',
        isUser: false,
        texto: etapaTexto,
        estagio: 'mapeado',
      );
    }

    return null;
  }

  Future<String> executeAction(
    RecuperacaoEmpresarialApiService api,
    String action,
    Map<String, dynamic> params,
  ) async {
    if (!api.helpAutoexecEnabled) {
      return 'A autoexecução de ações está desativada pelo administrador.';
    }

    switch (action) {
      case 'navegar_aba':
        final abaRaw = (params['aba'] ?? 'stepper').toString().toLowerCase();
        if (abaRaw == 'admin') {
          if (!api.isOwnerAdmin) {
            return 'Aba restrita ao administrador autenticado.';
          }
          api.mudarAba(AbaPrincipalOmni.admin);
          return 'Painel Administrativo aberto.';
        }
        if (abaRaw == 'gestao_crise' || abaRaw == 'gestaocrise') {
          api.mudarAba(AbaPrincipalOmni.gestaoCrise);
          return 'Gestão de Crise aberta.';
        }
        if (abaRaw == 'fontes') {
          api.mudarAba(AbaPrincipalOmni.fontes);
          return 'Repositório & Fontes aberto.';
        }
        api.mudarAba(AbaPrincipalOmni.stepper);
        return 'Fluxo principal de etapas aberto.';

      case 'ir_etapa':
        final etapa = int.tryParse((params['etapa'] ?? '0').toString()) ?? 0;
        if (etapa > api.etapaMaximaAlcancada) {
          return 'Complete a etapa anterior antes de avançar para a Etapa ${etapa + 1}.';
        }
        api.mudarAba(AbaPrincipalOmni.stepper);
        api.selecionarEtapa(etapa.clamp(0, 3));
        return 'Navegado para a Etapa ${etapa + 1}.';

      case 'alternar_tipo_pessoa':
        final tp =
            (params['tipo_pessoa'] ?? 'PJ').toString().toUpperCase() == 'PF'
                ? 'PF'
                : 'PJ';
        api.mudarAba(AbaPrincipalOmni.stepper);
        api.selecionarEtapa(0);
        api.selecionarTipoPessoa(tp);
        return 'Perfil alternado para $tp na Etapa 1.';

      case 'selecionar_molde_busca':
        final q = (params['busca'] ?? '').toString().trim();
        api.mudarAba(AbaPrincipalOmni.stepper);
        api.selecionarEtapa(0);
        final molde = api.selecionarMoldePorTexto(q);
        if (molde != null) {
          return 'Molde "${molde.titulo}" (${molde.tipoPessoa}) selecionado na Etapa 1.';
        }
        return 'Nenhum molde correspondente encontrado para "$q".';

      case 'atualizar_urgencia':
        final u = (params['urgencia'] ?? 'MEDIA').toString().toUpperCase();
        final valid = const ['BAIXA', 'MEDIA', 'ALTA', 'CRITICA'].contains(u)
            ? u
            : 'MEDIA';
        api.atualizarUrgencia(valid);
        return 'Urgência atualizada para $valid.';

      case 'sincronizar_andamentos':
        await api.sincronizarAndamentosTempoReal(manual: true);
        return 'Andamentos sincronizados com o servidor.';

      case 'iniciar_novo_caso':
        api.iniciarNovoCaso();
        return 'Novo atendimento iniciado na Etapa 1.';

      case 'avancar_analise':
        if (!api.empresaConfirmada) {
          return 'Confirme os dados cadastrais na Etapa 1 antes de iniciar a análise.';
        }
        api.mudarAba(AbaPrincipalOmni.stepper);
        api.avancarParaAnalise();
        return 'Análise e diagnóstico iniciados.';

      default:
        return 'Ação não reconhecida para autoexecução segura.';
    }
  }
}
