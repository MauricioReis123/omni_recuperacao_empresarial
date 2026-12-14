import 'package:flutter/material.dart';
import '../theme/omni_theme.dart';

enum PerfilVisaoOmni {
  admin('ADMIN', 'Admin / Operação'),
  empresa('EMPRESA', 'Empresa (Blindada)');

  final String codigo;
  final String rotulo;
  const PerfilVisaoOmni(this.codigo, this.rotulo);
}

enum StatusCaso {
  cadastrado('CADASTRADO', 'Cadastrado'),
  emTriagem('EM_TRIAGEM', 'Em Triagem'),
  emAnalise('EM_ANALISE', 'Em Análise'),
  aguardandoDocumentacao('AGUARDANDO_DOCUMENTACAO', 'Aguardando Docs'),
  aguardandoOrcamento('AGUARDANDO_ORCAMENTO', 'Aguardando Orçamento'),
  propostaDisponivel('PROPOSTA_DISPONIVEL', 'Proposta Pronta'),
  aguardandoAceite('AGUARDANDO_ACEITE', 'Aguardando Aceite'),
  aguardandoPagamento('AGUARDANDO_PAGAMENTO', 'Aguardando Pagamento'),
  pagamentoConfirmado('PAGAMENTO_CONFIRMADO', 'Pago / Confirmado'),
  aguardandoEncaminhamento('AGUARDANDO_ENCAMINHAMENTO', 'Aguardando Encaminhamento'),
  prestadorDesignado('PRESTADOR_DESIGNADO', 'Prestador Designado'),
  emExecucao('EM_EXECUCAO', 'Em Execução'),
  aguardandoTerceiro('AGUARDANDO_TERCEIRO', 'Aguardando Terceiro/Órgão'),
  concluido('CONCLUIDO', 'Concluído com Êxito'),
  cancelado('CANCELADO', 'Cancelado'),
  emRevisao('EM_REVISAO', 'Em Revisão Operacional');

  final String codigo;
  final String rotulo;

  const StatusCaso(this.codigo, this.rotulo);

  static StatusCaso fromCodigo(String? codigo) {
    return StatusCaso.values.firstWhere(
      (e) => e.codigo == codigo,
      orElse: () => StatusCaso.cadastrado,
    );
  }

  Color get textColor {
    switch (this) {
      case StatusCaso.cadastrado:
        return OmniTheme.textMuted;
      case StatusCaso.emTriagem:
      case StatusCaso.aguardandoEncaminhamento:
        return OmniTheme.sky;
      case StatusCaso.emAnalise:
      case StatusCaso.propostaDisponivel:
      case StatusCaso.emExecucao:
        return OmniTheme.neonPrimary;
      case StatusCaso.aguardandoDocumentacao:
      case StatusCaso.aguardandoOrcamento:
      case StatusCaso.aguardandoPagamento:
        return OmniTheme.amber;
      case StatusCaso.aguardandoAceite:
        return OmniTheme.purple;
      case StatusCaso.pagamentoConfirmado:
      case StatusCaso.prestadorDesignado:
      case StatusCaso.concluido:
        return OmniTheme.emerald;
      case StatusCaso.aguardandoTerceiro:
        return OmniTheme.orange;
      case StatusCaso.cancelado:
        return OmniTheme.rose;
      case StatusCaso.emRevisao:
        return OmniTheme.indigo;
    }
  }

  Color get bgColor {
    switch (this) {
      case StatusCaso.propostaDisponivel:
        return OmniTheme.neonPrimary.withOpacity(0.12);
      case StatusCaso.emExecucao:
        return OmniTheme.neonPrimary.withOpacity(0.18);
      case StatusCaso.pagamentoConfirmado:
      case StatusCaso.concluido:
      case StatusCaso.prestadorDesignado:
        return OmniTheme.emeraldBg.withOpacity(0.7);
      case StatusCaso.aguardandoDocumentacao:
      case StatusCaso.aguardandoOrcamento:
      case StatusCaso.aguardandoPagamento:
        return OmniTheme.amberBg.withOpacity(0.7);
      case StatusCaso.aguardandoTerceiro:
        return OmniTheme.orangeBg.withOpacity(0.7);
      case StatusCaso.cancelado:
        return OmniTheme.roseBg.withOpacity(0.7);
      default:
        return OmniTheme.inputBg;
    }
  }

  Color get borderColor => textColor.withOpacity(0.45);
}

enum NivelComplexidade {
  baixa('BAIXA'),
  moderada('MODERADA'),
  alta('ALTA'),
  muitoAlta('MUITO_ALTA'),
  critica('CRITICA');

  final String codigo;
  const NivelComplexidade(this.codigo);

  static NivelComplexidade fromCodigo(String? codigo) {
    return NivelComplexidade.values.firstWhere(
      (e) => e.codigo == codigo,
      orElse: () => NivelComplexidade.moderada,
    );
  }

  Color get textColor {
    switch (this) {
      case NivelComplexidade.baixa:
        return OmniTheme.emerald;
      case NivelComplexidade.moderada:
        return OmniTheme.neonPrimary;
      case NivelComplexidade.alta:
        return OmniTheme.amber;
      case NivelComplexidade.muitoAlta:
        return OmniTheme.orange;
      case NivelComplexidade.critica:
        return OmniTheme.rose;
    }
  }

  Color get bgColor {
    switch (this) {
      case NivelComplexidade.baixa:
        return OmniTheme.emeraldBg.withOpacity(0.65);
      case NivelComplexidade.moderada:
        return OmniTheme.neonPrimary.withOpacity(0.1);
      case NivelComplexidade.alta:
        return OmniTheme.amberBg.withOpacity(0.65);
      case NivelComplexidade.muitoAlta:
        return OmniTheme.orangeBg.withOpacity(0.65);
      case NivelComplexidade.critica:
        return OmniTheme.roseBg.withOpacity(0.65);
    }
  }
}

class Socio {
  String nome;
  String cpf;
  double participacao;

  Socio({
    required this.nome,
    required this.cpf,
    required this.participacao,
  });

  factory Socio.fromJson(Map<String, dynamic> json) => Socio(
        nome: (json['nome'] ?? '').toString(),
        cpf: (json['cpf'] ?? '').toString(),
        participacao: (json['participacao'] is num)
            ? (json['participacao'] as num).toDouble()
            : double.tryParse((json['participacao'] ?? '0').toString()) ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'nome': nome,
        'cpf': cpf,
        'participacao': participacao,
      };
}

class Empresa {
  String id;
  String cnpj;
  String razaoSocial;
  String nomeFantasia;
  String dataAbertura;
  String naturezaJuridica;
  String porte; // MEI, ME, EPP, MEDIO, GRANDE
  String cnae;
  String endereco;
  String cep;
  String cidade;
  String estado;
  String telefone;
  String email;
  String representanteNome;
  String representanteCpf;
  String representanteCargo;
  List<Socio> socios;
  int funcionariosQtd;
  double faturamentoMensal;
  double faturamentoAnual;
  double endividamentoTotal;
  int estabelecimentosQtd;
  String situacaoOperacional;
  String paisCodigo;
  String tipoPessoa; // PJ | PF

  Empresa({
    required this.id,
    required this.cnpj,
    required this.razaoSocial,
    required this.nomeFantasia,
    required this.dataAbertura,
    required this.naturezaJuridica,
    required this.porte,
    required this.cnae,
    required this.endereco,
    required this.cep,
    required this.cidade,
    required this.estado,
    required this.telefone,
    required this.email,
    required this.representanteNome,
    required this.representanteCpf,
    required this.representanteCargo,
    required this.socios,
    required this.funcionariosQtd,
    required this.faturamentoMensal,
    required this.faturamentoAnual,
    required this.endividamentoTotal,
    required this.estabelecimentosQtd,
    required this.situacaoOperacional,
    this.paisCodigo = 'BR',
    this.tipoPessoa = 'PJ',
  });

  factory Empresa.vazia() => Empresa(
        id: 'emp_${DateTime.now().millisecondsSinceEpoch}',
        cnpj: '',
        razaoSocial: '',
        nomeFantasia: '',
        dataAbertura: '',
        naturezaJuridica: '',
        porte: 'EPP',
        cnae: '',
        endereco: '',
        cep: '',
        cidade: '',
        estado: '',
        telefone: '',
        email: '',
        representanteNome: '',
        representanteCpf: '',
        representanteCargo: 'Sócio-Administrador',
        socios: [],
        funcionariosQtd: 1,
        faturamentoMensal: 0,
        faturamentoAnual: 0,
        endividamentoTotal: 0,
        estabelecimentosQtd: 1,
        situacaoOperacional: 'EM_ATIVIDADE',
        paisCodigo: 'BR',
        tipoPessoa: 'PJ',
      );

  factory Empresa.fromJson(Map<String, dynamic> json) => Empresa(
        id: (json['id'] ?? '').toString(),
        cnpj: (json['cnpj'] ?? '').toString(),
        razaoSocial: (json['razaoSocial'] ?? '').toString(),
        nomeFantasia: (json['nomeFantasia'] ?? '').toString(),
        dataAbertura: (json['dataAbertura'] ?? '').toString(),
        naturezaJuridica: (json['naturezaJuridica'] ?? '').toString(),
        porte: (json['porte'] ?? 'EPP').toString(),
        cnae: (json['cnae'] ?? '').toString(),
        endereco: (json['endereco'] ?? '').toString(),
        cep: (json['cep'] ?? '').toString(),
        cidade: (json['cidade'] ?? '').toString(),
        estado: (json['estado'] ?? '').toString(),
        telefone: (json['telefone'] ?? '').toString(),
        email: (json['email'] ?? '').toString(),
        representanteNome: (json['representanteNome'] ?? '').toString(),
        representanteCpf: (json['representanteCpf'] ?? '').toString(),
        representanteCargo: (json['representanteCargo'] ?? '').toString(),
        socios: (json['socios'] as List<dynamic>? ?? [])
            .map((e) => Socio.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        funcionariosQtd: (json['funcionariosQtd'] as num?)?.toInt() ?? 0,
        faturamentoMensal:
            (json['faturamentoMensal'] as num?)?.toDouble() ?? 0,
        faturamentoAnual: (json['faturamentoAnual'] as num?)?.toDouble() ?? 0,
        endividamentoTotal:
            (json['endividamentoTotal'] as num?)?.toDouble() ?? 0,
        estabelecimentosQtd:
            (json['estabelecimentosQtd'] as num?)?.toInt() ?? 1,
        situacaoOperacional:
            (json['situacaoOperacional'] ?? 'EM_ATIVIDADE').toString(),
        paisCodigo: ((json['paisCodigo'] ?? json['pais_codigo'] ?? 'BR'))
            .toString()
            .trim()
            .toUpperCase(),
        tipoPessoa: ((json['tipoPessoa'] ?? json['tipo_pessoa'] ?? 'PJ'))
                    .toString()
                    .trim()
                    .toUpperCase() ==
                'PF'
            ? 'PF'
            : 'PJ',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'cnpj': cnpj,
        'razaoSocial': razaoSocial,
        'nomeFantasia': nomeFantasia,
        'dataAbertura': dataAbertura,
        'naturezaJuridica': naturezaJuridica,
        'porte': porte,
        'cnae': cnae,
        'endereco': endereco,
        'cep': cep,
        'cidade': cidade,
        'estado': estado,
        'telefone': telefone,
        'email': email,
        'representanteNome': representanteNome,
        'representanteCpf': representanteCpf,
        'representanteCargo': representanteCargo,
        'socios': socios.map((s) => s.toJson()).toList(),
        'funcionariosQtd': funcionariosQtd,
        'faturamentoMensal': faturamentoMensal,
        'faturamentoAnual': faturamentoAnual,
        'endividamentoTotal': endividamentoTotal,
        'estabelecimentosQtd': estabelecimentosQtd,
        'situacaoOperacional': situacaoOperacional,
        'paisCodigo': paisCodigo,
        'tipoPessoa': tipoPessoa,
      };
}

class CategoriaProblema {
  final String id;
  final String titulo;
  final String descricao;
  final IconData icone;
  final List<String> subcategorias;
  final List<String> documentosRecomendados;
  final NivelComplexidade complexidadeBase;

  const CategoriaProblema({
    required this.id,
    required this.titulo,
    required this.descricao,
    required this.icone,
    required this.subcategorias,
    required this.documentosRecomendados,
    required this.complexidadeBase,
  });
}

enum TipoPergunta { texto, numero, selecao, simNao }

class PerguntaDinamica {
  final String id;
  final String categoriaId;
  final String pergunta;
  final TipoPergunta tipo;
  final List<String>? opcoes;
  final bool obrigatoria;

  const PerguntaDinamica({
    required this.id,
    required this.categoriaId,
    required this.pergunta,
    required this.tipo,
    this.opcoes,
    required this.obrigatoria,
  });
}

class DocumentoAnexo {
  final String id;
  final String nome;
  final String tipo;
  final int tamanhoKb;
  final String dataUpload;
  final String categoriaDoc;
  final String? hashSha256;
  final String? conteudoBase64;

  const DocumentoAnexo({
    required this.id,
    required this.nome,
    required this.tipo,
    required this.tamanhoKb,
    required this.dataUpload,
    required this.categoriaDoc,
    this.hashSha256,
    this.conteudoBase64,
  });

  factory DocumentoAnexo.fromJson(Map<String, dynamic> json) => DocumentoAnexo(
        id: (json['id'] ?? '').toString(),
        nome: (json['nome'] ?? '').toString(),
        tipo: (json['tipo'] ?? 'application/pdf').toString(),
        tamanhoKb: (json['tamanhoKb'] as num?)?.toInt() ?? 0,
        dataUpload: (json['dataUpload'] ?? DateTime.now().toIso8601String()).toString(),
        categoriaDoc: (json['categoriaDoc'] ?? 'Documento').toString(),
        hashSha256: json['hashSha256']?.toString(),
        conteudoBase64: json['conteudoBase64']?.toString(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'nome': nome,
        'tipo': tipo,
        'tamanhoKb': tamanhoKb,
        'dataUpload': dataUpload,
        'categoriaDoc': categoriaDoc,
        if (hashSha256 != null && hashSha256!.isNotEmpty) 'hashSha256': hashSha256,
        if (conteudoBase64 != null && conteudoBase64!.isNotEmpty)
          'conteudoBase64': conteudoBase64,
      };
}

class DiagnosticoResultado {
  final NivelComplexidade complexidade;
  final String resumoExecutivo;
  final List<String> pontosCriticos;
  final List<String> caminhosPossiveis;
  final List<String> especialidadesNecessarias;
  final List<String> documentosPendentes;
  final String urgencia;
  final bool exigeAnaliseHumana;
  final bool geradoPorIA;

  const DiagnosticoResultado({
    required this.complexidade,
    required this.resumoExecutivo,
    required this.pontosCriticos,
    required this.caminhosPossiveis,
    required this.especialidadesNecessarias,
    required this.documentosPendentes,
    required this.urgencia,
    required this.exigeAnaliseHumana,
    required this.geradoPorIA,
  });

  factory DiagnosticoResultado.fromJson(Map<String, dynamic> json) =>
      DiagnosticoResultado(
        complexidade:
            NivelComplexidade.fromCodigo((json['complexidade'] ?? '').toString()),
        resumoExecutivo: (json['resumoExecutivo'] ?? '').toString(),
        pontosCriticos: List<String>.from(json['pontosCriticos'] ?? const []),
        caminhosPossiveis:
            List<String>.from(json['caminhosPossiveis'] ?? const []),
        especialidadesNecessarias:
            List<String>.from(json['especialidadesNecessarias'] ?? const []),
        documentosPendentes:
            List<String>.from(json['documentosPendentes'] ?? const []),
        urgencia: (json['urgencia'] ?? 'ALTA').toString(),
        exigeAnaliseHumana: json['exigeAnaliseHumana'] != false,
        geradoPorIA: json['geradoPorIA'] == true,
      );

  Map<String, dynamic> toJson() => {
        'complexidade': complexidade.codigo,
        'resumoExecutivo': resumoExecutivo,
        'pontosCriticos': pontosCriticos,
        'caminhosPossiveis': caminhosPossiveis,
        'especialidadesNecessarias': especialidadesNecessarias,
        'documentosPendentes': documentosPendentes,
        'urgencia': urgencia,
        'exigeAnaliseHumana': exigeAnaliseHumana,
        'geradoPorIA': geradoPorIA,
      };
}

class Precificacao {
  final double custoPrestador;
  final double custosAdministrativos;
  final double taxasOperacionais;
  final double tributosAplicaveis;
  final double margemComercialPercentual;
  final double margemComercialValor;
  final double valorFinal;

  const Precificacao({
    required this.custoPrestador,
    required this.custosAdministrativos,
    required this.taxasOperacionais,
    required this.tributosAplicaveis,
    required this.margemComercialPercentual,
    required this.margemComercialValor,
    required this.valorFinal,
  });

  factory Precificacao.fromJson(Map<String, dynamic> json) => Precificacao(
        custoPrestador: (json['custoPrestador'] as num?)?.toDouble() ?? 0,
        custosAdministrativos:
            (json['custosAdministrativos'] as num?)?.toDouble() ?? 0,
        taxasOperacionais:
            (json['taxasOperacionais'] as num?)?.toDouble() ?? 0,
        tributosAplicaveis:
            (json['tributosAplicaveis'] as num?)?.toDouble() ?? 0,
        margemComercialPercentual:
            (json['margemComercialPercentual'] as num?)?.toDouble() ?? 25,
        margemComercialValor:
            (json['margemComercialValor'] as num?)?.toDouble() ?? 0,
        valorFinal: (json['valorFinal'] as num?)?.toDouble() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'custoPrestador': custoPrestador,
        'custosAdministrativos': custosAdministrativos,
        'taxasOperacionais': taxasOperacionais,
        'tributosAplicaveis': tributosAplicaveis,
        'margemComercialPercentual': margemComercialPercentual,
        'margemComercialValor': margemComercialValor,
        'valorFinal': valorFinal,
      };
}

class AceiteEletronico {
  final String id;
  final String protocolo;
  final String nomeRepresentante;
  final String cpf;
  final String cargo;
  final bool declaracaoPoderes;
  final bool aceiteTermosIntermediacao;
  final bool aceiteRegressoIndenizacao;
  final bool aceiteForo;
  final String dataHora;
  final String ipServidor;
  final String deviceId;
  final String geolocalizacao;
  final String userAgent;
  final String versaoContrato;
  final String hashTermos;
  final String hashAutenticidade;
  final String sessaoId;

  const AceiteEletronico({
    required this.id,
    required this.protocolo,
    required this.nomeRepresentante,
    required this.cpf,
    required this.cargo,
    required this.declaracaoPoderes,
    required this.aceiteTermosIntermediacao,
    this.aceiteRegressoIndenizacao = true,
    this.aceiteForo = true,
    required this.dataHora,
    required this.ipServidor,
    this.deviceId = '',
    this.geolocalizacao = '',
    this.userAgent = '',
    required this.versaoContrato,
    this.hashTermos = '',
    required this.hashAutenticidade,
    required this.sessaoId,
  });

  factory AceiteEletronico.fromJson(Map<String, dynamic> json) =>
      AceiteEletronico(
        id: (json['id'] ?? '').toString(),
        protocolo: (json['protocolo'] ?? '').toString(),
        nomeRepresentante: (json['nomeRepresentante'] ?? '').toString(),
        cpf: (json['cpf'] ?? '').toString(),
        cargo: (json['cargo'] ?? '').toString(),
        declaracaoPoderes: json['declaracaoPoderes'] != false,
        aceiteTermosIntermediacao: json['aceiteTermosIntermediacao'] != false,
        aceiteRegressoIndenizacao: json['aceiteRegressoIndenizacao'] != false,
        aceiteForo: json['aceiteForo'] != false,
        dataHora: (json['dataHora'] ?? '').toString(),
        ipServidor: (json['ipServidor'] ?? '127.0.0.1').toString(),
        deviceId: (json['deviceId'] ?? '').toString(),
        geolocalizacao: (json['geolocalizacao'] ?? '').toString(),
        userAgent: (json['userAgent'] ?? '').toString(),
        versaoContrato:
            (json['versaoContrato'] ?? 'OMNI-BLINDAGEM-v3.0-2026').toString(),
        hashTermos: (json['hashTermos'] ?? '').toString(),
        hashAutenticidade: (json['hashAutenticidade'] ?? '').toString(),
        sessaoId: (json['sessaoId'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'protocolo': protocolo,
        'nomeRepresentante': nomeRepresentante,
        'cpf': cpf,
        'cargo': cargo,
        'declaracaoPoderes': declaracaoPoderes,
        'aceiteTermosIntermediacao': aceiteTermosIntermediacao,
        'aceiteRegressoIndenizacao': aceiteRegressoIndenizacao,
        'aceiteForo': aceiteForo,
        'dataHora': dataHora,
        'ipServidor': ipServidor,
        'deviceId': deviceId,
        'geolocalizacao': geolocalizacao,
        'userAgent': userAgent,
        'versaoContrato': versaoContrato,
        'hashTermos': hashTermos,
        'hashAutenticidade': hashAutenticidade,
        'sessaoId': sessaoId,
      };
}

class PagamentoInfo {
  final String metodo; // PIX | CARTAO
  final String status; // PENDENTE | CONFIRMADO | CANCELADO
  final String transacaoId;
  final String dataHora;
  final double valor;
  final String? qrCodePix;
  final String? copiaColaPix;

  const PagamentoInfo({
    required this.metodo,
    required this.status,
    required this.transacaoId,
    required this.dataHora,
    required this.valor,
    this.qrCodePix,
    this.copiaColaPix,
  });

  factory PagamentoInfo.fromJson(Map<String, dynamic> json) => PagamentoInfo(
        metodo: (json['metodo'] ?? 'PIX').toString(),
        status: (json['status'] ?? 'CONFIRMADO').toString(),
        transacaoId: (json['transacaoId'] ?? '').toString(),
        dataHora: (json['dataHora'] ?? '').toString(),
        valor: (json['valor'] as num?)?.toDouble() ?? 0,
        qrCodePix: json['qrCodePix']?.toString(),
        copiaColaPix: json['copiaColaPix']?.toString(),
      );

  Map<String, dynamic> toJson() => {
        'metodo': metodo,
        'status': status,
        'transacaoId': transacaoId,
        'dataHora': dataHora,
        'valor': valor,
        if (qrCodePix != null) 'qrCodePix': qrCodePix,
        if (copiaColaPix != null) 'copiaColaPix': copiaColaPix,
      };
}

class NotaOS {
  final String data;
  final String autor;
  final String mensagem;

  const NotaOS({
    required this.data,
    required this.autor,
    required this.mensagem,
  });

  factory NotaOS.fromJson(Map<String, dynamic> json) => NotaOS(
        data: (json['data'] ?? '').toString(),
        autor: (json['autor'] ?? '').toString(),
        mensagem: (json['mensagem'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() => {
        'data': data,
        'autor': autor,
        'mensagem': mensagem,
      };
}

class OrdemServico {
  String id;
  String protocoloCaso;
  String especialidade;
  String? prestadorNome;
  String? prestadorTipo;
  String? dataDesignacao;
  String? previsaoConclusao;
  String statusExecucao;
  List<String> entregaveis;
  List<NotaOS> historicoNotas;

  OrdemServico({
    required this.id,
    required this.protocoloCaso,
    required this.especialidade,
    this.prestadorNome,
    this.prestadorTipo,
    this.dataDesignacao,
    this.previsaoConclusao,
    required this.statusExecucao,
    required this.entregaveis,
    required this.historicoNotas,
  });

  factory OrdemServico.fromJson(Map<String, dynamic> json) => OrdemServico(
        id: (json['id'] ?? '').toString(),
        protocoloCaso: (json['protocoloCaso'] ?? '').toString(),
        especialidade: (json['especialidade'] ?? '').toString(),
        prestadorNome: json['prestadorNome']?.toString(),
        prestadorTipo: json['prestadorTipo']?.toString(),
        dataDesignacao: json['dataDesignacao']?.toString(),
        previsaoConclusao: json['previsaoConclusao']?.toString(),
        statusExecucao: (json['statusExecucao'] ?? 'PENDENTE').toString(),
        entregaveis: List<String>.from(json['entregaveis'] ?? const []),
        historicoNotas: (json['historicoNotas'] as List<dynamic>? ?? [])
            .map((e) => NotaOS.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'protocoloCaso': protocoloCaso,
        'especialidade': especialidade,
        'prestadorNome': prestadorNome,
        'prestadorTipo': prestadorTipo,
        'dataDesignacao': dataDesignacao,
        'previsaoConclusao': previsaoConclusao,
        'statusExecucao': statusExecucao,
        'entregaveis': entregaveis,
        'historicoNotas': historicoNotas.map((n) => n.toJson()).toList(),
      };
}

class HistoricoStatusItem {
  final StatusCaso status;
  final String dataHora;
  final String observacao;

  const HistoricoStatusItem({
    required this.status,
    required this.dataHora,
    required this.observacao,
  });

  factory HistoricoStatusItem.fromJson(Map<String, dynamic> json) =>
      HistoricoStatusItem(
        status: StatusCaso.fromCodigo((json['status'] ?? '').toString()),
        dataHora: (json['dataHora'] ?? '').toString(),
        observacao: (json['observacao'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() => {
        'status': status.codigo,
        'dataHora': dataHora,
        'observacao': observacao,
      };
}

class ParceiroSolucao {
  final String id;
  final String razaoSocialNome;
  final String documento;
  final String categoria; // ADVOCACIA | CONTABILIDADE | CARTORIO | FINANCEIRA | GESTOR
  final String especialidade;
  final double taxaComissaoPlataforma;
  String status; // PENDENTE | APROVADO | REJEITADO
  String pixKey;
  String pixKeyType; // CPF | CNPJ | EMAIL | PHONE | EVP
  final double avaliacao;
  final String origem;

  ParceiroSolucao({
    required this.id,
    required this.razaoSocialNome,
    required this.documento,
    required this.categoria,
    required this.especialidade,
    this.taxaComissaoPlataforma = 20.0,
    this.status = 'APROVADO',
    this.pixKey = '',
    this.pixKeyType = 'CNPJ',
    this.avaliacao = 5.0,
    this.origem = 'DART',
  });

  factory ParceiroSolucao.fromJson(Map<String, dynamic> json) =>
      ParceiroSolucao(
        id: (json['id'] ?? '').toString(),
        razaoSocialNome:
            (json['razaoSocialNome'] ?? json['razao_social_nome'] ?? '')
                .toString(),
        documento: (json['documento'] ?? '').toString(),
        categoria: (json['categoria'] ?? 'ADVOCACIA').toString(),
        especialidade: (json['especialidade'] ?? '').toString(),
        taxaComissaoPlataforma: (json['taxaComissaoPlataforma'] ??
                json['taxa_comissao_plataforma'] as num?)
            ?.toDouble() ??
            20.0,
        status: (json['status'] ?? 'APROVADO').toString(),
        pixKey: (json['pixKey'] ?? json['pix_key'] ?? '').toString(),
        pixKeyType:
            (json['pixKeyType'] ?? json['pix_key_type'] ?? 'CNPJ').toString(),
        avaliacao: (json['avaliacao'] as num?)?.toDouble() ?? 5.0,
        origem: (json['origem'] ?? 'DART').toString(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'razaoSocialNome': razaoSocialNome,
        'documento': documento,
        'categoria': categoria,
        'especialidade': especialidade,
        'taxaComissaoPlataforma': taxaComissaoPlataforma,
        'status': status,
        'pixKey': pixKey,
        'pixKeyType': pixKeyType,
        'avaliacao': avaliacao,
        'origem': origem,
      };
}

class CatalogoServicoItem {
  final String id;
  final String parceiroId;
  final String tituloSolucao;
  final String categoria;
  final double valorEstimado;
  final int prazoDias;
  final List<String> entregaveis;

  const CatalogoServicoItem({
    required this.id,
    required this.parceiroId,
    required this.tituloSolucao,
    required this.categoria,
    required this.valorEstimado,
    this.prazoDias = 15,
    this.entregaveis = const [],
  });

  factory CatalogoServicoItem.fromJson(Map<String, dynamic> json) =>
      CatalogoServicoItem(
        id: (json['id'] ?? '').toString(),
        parceiroId: (json['parceiroId'] ?? json['parceiro_id'] ?? '').toString(),
        tituloSolucao:
            (json['tituloSolucao'] ?? json['titulo_solucao'] ?? '').toString(),
        categoria: (json['categoria'] ?? '').toString(),
        valorEstimado:
            (json['valorEstimado'] ?? json['valor_estimado'] as num?)
                ?.toDouble() ??
                0,
        prazoDias: (json['prazoDias'] ?? json['prazo_dias'] as num?)?.toInt() ?? 15,
        entregaveis: List<String>.from(json['entregaveis'] ?? const []),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'parceiroId': parceiroId,
        'tituloSolucao': tituloSolucao,
        'categoria': categoria,
        'valorEstimado': valorEstimado,
        'prazoDias': prazoDias,
        'entregaveis': entregaveis,
      };

  CatalogoServicoItem copyWith({double? valorEstimado}) => CatalogoServicoItem(
        id: id,
        parceiroId: parceiroId,
        tituloSolucao: tituloSolucao,
        categoria: categoria,
        valorEstimado: valorEstimado ?? this.valorEstimado,
        prazoDias: prazoDias,
        entregaveis: entregaveis,
      );
}

class TransacaoEscrow {
  final String protocolo;
  final String empresaNome;
  final double valorTotal;
  final double taxaPlataforma;
  final double valorLiquidoParceiro;
  String status; // RETIDO_ESCROW | LIBERADO_PARCEIRO | REEMBOLSO_DISPUTA
  final String formaPagamento;
  final String dataHora;

  TransacaoEscrow({
    required this.protocolo,
    required this.empresaNome,
    required this.valorTotal,
    required this.taxaPlataforma,
    required this.valorLiquidoParceiro,
    required this.status,
    this.formaPagamento = 'PIX',
    required this.dataHora,
  });

  factory TransacaoEscrow.fromJson(Map<String, dynamic> json) =>
      TransacaoEscrow(
        protocolo: (json['protocolo'] ?? '').toString(),
        empresaNome:
            (json['empresaNome'] ?? json['empresa_nome'] ?? '').toString(),
        valorTotal:
            (json['valorTotal'] ?? json['valor_total'] as num?)?.toDouble() ??
                0,
        taxaPlataforma: (json['taxaPlataforma'] ??
                json['taxa_plataforma'] as num?)
            ?.toDouble() ??
            0,
        valorLiquidoParceiro: (json['valorLiquidoParceiro'] ??
                json['valor_liquido_parceiro'] as num?)
            ?.toDouble() ??
            0,
        status: (json['status'] ?? 'RETIDO_ESCROW').toString(),
        formaPagamento:
            (json['formaPagamento'] ?? json['forma_pagamento'] ?? 'PIX')
                .toString(),
        dataHora:
            (json['dataHora'] ?? json['data_pagamento'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() => {
        'protocolo': protocolo,
        'empresaNome': empresaNome,
        'valorTotal': valorTotal,
        'taxaPlataforma': taxaPlataforma,
        'valorLiquidoParceiro': valorLiquidoParceiro,
        'status': status,
        'formaPagamento': formaPagamento,
        'dataHora': dataHora,
      };
}

class CasoRecuperacao {
  String id;
  String protocolo;
  String empresaId;
  Empresa empresa;
  String categoriaId;
  String categoriaNome;
  String subcategoria;
  String tipoPessoa; // PJ | PF
  String frenteId;
  String problemaId;
  bool isCredito;
  String urgenciaInformada;
  Map<String, String> respostasQuestionario;
  List<DocumentoAnexo> documentos;
  DiagnosticoResultado? diagnostico;
  Precificacao? precificacao;
  AceiteEletronico? aceite;
  PagamentoInfo? pagamento;
  OrdemServico? ordemServico;
  String? parceiroIdPhp;
  String? parceiroCategoria;
  TransacaoEscrow? transacaoEscrow;
  StatusCaso status;
  String dataCriacao;
  String dataAtualizacao;
  List<HistoricoStatusItem> historicoStatus;

  CasoRecuperacao({
    required this.id,
    required this.protocolo,
    required this.empresaId,
    required this.empresa,
    required this.categoriaId,
    required this.categoriaNome,
    required this.subcategoria,
    this.tipoPessoa = 'PJ',
    this.frenteId = '',
    this.problemaId = '',
    this.isCredito = false,
    required this.urgenciaInformada,
    required this.respostasQuestionario,
    required this.documentos,
    this.diagnostico,
    this.precificacao,
    this.aceite,
    this.pagamento,
    this.ordemServico,
    this.parceiroIdPhp,
    this.parceiroCategoria,
    this.transacaoEscrow,
    required this.status,
    required this.dataCriacao,
    required this.dataAtualizacao,
    required this.historicoStatus,
  });

  factory CasoRecuperacao.fromJson(Map<String, dynamic> json) {
    final empJson = Map<String, dynamic>.from(json['empresa'] ?? {});
    final empObj = Empresa.fromJson(empJson);
    final rawTp =
        (json['tipoPessoa'] ?? json['tipo_pessoa'] ?? empObj.tipoPessoa)
            .toString()
            .trim()
            .toUpperCase();
    final tpNorm = rawTp == 'PF' ? 'PF' : 'PJ';
    return CasoRecuperacao(
      id: (json['id'] ?? '').toString(),
      protocolo: (json['protocolo'] ?? '').toString(),
      empresaId: (json['empresaId'] ?? empJson['id'] ?? '').toString(),
      empresa: empObj,
      categoriaId: (json['categoriaId'] ?? '').toString(),
      categoriaNome: (json['categoriaNome'] ?? '').toString(),
      subcategoria: (json['subcategoria'] ?? '').toString(),
      tipoPessoa: tpNorm,
      frenteId: (json['frenteId'] ?? json['frente_id'] ?? '').toString(),
      problemaId: (json['problemaId'] ?? json['problema_id'] ?? '').toString(),
      isCredito: json['isCredito'] == true || json['is_credito'] == 1,
      urgenciaInformada: (json['urgenciaInformada'] ?? 'MEDIA').toString(),
      respostasQuestionario: Map<String, String>.from(
        (json['respostasQuestionario'] as Map? ?? {})
            .map((k, v) => MapEntry(k.toString(), v.toString())),
      ),
      documentos: (json['documentos'] as List<dynamic>? ?? [])
          .map((e) => DocumentoAnexo.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      diagnostico: json['diagnostico'] != null
          ? DiagnosticoResultado.fromJson(
              Map<String, dynamic>.from(json['diagnostico']),
            )
          : null,
      precificacao: json['precificacao'] != null
          ? Precificacao.fromJson(
              Map<String, dynamic>.from(json['precificacao']),
            )
          : null,
      aceite: json['aceite'] != null
          ? AceiteEletronico.fromJson(Map<String, dynamic>.from(json['aceite']))
          : null,
      pagamento: json['pagamento'] != null
          ? PagamentoInfo.fromJson(
              Map<String, dynamic>.from(json['pagamento']),
            )
          : null,
      ordemServico: json['ordemServico'] != null
          ? OrdemServico.fromJson(
              Map<String, dynamic>.from(json['ordemServico']),
            )
          : null,
      parceiroIdPhp: json['parceiroIdPhp']?.toString(),
      parceiroCategoria: json['parceiroCategoria']?.toString(),
      transacaoEscrow: json['transacaoEscrow'] != null
          ? TransacaoEscrow.fromJson(
              Map<String, dynamic>.from(json['transacaoEscrow']),
            )
          : null,
      status: StatusCaso.fromCodigo((json['status'] ?? '').toString()),
      dataCriacao: (json['dataCriacao'] ?? '').toString(),
      dataAtualizacao: (json['dataAtualizacao'] ?? '').toString(),
      historicoStatus: (json['historicoStatus'] as List<dynamic>? ?? [])
          .map((e) => HistoricoStatusItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'protocolo': protocolo,
        'empresaId': empresaId,
        'empresa': empresa.toJson(),
        'categoriaId': categoriaId,
        'categoriaNome': categoriaNome,
        'subcategoria': subcategoria,
        'tipoPessoa': tipoPessoa,
        'frenteId': frenteId,
        'problemaId': problemaId,
        'isCredito': isCredito,
        'urgenciaInformada': urgenciaInformada,
        'respostasQuestionario': respostasQuestionario,
        'documentos': documentos.map((d) => d.toJson()).toList(),
        if (diagnostico != null) 'diagnostico': diagnostico!.toJson(),
        if (precificacao != null) 'precificacao': precificacao!.toJson(),
        if (aceite != null) 'aceite': aceite!.toJson(),
        if (pagamento != null) 'pagamento': pagamento!.toJson(),
        if (ordemServico != null) 'ordemServico': ordemServico!.toJson(),
        if (parceiroIdPhp != null) 'parceiroIdPhp': parceiroIdPhp,
        if (parceiroCategoria != null) 'parceiroCategoria': parceiroCategoria,
        if (transacaoEscrow != null) 'transacaoEscrow': transacaoEscrow!.toJson(),
        'status': status.codigo,
        'dataCriacao': dataCriacao,
        'dataAtualizacao': dataAtualizacao,
        'historicoStatus': historicoStatus.map((h) => h.toJson()).toList(),
      };
}

class MoldeProblema {
  final String id;
  final String tipoPessoa; // PJ | PF
  final String frenteId;
  final String frenteTitulo;
  final String categoria16Id;
  final String titulo;
  final NivelComplexidade complexidade;
  final bool isCredito;
  final double custoPrestadorPadrao;
  final double margemPlataformaPctPadrao;
  final double taxaFixaPadrao;
  final List<String> documentosRecomendados;

  const MoldeProblema({
    required this.id,
    required this.tipoPessoa,
    required this.frenteId,
    required this.frenteTitulo,
    required this.categoria16Id,
    required this.titulo,
    required this.complexidade,
    this.isCredito = false,
    required this.custoPrestadorPadrao,
    required this.margemPlataformaPctPadrao,
    required this.taxaFixaPadrao,
    this.documentosRecomendados = const [],
  });
}

class FrenteCatalogo {
  final String id;
  final String tipoPessoa;
  final String titulo;
  final String descricao;
  final List<MoldeProblema> itens;

  const FrenteCatalogo({
    required this.id,
    required this.tipoPessoa,
    required this.titulo,
    required this.descricao,
    required this.itens,
  });
}

class RegraPrecificacaoMolde {
  final String problemaId;
  final String tipoPessoa;
  final String frenteId;
  final String categoria16Id;
  final String titulo;
  final bool isCredito;
  final NivelComplexidade complexidade;
  double custoPrestador;
  double margemPlataformaPct;
  double taxaFixa;
  bool ativo;
  final String origemCatalogo; // CATALOGO_PJ_PF | LEGADO_16
  double valorFixoPersonalizado;
  String modoPrecificacao; // PREDEFINIDO | COMPONENTES | FIXO_EDITADO
  String observacaoAdmin;
  final double valorPadraoBase;
  bool restaurarPadrao;

  RegraPrecificacaoMolde({
    required this.problemaId,
    required this.tipoPessoa,
    required this.frenteId,
    required this.categoria16Id,
    required this.titulo,
    this.isCredito = false,
    required this.complexidade,
    required this.custoPrestador,
    required this.margemPlataformaPct,
    required this.taxaFixa,
    this.ativo = true,
    this.origemCatalogo = 'CATALOGO_PJ_PF',
    this.valorFixoPersonalizado = 0.0,
    this.modoPrecificacao = 'PREDEFINIDO',
    this.observacaoAdmin = '',
    this.valorPadraoBase = 0.0,
    this.restaurarPadrao = false,
  });

  bool get isPersonalizado {
    final m = modoPrecificacao.toUpperCase();
    if (m == 'FIXO_EDITADO') return valorFixoPersonalizado > 0;
    return m == 'COMPONENTES';
  }

  double get valorPadraoPredefinido {
    if (valorPadraoBase > 0) return valorPadraoBase;
    final custo = custoPrestador;
    final mPct = margemPlataformaPct < 105.0 ? 105.0 : margemPlataformaPct;
    final custoAdm = double.parse((custo * 0.08).toStringAsFixed(2));
    final taxasOp = double.parse((custo * 0.05).toStringAsFixed(2));
    final tributos = double.parse((custo * 0.09).toStringAsFixed(2));
    var margemBruta =
        double.parse((custo * (mPct / 100.0) + taxaFixa).toStringAsFixed(2));
    final minMargem = double.parse(
      (custo + custoAdm + taxasOp + tributos + 35.0).toStringAsFixed(2),
    );
    if (margemBruta < minMargem) margemBruta = minMargem;
    return double.parse((custo + margemBruta).toStringAsFixed(2));
  }

  factory RegraPrecificacaoMolde.fromMolde(
    MoldeProblema m, {
    String origemCatalogo = 'CATALOGO_PJ_PF',
  }) {
    final custo = m.custoPrestadorPadrao;
    final mPct =
        m.margemPlataformaPctPadrao < 105.0 ? 105.0 : m.margemPlataformaPctPadrao;
    final custoAdm = double.parse((custo * 0.08).toStringAsFixed(2));
    final taxasOp = double.parse((custo * 0.05).toStringAsFixed(2));
    final tributos = double.parse((custo * 0.09).toStringAsFixed(2));
    var margemBruta = double.parse(
      (custo * (mPct / 100.0) + m.taxaFixaPadrao).toStringAsFixed(2),
    );
    final minMargem = double.parse(
      (custo + custoAdm + taxasOp + tributos + 35.0).toStringAsFixed(2),
    );
    if (margemBruta < minMargem) margemBruta = minMargem;
    final padrao = double.parse((custo + margemBruta).toStringAsFixed(2));

    return RegraPrecificacaoMolde(
      problemaId: m.id,
      tipoPessoa: m.tipoPessoa,
      frenteId: m.frenteId,
      categoria16Id: m.categoria16Id,
      titulo: m.titulo,
      isCredito: m.isCredito,
      complexidade: m.complexidade,
      custoPrestador: m.custoPrestadorPadrao,
      margemPlataformaPct: m.margemPlataformaPctPadrao,
      taxaFixa: m.taxaFixaPadrao,
      ativo: true,
      origemCatalogo: origemCatalogo,
      valorPadraoBase: padrao,
    );
  }

  factory RegraPrecificacaoMolde.fromJson(Map<String, dynamic> json) {
    final pid = (json['problema_id'] ?? json['problemaId'] ?? '').toString();
    final custo =
        (json['custo_prestador'] ?? json['custoPrestador'] as num?)
                ?.toDouble() ??
            600.0;
    final margemPct =
        (json['margem_plataforma_pct'] ?? json['margemPlataformaPct'] as num?)
                ?.toDouble() ??
            120.0;
    final taxa =
        (json['taxa_fixa'] ?? json['taxaFixa'] as num?)?.toDouble() ?? 120.0;
    final fixoPers = (json['valor_fixo_personalizado'] ??
                json['valorFixoPersonalizado'] as num?)
            ?.toDouble() ??
        0.0;
    var modo = (json['modo_precificacao'] ?? json['modoPrecificacao'] ?? '')
        .toString()
        .trim()
        .toUpperCase();
    if (modo.isEmpty) {
      modo = fixoPers > 0 ? 'FIXO_EDITADO' : 'PREDEFINIDO';
    }
    final padraoJson = (json['valor_padrao_predefinido'] ??
                json['valorPadraoPredefinido'] as num?)
            ?.toDouble() ??
        0.0;
    final orig = (json['origem_catalogo'] ??
            json['origemCatalogo'] ??
            (pid.startsWith('leg_cat_') ? 'LEGADO_16' : 'CATALOGO_PJ_PF'))
        .toString();

    return RegraPrecificacaoMolde(
      problemaId: pid,
      tipoPessoa:
          ((json['tipo_pessoa'] ?? json['tipoPessoa'] ?? 'PJ'))
                  .toString()
                  .trim()
                  .toUpperCase() ==
              'PF'
          ? 'PF'
          : 'PJ',
      frenteId: (json['frente_id'] ?? json['frenteId'] ?? '').toString(),
      categoria16Id:
          (json['categoria_16_id'] ?? json['categoria16Id'] ?? 'outros')
              .toString(),
      titulo: (json['titulo'] ?? '').toString(),
      isCredito: json['is_credito'] == 1 ||
          json['is_credito'] == true ||
          json['isCredito'] == true,
      complexidade: NivelComplexidade.fromCodigo(
          (json['complexidade'] ?? 'MODERADA').toString()),
      custoPrestador: custo,
      margemPlataformaPct: margemPct,
      taxaFixa: taxa,
      ativo: json['ativo'] != 0 && json['ativo'] != false,
      origemCatalogo: orig,
      valorFixoPersonalizado: fixoPers,
      modoPrecificacao: modo,
      observacaoAdmin:
          (json['observacao_admin'] ?? json['observacaoAdmin'] ?? '')
              .toString(),
      valorPadraoBase: padraoJson,
    );
  }

  Map<String, dynamic> toJson() => {
        'problema_id': problemaId,
        'tipo_pessoa': tipoPessoa,
        'frente_id': frenteId,
        'categoria_16_id': categoria16Id,
        'titulo': titulo,
        'is_credito': isCredito ? 1 : 0,
        'complexidade': complexidade.codigo,
        'custo_prestador': custoPrestador,
        'margem_plataforma_pct': margemPlataformaPct,
        'taxa_fixa': taxaFixa,
        'valor_fixo_personalizado': valorFixoPersonalizado,
        'modo_precificacao': modoPrecificacao,
        'origem_catalogo': origemCatalogo,
        'observacao_admin': observacaoAdmin,
        if (restaurarPadrao) 'restaurar_padrao': 1,
        'ativo': ativo ? 1 : 0,
      };
}
