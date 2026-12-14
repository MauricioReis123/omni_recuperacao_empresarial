import 'dart:async';
import 'dart:convert';
import '../data/catalogo_problemas_data.dart';
import '../data/termos_blindagem_juridica.dart';
import '../models/omni_models.dart';
import 'backends_service.dart';

/// Serviço de normalização canônica e sincronização segura via Ponte OMNI.
/// Toda comunicação de rede (SQL privativo, Firebase RTDB e Ponte PHP) passa
/// exclusivamente por `OmniBackendUniversal.executar`, sem acesso HTTP direto
/// ou credenciais expostas no aplicativo Dart.
class PonteSincronizacaoService {
  static String normalizarCnpj(String cnpj) {
    return cnpj.replaceAll(RegExp(r'\D+'), '');
  }

  static String formatarCnpj(String cnpj) {
    final d = normalizarCnpj(cnpj);
    if (d.length != 14) return cnpj;
    return '${d.substring(0, 2)}.${d.substring(2, 5)}.${d.substring(5, 8)}/${d.substring(8, 12)}-${d.substring(12, 14)}';
  }

  static String formatarCpf(String cpf) {
    final d = normalizarCnpj(cpf);
    if (d.length != 11) return cpf;
    return '${d.substring(0, 3)}.${d.substring(3, 6)}.${d.substring(6, 9)}-${d.substring(9, 11)}';
  }

  static String formatarDocumento(String doc) {
    final d = normalizarCnpj(doc);
    if (d.length == 14) return formatarCnpj(d);
    if (d.length == 11) return formatarCpf(d);
    return doc;
  }

  /// Blindagem Anti-Bypass reforçada para texto exibido antes de liberação/desbloqueio.
  /// Mascara e-mails, telefones, CPF/CNPJ com ou sem pontuação, CEPs e endereços.
  static String blindarTexto(
    String texto, {
    List<String> extraTerms = const [],
  }) {
    var out = texto;
    if (out.trim().isEmpty) return '';

    for (final term in extraTerms) {
      final t = term.trim();
      if (t.length >= 4) {
        out = out.replaceAll(
          RegExp(RegExp.escape(t), caseSensitive: false),
          '[dado protegido OMNI]',
        );
      }
    }

    out = out.replaceAll(
      RegExp(r'\b[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}\b'),
      '[e-mail protegido OMNI]',
    );
    out = out.replaceAll(
      RegExp(r'\b\d{2}\.?\d{3}\.?\d{3}/?\d{4}-?\d{2}\b'),
      '[CNPJ protegido OMNI]',
    );
    out = out.replaceAll(
      RegExp(r'\b\d{3}\.?\d{3}\.?\d{3}-?\d{2}\b'),
      '[CPF protegido OMNI]',
    );
    out = out.replaceAll(
      RegExp(r'\b\d{5}-?\d{3}\b'),
      '[CEP protegido]',
    );
    out = out.replaceAll(
      RegExp(
        r'(?:\+?55\s*)?(?:\(?\d{2}\)?[\s\-]?)?(?:9\d{4}|\d{4})[\s\-]?\d{4}',
      ),
      '[contato protegido OMNI]',
    );
    out = out.replaceAll(
      RegExp(
        r'\b(?:Rua|R\.|Avenida|Av\.|Alameda|Travessa|Pra[cç]a|Rodovia|Estrada)\s+[^,\n\|]{3,60}',
        caseSensitive: false,
      ),
      '[endereço protegido OMNI]',
    );
    return out;
  }

  static String inferirPorte(double faturamentoMensal) {
    if (faturamentoMensal <= 6750) return 'MEI';
    if (faturamentoMensal <= 30000) return 'ME';
    if (faturamentoMensal <= 400000) return 'EPP';
    if (faturamentoMensal <= 2500000) return 'MEDIO';
    return 'GRANDE';
  }

  static String inferirCategoriaId(String tipoCrise) {
    final t = tipoCrise.toLowerCase();
    if (t.contains('tribut') ||
        t.contains('fiscal') ||
        t.contains('pgfn') ||
        t.contains('refis')) {
      return 'tributario';
    }
    if (t.contains('banc') ||
        t.contains('sisbajud') ||
        t.contains('giro') ||
        t.contains('crédito') ||
        t.contains('credito')) {
      return 'financeiro_bancario';
    }
    if (t.contains('protesto') ||
        t.contains('cartór') ||
        t.contains('cartor')) {
      return 'cartorario_protestos';
    }
    if (t.contains('falên') ||
        t.contains('falen') ||
        t.contains('recupera') ||
        t.contains('judicial')) {
      return 'recuperacao_judicial';
    }
    if (t.contains('folha') || t.contains('trabalh')) {
      return 'trabalhista';
    }
    if (t.contains('fornecedor') || t.contains('operac')) {
      return 'operacional_fornecedores';
    }
    return kCategoriasProblemas.first.id;
  }

  static Map<String, dynamic> montarPayloadCanonico({
    required Empresa empresa,
    CasoRecuperacao? caso,
    String? categoriaId,
    String? categoriaNome,
    String? subcategoria,
    String? urgencia,
    String? frenteId,
    String? problemaId,
    bool? isCredito,
    Map<String, String>? respostasQuestionario,
    String? protocoloOverride,
  }) {
    final cnpjLimpo = normalizarCnpj(empresa.cnpj);
    final proto = protocoloOverride ??
        caso?.protocolo ??
        'DART-CAD-$cnpjLimpo';
    final tpRaw = (caso?.tipoPessoa ?? empresa.tipoPessoa).trim().toUpperCase();
    final tp = tpRaw == 'PF' ? 'PF' : 'PJ';
    final isPF = tp == 'PF';
    final catId = caso?.categoriaId ?? categoriaId ?? 'tributario';
    final catNome =
        caso?.categoriaNome ?? categoriaNome ?? 'Problemas Tributários';
    final sub = caso?.subcategoria ?? subcategoria ?? catNome;
    final fId = caso?.frenteId ?? frenteId ?? '';
    final pId = caso?.problemaId ?? problemaId ?? '';
    final ehCredito = isCredito ??
        caso?.isCredito ??
        problemaEhCredito(pId, categoriaId: catId, subcategoria: sub);
    final rotuloAnonimo =
        isPF ? 'Solicitante PF Protegido' : 'Solicitante PJ Protegido';
    final urg = caso?.urgenciaInformada ?? urgencia ?? 'ALTA';
    final resp = caso?.respostasQuestionario ?? respostasQuestionario ?? {};

    var detalhe =
        'Solicitação ($tp) originada no app Dart/Flutter OMNI para $catNome ($sub) | Urgência: $urg | Situação: ${isPF ? 'PESSOA_FISICA' : empresa.situacaoOperacional}.';
    if (resp.isNotEmpty) {
      detalhe += ' Questionário: ${jsonEncode(resp)}';
    }
    if (detalhe.length < 24) {
      detalhe = detalhe.padRight(24, ' ');
    }
    final detalheBlindado = blindarTexto(
      detalhe,
      extraTerms: [
        empresa.razaoSocial,
        empresa.nomeFantasia,
        empresa.representanteNome,
        empresa.endereco,
      ],
    );

    return {
      'ponteId': 'DART-$tp-$cnpjLimpo',
      'origem': 'DART',
      'protocolo': proto,
      'tipoPessoa': tp,
      'tipo_pessoa': tp,
      'paisCodigo': empresa.paisCodigo,
      'pais_codigo': empresa.paisCodigo,
      'frenteId': fId,
      'frente_id': fId,
      'problemaId': pId,
      'problema_id': pId,
      'isCredito': ehCredito,
      'is_credito': ehCredito ? 1 : 0,
      'solicitanteRotuloAnonimo': rotuloAnonimo,
      'cnpj': empresa.cnpj,
      'cnpjLimpo': cnpjLimpo,
      'razaoSocial': empresa.razaoSocial,
      'razao_social': empresa.razaoSocial,
      'nomeFantasia': isPF
          ? empresa.razaoSocial
          : (empresa.nomeFantasia.isNotEmpty
              ? empresa.nomeFantasia
              : empresa.razaoSocial),
      'porte': isPF
          ? 'PF'
          : (empresa.porte.isNotEmpty
              ? empresa.porte
              : inferirPorte(empresa.faturamentoMensal)),
      'cnae': isPF ? '' : empresa.cnae,
      'endereco': empresa.endereco,
      'cep': empresa.cep,
      'cidade': empresa.cidade,
      'estado': empresa.estado,
      'telefone': empresa.telefone,
      'email': empresa.email,
      'representanteNome': empresa.representanteNome.isNotEmpty
          ? empresa.representanteNome
          : (isPF ? empresa.razaoSocial : ''),
      'responsavel_nome': empresa.representanteNome.isNotEmpty
          ? empresa.representanteNome
          : (isPF ? empresa.razaoSocial : ''),
      'representanteCpf': empresa.representanteCpf.isNotEmpty
          ? empresa.representanteCpf
          : (isPF ? empresa.cnpj : ''),
      'representanteCargo': isPF
          ? 'Titular (Pessoa Física)'
          : empresa.representanteCargo,
      'socios': isPF ? [] : empresa.socios.map((s) => s.toJson()).toList(),
      'funcionariosQtd': isPF ? 0 : empresa.funcionariosQtd,
      'faturamentoMensal': isPF ? 0 : empresa.faturamentoMensal,
      'faturamento_medio': isPF ? 0 : empresa.faturamentoMensal,
      'faturamentoAnual': isPF
          ? 0
          : (empresa.faturamentoAnual > 0
              ? empresa.faturamentoAnual
              : empresa.faturamentoMensal * 12),
      'endividamentoTotal': empresa.endividamentoTotal,
      'passivo_total': empresa.endividamentoTotal,
      'estabelecimentosQtd': isPF ? 1 : empresa.estabelecimentosQtd,
      'situacaoOperacional':
          isPF ? 'PESSOA_FISICA' : empresa.situacaoOperacional,
      'categoriaId': catId,
      'categoriaNome': catNome,
      'subcategoria': sub,
      'tipoCrise': '$catNome - $sub',
      'tipo_crise': '$catNome - $sub',
      'detalheCrise': detalhe,
      'detalhe_crise': detalhe,
      'detalheCriseBlindado': detalheBlindado,
      'urgencia': urg,
      'respostasQuestionario': resp,
      if (caso?.diagnostico != null) 'diagnostico': caso!.diagnostico!.toJson(),
      if (caso?.precificacao != null)
        'precificacao': caso!.precificacao!.toJson(),
      'statusCaso': caso?.status.codigo ?? 'EM_ANALISE',
      'statusPagamento': caso?.pagamento?.status ?? 'PENDENTE',
      'valorIntermediacao': caso?.precificacao?.valorFinal ?? 0,
      if (caso?.ordemServico != null)
        'ordemServico': caso!.ordemServico!.toJson(),
      if (caso?.ordemServico != null)
        'notasOs':
            caso!.ordemServico!.historicoNotas.map((n) => n.toJson()).toList(),
      if (caso != null)
        'historicoStatus':
            caso.historicoStatus.map((h) => h.toJson()).toList(),
      if (caso?.parceiroIdPhp != null) 'parceiroIdPhp': caso!.parceiroIdPhp,
      if (caso?.parceiroCategoria != null)
        'parceiroCategoria': caso!.parceiroCategoria,
      if (caso?.transacaoEscrow != null)
        'transacaoEscrow': caso!.transacaoEscrow!.toJson(),
      'aceiteCadastroTermos': caso?.aceite != null,
      'aceiteCadastroVersao':
          caso?.aceite?.versaoContrato ?? kVersaoTermosJuridicos,
      'aceiteCadastroHash':
          caso?.aceite?.hashAutenticidade ?? calcularHashTermosJuridicos(),
      'aceiteCadastroDeviceId': caso?.aceite?.deviceId ?? '',
      'aceiteCadastroGeo': caso?.aceite?.geolocalizacao ?? '',
      'atualizadoEm': DateTime.now().toUtc().toIso8601String(),
    };
  }

  /// Sincroniza empresa/caso com o backend PHP seguro (SQL privativo + Ponte Firebase RTDB).
  static Future<Map<String, dynamic>> enviarEmpresaECaso({
    required Empresa empresa,
    CasoRecuperacao? caso,
    String? categoriaId,
    String? categoriaNome,
    String? subcategoria,
    String? urgencia,
    String? frenteId,
    String? problemaId,
    bool? isCredito,
    Map<String, String>? respostasQuestionario,
    String? protocoloOverride,
  }) async {
    final cnpjLimpo = normalizarCnpj(empresa.cnpj);
    if (cnpjLimpo.length < 11) {
      return {'sucesso': false, 'mensagem': 'CNPJ/CPF inválido para sincronização.'};
    }

    if (caso != null) {
      return OmniBackendUniversal.executar(
        targetMethod: 'caso_salvar',
        arguments: {
          'caso': caso.toJson(),
        },
        queueIfOffline: true,
      );
    }

    return OmniBackendUniversal.executar(
      targetMethod: 'empresa_salvar',
      arguments: {
        'empresa': empresa.toJson(),
        if (categoriaId != null) 'categoriaId': categoriaId,
        if (categoriaNome != null) 'categoriaNome': categoriaNome,
        if (subcategoria != null) 'subcategoria': subcategoria,
        if (urgencia != null) 'urgencia': urgencia,
        if (frenteId != null) 'frenteId': frenteId,
        if (problemaId != null) 'problemaId': problemaId,
        if (isCredito != null) 'isCredito': isCredito,
      },
      queueIfOffline: true,
    );
  }

  /// Envia cadastro/atualização de parceiro via backend PHP seguro.
  static Future<Map<String, dynamic>> enviarParceiro(
    ParceiroSolucao parceiro,
  ) async {
    return OmniBackendUniversal.executar(
      targetMethod: 'parceiro_cadastrar',
      arguments: {
        'id': parceiro.id,
        'razaoSocialNome': parceiro.razaoSocialNome,
        'cnpjCpf': parceiro.documento,
        'categoria': parceiro.categoria,
        'especialidades': parceiro.especialidade
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        'taxaComissaoPlataforma': parceiro.taxaComissaoPlataforma,
        'chavePix': parceiro.pixKey,
        'tipoChavePix': parceiro.pixKeyType,
      },
      queueIfOffline: true,
    );
  }

  /// Sincroniza distribuição de parceiro, atualização de status ou nota na OS via backend PHP.
  static Future<void> distribuirCasoNaPonte({
    required String protocolo,
    String? parceiroId,
    String? parceiroNome,
    String? parceiroCategoria,
    String? especialidade,
    StatusCaso? novoStatus,
    String? novaNotaOs,
    bool liberarEscrow = false,
    double? comissaoPlataforma,
    double? repasseParceiro,
  }) async {
    if (parceiroId != null && parceiroId.isNotEmpty) {
      await OmniBackendUniversal.executar(
        targetMethod: 'caso_distribuir',
        arguments: {
          'protocolo': protocolo,
          'parceiroId': parceiroId,
          if (parceiroNome != null) 'parceiroNome': parceiroNome,
          if (parceiroCategoria != null) 'parceiroCategoria': parceiroCategoria,
          if (especialidade != null) 'especialidade': especialidade,
          if (comissaoPlataforma != null)
            'comissaoPlataforma': comissaoPlataforma,
          if (repasseParceiro != null) 'repasseParceiro': repasseParceiro,
        },
        queueIfOffline: true,
      );
    }

    if (liberarEscrow) {
      await OmniBackendUniversal.executar(
        targetMethod: 'escrow_liberar',
        arguments: {'protocolo': protocolo},
        queueIfOffline: true,
      );
    }

    if (novoStatus != null) {
      await OmniBackendUniversal.executar(
        targetMethod: 'caso_status_atualizar',
        arguments: {
          'protocolo': protocolo,
          'status': novoStatus.codigo,
        },
        queueIfOffline: true,
      );
    }

    if (novaNotaOs != null && novaNotaOs.trim().isNotEmpty) {
      await OmniBackendUniversal.executar(
        targetMethod: 'os_nota_adicionar',
        arguments: {
          'protocolo': protocolo,
          'autor': 'Central OMNI',
          'mensagem': novaNotaOs.trim(),
        },
        queueIfOffline: true,
      );
    }
  }

  /// Salva regra de margem comercial no servidor PHP (SQL + RTDB `ponte_config`).
  static Future<void> salvarMargemNaPonte(double margem) async {
    await OmniBackendUniversal.executar(
      targetMethod: 'margem_salvar',
      arguments: {
        'taxaComissaoPercentual': margem,
      },
      queueIfOffline: true,
    );
  }

  /// Lista a matriz editável de precificação por molde (PJ e PF) do servidor PHP.
  static Future<Map<String, RegraPrecificacaoMolde>>
      buscarMoldesPrecificacaoRemotos() async {
    final mapa = <String, RegraPrecificacaoMolde>{};
    try {
      final res = await OmniBackendUniversal.executar(
        targetMethod: 'ponte_moldes_precificacao',
      );
      if (res['sucesso'] == true && res['moldes'] is List) {
        for (final item in (res['moldes'] as List)) {
          if (item is Map) {
            final r =
                RegraPrecificacaoMolde.fromJson(Map<String, dynamic>.from(item));
            if (r.problemaId.isNotEmpty) {
              mapa[r.problemaId] = r;
            }
          }
        }
      }
    } catch (_) {}
    return mapa;
  }

  /// Salva ou restaura alteração individual de molde de precificação na matriz do servidor PHP (SQL + RTDB `ponte_config_moldes`).
  static Future<Map<String, dynamic>> salvarMoldePrecificacaoRemoto(
    RegraPrecificacaoMolde regra, {
    bool restaurarPadrao = false,
  }) async {
    final payload = regra.toJson();
    if (restaurarPadrao) {
      payload['restaurar_padrao'] = 1;
    }
    return OmniBackendUniversal.executar(
      targetMethod: 'ponte_moldes_precificacao',
      arguments: payload,
      queueIfOffline: true,
    );
  }

  /// Salva preço personalizado para solução cadastrada de parceiro homologado.
  static Future<Map<String, dynamic>> salvarPrecoServicoRemoto({
    required String servicoId,
    required double novoValor,
  }) async {
    return OmniBackendUniversal.executar(
      targetMethod: 'admin_salvar_servico_precificacao',
      arguments: {
        'servicoId': servicoId,
        'valorEstimado': novoValor,
      },
      queueIfOffline: true,
    );
  }

  /// Puxa parceiros homologados (com Pix mascarada para não-owners) via backend seguro.
  static Future<Map<String, dynamic>> buscarParceirosECatalogoRemotos() async {
    final parceiros = <ParceiroSolucao>[];
    final catalogo = <CatalogoServicoItem>[];
    double? margem;

    try {
      final resParceiros = await OmniBackendUniversal.executar(
        targetMethod: 'parceiros_listar',
      );
      if (resParceiros['sucesso'] == true &&
          resParceiros['parceiros'] is List) {
        for (final p in (resParceiros['parceiros'] as List)) {
          if (p is Map) {
            parceiros.add(_converterParceiroServidor(Map<String, dynamic>.from(p)));
          }
        }
      }

      final resCatalogo = await OmniBackendUniversal.executar(
        targetMethod: 'catalogo_listar',
      );
      if (resCatalogo['sucesso'] == true && resCatalogo['catalogo'] is List) {
        for (final item in (resCatalogo['catalogo'] as List)) {
          if (item is Map) {
            catalogo.add(
              CatalogoServicoItem.fromJson(Map<String, dynamic>.from(item)),
            );
          }
        }
      }

      final resCfg = await OmniBackendUniversal.executar(
        targetMethod: 'config_publica_runtime',
      );
      if (resCfg['sucesso'] == true && resCfg['data'] is Map) {
        final cfg = Map<String, dynamic>.from(resCfg['data']);
        if (cfg['taxa_comissao_padrao'] != null) {
          margem = _toDouble(cfg['taxa_comissao_padrao']);
        }
      }
    } catch (_) {}

    return {
      'parceiros': parceiros,
      'catalogo': catalogo,
      if (margem != null && margem >= 10 && margem <= 50) 'margem': margem,
    };
  }

  static ParceiroSolucao _converterParceiroServidor(Map<String, dynamic> raw) {
    final espRaw = raw['especialidades'] ?? raw['especialidade'];
    final espTexto = espRaw is List
        ? espRaw.map((e) => e.toString()).join(', ')
        : (espRaw ?? '').toString();
    final pixRaw = (raw['pixKey'] ?? raw['chavePix'] ?? '').toString();
    final tipoRaw =
        (raw['pixKeyType'] ?? raw['tipoChavePix'] ?? 'CNPJ').toString();
    final statusRaw = (raw['status'] ?? 'APROVADO').toString().toUpperCase();
    final statusNorm = statusRaw == 'ATIVO' ? 'APROVADO' : statusRaw;

    return ParceiroSolucao(
      id: (raw['id'] ?? raw['parceiro_id'] ?? '').toString(),
      razaoSocialNome:
          (raw['razaoSocialNome'] ?? raw['razao_social'] ?? '').toString(),
      documento:
          (raw['documento'] ?? raw['cnpjCpf'] ?? '').toString(),
      categoria: (raw['categoria'] ?? 'ADVOCACIA').toString(),
      especialidade: espTexto,
      taxaComissaoPlataforma: _toDouble(raw['taxaComissaoPlataforma'] ?? 20),
      status: statusNorm,
      pixKey: pixRaw,
      pixKeyType: tipoRaw,
      avaliacao: _toDouble(raw['avaliacao'] ?? raw['notaMedia'] ?? 4.9),
      origem: 'SERVIDOR_SQL',
    );
  }

  /// Busca casos consolidados da Ponte RTDB + SQL via backend PHP (`ponte_sincronizar` + `casos_listar`).
  static Future<List<CasoRecuperacao>> buscarRegistrosPhpRemotos() async {
    final brutos = <Map<String, dynamic>>[];

    try {
      final resPonte = await OmniBackendUniversal.executar(
        targetMethod: 'ponte_sincronizar',
      );
      if (resPonte['sucesso'] == true && resPonte['casos_ponte'] is List) {
        for (final item in (resPonte['casos_ponte'] as List)) {
          if (item is Map) brutos.add(Map<String, dynamic>.from(item));
        }
      }
    } catch (_) {}

    final mapaDeduplicado = <String, CasoRecuperacao>{};
    for (final raw in brutos) {
      final caso = converterCanonicoParaCaso(raw);
      if (caso == null) continue;
      final chave = '${caso.protocolo}|${normalizarCnpj(caso.empresa.cnpj)}';
      mapaDeduplicado[chave] = caso;
    }

    return mapaDeduplicado.values.toList();
  }

  static CasoRecuperacao? converterCanonicoParaCaso(Map<String, dynamic> raw) {
    final cnpjRaw =
        (raw['cnpjLimpo'] ?? raw['cnpj_limpo'] ?? raw['cnpj'] ?? '').toString();
    final cnpjLimpo = normalizarCnpj(cnpjRaw);
    if (cnpjLimpo.length < 11) return null;

    final razao =
        (raw['razaoSocial'] ?? raw['razao_social'] ?? '').toString().trim();
    if (razao.isEmpty) return null;

    final tpRaw = (raw['tipoPessoa'] ?? raw['tipo_pessoa'] ?? '')
        .toString()
        .trim()
        .toUpperCase();
    final tpNorm = tpRaw == 'PF'
        ? 'PF'
        : (tpRaw == 'PJ' ? 'PJ' : (cnpjLimpo.length == 11 ? 'PF' : 'PJ'));
    final isPF = tpNorm == 'PF';
    final paisNorm =
        ((raw['paisCodigo'] ?? raw['pais_codigo'] ?? 'BR')).toString().trim().toUpperCase();
    final fId = (raw['frenteId'] ?? raw['frente_id'] ?? '').toString();
    final pId = (raw['problemaId'] ?? raw['problema_id'] ?? '').toString();

    final fatMensal = isPF
        ? 0.0
        : _toDouble(raw['faturamentoMensal'] ?? raw['faturamento_medio']);
    final fatAnualRaw = isPF
        ? 0.0
        : _toDouble(raw['faturamentoAnual'] ?? raw['faturamento_anual']);
    final fatAnual = isPF ? 0.0 : (fatAnualRaw > 0 ? fatAnualRaw : fatMensal * 12);
    final passivo =
        _toDouble(raw['endividamentoTotal'] ?? raw['passivo_total']);
    final tipoCrise = (raw['tipoCrise'] ??
            raw['tipo_crise'] ??
            raw['categoriaNome'] ??
            'Reestruturação e Regularização')
        .toString();
    final subcat = (raw['subcategoria'] ?? tipoCrise).toString();
    final catId = (raw['categoriaId'] ?? '').toString().isNotEmpty
        ? raw['categoriaId'].toString()
        : inferirCategoriaId(tipoCrise);
    final ehCredito = raw['isCredito'] == true ||
        raw['is_credito'] == 1 ||
        problemaEhCredito(pId, categoriaId: catId, subcategoria: subcat);
    final proto = (raw['protocolo'] ?? 'PHP-CASE-$cnpjLimpo').toString();
    final origem = (raw['origem'] ?? 'PHP').toString();
    final agora = (raw['atualizadoEm'] ??
            raw['dataCadastro'] ??
            DateTime.now().toIso8601String())
        .toString();

    final empId = (raw['ponteId'] ?? 'emp_$cnpjLimpo').toString();
    final repNome = (raw['representanteNome'] ??
            raw['responsavel_nome'] ??
            (isPF ? razao : 'Responsável Legal'))
        .toString();
    final repCpf = (raw['representanteCpf'] ??
            raw['representante_cpf'] ??
            (isPF ? cnpjRaw : ''))
        .toString();
    final repCargo = (raw['representanteCargo'] ??
            raw['representante_cargo'] ??
            (isPF ? 'Titular (Pessoa Física)' : 'Responsável Legal'))
        .toString();

    final sociosList = <Socio>[];
    if (!isPF) {
      if (raw['socios'] is List && (raw['socios'] as List).isNotEmpty) {
        for (final s in (raw['socios'] as List)) {
          if (s is Map) {
            sociosList.add(Socio.fromJson(Map<String, dynamic>.from(s)));
          }
        }
      } else if (repNome.isNotEmpty) {
        sociosList.add(Socio(nome: repNome, cpf: repCpf, participacao: 100));
      }
    }

    final empresa = Empresa(
      id: empId,
      cnpj: formatarDocumento(cnpjLimpo),
      razaoSocial: razao,
      nomeFantasia: isPF
          ? razao
          : ((raw['nomeFantasia'] ?? '').toString().isNotEmpty
              ? raw['nomeFantasia'].toString()
              : razao),
      dataAbertura: isPF ? '' : (raw['dataAbertura'] ?? '2020-01-01').toString(),
      naturezaJuridica: isPF
          ? 'Pessoa Física'
          : (raw['naturezaJuridica'] ?? 'Sociedade Empresária').toString(),
      porte: isPF
          ? 'PF'
          : ((raw['porte'] ?? '').toString().isNotEmpty
              ? raw['porte'].toString()
              : inferirPorte(fatMensal)),
      cnae: isPF ? '' : (raw['cnae'] ?? 'Não informado na origem').toString(),
      endereco: (raw['endereco'] ?? 'Via integração $origem').toString(),
      cep: (raw['cep'] ?? '').toString(),
      cidade: (raw['cidade'] ?? '').toString(),
      estado: (raw['estado'] ?? '').toString(),
      telefone: (raw['telefone'] ?? '').toString(),
      email: (raw['email'] ?? '').toString(),
      representanteNome: repNome,
      representanteCpf: repCpf,
      representanteCargo: repCargo,
      socios: sociosList,
      funcionariosQtd:
          isPF ? 0 : ((raw['funcionariosQtd'] as num?)?.toInt() ?? 1),
      faturamentoMensal: fatMensal,
      faturamentoAnual: fatAnual,
      endividamentoTotal: passivo,
      estabelecimentosQtd:
          isPF ? 1 : ((raw['estabelecimentosQtd'] as num?)?.toInt() ?? 1),
      situacaoOperacional: isPF
          ? 'PESSOA_FISICA'
          : (raw['situacaoOperacional'] ?? 'EM_ATIVIDADE').toString(),
      paisCodigo: paisNorm.isNotEmpty ? paisNorm : 'BR',
      tipoPessoa: tpNorm,
    );

    final statusBruto =
        (raw['statusCaso'] ?? raw['status_caso'] ?? 'EM_ANALISE').toString();
    final statusMapeado = _mapearStatusPhpParaDart(statusBruto);
    final valorInt = _toDouble(raw['valorIntermediacao']);
    final detalhe =
        (raw['detalheCrise'] ?? raw['detalhe_crise'] ?? tipoCrise).toString();

    final respMap = <String, String>{
      'origem_ponte': origem,
      'relato_crise': detalhe,
    };
    if (raw['respostasQuestionario'] is Map) {
      (raw['respostasQuestionario'] as Map).forEach((k, v) {
        respMap[k.toString()] = v.toString();
      });
    }

    DiagnosticoResultado diagnosticoParsed;
    if (raw['diagnostico'] is Map) {
      diagnosticoParsed = DiagnosticoResultado.fromJson(
        Map<String, dynamic>.from(raw['diagnostico']),
      );
    } else {
      diagnosticoParsed = DiagnosticoResultado(
        complexidade: NivelComplexidade.alta,
        resumoExecutivo: detalhe,
        pontosCriticos: [
          'Passivo declarado: R\$ ${passivo.toStringAsFixed(2)}',
          'Faturamento médio mensal: R\$ ${fatMensal.toStringAsFixed(2)}',
          'Registro integrado automaticamente via Ponte $origem ↔ DART',
        ],
        caminhosPossiveis: const [
          'Triagem técnica e proposta intermediada pela plataforma OMNI/NEXUS',
        ],
        especialidadesNecessarias: [tipoCrise],
        documentosPendentes: const [],
        urgencia: (raw['urgencia'] ?? 'ALTA').toString(),
        exigeAnaliseHumana: true,
        geradoPorIA: false,
      );
    }

    Precificacao? precificacaoParsed;
    if (raw['precificacao'] is Map) {
      precificacaoParsed = Precificacao.fromJson(
        Map<String, dynamic>.from(raw['precificacao']),
      );
    } else if (valorInt > 0) {
      precificacaoParsed = Precificacao(
        custoPrestador: valorInt * 0.70,
        custosAdministrativos: valorInt * 0.08,
        taxasOperacionais: valorInt * 0.04,
        tributosAplicaveis: valorInt * 0.03,
        margemComercialPercentual: 25,
        margemComercialValor: valorInt * 0.15,
        valorFinal: valorInt,
      );
    }

    OrdemServico? osParsed;
    if (raw['ordemServico'] is Map) {
      osParsed = OrdemServico.fromJson(
        Map<String, dynamic>.from(raw['ordemServico']),
      );
    } else {
      final notasRaw = (raw['notasOs'] as List? ?? [])
          .whereType<Map>()
          .map((e) => NotaOS.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      final parceiroNome = raw['parceiroNome']?.toString();
      if (notasRaw.isNotEmpty ||
          (parceiroNome != null && parceiroNome.isNotEmpty) ||
          valorInt > 0) {
        osParsed = OrdemServico(
          id: (raw['osCodigo'] ?? 'OS-PONTE-${proto.split('-').last}').toString(),
          protocoloCaso: proto,
          especialidade: (raw['categoriaNome'] ?? tipoCrise).toString(),
          prestadorNome: parceiroNome?.isNotEmpty == true
              ? parceiroNome
              : 'Aguardando designação de parceiro credenciado',
          prestadorTipo: raw['parceiroCategoria']?.toString(),
          statusExecucao: statusMapeado == StatusCaso.concluido
              ? 'CONCLUIDA'
              : (statusMapeado == StatusCaso.emExecucao
                  ? 'EM_ANDAMENTO'
                  : 'PENDENTE'),
          entregaveis: const [
            'Triagem preliminar e saneamento de passivos',
            'Plano de intervenção intermediado pela plataforma',
          ],
          historicoNotas: notasRaw,
        );
      }
    }

    final histParsed = <HistoricoStatusItem>[];
    if (raw['historicoStatus'] is List &&
        (raw['historicoStatus'] as List).isNotEmpty) {
      for (final h in (raw['historicoStatus'] as List)) {
        if (h is Map) {
          histParsed.add(
            HistoricoStatusItem.fromJson(Map<String, dynamic>.from(h)),
          );
        }
      }
    } else {
      histParsed.add(
        HistoricoStatusItem(
          status: statusMapeado,
          dataHora: agora,
          observacao: 'Sincronizado via Ponte ($origem -> Dart/Flutter).',
        ),
      );
    }

    TransacaoEscrow? escrowParsed;
    if (raw['transacaoEscrow'] is Map) {
      escrowParsed = TransacaoEscrow.fromJson(
        Map<String, dynamic>.from(raw['transacaoEscrow']),
      );
    } else if ((raw['statusPagamento'] ?? '').toString().toUpperCase() ==
            'CONFIRMADO' ||
        valorInt > 0) {
      final comissao = _toDouble(raw['comissaoPlataforma']);
      final repasse = _toDouble(raw['repasseParceiro']);
      final stPag = (raw['statusPagamento'] ?? '').toString().toUpperCase();
      if (stPag == 'CONFIRMADO' || stPag == 'PAGO') {
        escrowParsed = TransacaoEscrow(
          protocolo: proto,
          empresaNome: razao,
          valorTotal: valorInt,
          taxaPlataforma: comissao > 0 ? comissao : valorInt * 0.25,
          valorLiquidoParceiro: repasse > 0 ? repasse : valorInt * 0.75,
          status: statusMapeado == StatusCaso.concluido
              ? 'LIBERADO_PARCEIRO'
              : 'RETIDO_ESCROW',
          formaPagamento: 'PIX',
          dataHora: agora,
        );
      }
    }

    return CasoRecuperacao(
      id: 'ponte_$proto',
      protocolo: proto,
      empresaId: empId,
      empresa: empresa,
      categoriaId: catId,
      categoriaNome: (raw['categoriaNome'] ?? tipoCrise).toString(),
      subcategoria: subcat,
      tipoPessoa: tpNorm,
      frenteId: fId,
      problemaId: pId,
      isCredito: ehCredito,
      urgenciaInformada: (raw['urgencia'] ?? 'ALTA').toString(),
      respostasQuestionario: respMap,
      documentos: const [],
      diagnostico: diagnosticoParsed,
      precificacao: precificacaoParsed,
      ordemServico: osParsed,
      parceiroIdPhp: raw['parceiroIdPhp']?.toString(),
      parceiroCategoria: raw['parceiroCategoria']?.toString(),
      transacaoEscrow: escrowParsed,
      status: statusMapeado,
      dataCriacao: agora,
      dataAtualizacao: agora,
      historicoStatus: histParsed,
    );
  }

  static StatusCaso _mapearStatusPhpParaDart(String s) {
    switch (s.toUpperCase()) {
      case 'ABERTO':
      case 'EM_ANALISE':
        return StatusCaso.emAnalise;
      case 'PROPOSTA_AGUARDANDO_ACEITE':
      case 'PROPOSTA_DISPONIVEL':
        return StatusCaso.propostaDisponivel;
      case 'PROPOSTA_ACEITA':
      case 'AGUARDANDO_PAGAMENTO':
        return StatusCaso.aguardandoPagamento;
      case 'PAGO_EM_ESCROW':
      case 'PAGAMENTO_CONFIRMADO':
        return StatusCaso.pagamentoConfirmado;
      case 'AGUARDANDO_DISTRIBUICAO_MANUAL':
      case 'DISPONIVEL_DISTRIBUICAO':
        return StatusCaso.aguardandoEncaminhamento;
      case 'EM_EXECUCAO':
        return StatusCaso.emExecucao;
      case 'CONCLUIDO_COM_SUCESSO':
      case 'CONCLUIDO':
        return StatusCaso.concluido;
      default:
        return StatusCaso.fromCodigo(s);
    }
  }

  static double _toDouble(dynamic v) {
    if (v is num) return v.toDouble();
    if (v == null) return 0;
    return double.tryParse(v.toString().replaceAll(',', '.')) ?? 0;
  }

  /// Mescla casos remotos garantindo deduplicação por protocolo e CNPJ normalizado.
  static List<CasoRecuperacao> mesclarSemDuplicar(
    List<CasoRecuperacao> atuais,
    List<CasoRecuperacao> remotos,
  ) {
    final resultado = List<CasoRecuperacao>.from(atuais);
    for (final novo in remotos) {
      final novoCnpj = normalizarCnpj(novo.empresa.cnpj);
      final idxProtocolo =
          resultado.indexWhere((c) => c.protocolo == novo.protocolo);
      if (idxProtocolo != -1) {
        if (resultado[idxProtocolo].id.startsWith('ponte_') ||
            novo.dataAtualizacao
                    .compareTo(resultado[idxProtocolo].dataAtualizacao) >
                0) {
          resultado[idxProtocolo] = novo;
        }
        continue;
      }

      final idxMesmoCnpjCad = resultado.indexWhere(
        (c) =>
            normalizarCnpj(c.empresa.cnpj) == novoCnpj &&
            (c.protocolo.startsWith('DART-CAD-') ||
                c.protocolo.startsWith('PHP-CASE-')),
      );
      if (idxMesmoCnpjCad != -1 &&
          !novo.protocolo.startsWith('DART-CAD-') &&
          !novo.protocolo.startsWith('PHP-CASE-')) {
        resultado[idxMesmoCnpjCad] = novo;
        continue;
      }

      resultado.insert(0, novo);
    }
    return resultado;
  }
}
