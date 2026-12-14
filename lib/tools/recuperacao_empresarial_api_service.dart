import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/omni_router_config.dart';
import '../data/catalogo_problemas_data.dart';
import '../data/termos_blindagem_juridica.dart';
import '../models/omni_models.dart';
import 'backends_service.dart';
import 'contratos_aceites_service.dart';
import 'i18n.dart';
import 'ponte_sincronizacao_service.dart';
import 'validadores_omni_service.dart';
import 'voz_andamento_service.dart';

class AndamentoTempoReal {
  final String id;
  final String protocolo;
  final String cnpjLimpo;
  final String indicadorStatus;
  final String statusCaso;
  final String origemAcao;
  final String especialidade;
  final String especialistaCodigo;
  final String especialistaRotulo;
  final String mensagem;
  final String textoVoz;
  final String criadoEm;
  final int timestamp;

  const AndamentoTempoReal({
    required this.id,
    required this.protocolo,
    this.cnpjLimpo = '',
    required this.indicadorStatus,
    required this.statusCaso,
    this.origemAcao = 'tempo_real',
    this.especialidade = 'Solução OMNI',
    this.especialistaCodigo = 'ESP-OMNI',
    this.especialistaRotulo = 'Especialista Homologado pela Plataforma OMNI',
    required this.mensagem,
    required this.textoVoz,
    required this.criadoEm,
    required this.timestamp,
  });

  factory AndamentoTempoReal.fromJson(Map<String, dynamic> json) {
    final msg = (json['mensagem'] ?? json['body'] ?? '').toString();
    final proto = (json['protocolo'] ?? '').toString();
    final ind = (json['indicadorStatus'] ??
            json['indicador_status'] ??
            'EM_EXECUCAO')
        .toString();
    final cod = (json['especialistaCodigo'] ??
            json['especialista_codigo'] ??
            'ESP-OMNI')
        .toString();
    final rot = (json['especialistaRotulo'] ??
            json['especialista_rotulo'] ??
            'Especialista Homologado OMNI · $cod')
        .toString();
    return AndamentoTempoReal(
      id: (json['id'] ??
              json['andamento_id'] ??
              'AND-${DateTime.now().millisecondsSinceEpoch}')
          .toString(),
      protocolo: proto,
      cnpjLimpo: (json['cnpjLimpo'] ?? json['cnpj_limpo'] ?? '').toString(),
      indicadorStatus: ind,
      statusCaso: (json['statusCaso'] ?? json['status_caso'] ?? 'EM_EXECUCAO')
          .toString(),
      origemAcao:
          (json['origemAcao'] ?? json['origem_acao'] ?? 'tempo_real').toString(),
      especialidade: (json['especialidade'] ?? 'Solução Corporativa').toString(),
      especialistaCodigo: cod,
      especialistaRotulo: rot,
      mensagem: msg,
      textoVoz: (json['textoVoz'] ??
              json['texto_voz'] ??
              'Atualização do protocolo $proto. Status: $ind. $msg')
          .toString(),
      criadoEm: (json['criadoEm'] ??
              json['criado_em'] ??
              DateTime.now().toIso8601String())
          .toString(),
      timestamp: (json['timestamp'] as num?)?.toInt() ??
          DateTime.now().millisecondsSinceEpoch,
    );
  }
}

enum AbaPrincipalOmni {
  stepper,
  gestaoCrise,
  admin,
  fontes,
}

class RecuperacaoEmpresarialApiService with ChangeNotifier {
  static const String _prefContasSalvasKey = 'omni_rec_saved_accounts_v1';
  static const String _prefUsuarioAtivoKey = 'omni_rec_active_user_v1';

  AbaPrincipalOmni abaPrincipal = AbaPrincipalOmni.stepper;
  PerfilVisaoOmni perfilVisaoAtivo = PerfilVisaoOmni.admin;
  int etapaAtual = 0; // 0: Problema, 1: Análise, 2: Proposta, 3: Checkout
  int etapaMaximaAlcancada = 0;
  double margemPadrao = 25;

  // Estado de Autenticação, Multi-conta, FCM e APIs Controladas pelo Servidor PHP
  bool sessaoInicializada = false;
  bool autenticado = false;
  bool modoOfflineIndependente = false;
  bool autenticando = false;
  bool isOwnerAdmin = false;
  bool contaBloqueada = false;
  String motivoBloqueio = '';
  String? authError;
  Map<String, dynamic>? usuarioAtual;
  List<Map<String, dynamic>> contasSalvas = [];
  String adminPanelUrl = '';
  String adminHandoffToken = '';
  String fcmTokenAtual = '';

  String aiApiMode = 'free_local';
  String translationApiMode = 'spinozza';
  String spinozzaEndpoint = '';
  String spinozzaModel = 'spinozza-translate-v2';
  String libreTranslateEndpoint = 'https://libretranslate.com/translate';
  String paymentApiMode = 'free_pix_interno';
  String geoApiMode = 'free_osm_viacep';
  String googleClientId = '';
  String motorAnaliseUtilizado = 'Servidor Seguro OMNI (Modo Gratuito)';

  String ttsEngineMode = 'free_device_tts';
  String selectedVoicePresetId = 'free_pt_br_padrao';
  List<Map<String, dynamic>> voiceCatalog =
      List<Map<String, dynamic>>.from(VozAndamentoService.defaultVoiceCatalog);
  bool vozMutada = false;
  bool beepAtivo = true;

  // Assistente de Ajuda Inteligente, Autoexecução Contextual & Voz (Plugável)
  bool helpAssistantEnabled = true;
  bool helpVoiceEnabled = true;
  bool helpAutoexecEnabled = true;
  String helpAiMode = 'free';
  String helpAiProvider = 'free_gemini_flash_lite';
  String helpAiModel = 'gemini-3.5-flash-lite';
  String helpVoiceMode = 'free';
  String helpVoicePreset = 'free_pt_br_padrao';
  String helpVoiceLang = 'pt-BR';
  double helpVoiceRate = 1.0;
  String helpStrictMode = 'rigoroso';
  List<Map<String, dynamic>> helpAiProviders = [];

  List<AndamentoTempoReal> andamentosTempoReal = [];
  AndamentoTempoReal? ultimoAlertaAndamento;
  final Set<String> _seenAndamentoIds = {};
  bool _realtimeSeeded = false;
  bool sincronizandoAndamentos = false;
  VoidCallback? onProtocolosAtualizados;

  bool empresaConfirmada = false;
  bool carregandoAnalise = false;
  bool registrandoAceite = false;
  bool processandoPagamento = false;
  int empresaRevision = 0;
  Timer? _syncTimer;
  Timer? _realtimeAndamentosTimer;

  Empresa empresa = Empresa.vazia();
  String frenteSelecionadaId = kCatalogoFrentesPJ.first.id;
  String problemaSelecionadoId = kCatalogoFrentesPJ.first.itens.first.id;
  String categoriaSelecionadaId =
      kCatalogoFrentesPJ.first.itens.first.categoria16Id;
  String subcategoriaSelecionada = kCatalogoFrentesPJ.first.itens.first.titulo;
  String urgencia = 'MEDIA'; // BAIXA | MEDIA | ALTA | CRITICA
  Map<String, String> respostasQuestionario = {};
  Map<String, RegraPrecificacaoMolde> regrasPrecificacao =
      gerarMoldesPrecificacaoPadrao();

  List<DocumentoAnexo> documentos = [];

  DiagnosticoResultado? diagnostico;
  String protocoloAtual = '';
  Precificacao precificacao = const Precificacao(
    custoPrestador: 0,
    custosAdministrativos: 0,
    taxasOperacionais: 0,
    tributosAplicaveis: 0,
    margemComercialPercentual: 25,
    margemComercialValor: 0,
    valorFinal: 0,
  );
  AceiteEletronico? aceiteAtual;

  List<CasoRecuperacao> casos = [];
  List<ParceiroSolucao> parceiros = [];
  List<CatalogoServicoItem> catalogoServicos = [];

  RecuperacaoEmpresarialApiService() {
    inicializarSessaoSalva();
    _syncTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) {
        if (autenticado && !modoOfflineIndependente) {
          carregarCasosRemotos();
        }
      },
    );
    _realtimeAndamentosTimer = Timer.periodic(
      const Duration(seconds: 6),
      (_) {
        if (autenticado && !modoOfflineIndependente) {
          sincronizarAndamentosTempoReal();
        }
      },
    );
  }

  void _onI18nChanged() {
    notifyListeners();
  }

  String tr(String ptBrText) => OmniI18nService.instance.tr(ptBrText);

  @override
  void dispose() {
    OmniI18nService.instance.removeListener(_onI18nChanged);
    _syncTimer?.cancel();
    _realtimeAndamentosTimer?.cancel();
    super.dispose();
  }

  // =========================================================================
  // CONFIGURAÇÃO DINÂMICA DE DOMÍNIO / SERVIDOR PHP (HTTP/HTTPS CACHE)
  // =========================================================================

  String get backendScheme => OmniBackendUniversal.configuredScheme;
  String get backendDomain => OmniBackendUniversal.configuredDomain;
  String get backendAjaxUrl => OmniBackendUniversal.urlAjaxBase;
  bool get hasCustomBackendDomain => OmniBackendUniversal.hasCustomDomain;

  Future<Map<String, String>> setBackendScheme(
    String scheme, {
    String? currentRawDomain,
  }) async {
    final res = await OmniBackendUniversal.setConfiguredScheme(
      scheme,
      currentRawDomain: currentRawDomain,
    );
    notifyListeners();
    return res;
  }

  Future<Map<String, String>> saveBackendDomain(
    String rawDomain, {
    String? scheme,
    bool prewarm = true,
  }) async {
    final res = await OmniBackendUniversal.saveConfiguredDomain(
      rawDomain,
      scheme: scheme,
      prewarm: prewarm,
    );
    notifyListeners();
    return res;
  }

  Future<Map<String, String>> resetBackendDomain() async {
    final res = await OmniBackendUniversal.resetConfiguredDomain();
    notifyListeners();
    return res;
  }

  Future<Map<String, dynamic>> testBackendDomain() async {
    final res = await OmniBackendUniversal.testRouterConnection();
    if (res['ok'] == true) {
      await carregarConfigPublicaRuntime();
    }
    notifyListeners();
    return res;
  }

  // =========================================================================
  // SESSÃO, LOGIN CREDENCIAIS, GOOGLE SIGN-IN, MULTI-CONTA, MODO OFFLINE & FCM
  // =========================================================================

  Future<void> inicializarSessaoSalva() async {
    try {
      await OmniBackendUniversal.loadConfiguredDomain();
      final prefs = await SharedPreferences.getInstance();
      final savedListRaw = prefs.getString(_prefContasSalvasKey);
      if (savedListRaw != null && savedListRaw.isNotEmpty) {
        final decoded = jsonDecode(savedListRaw);
        if (decoded is List) {
          contasSalvas = decoded
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
      }

      final token = await OmniBackendUniversal.loadSessionToken();
      final activeRaw = prefs.getString(_prefUsuarioAtivoKey);
      if (token != null && token.isNotEmpty) {
        final val = await OmniBackendUniversal.executar(
          targetMethod: 'autenticacao_validar_sessao',
          timeout: const Duration(seconds: 6),
        );
        if (val['sucesso'] == true) {
          if (activeRaw != null && activeRaw.isNotEmpty) {
            usuarioAtual = Map<String, dynamic>.from(jsonDecode(activeRaw));
          }
          isOwnerAdmin = val['is_owner'] == true;
          autenticado = true;
          modoOfflineIndependente = false;
          if (isOwnerAdmin) {
            perfilVisaoAtivo = PerfilVisaoOmni.admin;
          }
        } else if (val['codigo'] == 403) {
          contaBloqueada = true;
          motivoBloqueio =
              (val['mensagem'] ?? 'Conta empresarial bloqueada.').toString();
          await OmniBackendUniversal.definirTokenSessao(null);
        } else if (val['offline_fallback'] == true &&
            activeRaw != null &&
            activeRaw.isNotEmpty) {
          usuarioAtual = Map<String, dynamic>.from(jsonDecode(activeRaw));
          autenticado = true;
          modoOfflineIndependente = true;
        }
      }

      await OmniI18nService.instance.init();
      OmniI18nService.instance.removeListener(_onI18nChanged);
      OmniI18nService.instance.addListener(_onI18nChanged);
      if (empresa.paisCodigo.isEmpty || empresa.paisCodigo == 'BR') {
        empresa.paisCodigo = OmniI18nService.instance.confirmedCountryCode;
      }

      await VozAndamentoService.instance.init();
      vozMutada = VozAndamentoService.instance.muted;
      beepAtivo = VozAndamentoService.instance.beepEnabled;
      selectedVoicePresetId = VozAndamentoService.instance.selectedPresetId;
      ttsEngineMode = VozAndamentoService.instance.engineMode;

      await carregarConfigPublicaRuntime();
      if (autenticado && !modoOfflineIndependente) {
        unawaited(OmniBackendUniversal.flushOfflineOutbox());
        unawaited(carregarCasosRemotos());
        unawaited(carregarParceirosECatalogoRemotos());
        unawaited(carregarMoldesPrecificacaoRemotos());
        unawaited(sincronizarAndamentosTempoReal());
      }
    } catch (_) {}
    sessaoInicializada = true;
    notifyListeners();
  }

  Future<void> carregarConfigPublicaRuntime() async {
    try {
      final res = await OmniBackendUniversal.executar(
        targetMethod: 'config_publica_runtime',
        timeout: const Duration(seconds: 6),
      );
      if (res['sucesso'] == true && res['data'] is Map) {
        final data = Map<String, dynamic>.from(res['data']);
        aiApiMode = (data['ai_api_mode'] ?? aiApiMode).toString();
        translationApiMode =
            (data['translation_api_mode'] ?? translationApiMode).toString();
        spinozzaEndpoint =
            (data['spinozza_endpoint'] ?? spinozzaEndpoint).toString();
        spinozzaModel = (data['spinozza_model'] ?? spinozzaModel).toString();
        libreTranslateEndpoint =
            (data['libretranslate_endpoint'] ?? libreTranslateEndpoint)
                .toString();
        await OmniI18nService.instance
            .setTranslationProvider(translationApiMode, notify: false);
        paymentApiMode =
            (data['payment_api_mode'] ?? paymentApiMode).toString();
        geoApiMode = (data['geo_api_mode'] ?? geoApiMode).toString();
        googleClientId = (data['google_client_id'] ?? '').toString();

        if (data['tts_voice_catalog'] is List) {
          VozAndamentoService.instance
              .updateCatalogFromBackend(data['tts_voice_catalog'] as List);
          voiceCatalog = List<Map<String, dynamic>>.from(
            VozAndamentoService.instance.remoteVoiceCatalog,
          );
        }
        final remoteVoice = (data['tts_default_voice'] ?? '').toString();
        if (remoteVoice.isNotEmpty) {
          selectedVoicePresetId = remoteVoice;
          await VozAndamentoService.instance
              .setPresetVoice(remoteVoice, save: false);
          ttsEngineMode = VozAndamentoService.instance.engineMode;
        }
        _applyHelpAssistantConfigMap(data);

        if (data['panel_url'] != null &&
            data['panel_url'].toString().isNotEmpty) {
          adminPanelUrl = data['panel_url'].toString();
        }
        if (data['taxa_comissao_padrao'] != null) {
          final m = double.tryParse(data['taxa_comissao_padrao'].toString());
          if (m != null && m >= 10 && m <= 50) {
            margemPadrao = m;
          }
        }
        if (data['conta_bloqueada'] == true) {
          contaBloqueada = true;
          motivoBloqueio = (data['motivo_bloqueio'] ??
                  'Empresa bloqueada pelo Painel Administrativo.')
              .toString();
          autenticado = false;
          await OmniBackendUniversal.definirTokenSessao(null);
        }
        notifyListeners();
      }
    } catch (_) {}
  }

  void _applyHelpAssistantConfigMap(Map<String, dynamic> data) {
    if (data.containsKey('help_assistant_enabled')) {
      helpAssistantEnabled = data['help_assistant_enabled'] == true ||
          data['help_assistant_enabled']?.toString() == '1';
    }
    if (data.containsKey('help_voice_enabled')) {
      helpVoiceEnabled = data['help_voice_enabled'] == true ||
          data['help_voice_enabled']?.toString() == '1';
    }
    if (data.containsKey('help_autoexec_enabled')) {
      helpAutoexecEnabled = data['help_autoexec_enabled'] == true ||
          data['help_autoexec_enabled']?.toString() == '1';
    }
    if (data['help_ai_mode'] != null &&
        data['help_ai_mode'].toString().isNotEmpty) {
      helpAiMode = data['help_ai_mode'].toString();
    }
    if (data['help_ai_provider'] != null &&
        data['help_ai_provider'].toString().isNotEmpty) {
      helpAiProvider = data['help_ai_provider'].toString();
    }
    if (data['help_ai_model'] != null &&
        data['help_ai_model'].toString().isNotEmpty) {
      helpAiModel = data['help_ai_model'].toString();
    }
    if (data['help_voice_mode'] != null &&
        data['help_voice_mode'].toString().isNotEmpty) {
      helpVoiceMode = data['help_voice_mode'].toString();
    }
    if (data['help_voice_preset'] != null &&
        data['help_voice_preset'].toString().isNotEmpty) {
      helpVoicePreset = data['help_voice_preset'].toString();
    }
    if (data['help_voice_lang'] != null &&
        data['help_voice_lang'].toString().isNotEmpty) {
      helpVoiceLang = data['help_voice_lang'].toString();
    }
    if (data['help_voice_rate'] != null) {
      final r = double.tryParse(data['help_voice_rate'].toString());
      if (r != null) {
        helpVoiceRate = r.clamp(0.75, 1.35);
      }
    }
    if (data['help_strict_mode'] != null &&
        data['help_strict_mode'].toString().isNotEmpty) {
      helpStrictMode = data['help_strict_mode'].toString();
    }
    if (data['help_ai_providers'] is List) {
      helpAiProviders = (data['help_ai_providers'] as List)
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
  }

  Future<Map<String, dynamic>> saveAssistenteAdminConfig(
    Map<String, dynamic> payload,
  ) async {
    final res = await OmniBackendUniversal.executar(
      targetMethod: 'assistente_config_salvar',
      arguments: payload,
      timeout: const Duration(seconds: 12),
    );
    if (res['sucesso'] == true && res['data'] is Map) {
      _applyHelpAssistantConfigMap(Map<String, dynamic>.from(res['data']));
      await carregarConfigPublicaRuntime();
      notifyListeners();
    }
    return res;
  }

  Future<Map<String, dynamic>> perguntarAssistente(String pergunta) async {
    return OmniBackendUniversal.executar(
      targetMethod: 'assistente_perguntar',
      arguments: {
        'pergunta': pergunta,
        'tela_atual': abaPrincipal.name,
        'etapa_atual': etapaAtual,
        'tipo_pessoa': empresa.tipoPessoa,
      },
      timeout: const Duration(seconds: 18),
    );
  }

  Future<void> _persistirContaAtiva(
    Map<String, dynamic> user,
    String token, {
    String adminToken = '',
    String panelUrl = '',
  }) async {
    usuarioAtual = user;
    isOwnerAdmin = user['is_owner'] == true ||
        (user['role'] ?? '').toString().toLowerCase() == 'owner';
    if (panelUrl.isNotEmpty) {
      adminPanelUrl = panelUrl;
    } else if (adminPanelUrl.isEmpty) {
      adminPanelUrl = OmniRouterConfig.resolveAdminPanelUrlFromDomain(
        OmniBackendUniversal.configuredDomain,
        preferredScheme: OmniBackendUniversal.configuredScheme,
      );
    }
    if (adminToken.isNotEmpty) {
      adminHandoffToken = adminToken;
    }

    await OmniBackendUniversal.definirTokenSessao(token);

    final entry = <String, dynamic>{
      'usuario_id': user['usuario_id'] ?? user['email'],
      'nome': user['nome'] ?? user['username'] ?? 'Empresa',
      'email': user['email'] ?? '',
      'cpf': user['cpf'] ?? '',
      'provider': user['provider'] ?? 'credentials',
      'is_owner': isOwnerAdmin,
      'token': token,
      'ultimo_acesso': DateTime.now().toIso8601String(),
    };
    contasSalvas.removeWhere(
      (c) =>
          (c['email'] ?? '').toString().toLowerCase() ==
              entry['email'].toString().toLowerCase() &&
          entry['email'].toString().isNotEmpty,
    );
    contasSalvas.insert(0, entry);
    if (contasSalvas.length > 6) {
      contasSalvas = contasSalvas.take(6).toList();
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefUsuarioAtivoKey, jsonEncode(user));
    await prefs.setString(_prefContasSalvasKey, jsonEncode(contasSalvas));
  }

  Future<bool> loginCredenciais({
    required String identifier,
    String cpf = '',
    required String password,
  }) async {
    autenticando = true;
    authError = null;
    contaBloqueada = false;
    motivoBloqueio = '';
    notifyListeners();

    try {
      final res = await OmniBackendUniversal.executar(
        targetMethod: 'autenticacao_login',
        arguments: {
          'identifier': identifier.trim(),
          'cpf': cpf.trim(),
          'password': password,
        },
      );

      if (res['sucesso'] == true && res['token'] != null) {
        final usr = Map<String, dynamic>.from(res['usuario'] ?? {});
        await _persistirContaAtiva(
          usr,
          res['token'].toString(),
          adminToken: (res['admin_token'] ?? '').toString(),
          panelUrl: (res['panel_url'] ?? '').toString(),
        );
        autenticado = true;
        modoOfflineIndependente = false;
        if (isOwnerAdmin) {
          perfilVisaoAtivo = PerfilVisaoOmni.admin;
        }
        if (fcmTokenAtual.isNotEmpty) {
          unawaited(registrarTokenFcm(fcmTokenAtual));
        }
        unawaited(carregarConfigPublicaRuntime());
        unawaited(carregarCasosRemotos());
        unawaited(carregarParceirosECatalogoRemotos());
        unawaited(carregarMoldesPrecificacaoRemotos());
        autenticando = false;
        notifyListeners();
        return true;
      }

      if (res['codigo'] == 403) {
        contaBloqueada = true;
        motivoBloqueio =
            (res['mensagem'] ?? 'Acesso empresarial bloqueado.').toString();
      }
      authError =
          (res['mensagem'] ?? res['erro'] ?? 'Falha ao autenticar.').toString();
    } catch (e) {
      authError = 'Erro ao comunicar com o servidor PHP: $e';
    }

    autenticando = false;
    notifyListeners();
    return false;
  }

  Future<bool> registrarContaPadrao({
    required String nomeCompleto,
    required String email,
    required String password,
    String cpf = '',
    String cnpj = '',
    String telefone = '',
    String cidade = 'São Paulo',
    String estado = 'SP',
    String paisCodigo = 'BR',
    String endereco = '',
    String cep = '',
  }) async {
    autenticando = true;
    authError = null;
    contaBloqueada = false;
    notifyListeners();

    final paisNorm = paisCodigo.trim().isNotEmpty
        ? paisCodigo.trim().toUpperCase()
        : 'BR';

    try {
      final res = await OmniBackendUniversal.executar(
        targetMethod: 'autenticacao_registro',
        arguments: {
          'nome_completo': nomeCompleto.trim(),
          'email': email.trim().toLowerCase(),
          'password': password,
          'cpf': cpf.trim(),
          'cnpj': cnpj.trim(),
          'telefone': telefone.trim(),
          'cidade': cidade.trim(),
          'estado': estado.trim().toUpperCase(),
          'pais_codigo': paisNorm,
          'endereco': endereco.trim(),
          'cep': cep.trim(),
        },
      );

      if (res['sucesso'] == true && res['token'] != null) {
        await confirmarRegiaoEmpresa(
          countryCode: paisNorm,
          address: endereco,
          city: cidade,
          region: estado,
          postalCode: cep,
        );
        final usr = Map<String, dynamic>.from(res['usuario'] ?? {});
        await _persistirContaAtiva(usr, res['token'].toString());
        autenticado = true;
        modoOfflineIndependente = false;
        if (fcmTokenAtual.isNotEmpty) {
          unawaited(registrarTokenFcm(fcmTokenAtual));
        }
        unawaited(carregarConfigPublicaRuntime());
        autenticando = false;
        notifyListeners();
        return true;
      }

      if (res['codigo'] == 403) {
        contaBloqueada = true;
        motivoBloqueio =
            (res['mensagem'] ?? 'Empresa impedida de registrar nova conta.')
                .toString();
      }
      authError =
          (res['mensagem'] ?? res['erro'] ?? 'Não foi possível criar a conta.')
              .toString();
    } catch (e) {
      authError = 'Erro ao registrar conta no backend PHP: $e';
    }

    autenticando = false;
    notifyListeners();
    return false;
  }

  Future<bool> loginComGoogle({bool selecionarOutraConta = false}) async {
    autenticando = true;
    authError = null;
    contaBloqueada = false;
    notifyListeners();

    try {
      final gs = GoogleSignIn(
        scopes: const ['email', 'profile'],
        serverClientId:
            googleClientId.trim().isNotEmpty ? googleClientId.trim() : null,
      );
      if (selecionarOutraConta) {
        try {
          await gs.disconnect();
        } catch (_) {
          try {
            await gs.signOut();
          } catch (_) {}
        }
      }

      final account = await gs.signIn();
      if (account == null) {
        authError = 'Seleção de conta Google cancelada.';
        autenticando = false;
        notifyListeners();
        return false;
      }

      final auth = await account.authentication;
      final idToken = auth.idToken ?? '';
      if (idToken.isEmpty) {
        authError =
            'O Google não retornou idToken para validação no servidor. Configure o Google Client ID no Painel Web Admin ou entre com e-mail/senha.';
        autenticando = false;
        notifyListeners();
        return false;
      }

      final res = await OmniBackendUniversal.executar(
        targetMethod: 'autenticacao_google',
        arguments: {
          'id_token': idToken,
          'display_name': account.displayName ?? '',
        },
      );

      if (res['sucesso'] == true && res['token'] != null) {
        final usr = Map<String, dynamic>.from(res['usuario'] ?? {});
        await _persistirContaAtiva(usr, res['token'].toString());
        autenticado = true;
        modoOfflineIndependente = false;
        if (fcmTokenAtual.isNotEmpty) {
          unawaited(registrarTokenFcm(fcmTokenAtual));
        }
        unawaited(carregarConfigPublicaRuntime());
        unawaited(carregarCasosRemotos());
        autenticando = false;
        notifyListeners();
        return true;
      }

      if (res['codigo'] == 403) {
        contaBloqueada = true;
        motivoBloqueio =
            (res['mensagem'] ?? 'Conta Google bloqueada pelo administrador.')
                .toString();
      }
      authError =
          (res['mensagem'] ?? res['erro'] ?? 'Falha ao validar Google no PHP.')
              .toString();
    } catch (e) {
      authError = 'Login Google indisponível neste dispositivo/ambiente ($e).';
    }

    autenticando = false;
    notifyListeners();
    return false;
  }

  Future<bool> trocarContaSalva(Map<String, dynamic> conta) async {
    final token = (conta['token'] ?? '').toString();
    if (token.isEmpty) {
      authError = 'Token da conta selecionada expirou. Autentique novamente.';
      notifyListeners();
      return false;
    }

    autenticando = true;
    authError = null;
    notifyListeners();

    await OmniBackendUniversal.definirTokenSessao(token);
    final val = await OmniBackendUniversal.executar(
      targetMethod: 'autenticacao_validar_sessao',
      timeout: const Duration(seconds: 6),
    );
    if (val['sucesso'] == true) {
      usuarioAtual = Map<String, dynamic>.from(conta);
      isOwnerAdmin = val['is_owner'] == true || conta['is_owner'] == true;
      autenticado = true;
      modoOfflineIndependente = false;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefUsuarioAtivoKey, jsonEncode(usuarioAtual));
      unawaited(carregarConfigPublicaRuntime());
      unawaited(carregarCasosRemotos());
      autenticando = false;
      notifyListeners();
      return true;
    }

    if (val['codigo'] == 403) {
      contaBloqueada = true;
      motivoBloqueio =
          (val['mensagem'] ?? 'Empresa bloqueada pelo administrador.')
              .toString();
    }
    authError =
        (val['mensagem'] ?? 'Sessão da conta expirou. Faça login novamente.')
            .toString();
    autenticando = false;
    notifyListeners();
    return false;
  }

  Future<void> removerContaSalva(String emailOrId) async {
    contasSalvas.removeWhere(
      (c) =>
          (c['email'] ?? '').toString() == emailOrId ||
          (c['usuario_id'] ?? '').toString() == emailOrId,
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefContasSalvasKey, jsonEncode(contasSalvas));
    notifyListeners();
  }

  Future<void> entrarModoOffline() async {
    autenticado = true;
    modoOfflineIndependente = true;
    isOwnerAdmin = false;
    authError = null;
    contaBloqueada = false;
    usuarioAtual = {
      'usuario_id': 'OFFLINE-LOCAL',
      'nome': empresa.representanteNome.isNotEmpty
          ? empresa.representanteNome
          : 'Operação Offline Independente',
      'email': 'offline@local.device',
      'role': 'empresa',
      'provider': 'offline',
    };
    notifyListeners();
  }

  Future<void> logout() async {
    if (!modoOfflineIndependente) {
      unawaited(
        OmniBackendUniversal.executar(targetMethod: 'autenticacao_logout'),
      );
    }
    await OmniBackendUniversal.definirTokenSessao(null);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefUsuarioAtivoKey);
    autenticado = false;
    modoOfflineIndependente = false;
    isOwnerAdmin = false;
    adminHandoffToken = '';
    usuarioAtual = null;
    notifyListeners();
  }

  Future<void> registrarTokenFcm(
    String token, {
    String platform = 'android',
  }) async {
    final clean = token.trim();
    if (clean.isEmpty) return;
    fcmTokenAtual = clean;
    await OmniBackendUniversal.executar(
      targetMethod: 'fcm_registrar_token',
      arguments: {
        'fcm_token': clean,
        'cnpj': empresa.cnpj,
        'platform': platform,
        if (usuarioAtual?['usuario_id'] != null)
          'usuario_id': usuarioAtual!['usuario_id'],
      },
      queueIfOffline: true,
    );
  }

  Future<String> traduzirTextoViaBackend(
    String texto, {
    String origem = 'pt',
    String destino = 'en',
  }) async {
    final res = await OmniBackendUniversal.executar(
      targetMethod: 'traduzir_texto',
      arguments: {
        'texto': texto,
        'origem': origem,
        'destino': destino,
        'pais': OmniI18nService.instance.confirmedCountryCode,
        'provedor': translationApiMode,
      },
    );
    if (res['sucesso'] == true && res['traduzido'] != null) {
      return res['traduzido'].toString();
    }
    return texto;
  }

  Future<void> confirmarRegiaoEmpresa({
    required String countryCode,
    String address = '',
    String city = '',
    String region = '',
    String postalCode = '',
  }) async {
    final norm = OmniI18nService.profileFor(countryCode).code;
    empresa.paisCodigo = norm;
    if (address.trim().isNotEmpty) empresa.endereco = address.trim();
    if (city.trim().isNotEmpty) empresa.cidade = city.trim();
    if (region.trim().isNotEmpty) empresa.estado = region.trim();
    if (postalCode.trim().isNotEmpty) empresa.cep = postalCode.trim();
    await OmniI18nService.instance.confirmCountryAndAddress(
      countryCode: norm,
      address: empresa.endereco,
      city: empresa.cidade,
      region: empresa.estado,
      postalCode: empresa.cep,
      manual: true,
    );
    notifyListeners();
  }

  Future<Map<String, dynamic>> salvarConfigTraducaoAdmin({
    required String providerMode,
    String spinozzaEndpointVal = '',
    String spinozzaApiKeyVal = '',
    String spinozzaModelVal = '',
    String libreEndpointVal = '',
    String libreApiKeyVal = '',
    String googleKeyVal = '',
    String deepLKeyVal = '',
  }) async {
    translationApiMode = providerMode.trim();
    if (spinozzaEndpointVal.trim().isNotEmpty) {
      spinozzaEndpoint = spinozzaEndpointVal.trim();
    }
    if (spinozzaModelVal.trim().isNotEmpty) {
      spinozzaModel = spinozzaModelVal.trim();
    }
    if (libreEndpointVal.trim().isNotEmpty) {
      libreTranslateEndpoint = libreEndpointVal.trim();
    }
    await OmniI18nService.instance.setTranslationProvider(translationApiMode);
    final res = await OmniBackendUniversal.executar(
      targetMethod: 'admin_save_api_config',
      arguments: {
        'translation_api_mode': translationApiMode,
        if (spinozzaEndpointVal.trim().isNotEmpty)
          'spinozza_endpoint': spinozzaEndpointVal.trim(),
        if (spinozzaApiKeyVal.trim().isNotEmpty)
          'spinozza_api_key': spinozzaApiKeyVal.trim(),
        if (spinozzaModelVal.trim().isNotEmpty)
          'spinozza_model': spinozzaModelVal.trim(),
        if (libreEndpointVal.trim().isNotEmpty)
          'libretranslate_endpoint': libreEndpointVal.trim(),
        if (libreApiKeyVal.trim().isNotEmpty)
          'libretranslate_api_key': libreApiKeyVal.trim(),
        if (googleKeyVal.trim().isNotEmpty)
          'google_translate_api_key': googleKeyVal.trim(),
        if (deepLKeyVal.trim().isNotEmpty) 'deepl_api_key': deepLKeyVal.trim(),
      },
    );
    notifyListeners();
    return res;
  }

  Future<OmniI18nAdminTestResult> runAdminI18nTest({
    required String countryCode,
    required String streetAddress,
    required String city,
    required String region,
    required String postalCode,
  }) async {
    return OmniI18nService.instance.runAdminInternationalizationTest(
      countryCode: countryCode,
      streetAddress: streetAddress,
      city: city,
      region: region,
      postalCode: postalCode,
    );
  }

  void clearAdminI18nTest() {
    OmniI18nService.instance.clearAdminTest();
  }

  String obterUrlPainelWebAdminComHandoff() {
    final base = adminPanelUrl.isNotEmpty
        ? adminPanelUrl
        : OmniRouterConfig.resolveAdminPanelUrlFromDomain(
            OmniBackendUniversal.configuredDomain,
            preferredScheme: OmniBackendUniversal.configuredScheme,
          );
    if (adminHandoffToken.isNotEmpty) {
      final sep = base.contains('?') ? '&' : '?';
      return '$base${sep}omni_handoff=${Uri.encodeQueryComponent(adminHandoffToken)}';
    }
    return base;
  }

  // Parceiros, catálogo e casos são carregados diretamente do servidor PHP / Ponte RTDB.

  bool get isPessoaFisica => empresa.tipoPessoa.toUpperCase() == 'PF';

  MoldeProblema? get problemaAtual =>
      buscarMoldeProblema(problemaSelecionadoId);

  bool get isDemandaCredito => problemaEhCredito(
        problemaSelecionadoId,
        categoriaId: categoriaSelecionadaId,
        subcategoria: subcategoriaSelecionada,
      );

  CategoriaProblema get categoriaAtual => kCategoriasProblemas.firstWhere(
        (c) => c.id == categoriaSelecionadaId,
        orElse: () => kCategoriasProblemas.first,
      );

  bool get isVisaoBlindada => perfilVisaoAtivo == PerfilVisaoOmni.empresa;

  void alternarPerfilVisao(PerfilVisaoOmni novo) {
    perfilVisaoAtivo = novo;
    notifyListeners();
  }

  /// Retorna nome mascarado na visão Empresa Blindada (paridade PHP Blindagem de Identidade).
  String nomePrestadorVisivel(CasoRecuperacao caso) {
    final real = caso.ordemServico?.prestadorNome ?? '';
    if (isVisaoBlindada) {
      if (real.isEmpty || real.toLowerCase().contains('aguardando')) {
        return 'Em triagem pela Central de Intermediação OMNI';
      }
      return 'Especialista Homologado pela Plataforma OMNI (Identidade Protegida)';
    }
    return real.isNotEmpty
        ? real
        : 'Aguardando designação de prestador homologado';
  }

  String textoObservacaoVisivel(CasoRecuperacao caso, String texto) {
    if (!isVisaoBlindada) return texto;
    final nomeOs = caso.ordemServico?.prestadorNome ?? '';
    var limpo = PonteSincronizacaoService.blindarTexto(
      texto,
      extraTerms: [
        if (nomeOs.trim().length >= 4) nomeOs,
        caso.empresa.razaoSocial,
        caso.empresa.nomeFantasia,
        caso.empresa.representanteNome,
        caso.empresa.endereco,
      ],
    );
    if (nomeOs.trim().length >= 4) {
      limpo = limpo.replaceAll(
        '[dado protegido OMNI]',
        'Dado Protegido OMNI',
      );
    }
    return limpo;
  }

  List<AndamentoTempoReal> andamentosDoCaso(String protocolo) {
    return andamentosTempoReal
        .where((a) => a.protocolo == protocolo)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  void dismissAlertaAndamento() {
    ultimoAlertaAndamento = null;
    notifyListeners();
  }

  Future<void> setTtsPresetVoice(String presetId) async {
    selectedVoicePresetId = presetId;
    await VozAndamentoService.instance.setPresetVoice(presetId);
    ttsEngineMode = VozAndamentoService.instance.engineMode;
    notifyListeners();
  }

  Future<void> alternarMudoVoz(bool mutar) async {
    vozMutada = mutar;
    await VozAndamentoService.instance.setMuted(mutar);
    notifyListeners();
  }

  Future<void> alternarBeepVoz(bool ativo) async {
    beepAtivo = ativo;
    await VozAndamentoService.instance.setBeepEnabled(ativo);
    notifyListeners();
  }

  Future<void> testarVozAoVivo() async {
    await VozAndamentoService.instance.speak(
      'Sistema de voz em tempo real do Sistema de Intermediação OMNI PJ e PF ativo e operacional.',
      withChime: true,
    );
  }

  Future<void> reproduzirAndamentoEmVoz(AndamentoTempoReal item) async {
    await VozAndamentoService.instance.anunciarAndamentoTempoReal(
      protocolo: item.protocolo,
      indicadorStatus: item.indicadorStatus,
      mensagem: item.mensagem,
      textoVozCustom: item.textoVoz,
    );
  }

  Future<void> registrarAlertaPushTempoReal(Map<String, dynamic> data) async {
    final proto = (data['protocolo'] ?? '').toString().trim();
    if (proto.isEmpty) return;
    final ev = AndamentoTempoReal.fromJson(data);
    _aplicarAndamentoRecebido(ev, anunciarVoz: true);
    unawaited(sincronizarAndamentosTempoReal());
  }

  Future<void> sincronizarAndamentosTempoReal({bool manual = false}) async {
    if (sincronizandoAndamentos || modoOfflineIndependente) return;
    sincronizandoAndamentos = true;
    if (manual) notifyListeners();
    try {
      final res = await OmniBackendUniversal.executar(
        targetMethod: 'andamentos_sincronizar',
        arguments: {
          if (empresa.cnpj.trim().isNotEmpty) 'cnpj': empresa.cnpj,
        },
        timeout: const Duration(seconds: 8),
      );
      if (res['sucesso'] == true && res['andamentos'] is List) {
        final lista = (res['andamentos'] as List)
            .whereType<Map>()
            .map((e) => AndamentoTempoReal.fromJson(Map<String, dynamic>.from(e)))
            .toList()
          ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

        if (!_realtimeSeeded) {
          for (final item in lista) {
            _seenAndamentoIds.add(item.id);
            _inserirSemDuplicarAndamento(item, atualizarCaso: true);
          }
          _realtimeSeeded = true;
          notifyListeners();
        } else {
          AndamentoTempoReal? maisRecenteNovo;
          for (final item in lista) {
            if (_seenAndamentoIds.contains(item.id)) continue;
            _seenAndamentoIds.add(item.id);
            _inserirSemDuplicarAndamento(item, atualizarCaso: true);
            maisRecenteNovo = item;
          }
          if (maisRecenteNovo != null) {
            ultimoAlertaAndamento = maisRecenteNovo;
            notifyListeners();
            unawaited(reproduzirAndamentoEmVoz(maisRecenteNovo));
          }
        }
      }
    } catch (_) {}
    sincronizandoAndamentos = false;
    if (manual) notifyListeners();
  }

  void _aplicarAndamentoRecebido(
    AndamentoTempoReal item, {
    required bool anunciarVoz,
  }) {
    final isNew = !_seenAndamentoIds.contains(item.id);
    _seenAndamentoIds.add(item.id);
    _inserirSemDuplicarAndamento(item, atualizarCaso: true);
    ultimoAlertaAndamento = item;
    notifyListeners();
    if (anunciarVoz && isNew) {
      unawaited(reproduzirAndamentoEmVoz(item));
    }
  }

  void _inserirSemDuplicarAndamento(
    AndamentoTempoReal item, {
    bool atualizarCaso = false,
  }) {
    final idx = andamentosTempoReal.indexWhere((a) => a.id == item.id);
    if (idx == -1) {
      andamentosTempoReal.insert(0, item);
      if (andamentosTempoReal.length > 80) {
        andamentosTempoReal = andamentosTempoReal.sublist(0, 80);
      }
    } else {
      andamentosTempoReal[idx] = item;
    }

    if (atualizarCaso && item.protocolo.isNotEmpty) {
      final cIdx = casos.indexWhere((c) => c.protocolo == item.protocolo);
      if (cIdx != -1) {
        final caso = casos[cIdx];
        final st = StatusCaso.fromCodigo(item.statusCaso);
        caso.status = st;
        caso.dataAtualizacao = item.criadoEm;
        caso.ordemServico ??= OrdemServico(
          id: 'OS-${item.protocolo}',
          protocoloCaso: item.protocolo,
          especialidade: item.especialidade,
          prestadorNome: item.especialistaRotulo,
          statusExecucao: st == StatusCaso.concluido ? 'CONCLUIDA' : 'EM_ANDAMENTO',
          entregaveis: const ['Execução técnica intermediada via OMNI'],
          historicoNotas: [],
        );
        if (caso.ordemServico != null) {
          caso.ordemServico!.statusExecucao =
              st == StatusCaso.concluido ? 'CONCLUIDA' : 'EM_ANDAMENTO';
          if ((caso.ordemServico!.prestadorNome ?? '').isEmpty) {
            caso.ordemServico!.prestadorNome = item.especialistaRotulo;
          }
        }
        final jaExiste = caso.historicoStatus.any(
          (h) => h.dataHora == item.criadoEm && h.observacao == item.mensagem,
        );
        if (!jaExiste) {
          caso.historicoStatus.insert(
            0,
            HistoricoStatusItem(
              status: st,
              dataHora: item.criadoEm,
              observacao: '[${item.indicadorStatus}] ${item.mensagem}',
            ),
          );
        }
      }
    }
  }

  List<TransacaoEscrow> get transacoesEscrow {
    final list = <TransacaoEscrow>[];
    for (final c in casos) {
      if (c.transacaoEscrow != null) {
        list.add(c.transacaoEscrow!);
      } else if (c.pagamento != null) {
        final total = c.pagamento!.valor > 0
            ? c.pagamento!.valor
            : (c.precificacao?.valorFinal ?? 0);
        final margemPct = c.precificacao?.margemComercialPercentual ?? margemPadrao;
        final taxa = c.precificacao?.margemComercialValor ??
            double.parse((total * (margemPct / 100)).toStringAsFixed(2));
        final liq = double.parse((total - taxa).clamp(0, total).toStringAsFixed(2));
        list.add(
          TransacaoEscrow(
            protocolo: c.protocolo,
            empresaNome: c.empresa.razaoSocial,
            valorTotal: total,
            taxaPlataforma: taxa,
            valorLiquidoParceiro: liq,
            status: c.status == StatusCaso.concluido
                ? 'LIBERADO_PARCEIRO'
                : 'RETIDO_ESCROW',
            formaPagamento: c.pagamento!.metodo,
            dataHora: c.pagamento!.dataHora,
          ),
        );
      }
    }
    return list;
  }

  double get totalReceita => casos.fold<double>(
        0,
        (acc, c) =>
            acc + (c.pagamento?.valor ?? c.precificacao?.valorFinal ?? 0),
      );

  Future<void> carregarParceirosECatalogoRemotos() async {
    try {
      final res =
          await PonteSincronizacaoService.buscarParceirosECatalogoRemotos();
      final remParceiros = res['parceiros'] as List<ParceiroSolucao>? ?? [];
      final remCatalogo = res['catalogo'] as List<CatalogoServicoItem>? ?? [];
      final remMargem = res['margem'] as double?;

      for (final p in remParceiros) {
        final idx = parceiros.indexWhere((x) => x.id == p.id);
        if (idx != -1) {
          parceiros[idx] = p;
        } else {
          parceiros.add(p);
        }
      }
      for (final s in remCatalogo) {
        final idx = catalogoServicos.indexWhere((x) => x.id == s.id);
        if (idx != -1) {
          catalogoServicos[idx] = s;
        } else {
          catalogoServicos.add(s);
        }
      }
      if (remMargem != null && remMargem >= 10 && remMargem <= 50) {
        margemPadrao = remMargem;
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> carregarCasosRemotos() async {
    final res = await OmniBackendUniversal.executar(
      targetMethod: 'casos_listar',
    );
    var listaMesclada = List<CasoRecuperacao>.from(casos);
    if (res['sucesso'] == true && res['casos'] is List) {
      final list = (res['casos'] as List)
          .whereType<Map>()
          .map((item) =>
              CasoRecuperacao.fromJson(Map<String, dynamic>.from(item)))
          .toList();
      if (list.isNotEmpty) {
        listaMesclada = PonteSincronizacaoService.mesclarSemDuplicar(
          listaMesclada,
          list,
        );
      }
    }

    try {
      final remotosPonte =
          await PonteSincronizacaoService.buscarRegistrosPhpRemotos();
      if (remotosPonte.isNotEmpty) {
        listaMesclada = PonteSincronizacaoService.mesclarSemDuplicar(
          listaMesclada,
          remotosPonte,
        );
      }
    } catch (_) {}

    casos = listaMesclada;
    notifyListeners();
  }

  void mudarAba(AbaPrincipalOmni aba) {
    abaPrincipal = aba;
    if (aba == AbaPrincipalOmni.gestaoCrise || aba == AbaPrincipalOmni.admin) {
      carregarCasosRemotos();
      carregarParceirosECatalogoRemotos();
      if (aba == AbaPrincipalOmni.admin) {
        unawaited(carregarMoldesPrecificacaoRemotos());
      }
    }
    notifyListeners();
  }

  void selecionarEtapa(int etapa) {
    if (etapa <= etapaMaximaAlcancada) {
      etapaAtual = etapa;
      notifyListeners();
    }
  }

  void iniciarNovoCaso() {
    etapaAtual = 0;
    etapaMaximaAlcancada = 0;
    diagnostico = null;
    aceiteAtual = null;
    abaPrincipal = AbaPrincipalOmni.stepper;
    empresaRevision++;
    notifyListeners();
  }

  void limparFormularioEmpresa() {
    final tipoAtual = empresa.tipoPessoa;
    empresa = Empresa.vazia();
    empresa.tipoPessoa = tipoAtual;
    if (tipoAtual == 'PF') {
      empresa.porte = 'PF';
      empresa.funcionariosQtd = 0;
      empresa.representanteCargo = 'Titular (Pessoa Física)';
      empresa.situacaoOperacional = 'PESSOA_FISICA';
    }
    empresaConfirmada = false;
    respostasQuestionario.clear();
    documentos.clear();
    empresaRevision++;
    notifyListeners();
  }

  void selecionarTipoPessoa(String novoTipo) {
    final norm = novoTipo.trim().toUpperCase() == 'PF' ? 'PF' : 'PJ';
    if (empresa.tipoPessoa == norm) return;
    empresa.tipoPessoa = norm;
    empresaConfirmada = false;
    final frentes = obterFrentesPorPerfil(norm);
    if (frentes.isNotEmpty && frentes.first.itens.isNotEmpty) {
      final primeiro = frentes.first.itens.first;
      frenteSelecionadaId = frentes.first.id;
      problemaSelecionadoId = primeiro.id;
      categoriaSelecionadaId = primeiro.categoria16Id;
      subcategoriaSelecionada = primeiro.titulo;
    }
    if (norm == 'PF') {
      empresa.porte = 'PF';
      empresa.cnae = '';
      empresa.nomeFantasia = '';
      empresa.funcionariosQtd = 0;
      empresa.faturamentoMensal = 0;
      empresa.faturamentoAnual = 0;
      empresa.socios.clear();
      empresa.representanteCargo = 'Titular (Pessoa Física)';
      empresa.situacaoOperacional = 'PESSOA_FISICA';
    } else {
      if (empresa.porte == 'PF' || empresa.porte.isEmpty) empresa.porte = 'EPP';
      if (empresa.funcionariosQtd == 0) empresa.funcionariosQtd = 1;
      if (empresa.representanteCargo == 'Titular (Pessoa Física)' ||
          empresa.representanteCargo.isEmpty) {
        empresa.representanteCargo = 'Sócio-Administrador';
      }
      if (empresa.situacaoOperacional == 'PESSOA_FISICA' ||
          empresa.situacaoOperacional.isEmpty) {
        empresa.situacaoOperacional = 'EM_ATIVIDADE';
      }
    }
    empresaRevision++;
    notifyListeners();
  }

  void selecionarFrenteCatalogo(String frenteId) {
    final frentes = obterFrentesPorPerfil(empresa.tipoPessoa);
    final alvo = frentes.firstWhere(
      (f) => f.id == frenteId,
      orElse: () => frentes.first,
    );
    frenteSelecionadaId = alvo.id;
    if (alvo.itens.isNotEmpty) {
      final item = alvo.itens.first;
      problemaSelecionadoId = item.id;
      categoriaSelecionadaId = item.categoria16Id;
      subcategoriaSelecionada = item.titulo;
    }
    notifyListeners();
  }

  void selecionarMoldeProblema(MoldeProblema molde) {
    if (molde.tipoPessoa.toUpperCase() != empresa.tipoPessoa.toUpperCase()) {
      selecionarTipoPessoa(molde.tipoPessoa);
    }
    frenteSelecionadaId = molde.frenteId;
    problemaSelecionadoId = molde.id;
    categoriaSelecionadaId = molde.categoria16Id;
    subcategoriaSelecionada = molde.titulo;
    notifyListeners();
  }

  MoldeProblema? selecionarMoldePorTexto(String query) {
    final clean = query.trim();
    if (clean.isEmpty) return null;
    final matchesAtual = buscarMoldesCatalogo(
      query: clean,
      tipoPessoa: empresa.tipoPessoa,
    );
    if (matchesAtual.isNotEmpty) {
      selecionarMoldeProblema(matchesAtual.first);
      return matchesAtual.first;
    }
    final outroTipo = empresa.tipoPessoa.toUpperCase() == 'PF' ? 'PJ' : 'PF';
    final matchesTodos = buscarMoldesCatalogo(
      tipoPessoa: outroTipo,
      query: clean,
    );
    if (matchesTodos.isNotEmpty) {
      selecionarMoldeProblema(matchesTodos.first);
      return matchesTodos.first;
    }
    return null;
  }

  Future<void> carregarMoldesPrecificacaoRemotos() async {
    try {
      final remotos =
          await PonteSincronizacaoService.buscarMoldesPrecificacaoRemotos();
      if (remotos.isNotEmpty) {
        regrasPrecificacao = {
          ...gerarMoldesPrecificacaoPadrao(),
          ...regrasPrecificacao,
          ...remotos,
        };
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> atualizarMoldePrecificacao(RegraPrecificacaoMolde regra) async {
    if (regra.restaurarPadrao) {
      await restaurarMoldePrecificacaoPadrao(regra.problemaId);
      return;
    }
    final padraoOriginal = gerarMoldesPrecificacaoPadrao()[regra.problemaId];
    final custo = regra.custoPrestador < 1 ? 1.0 : regra.custoPrestador;
    final margem = regra.margemPlataformaPct.clamp(0.0, 500.0).toDouble();
    final taxa = regra.taxaFixa < 0 ? 0.0 : regra.taxaFixa;
    final fixoLivre =
        regra.valorFixoPersonalizado > 0 ? regra.valorFixoPersonalizado : 0.0;
    final String modoEfetivo;
    if (fixoLivre > 0) {
      modoEfetivo = 'FIXO_EDITADO';
    } else if (regra.modoPrecificacao.toUpperCase() == 'COMPONENTES') {
      modoEfetivo = 'COMPONENTES';
    } else if (padraoOriginal != null &&
        ((custo - padraoOriginal.custoPrestador).abs() > 0.01 ||
            (margem - padraoOriginal.margemPlataformaPct).abs() > 0.01 ||
            (taxa - padraoOriginal.taxaFixa).abs() > 0.01)) {
      modoEfetivo = 'COMPONENTES';
    } else {
      modoEfetivo = 'PREDEFINIDO';
    }

    final corrigida = RegraPrecificacaoMolde(
      problemaId: regra.problemaId,
      tipoPessoa: regra.tipoPessoa,
      frenteId: regra.frenteId,
      categoria16Id: regra.categoria16Id,
      titulo: regra.titulo,
      isCredito: regra.isCredito,
      complexidade: regra.complexidade,
      custoPrestador: double.parse(custo.toStringAsFixed(2)),
      margemPlataformaPct: double.parse(margem.toStringAsFixed(2)),
      taxaFixa: double.parse(taxa.toStringAsFixed(2)),
      ativo: regra.ativo,
      origemCatalogo:
          padraoOriginal?.origemCatalogo ?? regra.origemCatalogo,
      valorFixoPersonalizado: double.parse(fixoLivre.toStringAsFixed(2)),
      modoPrecificacao: modoEfetivo,
      observacaoAdmin: regra.observacaoAdmin.trim(),
      valorPadraoBase:
          padraoOriginal?.valorPadraoPredefinido ?? regra.valorPadraoPredefinido,
    );
    regrasPrecificacao[corrigida.problemaId] = corrigida;
    notifyListeners();
    await PonteSincronizacaoService.salvarMoldePrecificacaoRemoto(corrigida);
  }

  Future<void> restaurarMoldePrecificacaoPadrao(String problemaId) async {
    final padrao = gerarMoldesPrecificacaoPadrao()[problemaId];
    if (padrao != null) {
      regrasPrecificacao[problemaId] = padrao;
      notifyListeners();
      await PonteSincronizacaoService.salvarMoldePrecificacaoRemoto(
        padrao,
        restaurarPadrao: true,
      );
    }
  }

  Future<void> atualizarPrecoServicoCatalogo(
    String servicoId,
    double novoValor,
  ) async {
    if (novoValor <= 0) return;
    final idx = catalogoServicos.indexWhere((s) => s.id == servicoId);
    if (idx != -1) {
      catalogoServicos[idx] = catalogoServicos[idx].copyWith(
        valorEstimado: double.parse(novoValor.toStringAsFixed(2)),
      );
      notifyListeners();
    }
    await PonteSincronizacaoService.salvarPrecoServicoRemoto(
      servicoId: servicoId,
      novoValor: novoValor,
    );
  }

  Future<String?> confirmarCadastroEmpresa() async {
    final pais = empresa.paisCodigo.trim().isNotEmpty
        ? empresa.paisCodigo.trim().toUpperCase()
        : 'BR';
    if (!ValidadoresOmniService.validarDocumentoPorTipo(
      empresa.cnpj,
      empresa.tipoPessoa,
      pais,
    )) {
      if (pais == 'BR') {
        return isPessoaFisica
            ? 'Informe um CPF válido (11 dígitos, Módulo-11) antes de confirmar o cadastro.'
            : 'Informe um CNPJ válido (14 dígitos, Módulo-11) antes de confirmar o cadastro.';
      }
      final prof = OmniI18nService.profileFor(pais);
      return 'Informe um ${prof.taxIdLabel} válido para ${prof.namePt} (ex: ${prof.taxIdHint}).';
    }
    if (empresa.razaoSocial.trim().length < 3) {
      return isPessoaFisica
          ? 'Informe o Nome Completo do solicitante (Pessoa Física).'
          : 'Informe a Razão Social completa da empresa.';
    }
    if (empresa.email.trim().isNotEmpty &&
        !ValidadoresOmniService.validarEmail(empresa.email)) {
      return isPessoaFisica
          ? 'O e-mail pessoal informado é inválido.'
          : 'O e-mail corporativo informado é inválido.';
    }

    if (isPessoaFisica) {
      if (empresa.representanteNome.trim().isEmpty) {
        empresa.representanteNome = empresa.razaoSocial.trim();
      }
      if (empresa.representanteCpf.trim().isEmpty) {
        empresa.representanteCpf = empresa.cnpj.trim();
      }
      empresa.representanteCargo = 'Titular (Pessoa Física)';
      empresa.funcionariosQtd = 0;
      empresa.faturamentoMensal = 0;
      empresa.faturamentoAnual = 0;
      empresa.socios.clear();
    }

    await OmniI18nService.instance.confirmCountryAndAddress(
      countryCode: pais,
      address: empresa.endereco,
      city: empresa.cidade,
      region: empresa.estado,
      postalCode: empresa.cep,
      manual: true,
    );

    empresaConfirmada = true;
    notifyListeners();
    final res = await PonteSincronizacaoService.enviarEmpresaECaso(
      empresa: empresa,
      categoriaId: categoriaSelecionadaId,
      categoriaNome: categoriaAtual.titulo,
      subcategoria: subcategoriaSelecionada,
      urgencia: urgencia,
      frenteId: frenteSelecionadaId,
      problemaId: problemaSelecionadoId,
      isCredito: isDemandaCredito,
      respostasQuestionario: respostasQuestionario,
    );
    if (res['sucesso'] == false &&
        res['offline_fallback'] != true &&
        (res['mensagem'] ?? '').toString().isNotEmpty) {
      return res['mensagem'].toString();
    }
    return null;
  }

  void atualizarEmpresa(Empresa nova) {
    empresa = nova;
    notifyListeners();
  }

  void adicionarSocio() {
    empresa.socios.add(Socio(nome: '', cpf: '', participacao: 0));
    empresaRevision++;
    notifyListeners();
  }

  void removerSocio(int index) {
    if (index >= 0 && index < empresa.socios.length) {
      empresa.socios.removeAt(index);
      empresaRevision++;
      notifyListeners();
    }
  }

  void selecionarCategoria(String catId, String sub) {
    categoriaSelecionadaId = catId;
    subcategoriaSelecionada = sub;
    notifyListeners();
  }

  void atualizarUrgencia(String novaUrgencia) {
    urgencia = novaUrgencia;
    notifyListeners();
  }

  void atualizarResposta(String perguntaId, String valor) {
    respostasQuestionario[perguntaId] = valor;
    notifyListeners();
  }

  /// Valida extensão/MIME e adiciona documento anexo ao dossiê do caso com tamanho e hash SHA-256 reais.
  String? adicionarDocumento(
    String nome,
    String categoriaDoc, {
    int tamanhoKb = 0,
    String? hashSha256,
    String? conteudoBase64,
  }) {
    final limpo = nome.trim();
    if (limpo.isEmpty) {
      return 'Informe ou selecione um arquivo válido para anexar.';
    }
    final nomeComExtensao = limpo.contains('.') ? limpo : '$limpo.pdf';
    final validacao = ValidadoresOmniService.validarAnexoPermitido(
      nomeComExtensao,
      tamanhoKb: tamanhoKb,
    );
    if (!validacao.valido) {
      return validacao.erro;
    }

    documentos.add(
      DocumentoAnexo(
        id: 'doc_${DateTime.now().millisecondsSinceEpoch}',
        nome: nomeComExtensao,
        tipo: validacao.mimeType,
        tamanhoKb: tamanhoKb,
        dataUpload: DateTime.now().toIso8601String(),
        categoriaDoc: categoriaDoc,
        hashSha256: hashSha256,
        conteudoBase64: conteudoBase64,
      ),
    );
    notifyListeners();
    return null;
  }

  void removerDocumento(String id) {
    documentos.removeWhere((d) => d.id == id);
    notifyListeners();
  }

  Future<void> atualizarMargem(double novaMargem) async {
    margemPadrao = novaMargem.clamp(10, 50).toDouble();
    notifyListeners();
    await PonteSincronizacaoService.salvarMargemNaPonte(margemPadrao);
  }

  void avancarParaAnalise() {
    etapaAtual = 1;
    if (etapaMaximaAlcancada < 1) etapaMaximaAlcancada = 1;
    diagnostico = null;
    notifyListeners();
    executarAnalise();
  }

  /// Executa diagnóstico de IA exclusivamente via backend PHP seguro (`diagnostico_ia_executar`),
  /// sem chaves Gemini/OpenAI no aplicativo Dart.
  Future<void> executarAnalise() async {
    carregandoAnalise = true;
    notifyListeners();

    final res = await OmniBackendUniversal.executar(
      targetMethod: 'diagnostico_ia_executar',
      arguments: {
        'tipoPessoa': empresa.tipoPessoa,
        'frenteId': frenteSelecionadaId,
        'problemaId': problemaSelecionadoId,
        'isCredito': isDemandaCredito,
        'categoriaId': categoriaSelecionadaId,
        'categoriaTitulo': categoriaAtual.titulo,
        'subcategoria': subcategoriaSelecionada,
        'urgencia': urgencia,
        'faturamentoMensal': isPessoaFisica ? 0 : empresa.faturamentoMensal,
        'endividamentoTotal': empresa.endividamentoTotal,
        'respostas': respostasQuestionario,
      },
    );

    if (res['sucesso'] == true && res['data'] is Map) {
      final d = Map<String, dynamic>.from(res['data']);
      motorAnaliseUtilizado =
          (d['motorUtilizado'] ?? 'Servidor Seguro OMNI').toString();
      aiApiMode = (d['modoConfigurado'] ?? aiApiMode).toString();
      final codComp = (d['complexidadeCodigo'] ?? '').toString();
      final acoes = (d['recomendacoesImediatas'] as List? ?? [])
          .map((e) => e.toString())
          .toList();

      var resumo = (d['resumoExecutivo'] ?? '').toString();
      if (isDemandaCredito &&
          !resumo.toLowerCase().contains('sem garantia de aprovação')) {
        resumo = '$resumo\n\n$kAvisoCreditoNaoGarantia';
      }

      diagnostico = DiagnosticoResultado(
        complexidade: NivelComplexidade.fromCodigo(
          codComp == 'MEDIA_ALTA' ? 'ALTA' : codComp,
        ),
        resumoExecutivo: resumo,
        pontosCriticos: [
          'Score de criticidade calculado no servidor: ${d['scoreRisco'] ?? 70}/100',
          'Passivo total declarado: R\$ ${empresa.endividamentoTotal.toStringAsFixed(2)}',
          if (isDemandaCredito)
            'Demanda de crédito sujeita exclusivamente à análise da instituição parceira (sem garantia de aprovação).',
          'Motor aplicado no backend PHP: $motorAnaliseUtilizado',
        ],
        caminhosPossiveis: acoes.isNotEmpty
            ? acoes
            : const [
                'Renegociação extrajudicial estruturada com credores',
                'Auditoria documental e encaminhamento técnico via plataforma',
              ],
        especialidadesNecessarias: [
          'Especialista em ${categoriaAtual.titulo}',
          if (isPessoaFisica)
            'Consultor / Advogado para Pessoa Física'
          else
            'Consultor Financeiro / Tributário',
        ],
        documentosPendentes: problemaAtual?.documentosRecomendados.isNotEmpty == true
            ? List<String>.from(problemaAtual!.documentosRecomendados)
            : const [
                'Comprovantes atualizados e documentos de identificação',
                'Cópia das notificações ou contratos mais recentes',
              ],
        urgencia: urgencia,
        exigeAnaliseHumana: true,
        geradoPorIA: aiApiMode != 'free_local',
      );
    } else {
      await Future.delayed(const Duration(milliseconds: 900));
      motorAnaliseUtilizado = 'Modo Offline Independente (Determinístico)';
      diagnostico = _diagnosticoDeterministicoLocal();
    }

    carregandoAnalise = false;
    notifyListeners();
  }

  DiagnosticoResultado _diagnosticoDeterministicoLocal() {
    final catNome = categoriaAtual.titulo;
    var comp = problemaAtual?.complexidade ?? NivelComplexidade.moderada;
    if (urgencia == 'CRITICA' ||
        catNome.contains('Judicial') ||
        subcategoriaSelecionada.contains('Falência')) {
      comp = NivelComplexidade.critica;
    } else if (urgencia == 'ALTA' &&
        (comp == NivelComplexidade.baixa || comp == NivelComplexidade.moderada)) {
      comp = NivelComplexidade.alta;
    }

    final identTexto = isPessoaFisica
        ? 'O(A) solicitante ${empresa.razaoSocial} (PF)'
        : 'A empresa ${empresa.razaoSocial} (PJ)';

    var resumo =
        'Diagnóstico Preliminar OMNI (Offline): $identTexto apresenta demanda de $catNome focada em $subcategoriaSelecionada. Foi constatado nível de urgência $urgencia. Recomenda-se intermediação técnica estruturada para mitigar riscos.';
    if (isDemandaCredito) {
      resumo = '$resumo\n\n$kAvisoCreditoNaoGarantia';
    }

    return DiagnosticoResultado(
      complexidade: comp,
      resumoExecutivo: resumo,
      pontosCriticos: [
        if (isPessoaFisica)
          'Risco de comprometimento da renda pessoal, negativação ou bloqueio judicial em conta'
        else
          'Impacto direto na liquidez operacional e faturamento mensal declarado',
        'Acréscimo progressivo de juros, encargos ou medidas coercitivas caso não haja atuação célere',
        if (isDemandaCredito)
          'Encaminhamento para análise de crédito sem garantia automática de liberação.',
      ],
      caminhosPossiveis: const [
        'Renegociação extrajudicial preventiva com desconto e carência',
        'Auditoria documental e plano técnico de regularização intermediado',
        'Atuação especializada sob custódia e acompanhamento OMNI',
      ],
      especialidadesNecessarias: [
        'Especialista em ${categoriaAtual.titulo}',
        isPessoaFisica
            ? 'Advogado / Consultor Pessoa Física'
            : 'Consultor Financeiro / Tributário',
      ],
      documentosPendentes:
          problemaAtual?.documentosRecomendados.isNotEmpty == true
              ? List<String>.from(problemaAtual!.documentosRecomendados)
              : const [
                  'Documentos de identificação e extratos recentes',
                  'Comprovante das notificações ou contratos mais recentes',
                ],
      urgencia: urgencia,
      exigeAnaliseHumana: true,
      geradoPorIA: false,
    );
  }

  /// Calcula precificação híbrida exata a partir da Matriz Editável do molde (suportando Padrão Pré-definido, Componentes Editados e Preço Fixo Livre do dono).
  Precificacao calcularPrecificacaoPorMolde(
    String problemaId,
    String urgenciaInf,
    NivelComplexidade compFallback, {
    String? categoriaIdFallback,
  }) {
    final catFb = (categoriaIdFallback ?? '').trim();
    final regra = regrasPrecificacao[problemaId] ??
        (catFb.isNotEmpty ? regrasPrecificacao['leg_cat_$catFb'] : null) ??
        (problemaAtual != null
            ? RegraPrecificacaoMolde.fromMolde(problemaAtual!)
            : null);
    if (regra == null) {
      return calcularPrecificacaoLocal(compFallback, margemPadrao);
    }

    final modo = regra.modoPrecificacao.toUpperCase();
    if (modo == 'FIXO_EDITADO' && regra.valorFixoPersonalizado > 0) {
      final total =
          double.parse(regra.valorFixoPersonalizado.toStringAsFixed(2));
      final custoBase = double.parse(regra.custoPrestador.toStringAsFixed(2));
      final custoPrestador = (custoBase > 0 && custoBase < total * 0.72)
          ? custoBase
          : double.parse((total * 0.42).toStringAsFixed(2));
      final custoAdm = double.parse((total * 0.06).toStringAsFixed(2));
      final taxasOp = double.parse((total * 0.04).toStringAsFixed(2));
      final tributos = double.parse((total * 0.07).toStringAsFixed(2));
      final margemBruta = total - custoPrestador;
      final platLiq = double.parse(
        (total - (custoPrestador + custoAdm + taxasOp + tributos))
            .clamp(0.0, total)
            .toStringAsFixed(2),
      );
      final margemPctEfetiva = custoPrestador > 0
          ? double.parse(
              ((margemBruta / custoPrestador) * 100.0).toStringAsFixed(2),
            )
          : 0.0;
      return Precificacao(
        custoPrestador: custoPrestador,
        custosAdministrativos: custoAdm,
        taxasOperacionais: taxasOp,
        tributosAplicaveis: tributos,
        margemComercialPercentual: margemPctEfetiva,
        margemComercialValor: platLiq,
        valorFinal: total,
      );
    }

    final double fatorUrg;
    switch (urgenciaInf.toUpperCase()) {
      case 'BAIXA':
        fatorUrg = 0.90;
        break;
      case 'ALTA':
        fatorUrg = 1.20;
        break;
      case 'CRITICA':
        fatorUrg = 1.40;
        break;
      default:
        fatorUrg = 1.00;
        break;
    }

    final custoPrestador =
        double.parse((regra.custoPrestador * fatorUrg).toStringAsFixed(2));
    var margemPct = regra.margemPlataformaPct.clamp(0.0, 500.0).toDouble();
    final taxaFixa =
        double.parse((regra.taxaFixa * fatorUrg).toStringAsFixed(2));
    final custoAdm = double.parse((custoPrestador * 0.08).toStringAsFixed(2));
    final taxasOp = double.parse((custoPrestador * 0.05).toStringAsFixed(2));
    final tributos = double.parse((custoPrestador * 0.09).toStringAsFixed(2));

    var margemBruta = double.parse(
      (custoPrestador * (margemPct / 100.0) + taxaFixa).toStringAsFixed(2),
    );
    if (modo == 'PREDEFINIDO') {
      margemPct = margemPct < 105.0 ? 105.0 : margemPct;
      margemBruta = double.parse(
        (custoPrestador * (margemPct / 100.0) + taxaFixa).toStringAsFixed(2),
      );
      final minMargemBruta = double.parse(
        (custoPrestador + custoAdm + taxasOp + tributos + 35.0)
            .toStringAsFixed(2),
      );
      if (margemBruta < minMargemBruta) {
        margemBruta = minMargemBruta;
      }
    }

    final plataformaLiquido = double.parse(
      (margemBruta - (custoAdm + taxasOp + tributos)).toStringAsFixed(2),
    );
    final valorFinal =
        double.parse((custoPrestador + margemBruta).toStringAsFixed(2));

    return Precificacao(
      custoPrestador: custoPrestador,
      custosAdministrativos: custoAdm,
      taxasOperacionais: taxasOp,
      tributosAplicaveis: tributos,
      margemComercialPercentual: margemPct,
      margemComercialValor: plataformaLiquido,
      valorFinal: valorFinal,
    );
  }

  Precificacao calcularPrecificacaoLocal(
    NivelComplexidade complexidade,
    double margemPercentual,
  ) {
    double custoPrestador = 3200;
    double custoAdm = 450;
    double taxas = 180;
    double tributos = 350;

    switch (complexidade) {
      case NivelComplexidade.baixa:
        custoPrestador = 1800;
        custoAdm = 300;
        taxas = 100;
        tributos = 220;
        break;
      case NivelComplexidade.moderada:
        custoPrestador = 3200;
        custoAdm = 450;
        taxas = 180;
        tributos = 350;
        break;
      case NivelComplexidade.alta:
        custoPrestador = 5500;
        custoAdm = 750;
        taxas = 280;
        tributos = 580;
        break;
      case NivelComplexidade.muitoAlta:
        custoPrestador = 8900;
        custoAdm = 1200;
        taxas = 450;
        tributos = 950;
        break;
      case NivelComplexidade.critica:
        custoPrestador = 14500;
        custoAdm = 1900;
        taxas = 750;
        tributos = 1600;
        break;
    }

    final subtotal = custoPrestador + custoAdm + taxas + tributos;
    final margemValor = (subtotal * margemPercentual) / 100.0;
    final total = subtotal + margemValor;

    return Precificacao(
      custoPrestador: custoPrestador,
      custosAdministrativos: custoAdm,
      taxasOperacionais: taxas,
      tributosAplicaveis: tributos,
      margemComercialPercentual: margemPercentual,
      margemComercialValor: double.parse(margemValor.toStringAsFixed(2)),
      valorFinal: double.parse(total.toStringAsFixed(2)),
    );
  }

  Future<void> avancarParaProposta() async {
    final comp = diagnostico?.complexidade ??
        problemaAtual?.complexidade ??
        NivelComplexidade.moderada;
    precificacao = calcularPrecificacaoPorMolde(
      problemaSelecionadoId,
      urgencia,
      comp,
      categoriaIdFallback: categoriaSelecionadaId,
    );

    final ano = DateTime.now().year;
    final numero = (casos.length + 109).toString().padLeft(6, '0');
    protocoloAtual = 'OMNI-$ano-$numero';
    final agora = DateTime.now().toIso8601String();

    final novoCaso = CasoRecuperacao(
      id: 'caso_${DateTime.now().millisecondsSinceEpoch}',
      protocolo: protocoloAtual,
      empresaId: empresa.id,
      empresa: empresa,
      categoriaId: categoriaSelecionadaId,
      categoriaNome: categoriaAtual.titulo,
      subcategoria: subcategoriaSelecionada,
      tipoPessoa: empresa.tipoPessoa,
      frenteId: frenteSelecionadaId,
      problemaId: problemaSelecionadoId,
      isCredito: isDemandaCredito,
      urgenciaInformada: urgencia,
      respostasQuestionario: Map<String, String>.from(respostasQuestionario),
      documentos: List<DocumentoAnexo>.from(documentos),
      diagnostico: diagnostico,
      precificacao: precificacao,
      status: StatusCaso.propostaDisponivel,
      dataCriacao: agora,
      dataAtualizacao: agora,
      historicoStatus: [
        HistoricoStatusItem(
          status: StatusCaso.cadastrado,
          dataHora: agora,
          observacao:
              'Cadastro (${empresa.tipoPessoa}) e demanda de intermediação inicializados.',
        ),
        HistoricoStatusItem(
          status: StatusCaso.emAnalise,
          dataHora: agora,
          observacao: 'Triagem de complexidade e diagnóstico concluídos.',
        ),
        HistoricoStatusItem(
          status: StatusCaso.propostaDisponivel,
          dataHora: agora,
          observacao: 'Proposta gerada com protocolo oficial.',
        ),
      ],
    );

    casos.insert(0, novoCaso);

    await PonteSincronizacaoService.enviarEmpresaECaso(
      empresa: empresa,
      caso: novoCaso,
    );

    etapaAtual = 2;
    if (etapaMaximaAlcancada < 2) etapaMaximaAlcancada = 2;
    notifyListeners();
  }

  Future<void> registrarAceite({
    required String nomeRepresentante,
    required String cpf,
    required String cargo,
    bool aceiteRegressoIndenizacao = true,
    bool aceiteForo = true,
  }) async {
    registrandoAceite = true;
    notifyListeners();

    final contratosService = ContratosAceitesService();
    final cidadeUf = [empresa.cidade, empresa.estado]
        .where((e) => e.trim().isNotEmpty)
        .join('/');
    final res = await contratosService.registrarAceiteFormal(
      protocolo: protocoloAtual,
      nomeRepresentante: nomeRepresentante,
      cpf: cpf,
      cargo: cargo,
      cnpj: empresa.cnpj,
      cidadeUf: cidadeUf,
      paisCodigo: empresa.paisCodigo,
      aceiteRegressoIndenizacao: aceiteRegressoIndenizacao,
      aceiteForo: aceiteForo,
    );

    final local = res['aceiteLocal'] as AceiteEletronico;
    if (res['sucesso'] == true) {
      aceiteAtual = AceiteEletronico(
        id: (res['aceiteId'] ?? local.id).toString(),
        protocolo: local.protocolo,
        nomeRepresentante: local.nomeRepresentante,
        cpf: local.cpf,
        cargo: local.cargo,
        declaracaoPoderes: local.declaracaoPoderes,
        aceiteTermosIntermediacao: local.aceiteTermosIntermediacao,
        aceiteRegressoIndenizacao: aceiteRegressoIndenizacao,
        aceiteForo: aceiteForo,
        dataHora: (res['dataHora'] ?? local.dataHora).toString(),
        ipServidor: (res['ipOrigem'] ?? local.ipServidor).toString(),
        deviceId: local.deviceId,
        geolocalizacao: local.geolocalizacao,
        userAgent: local.userAgent,
        versaoContrato: local.versaoContrato,
        hashTermos: local.hashTermos,
        hashAutenticidade: (res['hash'] ?? local.hashAutenticidade).toString(),
        sessaoId: local.sessaoId,
      );
    } else {
      aceiteAtual = local;
    }

    final idx = casos.indexWhere((c) => c.protocolo == protocoloAtual);
    if (idx != -1) {
      final ver = obterVersaoTermosPorPais(empresa.paisCodigo);
      casos[idx].aceite = aceiteAtual;
      casos[idx].status = StatusCaso.aguardandoPagamento;
      casos[idx].historicoStatus.add(
            HistoricoStatusItem(
              status: StatusCaso.aguardandoPagamento,
              dataHora: DateTime.now().toIso8601String(),
              observacao:
                  'Aceite eletrônico formalizado ($ver) por $nomeRepresentante ($cargo) | Device: ${aceiteAtual?.deviceId ?? ''} | Hash: ${(aceiteAtual?.hashAutenticidade ?? '').length >= 12 ? aceiteAtual!.hashAutenticidade.substring(0, 12) : ''}.',
            ),
          );

      await PonteSincronizacaoService.enviarEmpresaECaso(
        empresa: empresa,
        caso: casos[idx],
      );
    }

    registrandoAceite = false;
    etapaAtual = 3;
    if (etapaMaximaAlcancada < 3) etapaMaximaAlcancada = 3;
    notifyListeners();
  }

  void concluirPagamentoNoCaso({
    required PagamentoInfo pagamento,
    required OrdemServico ordemServico,
  }) {
    final idx = casos.indexWhere((c) => c.protocolo == protocoloAtual);
    if (idx != -1) {
      final caso = casos[idx];
      final valorTotal = pagamento.valor > 0
          ? pagamento.valor
          : (caso.precificacao?.valorFinal ?? 0);
      final taxa = caso.precificacao?.margemComercialValor ??
          double.parse((valorTotal * (margemPadrao / 100)).toStringAsFixed(2));
      final repasse =
          double.parse((valorTotal - taxa).clamp(0, valorTotal).toStringAsFixed(2));

      caso.pagamento = pagamento;
      caso.ordemServico = ordemServico;
      caso.transacaoEscrow = TransacaoEscrow(
        protocolo: caso.protocolo,
        empresaNome: caso.empresa.razaoSocial,
        valorTotal: valorTotal,
        taxaPlataforma: taxa,
        valorLiquidoParceiro: repasse,
        status: 'RETIDO_ESCROW',
        formaPagamento: pagamento.metodo,
        dataHora: pagamento.dataHora,
      );
      caso.status = StatusCaso.pagamentoConfirmado;
      caso.dataAtualizacao = DateTime.now().toIso8601String();
      caso.historicoStatus.add(
        HistoricoStatusItem(
          status: StatusCaso.pagamentoConfirmado,
          dataHora: DateTime.now().toIso8601String(),
          observacao:
              'Pagamento validado em custódia Escrow (RETIDO_ESCROW). Ordem de Serviço ${ordemServico.id} aberta.',
        ),
      );
      notifyListeners();

      PonteSincronizacaoService.enviarEmpresaECaso(
        empresa: caso.empresa,
        caso: caso,
      );
    }
  }

  /// Ranqueia parceiros homologados por afinidade lexical.
  List<ParceiroSolucao> executarMatchParceiro(String textoDemanda) {
    final termos = textoDemanda
        .toLowerCase()
        .split(RegExp(r'[^a-záéíóúâêôãõç0-9]+'))
        .where((t) => t.length >= 3)
        .toList();

    final aprovados =
        parceiros.where((p) => p.status.toUpperCase() == 'APROVADO').toList();

    aprovados.sort((a, b) {
      int score(ParceiroSolucao p) {
        final alvo = '${p.categoria} ${p.especialidade} ${p.razaoSocialNome}'
            .toLowerCase();
        var s = 0;
        for (final t in termos) {
          if (alvo.contains(t)) s += 2;
        }
        return s;
      }

      final diff = score(b).compareTo(score(a));
      if (diff != 0) return diff;
      return b.avaliacao.compareTo(a.avaliacao);
    });
    return aprovados;
  }

  Future<String?> cadastrarParceiro({
    required String razaoSocialNome,
    required String documento,
    required String categoria,
    required String especialidade,
    double taxaComissao = 20,
    String pixKeyType = 'CNPJ',
    String pixKey = '',
  }) async {
    final nome = razaoSocialNome.trim();
    if (nome.length < 3) {
      return 'Informe a razão social ou nome completo do parceiro.';
    }
    final dig = ValidadoresOmniService.apenasDigitos(documento);
    final docValido = dig.length == 14
        ? ValidadoresOmniService.validarCnpj(dig)
        : ValidadoresOmniService.validarCpf(dig);
    if (!docValido) {
      return 'CPF ou CNPJ do parceiro inválido (falha na validação Módulo-11).';
    }

    var pixNormalizada = '';
    if (pixKey.trim().isNotEmpty) {
      final (ok, res) =
          ValidadoresOmniService.validarChavePix(pixKeyType, pixKey);
      if (!ok) return res;
      pixNormalizada = res;
    }

    final novo = ParceiroSolucao(
      id: 'parc_${DateTime.now().millisecondsSinceEpoch}',
      razaoSocialNome: nome,
      documento: dig.length == 14
          ? ValidadoresOmniService.formatarCnpj(dig)
          : ValidadoresOmniService.formatarCpf(dig),
      categoria: categoria,
      especialidade: especialidade.trim(),
      taxaComissaoPlataforma: taxaComissao.clamp(5, 50).toDouble(),
      status: 'PENDENTE',
      pixKey: pixNormalizada,
      pixKeyType: pixKeyType,
      avaliacao: 5.0,
      origem: 'DART',
    );
    parceiros.insert(0, novo);
    notifyListeners();
    final res = await PonteSincronizacaoService.enviarParceiro(novo);
    if (res['parceiroId'] != null) {
      parceiros[0] = ParceiroSolucao(
        id: res['parceiroId'].toString(),
        razaoSocialNome: novo.razaoSocialNome,
        documento: novo.documento,
        categoria: novo.categoria,
        especialidade: novo.especialidade,
        taxaComissaoPlataforma: novo.taxaComissaoPlataforma,
        status: 'PENDENTE',
        pixKey: pixNormalizada.isNotEmpty ? '*** Salva no servidor ***' : '',
        pixKeyType: novo.pixKeyType,
        avaliacao: novo.avaliacao,
        origem: 'SERVIDOR_SQL',
      );
      notifyListeners();
    }
    return null;
  }

  Future<void> aprovarOuRejeitarParceiro(
    String parceiroId,
    String novoStatus,
  ) async {
    final idx = parceiros.indexWhere((p) => p.id == parceiroId);
    if (idx == -1) return;
    parceiros[idx].status = novoStatus;
    notifyListeners();
    await OmniBackendUniversal.executar(
      targetMethod: 'parceiro_moderar',
      arguments: {
        'parceiroId': parceiroId,
        'status': novoStatus == 'APROVADO' ? 'ATIVO' : novoStatus,
      },
      queueIfOffline: true,
    );
  }

  Future<String?> configurarPixParceiro(
    String parceiroId,
    String pixKeyType,
    String pixKey,
  ) async {
    final (ok, res) = ValidadoresOmniService.validarChavePix(pixKeyType, pixKey);
    if (!ok) return res;

    final idx = parceiros.indexWhere((p) => p.id == parceiroId);
    if (idx == -1) return 'Parceiro não encontrado.';
    parceiros[idx].pixKeyType = pixKeyType;
    parceiros[idx].pixKey = isOwnerAdmin ? res : '*** Salva no servidor ***';
    notifyListeners();

    await OmniBackendUniversal.executar(
      targetMethod: 'parceiro_pix_salvar',
      arguments: {
        'parceiroId': parceiroId,
        'tipoChavePix': pixKeyType,
        'chavePix': res,
      },
      queueIfOffline: true,
    );
    return null;
  }

  Future<void> distribuirParceiroCaso({
    required String protocolo,
    required String parceiroId,
    String? servicoId,
  }) async {
    final cIdx = casos.indexWhere((c) => c.protocolo == protocolo);
    final pIdx = parceiros.indexWhere((p) => p.id == parceiroId);
    if (cIdx == -1 || pIdx == -1) return;

    final caso = casos[cIdx];
    final parc = parceiros[pIdx];
    final agora = DateTime.now().toIso8601String();
    final servico = servicoId != null
        ? catalogoServicos.where((s) => s.id == servicoId).firstOrNull
        : null;

    caso.parceiroIdPhp = parc.id;
    caso.parceiroCategoria = parc.categoria;
    final osAtual = caso.ordemServico ??
        OrdemServico(
          id: 'OS-2026-${(10000 + casos.length).toString()}',
          protocoloCaso: protocolo,
          especialidade: servico?.tituloSolucao ?? parc.especialidade,
          statusExecucao: 'EM_ANDAMENTO',
          entregaveis: servico?.entregaveis ??
              const [
                'Auditoria documental e parecer inicial',
                'Execução técnica de recuperação e saneamento',
              ],
          historicoNotas: [],
        );
    osAtual.prestadorNome = parc.razaoSocialNome;
    osAtual.prestadorTipo = parc.categoria;
    osAtual.dataDesignacao = agora;
    osAtual.statusExecucao = 'EM_ANDAMENTO';
    if (servico != null) {
      osAtual.especialidade = servico.tituloSolucao;
      if (servico.entregaveis.isNotEmpty) {
        osAtual.entregaveis = List<String>.from(servico.entregaveis);
      }
    }
    osAtual.historicoNotas.add(
      NotaOS(
        data: agora,
        autor: 'Central de Distribuição OMNI',
        mensagem:
            'Parceiro ${parc.razaoSocialNome} (${parc.categoria}) designado para execução da OS.',
      ),
    );
    caso.ordemServico = osAtual;
    caso.status = StatusCaso.prestadorDesignado;
    caso.dataAtualizacao = agora;
    caso.historicoStatus.add(
      HistoricoStatusItem(
        status: StatusCaso.prestadorDesignado,
        dataHora: agora,
        observacao:
            'Parceiro homologado designado: ${parc.razaoSocialNome} (${parc.categoria}).',
      ),
    );

    if (caso.transacaoEscrow != null) {
      final total = caso.transacaoEscrow!.valorTotal;
      final comissao = double.parse(
        (total * (parc.taxaComissaoPlataforma / 100)).toStringAsFixed(2),
      );
      final repasse = double.parse((total - comissao).toStringAsFixed(2));
      caso.transacaoEscrow = TransacaoEscrow(
        protocolo: protocolo,
        empresaNome: caso.empresa.razaoSocial,
        valorTotal: total,
        taxaPlataforma: comissao,
        valorLiquidoParceiro: repasse,
        status: caso.transacaoEscrow!.status,
        formaPagamento: caso.transacaoEscrow!.formaPagamento,
        dataHora: caso.transacaoEscrow!.dataHora,
      );
    }

    notifyListeners();

    await PonteSincronizacaoService.distribuirCasoNaPonte(
      protocolo: protocolo,
      parceiroId: parc.id,
      parceiroNome: parc.razaoSocialNome,
      parceiroCategoria: parc.categoria,
      especialidade: osAtual.especialidade,
      novoStatus: StatusCaso.prestadorDesignado,
      novaNotaOs:
          'Parceiro ${parc.razaoSocialNome} (${parc.categoria}) alocado via Hub Administrativo.',
      comissaoPlataforma: caso.transacaoEscrow?.taxaPlataforma,
      repasseParceiro: caso.transacaoEscrow?.valorLiquidoParceiro,
    );
    await PonteSincronizacaoService.enviarEmpresaECaso(
      empresa: caso.empresa,
      caso: caso,
    );
  }

  Future<void> liberarRepasseEscrow(String protocolo) async {
    final idx = casos.indexWhere((c) => c.protocolo == protocolo);
    if (idx == -1) return;
    final caso = casos[idx];
    final agora = DateTime.now().toIso8601String();

    if (caso.transacaoEscrow != null) {
      caso.transacaoEscrow!.status = 'LIBERADO_PARCEIRO';
    }
    caso.status = StatusCaso.concluido;
    caso.dataAtualizacao = agora;
    caso.ordemServico?.statusExecucao = 'CONCLUIDA';
    caso.ordemServico?.historicoNotas.add(
      NotaOS(
        data: agora,
        autor: 'Custódia Escrow OMNI',
        mensagem:
            'Repasse financeiro liberado ao parceiro e caso encerrado com êxito.',
      ),
    );
    caso.historicoStatus.add(
      HistoricoStatusItem(
        status: StatusCaso.concluido,
        dataHora: agora,
        observacao:
            'Custódia Escrow liberada ao parceiro (${caso.transacaoEscrow?.status ?? 'LIBERADO_PARCEIRO'}).',
      ),
    );
    notifyListeners();

    await PonteSincronizacaoService.distribuirCasoNaPonte(
      protocolo: protocolo,
      novoStatus: StatusCaso.concluido,
      novaNotaOs: 'Repasse Escrow liberado ao parceiro.',
      liberarEscrow: true,
    );
    await PonteSincronizacaoService.enviarEmpresaECaso(
      empresa: caso.empresa,
      caso: caso,
    );
  }

  Future<void> atualizarStatusCaso(
    String protocolo,
    StatusCaso novoStatus,
    String observacao,
  ) async {
    final idx = casos.indexWhere((c) => c.protocolo == protocolo);
    if (idx != -1) {
      casos[idx].status = novoStatus;
      casos[idx].dataAtualizacao = DateTime.now().toIso8601String();
      casos[idx].historicoStatus.add(
            HistoricoStatusItem(
              status: novoStatus,
              dataHora: DateTime.now().toIso8601String(),
              observacao: observacao,
            ),
          );
      notifyListeners();

      await PonteSincronizacaoService.distribuirCasoNaPonte(
        protocolo: protocolo,
        novoStatus: novoStatus,
        novaNotaOs: observacao,
      );
      await PonteSincronizacaoService.enviarEmpresaECaso(
        empresa: casos[idx].empresa,
        caso: casos[idx],
      );
    }
  }

  Future<void> adicionarNotaOS(String protocolo, String nota) async {
    final idx = casos.indexWhere((c) => c.protocolo == protocolo);
    if (idx != -1) {
      final agora = DateTime.now().toIso8601String();
      casos[idx].dataAtualizacao = agora;
      casos[idx].historicoStatus.add(
            HistoricoStatusItem(
              status: casos[idx].status,
              dataHora: agora,
              observacao: nota,
            ),
          );
      casos[idx].ordemServico?.historicoNotas.add(
            NotaOS(
              data: agora,
              autor: 'Operador / Empresa',
              mensagem: nota,
            ),
          );
      notifyListeners();

      await OmniBackendUniversal.executar(
        targetMethod: 'os_nota_adicionar',
        arguments: {
          'protocolo': protocolo,
          'autor': 'Operador / Empresa',
          'mensagem': nota,
        },
        queueIfOffline: true,
      );
    }
  }
}
