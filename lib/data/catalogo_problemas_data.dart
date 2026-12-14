import 'package:flutter/material.dart';
import '../models/omni_models.dart';

const List<CategoriaProblema> kCategoriasProblemas = [
  CategoriaProblema(
    id: 'financeiro',
    titulo: 'Problemas Financeiros',
    descricao:
        'Fluxo de caixa negativo, capital de giro comprometido, dívidas bancárias e inadimplência crônica.',
    icone: Icons.trending_down_rounded,
    subcategorias: [
      'Crise de Fluxo de Caixa',
      'Endividamento Bancário Crônico',
      'Falta de Capital de Giro',
      'Inadimplência de Clientes e Calotes',
      'Juros e Encargos Abusivos',
    ],
    documentosRecomendados: [
      'Extrato bancário dos últimos 6 meses',
      'DRE e Balancete atualizado',
      'Relação de contratos de empréstimos/financiamentos',
    ],
    complexidadeBase: NivelComplexidade.moderada,
  ),
  CategoriaProblema(
    id: 'tributario',
    titulo: 'Problemas Tributários',
    descricao:
        'Inscrição em Dívida Ativa da União, Estados ou Municípios, execuções fiscais e penhoras.',
    icone: Icons.receipt_long_rounded,
    subcategorias: [
      'Inscrição em Dívida Ativa (PGFN/SEFAZ)',
      'Execução Fiscal em Andamento',
      'Penhora de Faturamento ou Bloqueio SISBAJUD',
      'Necessidade de Transação Tributária Extraordinária',
      'Rescisão de Parcelamentos Anteriores',
    ],
    documentosRecomendados: [
      'Certidão de Dívida Ativa (CDA)',
      'Relatório de Situação Fiscal (e-CAC)',
      'Notificação ou Mandado de Citação',
    ],
    complexidadeBase: NivelComplexidade.alta,
  ),
  CategoriaProblema(
    id: 'fiscal',
    titulo: 'Problemas Fiscais',
    descricao:
        'Exclusão do Simples Nacional, autos de infração, desenquadramento e irregularidades no SPED.',
    icone: Icons.table_chart_outlined,
    subcategorias: [
      'Exclusão Iminente do Simples Nacional',
      'Autos de Infração e Multas Punitivas',
      'Bloqueio de Emissão de Nota Fiscal (Inscrição Estadual Inapta)',
      'Divergências de Cruzamento EFD/EFD-Reinf/SPED',
      'Malha Fina da Receita Federal',
    ],
    documentosRecomendados: [
      'Notificação de exclusão do Simples',
      'Auto de infração lavrado',
      'Espelho cadastral da SEFAZ/Receita',
    ],
    complexidadeBase: NivelComplexidade.moderada,
  ),
  CategoriaProblema(
    id: 'contabil',
    titulo: 'Problemas Contábeis',
    descricao:
        'Balanços desatualizados, falta de escrituração mercantil, confusão patrimonial sócio-empresa.',
    icone: Icons.calculate_outlined,
    subcategorias: [
      'Atraso Crônico na Escrituração Contábil',
      'Passivo a Descoberto Não Declarado',
      'Mistura de Contas Pessoais com a Empresa',
      'Perda de Prazos do ECD e ECF',
      'Troca Emergencial de Contador',
    ],
    documentosRecomendados: [
      'Último Balanço Patrimonial registrado',
      'Livro Diário / Razão recente',
      'Termo de rescisão contratual com a contabilidade',
    ],
    complexidadeBase: NivelComplexidade.moderada,
  ),
  CategoriaProblema(
    id: 'societario',
    titulo: 'Problemas Societários',
    descricao:
        'Disputas entre sócios, exclusão de sócio dissidente, apuração de haveres e herança empresarial.',
    icone: Icons.groups_outlined,
    subcategorias: [
      'Conflito Grave na Tomada de Decisão',
      'Saída Litigiosa ou Falecimento de Sócio',
      'Apuração de Haveres e Liquidação de Quotas',
      'Contrato Social Desatualizado ou Sem Regras Claras',
      'Acordo de Sócios Inexistente ou Descumprido',
    ],
    documentosRecomendados: [
      'Contrato Social consolidado e alterações',
      'Acordo de quotistas (se houver)',
      'Notificações extrajudiciais trocadas',
    ],
    complexidadeBase: NivelComplexidade.muitoAlta,
  ),
  CategoriaProblema(
    id: 'trabalhista',
    titulo: 'Problemas Trabalhistas',
    descricao:
        'Reclamatórias trabalhistas em massa, FGTS/eSocial em atraso, ações com risco de desconsideração da personalidade jurídica.',
    icone: Icons.work_outline_rounded,
    subcategorias: [
      'Passivo Trabalhista Acumulado',
      'FGTS e INSS Não Recolhidos',
      'Autuações do Ministério do Trabalho / MPT',
      'Risco de Penhora sobre Bens Pessoais dos Sócios',
      'Greve ou Paralisação Operacional',
    ],
    documentosRecomendados: [
      'Lista de reclamações trabalhistas ativas',
      'Extrato de débito do FGTS / eSocial',
      'Acordos coletivos vigentes',
    ],
    complexidadeBase: NivelComplexidade.alta,
  ),
  CategoriaProblema(
    id: 'juridico',
    titulo: 'Problemas Jurídicos',
    descricao:
        'Ações cíveis de cobrança, rescisões contratuais contenciosas, quebra de contratos de franquia ou fornecimento.',
    icone: Icons.balance_rounded,
    subcategorias: [
      'Ações Monitórias e de Cobrança',
      'Despejo Comercial por Falta de Pagamento',
      'Rescisão Contratual com Multas Pesadas',
      'Protestos em Cartório e Negativação Serasa',
      'Risco de Falência Requerida por Credor',
    ],
    documentosRecomendados: [
      'Cópia inicial dos processos em andamento',
      'Contrato de locação ou fornecimento',
      'Certidão dos Cartórios de Protesto',
    ],
    complexidadeBase: NivelComplexidade.alta,
  ),
  CategoriaProblema(
    id: 'administrativo',
    titulo: 'Problemas Administrativos',
    descricao:
        'Desorganização de controles internos, perda de prazos regulatórios e falta de governança.',
    icone: Icons.assignment_outlined,
    subcategorias: [
      'Falta de Controles Financeiros Básicos',
      'Ineficiência Operacional Severa',
      'Dependência Excessiva de Pessoas-Chave',
      'Inexistência de Procedimentos Operacionais Padrão',
    ],
    documentosRecomendados: [
      'Organograma atual',
      'Relatório de rotinas e gargalos',
    ],
    complexidadeBase: NivelComplexidade.baixa,
  ),
  CategoriaProblema(
    id: 'documental',
    titulo: 'Problemas Documentais',
    descricao:
        'CNDs vencidas, ausência de certidões conjuntas, falta de documentação comprobatória de despesas.',
    icone: Icons.folder_shared_outlined,
    subcategorias: [
      'CND Federal, Estadual ou Municipal Travada',
      'Certidão Positiva com Efeito de Negativa Vencida',
      'Falta de Comprovação Fiscal para Licitações',
      'Extravio de Livros e Arquivos Fiscais',
    ],
    documentosRecomendados: [
      'Relatório de pendências cadastrais',
      'Edital da licitação (se houver urgência)',
    ],
    complexidadeBase: NivelComplexidade.baixa,
  ),
  CategoriaProblema(
    id: 'cadastral',
    titulo: 'Problemas Cadastrais',
    descricao:
        'CNPJ inapto, suspenso ou baixado na Receita Federal, cadastro desatualizado na Junta Comercial.',
    icone: Icons.apartment_rounded,
    subcategorias: [
      'CNPJ Inapto por Omissão de Declarações',
      'Bloqueio do CNPJ na Junta Comercial (JUCESP/JUCEMG/etc)',
      'Divergência entre CNPJ e Inscrição Estadual',
      'Falta de Registro de Atas Obrigatórias',
    ],
    documentosRecomendados: [
      'Comprovante de Situação Cadastral no CNPJ',
      'Ficha Cadastral Simplificada da Junta Comercial',
    ],
    complexidadeBase: NivelComplexidade.moderada,
  ),
  CategoriaProblema(
    id: 'operacional',
    titulo: 'Problemas Operacionais',
    descricao:
        'Rompimento de cadeia de suprimentos, paralisação de maquinário essencial ou descontinuidade de produto.',
    icone: Icons.build_outlined,
    subcategorias: [
      'Perda de Fornecedores Críticos',
      'Atrasos Graves na Entrega a Clientes',
      'Capacidade Produtiva Ociosa ou Sobrecarregada',
      'Quebra de Equipamento Sem Capital para Reparo',
    ],
    documentosRecomendados: [
      'Relatório de estoques e pedidos pendentes',
      'Contratos com fornecedores críticos',
    ],
    complexidadeBase: NivelComplexidade.moderada,
  ),
  CategoriaProblema(
    id: 'estrutural',
    titulo: 'Problemas Estruturais',
    descricao:
        'Alvarás cassados, AVCB dos Bombeiros vencido, interdição do imóvel pela Prefeitura ou Vigilância.',
    icone: Icons.security_rounded,
    subcategorias: [
      'Interdição por Falta de Alvará de Funcionamento',
      'AVCB do Corpo de Bombeiros Vencido ou Cassado',
      'Notificação da Vigilância Sanitária ou Ambiental',
      'Problemas Estruturais Físicos no Imóvel Locado',
    ],
    documentosRecomendados: [
      'Auto de fiscalização ou interdição',
      'Último alvará ou protocolo de renovação',
    ],
    complexidadeBase: NivelComplexidade.moderada,
  ),
  CategoriaProblema(
    id: 'credito_financiamento',
    titulo: 'Crédito e Financiamento',
    descricao:
        'Necessidade urgente de injeção de liquidez, renegociação de dívidas com desconto e captação de recursos.',
    icone: Icons.credit_card_rounded,
    subcategorias: [
      'Renegociação Global de Dívidas (Haircut/Desconto)',
      'Captação de Fundo de Investimento / DIP Financing',
      'Alongamento de Prazos com Bancos Comerciais',
      'Securitização de Recebíveis e Cessão de Crédito',
    ],
    documentosRecomendados: [
      'Relação de recebíveis futuros',
      'Planilha de endividamento por instituição',
      'Faturamento dos últimos 12 meses',
    ],
    complexidadeBase: NivelComplexidade.alta,
  ),
  CategoriaProblema(
    id: 'encerramento_empresarial',
    titulo: 'Encerramento Empresarial',
    descricao:
        'Baixa ordenada de CNPJ, liquidação de ativos, parcelamento de débitos remanescentes e extinção sem passivo pessoal.',
    icone: Icons.archive_outlined,
    subcategorias: [
      'Baixa Regular de CNPJ com Dívidas em Aberto',
      'Liquidação Extrajudicial de Ativos e Estoques',
      'Distrato Social e Extinção dos Vínculos',
      'Proteção Patrimonial dos Sócios no Encerramento',
    ],
    documentosRecomendados: [
      'Inventário sumário de bens e dívidas',
      'Contrato Social e última alteração',
    ],
    complexidadeBase: NivelComplexidade.moderada,
  ),
  CategoriaProblema(
    id: 'recuperacao_atividades',
    titulo: 'Recuperação de Atividades & Judicial',
    descricao:
        'Processamento de Recuperação Judicial (Lei 11.101/05), Plano de Recuperação Extrajudicial e Blindagem contra falência.',
    icone: Icons.autorenew_rounded,
    subcategorias: [
      'Elaboração de Plano de Recuperação Judicial',
      'Acordo de Recuperação Extrajudicial com Credores',
      'Pedido de Stay Period (Suspensão de Execuções por 180 dias)',
      'Negociação de Classes Trabalhistas e Quirografárias',
    ],
    documentosRecomendados: [
      'Demonstrações contábeis completas dos últimos 3 anos',
      'Relação nominal de credores com valor e classificação',
      'Relação de bens particulares dos sócios',
    ],
    complexidadeBase: NivelComplexidade.critica,
  ),
  CategoriaProblema(
    id: 'outros',
    titulo: 'Outros Problemas Empresariais',
    descricao:
        'Demandas atípicas, mediação corporativa especializada e diagnósticos sob medida.',
    icone: Icons.help_outline_rounded,
    subcategorias: [
      'Demanda Multidisciplinar Complexa',
      'Fraude Interna ou Desvio de Patrimônio',
      'Crise Reputacional e Gestão de Imagem Corporativa',
    ],
    documentosRecomendados: [
      'Relato sucinto dos fatos e documentos comprobatórios',
    ],
    complexidadeBase: NivelComplexidade.moderada,
  ),
];

const Map<String, List<PerguntaDinamica>> kPerguntasPorCategoria = {
  'financeiro': [
    PerguntaDinamica(
      id: 'fin_valor_divida',
      categoriaId: 'financeiro',
      pergunta:
          'Qual o valor total estimado das dívidas financeiras/bancárias atuais?',
      tipo: TipoPergunta.texto,
      obrigatoria: true,
    ),
    PerguntaDinamica(
      id: 'fin_atraso_meses',
      categoriaId: 'financeiro',
      pergunta:
          'Há quanto tempo as obrigações financeiras estão em atraso?',
      tipo: TipoPergunta.selecao,
      opcoes: [
        'Menos de 30 dias',
        'De 1 a 3 meses',
        'De 3 a 6 meses',
        'Mais de 6 meses',
      ],
      obrigatoria: true,
    ),
    PerguntaDinamica(
      id: 'fin_tem_protestos',
      categoriaId: 'financeiro',
      pergunta:
          'A empresa já possui títulos protestados em cartório ou restrições nos birôs?',
      tipo: TipoPergunta.simNao,
      obrigatoria: true,
    ),
  ],
  'tributario': [
    PerguntaDinamica(
      id: 'trib_esfera',
      categoriaId: 'tributario',
      pergunta:
          'Em quais esferas se concentram as maiores pendências fiscais?',
      tipo: TipoPergunta.selecao,
      opcoes: [
        'Federal (Receita/PGFN)',
        'Estadual (ICMS)',
        'Municipal (ISS/IPTU)',
        'Todas as anteriores',
      ],
      obrigatoria: true,
    ),
    PerguntaDinamica(
      id: 'trib_execucao',
      categoriaId: 'tributario',
      pergunta:
          'Já existe citação em Execução Fiscal ou ordem de penhora sobre faturamento?',
      tipo: TipoPergunta.simNao,
      obrigatoria: true,
    ),
    PerguntaDinamica(
      id: 'trib_valor_estimado',
      categoriaId: 'tributario',
      pergunta: 'Qual o valor total consolidado do passivo tributário?',
      tipo: TipoPergunta.texto,
      obrigatoria: true,
    ),
  ],
  'societario': [
    PerguntaDinamica(
      id: 'soc_quantidade_socios',
      categoriaId: 'societario',
      pergunta: 'Quantos sócios compõem o quadro societário atualmente?',
      tipo: TipoPergunta.numero,
      obrigatoria: true,
    ),
    PerguntaDinamica(
      id: 'soc_tipo_disputa',
      categoriaId: 'societario',
      pergunta: 'Qual a principal motivação da controvérsia societária?',
      tipo: TipoPergunta.selecao,
      opcoes: [
        'Divergência de gestão',
        'Retirada de sócio e apuração de haveres',
        'Suspeita de desvio',
        'Falecimento com herdeiros',
      ],
      obrigatoria: true,
    ),
    PerguntaDinamica(
      id: 'soc_acordo_quotistas',
      categoriaId: 'societario',
      pergunta: 'Existe Acordo de Sócios formal assinado?',
      tipo: TipoPergunta.simNao,
      obrigatoria: true,
    ),
  ],
  'recuperacao_atividades': [
    PerguntaDinamica(
      id: 'rec_tempo_atividade',
      categoriaId: 'recuperacao_atividades',
      pergunta:
          'A empresa exerce atividade regular há mais de 2 anos com CNPJ ativo?',
      tipo: TipoPergunta.simNao,
      obrigatoria: true,
    ),
    PerguntaDinamica(
      id: 'rec_credor_principal',
      categoriaId: 'recuperacao_atividades',
      pergunta: 'Qual é o perfil do principal credor?',
      tipo: TipoPergunta.selecao,
      opcoes: [
        'Instituições Financeiras',
        'Trabalhadores/Sindicatos',
        'Fornecedores Operacionais',
        'Fisco e Tributos',
      ],
      obrigatoria: true,
    ),
    PerguntaDinamica(
      id: 'rec_urgencia_bloqueios',
      categoriaId: 'recuperacao_atividades',
      pergunta:
          'Existe risco iminente de paralisação total das operações nos próximos 15 dias?',
      tipo: TipoPergunta.simNao,
      obrigatoria: true,
    ),
  ],
};

// ============================================================================
// SISTEMA DE INTERMEDIAÇÃO PARA REESTRUTURAÇÃO E REGULARIZAÇÃO (PJ E PF)
// CATÁLOGO ESTRUTURADO EM CASCATA, BUSCA POR RELEVÂNCIA E MATRIZ DE PREÇOS
// ============================================================================

const String kSistemaIntermediacaoTitulo =
    'Sistema de Intermediação para Reestruturação e Regularização (PJ e PF)';

const String kAvisoIntermediacaoTecnologica =
    'Esta plataforma atua exclusivamente na triagem cadastral e intermediação tecnológica entre solicitantes (Pessoa Física ou Pessoa Jurídica) e profissionais liberais ou instituições independentes devidamente habilitados. Não prestamos consultoria jurídica, contábil ou financeira direta, nem assumimos responsabilidade técnica ou garantia de resultado.';

const String kAvisoCreditoNaoGarantia =
    'ATENÇÃO — ANÁLISE DE CRÉDITO SEM GARANTIA DE APROVAÇÃO: Demandas envolvendo empréstimo, financiamento ou capital de giro são encaminhadas para análise cadastral e de risco das instituições/parceiros independentes, NÃO havendo garantia de aprovação nem de liberação de valores.';

String normalizarBusca(String texto) {
  var s = texto.trim().toLowerCase();
  const comAcento = 'áàâãäåéèêëíìîïóòôõöúùûüçñýÿ';
  const semAcento = 'aaaaaaeeeeiiiiooooouuuucnyy';
  for (var i = 0; i < comAcento.length; i++) {
    s = s.replaceAll(comAcento[i], semAcento[i]);
  }
  s = s.replaceAll(RegExp(r'[^a-z0-9\s]+'), ' ');
  return s.replaceAll(RegExp(r'\s+'), ' ').trim();
}

const List<FrenteCatalogo> kCatalogoFrentesPJ = [
  FrenteCatalogo(
    id: 'pj_tributario_fiscal',
    tipoPessoa: 'PJ',
    titulo: '1. Tributário & Fiscal (PJ)',
    descricao:
        'Dívida ativa, execuções fiscais, Simples Nacional, autos de infração e obrigações SPED.',
    itens: [
      MoldeProblema(
        id: 'pj_trib_divida_ativa',
        tipoPessoa: 'PJ',
        frenteId: 'pj_tributario_fiscal',
        frenteTitulo: '1. Tributário & Fiscal (PJ)',
        categoria16Id: 'tributario',
        titulo: 'Inscrição em Dívida Ativa (PGFN / SEFAZ / Município)',
        complexidade: NivelComplexidade.alta,
        custoPrestadorPadrao: 950.0,
        margemPlataformaPctPadrao: 122.0,
        taxaFixaPadrao: 180.0,
        documentosRecomendados: [
          'Certidão de Dívida Ativa (CDA)',
          'Relatório de Situação Fiscal (e-CAC)',
        ],
      ),
      MoldeProblema(
        id: 'pj_trib_execucao_fiscal',
        tipoPessoa: 'PJ',
        frenteId: 'pj_tributario_fiscal',
        frenteTitulo: '1. Tributário & Fiscal (PJ)',
        categoria16Id: 'tributario',
        titulo: 'Execução Fiscal, Penhora de Faturamento ou Bloqueio SISBAJUD',
        complexidade: NivelComplexidade.critica,
        custoPrestadorPadrao: 1450.0,
        margemPlataformaPctPadrao: 125.0,
        taxaFixaPadrao: 240.0,
        documentosRecomendados: [
          'Mandado de Citação / Penhora',
          'Extrato do bloqueio judicial',
        ],
      ),
      MoldeProblema(
        id: 'pj_trib_transacao',
        tipoPessoa: 'PJ',
        frenteId: 'pj_tributario_fiscal',
        frenteTitulo: '1. Tributário & Fiscal (PJ)',
        categoria16Id: 'tributario',
        titulo: 'Transação Tributária Extraordinária / Parcelamento Especial',
        complexidade: NivelComplexidade.alta,
        custoPrestadorPadrao: 880.0,
        margemPlataformaPctPadrao: 120.0,
        taxaFixaPadrao: 160.0,
        documentosRecomendados: [
          'Relatório consolidado e-CAC/PGFN',
          'Faturamento dos últimos 12 meses',
        ],
      ),
      MoldeProblema(
        id: 'pj_fisc_simples',
        tipoPessoa: 'PJ',
        frenteId: 'pj_tributario_fiscal',
        frenteTitulo: '1. Tributário & Fiscal (PJ)',
        categoria16Id: 'fiscal',
        titulo: 'Exclusão Iminente ou Desenquadramento do Simples Nacional',
        complexidade: NivelComplexidade.moderada,
        custoPrestadorPadrao: 720.0,
        margemPlataformaPctPadrao: 122.0,
        taxaFixaPadrao: 140.0,
        documentosRecomendados: [
          'Termo de Exclusão do Simples Nacional',
          'Extrato PGDAS-D',
        ],
      ),
      MoldeProblema(
        id: 'pj_fisc_auto_infracao',
        tipoPessoa: 'PJ',
        frenteId: 'pj_tributario_fiscal',
        frenteTitulo: '1. Tributário & Fiscal (PJ)',
        categoria16Id: 'fiscal',
        titulo: 'Autos de Infração, Multas Punitivas e Malha Fina PJ',
        complexidade: NivelComplexidade.alta,
        custoPrestadorPadrao: 980.0,
        margemPlataformaPctPadrao: 122.0,
        taxaFixaPadrao: 170.0,
        documentosRecomendados: [
          'Auto de Infração lavrado',
          'Notificação fiscal',
        ],
      ),
      MoldeProblema(
        id: 'pj_fisc_sped_ie',
        tipoPessoa: 'PJ',
        frenteId: 'pj_tributario_fiscal',
        frenteTitulo: '1. Tributário & Fiscal (PJ)',
        categoria16Id: 'fiscal',
        titulo: 'Inscrição Estadual Inapta, Bloqueio de NF-e ou Divergência SPED',
        complexidade: NivelComplexidade.moderada,
        custoPrestadorPadrao: 680.0,
        margemPlataformaPctPadrao: 120.0,
        taxaFixaPadrao: 130.0,
        documentosRecomendados: [
          'Espelho cadastral SEFAZ',
          'Recibos de entrega EFD/SPED',
        ],
      ),
    ],
  ),
  FrenteCatalogo(
    id: 'pj_financeiro_credito',
    tipoPessoa: 'PJ',
    titulo: '2. Financeiro, Bancário & Crédito (PJ)',
    descricao:
        'Fluxo de caixa, passivos bancários, revisão contratual e encaminhamento de crédito sem garantia de liberação.',
    itens: [
      MoldeProblema(
        id: 'pj_fin_fluxo_giro',
        tipoPessoa: 'PJ',
        frenteId: 'pj_financeiro_credito',
        frenteTitulo: '2. Financeiro, Bancário & Crédito (PJ)',
        categoria16Id: 'financeiro',
        titulo: 'Crise de Fluxo de Caixa e Insuficiência de Capital de Giro',
        complexidade: NivelComplexidade.moderada,
        custoPrestadorPadrao: 750.0,
        margemPlataformaPctPadrao: 120.0,
        taxaFixaPadrao: 150.0,
        documentosRecomendados: [
          'Extrato bancário dos últimos 6 meses',
          'Fluxo de caixa projetado',
        ],
      ),
      MoldeProblema(
        id: 'pj_fin_endividamento',
        tipoPessoa: 'PJ',
        frenteId: 'pj_financeiro_credito',
        frenteTitulo: '2. Financeiro, Bancário & Crédito (PJ)',
        categoria16Id: 'financeiro',
        titulo: 'Endividamento Bancário Crônico e Juros / Encargos Abusivos',
        complexidade: NivelComplexidade.alta,
        custoPrestadorPadrao: 980.0,
        margemPlataformaPctPadrao: 124.0,
        taxaFixaPadrao: 180.0,
        documentosRecomendados: [
          'Contratos de empréstimo/capital de giro',
          'Planilha de saldo devedor',
        ],
      ),
      MoldeProblema(
        id: 'pj_fin_inadimplencia',
        tipoPessoa: 'PJ',
        frenteId: 'pj_financeiro_credito',
        frenteTitulo: '2. Financeiro, Bancário & Crédito (PJ)',
        categoria16Id: 'financeiro',
        titulo: 'Inadimplência de Clientes e Recuperação de Carteira',
        complexidade: NivelComplexidade.moderada,
        custoPrestadorPadrao: 620.0,
        margemPlataformaPctPadrao: 120.0,
        taxaFixaPadrao: 120.0,
        documentosRecomendados: [
          'Títulos/boletos em atraso',
          'Contratos inadimplidos',
        ],
      ),
      MoldeProblema(
        id: 'pj_cred_capital_giro',
        tipoPessoa: 'PJ',
        frenteId: 'pj_financeiro_credito',
        frenteTitulo: '2. Financeiro, Bancário & Crédito (PJ)',
        categoria16Id: 'credito_financiamento',
        titulo: 'Encaminhamento p/ Análise de Crédito & Capital de Giro (PJ)',
        complexidade: NivelComplexidade.alta,
        isCredito: true,
        custoPrestadorPadrao: 790.0,
        margemPlataformaPctPadrao: 125.0,
        taxaFixaPadrao: 190.0,
        documentosRecomendados: [
          'Faturamento dos últimos 12 meses',
          'DRE / Balanço atualizado',
          'Relação de garantias (se houver)',
        ],
      ),
      MoldeProblema(
        id: 'pj_cred_dip_recebiveis',
        tipoPessoa: 'PJ',
        frenteId: 'pj_financeiro_credito',
        frenteTitulo: '2. Financeiro, Bancário & Crédito (PJ)',
        categoria16Id: 'credito_financiamento',
        titulo:
            'Encaminhamento p/ Antecipação / Securitização de Recebíveis & DIP',
        complexidade: NivelComplexidade.alta,
        isCredito: true,
        custoPrestadorPadrao: 920.0,
        margemPlataformaPctPadrao: 125.0,
        taxaFixaPadrao: 210.0,
        documentosRecomendados: [
          'Borderô de recebíveis futuros',
          'Notas fiscais faturadas',
        ],
      ),
      MoldeProblema(
        id: 'pj_cred_alongamento',
        tipoPessoa: 'PJ',
        frenteId: 'pj_financeiro_credito',
        frenteTitulo: '2. Financeiro, Bancário & Crédito (PJ)',
        categoria16Id: 'credito_financiamento',
        titulo: 'Renegociação Global de Dívidas (Haircut) e Alongamento Bancário',
        complexidade: NivelComplexidade.alta,
        isCredito: true,
        custoPrestadorPadrao: 960.0,
        margemPlataformaPctPadrao: 124.0,
        taxaFixaPadrao: 190.0,
        documentosRecomendados: [
          'Planilha consolidada de credores financeiros',
          'SCR Banco Central (Registrato PJ)',
        ],
      ),
    ],
  ),
  FrenteCatalogo(
    id: 'pj_contabil_patrimonial',
    tipoPessoa: 'PJ',
    titulo: '3. Contábil & Patrimonial (PJ)',
    descricao:
        'Escrituração contábil, balanços atrasados, ECD/ECF e separação patrimonial sócio-empresa.',
    itens: [
      MoldeProblema(
        id: 'pj_cont_escrituracao',
        tipoPessoa: 'PJ',
        frenteId: 'pj_contabil_patrimonial',
        frenteTitulo: '3. Contábil & Patrimonial (PJ)',
        categoria16Id: 'contabil',
        titulo: 'Atraso na Escrituração Contábil e Balanços Desatualizados',
        complexidade: NivelComplexidade.moderada,
        custoPrestadorPadrao: 690.0,
        margemPlataformaPctPadrao: 120.0,
        taxaFixaPadrao: 130.0,
        documentosRecomendados: [
          'Último Balanço Patrimonial registrado',
          'Balancetes mensais',
        ],
      ),
      MoldeProblema(
        id: 'pj_cont_confusao',
        tipoPessoa: 'PJ',
        frenteId: 'pj_contabil_patrimonial',
        frenteTitulo: '3. Contábil & Patrimonial (PJ)',
        categoria16Id: 'contabil',
        titulo: 'Confusão Patrimonial Sócio-Empresa / Passivo a Descoberto',
        complexidade: NivelComplexidade.alta,
        custoPrestadorPadrao: 890.0,
        margemPlataformaPctPadrao: 122.0,
        taxaFixaPadrao: 160.0,
        documentosRecomendados: [
          'Razão contábil e extratos bancários',
          'Demonstrativo de retiradas/empréstimos',
        ],
      ),
      MoldeProblema(
        id: 'pj_cont_ecd_ecf',
        tipoPessoa: 'PJ',
        frenteId: 'pj_contabil_patrimonial',
        frenteTitulo: '3. Contábil & Patrimonial (PJ)',
        categoria16Id: 'contabil',
        titulo:
            'Regularização de ECD / ECF e Transição Emergencial de Contador',
        complexidade: NivelComplexidade.moderada,
        custoPrestadorPadrao: 640.0,
        margemPlataformaPctPadrao: 120.0,
        taxaFixaPadrao: 120.0,
        documentosRecomendados: [
          'Distrato com contabilidade anterior',
          'Recibos SPED ECD/ECF',
        ],
      ),
      MoldeProblema(
        id: 'pj_cont_auditoria',
        tipoPessoa: 'PJ',
        frenteId: 'pj_contabil_patrimonial',
        frenteTitulo: '3. Contábil & Patrimonial (PJ)',
        categoria16Id: 'contabil',
        titulo: 'Auditoria Preventiva e Levantamento Patrimonial Corporativo',
        complexidade: NivelComplexidade.alta,
        custoPrestadorPadrao: 1050.0,
        margemPlataformaPctPadrao: 122.0,
        taxaFixaPadrao: 190.0,
        documentosRecomendados: [
          'Balanços dos últimos 3 exercícios',
          'Inventário de ativos e passivos',
        ],
      ),
    ],
  ),
  FrenteCatalogo(
    id: 'pj_societario_governanca',
    tipoPessoa: 'PJ',
    titulo: '4. Societário & Governança (PJ)',
    descricao:
        'Disputas entre sócios, apuração de haveres, acordo de quotistas e controles administrativos.',
    itens: [
      MoldeProblema(
        id: 'pj_soc_conflito',
        tipoPessoa: 'PJ',
        frenteId: 'pj_societario_governanca',
        frenteTitulo: '4. Societário & Governança (PJ)',
        categoria16Id: 'societario',
        titulo: 'Conflito Grave entre Sócios ou Impasse na Gestão',
        complexidade: NivelComplexidade.muitoAlta,
        custoPrestadorPadrao: 1250.0,
        margemPlataformaPctPadrao: 125.0,
        taxaFixaPadrao: 220.0,
        documentosRecomendados: [
          'Contrato Social consolidado',
          'Notificações trocadas entre sócios',
        ],
      ),
      MoldeProblema(
        id: 'pj_soc_saida_falecimento',
        tipoPessoa: 'PJ',
        frenteId: 'pj_societario_governanca',
        frenteTitulo: '4. Societário & Governança (PJ)',
        categoria16Id: 'societario',
        titulo: 'Saída Litigiosa, Exclusão ou Falecimento de Sócio',
        complexidade: NivelComplexidade.muitoAlta,
        custoPrestadorPadrao: 1300.0,
        margemPlataformaPctPadrao: 125.0,
        taxaFixaPadrao: 230.0,
        documentosRecomendados: [
          'Contrato Social e alterações',
          'Documentação de sucessão/notificação',
        ],
      ),
      MoldeProblema(
        id: 'pj_soc_haveres',
        tipoPessoa: 'PJ',
        frenteId: 'pj_societario_governanca',
        frenteTitulo: '4. Societário & Governança (PJ)',
        categoria16Id: 'societario',
        titulo: 'Apuração de Haveres, Valuation e Liquidação de Quotas',
        complexidade: NivelComplexidade.muitoAlta,
        custoPrestadorPadrao: 1350.0,
        margemPlataformaPctPadrao: 125.0,
        taxaFixaPadrao: 240.0,
        documentosRecomendados: [
          'Balanço de determinação',
          'Contrato Social',
        ],
      ),
      MoldeProblema(
        id: 'pj_soc_contrato_acordo',
        tipoPessoa: 'PJ',
        frenteId: 'pj_societario_governanca',
        frenteTitulo: '4. Societário & Governança (PJ)',
        categoria16Id: 'societario',
        titulo: 'Atualização de Contrato Social e Acordo de Sócios/Quotistas',
        complexidade: NivelComplexidade.moderada,
        custoPrestadorPadrao: 760.0,
        margemPlataformaPctPadrao: 120.0,
        taxaFixaPadrao: 140.0,
        documentosRecomendados: ['Última alteração contratual registrada'],
      ),
      MoldeProblema(
        id: 'pj_adm_governanca',
        tipoPessoa: 'PJ',
        frenteId: 'pj_societario_governanca',
        frenteTitulo: '4. Societário & Governança (PJ)',
        categoria16Id: 'administrativo',
        titulo:
            'Reorganização Administrativa, Controles Internos e Governança',
        complexidade: NivelComplexidade.baixa,
        custoPrestadorPadrao: 560.0,
        margemPlataformaPctPadrao: 120.0,
        taxaFixaPadrao: 110.0,
        documentosRecomendados: [
          'Organograma atual',
          'Mapa de rotinas operacionais',
        ],
      ),
    ],
  ),
  FrenteCatalogo(
    id: 'pj_trabalhista_prev',
    tipoPessoa: 'PJ',
    titulo: '5. Trabalhista & Previdenciário (PJ)',
    descricao:
        'Reclamatórias, passivo FGTS/INSS, autuações MPT e blindagem contra desconsideração.',
    itens: [
      MoldeProblema(
        id: 'pj_trab_passivo',
        tipoPessoa: 'PJ',
        frenteId: 'pj_trabalhista_prev',
        frenteTitulo: '5. Trabalhista & Previdenciário (PJ)',
        categoria16Id: 'trabalhista',
        titulo: 'Passivo Trabalhista Acumulado e Reclamatórias em Massa',
        complexidade: NivelComplexidade.alta,
        custoPrestadorPadrao: 980.0,
        margemPlataformaPctPadrao: 122.0,
        taxaFixaPadrao: 180.0,
        documentosRecomendados: [
          'Relação de processos trabalhistas ativos',
          'Relatório de folha e rescisões',
        ],
      ),
      MoldeProblema(
        id: 'pj_trab_fgts_inss',
        tipoPessoa: 'PJ',
        frenteId: 'pj_trabalhista_prev',
        frenteTitulo: '5. Trabalhista & Previdenciário (PJ)',
        categoria16Id: 'trabalhista',
        titulo: 'FGTS, INSS e Obrigações do eSocial em Atraso',
        complexidade: NivelComplexidade.moderada,
        custoPrestadorPadrao: 720.0,
        margemPlataformaPctPadrao: 120.0,
        taxaFixaPadrao: 140.0,
        documentosRecomendados: [
          'Extrato de débito CRF/FGTS',
          'Relatório eSocial / DCTFWeb',
        ],
      ),
      MoldeProblema(
        id: 'pj_trab_autuacoes',
        tipoPessoa: 'PJ',
        frenteId: 'pj_trabalhista_prev',
        frenteTitulo: '5. Trabalhista & Previdenciário (PJ)',
        categoria16Id: 'trabalhista',
        titulo:
            'Autuações do Ministério do Trabalho / MPT e Multas Administrativas',
        complexidade: NivelComplexidade.alta,
        custoPrestadorPadrao: 880.0,
        margemPlataformaPctPadrao: 122.0,
        taxaFixaPadrao: 160.0,
        documentosRecomendados: [
          'Auto de infração trabalhista',
          'Termo de Ajuste de Conduta (TAC)',
        ],
      ),
      MoldeProblema(
        id: 'pj_trab_desconsideracao',
        tipoPessoa: 'PJ',
        frenteId: 'pj_trabalhista_prev',
        frenteTitulo: '5. Trabalhista & Previdenciário (PJ)',
        categoria16Id: 'trabalhista',
        titulo: 'Risco de Penhora / Desconsideração sobre Bens dos Sócios',
        complexidade: NivelComplexidade.critica,
        custoPrestadorPadrao: 1280.0,
        margemPlataformaPctPadrao: 125.0,
        taxaFixaPadrao: 220.0,
        documentosRecomendados: [
          'Decisão IDPJ / mandado de penhora',
          'Contrato Social',
        ],
      ),
      MoldeProblema(
        id: 'pj_trab_paralisacao',
        tipoPessoa: 'PJ',
        frenteId: 'pj_trabalhista_prev',
        frenteTitulo: '5. Trabalhista & Previdenciário (PJ)',
        categoria16Id: 'trabalhista',
        titulo:
            'Mediação Sindical, Acordos Coletivos ou Paralisação Operacional',
        complexidade: NivelComplexidade.alta,
        custoPrestadorPadrao: 860.0,
        margemPlataformaPctPadrao: 120.0,
        taxaFixaPadrao: 150.0,
        documentosRecomendados: [
          'Convenção/Acordo Coletivo vigente',
          'Pauta de reivindicação',
        ],
      ),
    ],
  ),
  FrenteCatalogo(
    id: 'pj_juridico_cadastral',
    tipoPessoa: 'PJ',
    titulo: '6. Jurídico, Cartorário & Cadastral (PJ)',
    descricao:
        'Cobranças, despejo comercial, protestos, CNDs travadas e regularização de CNPJ/Junta.',
    itens: [
      MoldeProblema(
        id: 'pj_jur_cobranca_despejo',
        tipoPessoa: 'PJ',
        frenteId: 'pj_juridico_cadastral',
        frenteTitulo: '6. Jurídico, Cartorário & Cadastral (PJ)',
        categoria16Id: 'juridico',
        titulo: 'Ações de Cobrança, Monitórias, Execuções ou Despejo Comercial',
        complexidade: NivelComplexidade.alta,
        custoPrestadorPadrao: 940.0,
        margemPlataformaPctPadrao: 122.0,
        taxaFixaPadrao: 170.0,
        documentosRecomendados: [
          'Petição inicial / mandado',
          'Contrato de locação ou fornecimento',
        ],
      ),
      MoldeProblema(
        id: 'pj_jur_contratos',
        tipoPessoa: 'PJ',
        frenteId: 'pj_juridico_cadastral',
        frenteTitulo: '6. Jurídico, Cartorário & Cadastral (PJ)',
        categoria16Id: 'juridico',
        titulo: 'Rescisão Contratual Contenciosa / Fornecimento / Franquia',
        complexidade: NivelComplexidade.alta,
        custoPrestadorPadrao: 890.0,
        margemPlataformaPctPadrao: 122.0,
        taxaFixaPadrao: 160.0,
        documentosRecomendados: [
          'Instrumento contratual e aditivos',
          'Notificações enviadas',
        ],
      ),
      MoldeProblema(
        id: 'pj_jur_protestos',
        tipoPessoa: 'PJ',
        frenteId: 'pj_juridico_cadastral',
        frenteTitulo: '6. Jurídico, Cartorário & Cadastral (PJ)',
        categoria16Id: 'juridico',
        titulo: 'Protestos em Cartório e Negativação em Birôs (Serasa / SPC)',
        complexidade: NivelComplexidade.moderada,
        custoPrestadorPadrao: 580.0,
        margemPlataformaPctPadrao: 120.0,
        taxaFixaPadrao: 120.0,
        documentosRecomendados: [
          'Certidão dos Cartórios de Protesto',
          'Extrato Serasa/SPC',
        ],
      ),
      MoldeProblema(
        id: 'pj_doc_cnd',
        tipoPessoa: 'PJ',
        frenteId: 'pj_juridico_cadastral',
        frenteTitulo: '6. Jurídico, Cartorário & Cadastral (PJ)',
        categoria16Id: 'documental',
        titulo: 'CNDs Vencidas / Certidão Positiva com Efeito de Negativa',
        complexidade: NivelComplexidade.baixa,
        custoPrestadorPadrao: 480.0,
        margemPlataformaPctPadrao: 120.0,
        taxaFixaPadrao: 100.0,
        documentosRecomendados: ['Relatório de pendências fiscais/cartorárias'],
      ),
      MoldeProblema(
        id: 'pj_cad_cnpj_inapto',
        tipoPessoa: 'PJ',
        frenteId: 'pj_juridico_cadastral',
        frenteTitulo: '6. Jurídico, Cartorário & Cadastral (PJ)',
        categoria16Id: 'cadastral',
        titulo: 'CNPJ Inapto/Suspenso ou Bloqueio na Junta Comercial',
        complexidade: NivelComplexidade.moderada,
        custoPrestadorPadrao: 620.0,
        margemPlataformaPctPadrao: 120.0,
        taxaFixaPadrao: 120.0,
        documentosRecomendados: [
          'Comprovante CNPJ Receita Federal',
          'Ficha Cadastral da Junta Comercial',
        ],
      ),
      MoldeProblema(
        id: 'pj_cad_atas_ie',
        tipoPessoa: 'PJ',
        frenteId: 'pj_juridico_cadastral',
        frenteTitulo: '6. Jurídico, Cartorário & Cadastral (PJ)',
        categoria16Id: 'cadastral',
        titulo: 'Divergência Cadastral CNPJ/IE ou Registro de Atas Obrigatórias',
        complexidade: NivelComplexidade.moderada,
        custoPrestadorPadrao: 590.0,
        margemPlataformaPctPadrao: 120.0,
        taxaFixaPadrao: 115.0,
        documentosRecomendados: ['Ficha Cadastral e Sintegra/CADESP'],
      ),
    ],
  ),
  FrenteCatalogo(
    id: 'pj_operacional_estrutural',
    tipoPessoa: 'PJ',
    titulo: '7. Operacional, Suprimentos & Estrutural (PJ)',
    descricao:
        'Fornecedores, gargalos produtivos, alvarás, AVCB Bombeiros, vigilância e imóvel locado.',
    itens: [
      MoldeProblema(
        id: 'pj_op_fornecedores',
        tipoPessoa: 'PJ',
        frenteId: 'pj_operacional_estrutural',
        frenteTitulo: '7. Operacional, Suprimentos & Estrutural (PJ)',
        categoria16Id: 'operacional',
        titulo: 'Rompimento de Cadeia de Suprimentos / Perda de Fornecedores',
        complexidade: NivelComplexidade.moderada,
        custoPrestadorPadrao: 680.0,
        margemPlataformaPctPadrao: 120.0,
        taxaFixaPadrao: 130.0,
        documentosRecomendados: [
          'Contratos de fornecimento',
          'Pedidos críticos em aberto',
        ],
      ),
      MoldeProblema(
        id: 'pj_op_entregas_equip',
        tipoPessoa: 'PJ',
        frenteId: 'pj_operacional_estrutural',
        frenteTitulo: '7. Operacional, Suprimentos & Estrutural (PJ)',
        categoria16Id: 'operacional',
        titulo:
            'Atrasos Críticos na Entrega ou Paralisação de Maquinário Essencial',
        complexidade: NivelComplexidade.moderada,
        custoPrestadorPadrao: 700.0,
        margemPlataformaPctPadrao: 120.0,
        taxaFixaPadrao: 140.0,
        documentosRecomendados: ['Relatório de SLA e manutenção'],
      ),
      MoldeProblema(
        id: 'pj_est_alvara',
        tipoPessoa: 'PJ',
        frenteId: 'pj_operacional_estrutural',
        frenteTitulo: '7. Operacional, Suprimentos & Estrutural (PJ)',
        categoria16Id: 'estrutural',
        titulo:
            'Cassação/Falta de Alvará de Funcionamento ou Interdição Municipal',
        complexidade: NivelComplexidade.alta,
        custoPrestadorPadrao: 840.0,
        margemPlataformaPctPadrao: 120.0,
        taxaFixaPadrao: 160.0,
        documentosRecomendados: [
          'Auto de interdição / multa municipal',
          'Matrícula ou contrato do imóvel',
        ],
      ),
      MoldeProblema(
        id: 'pj_est_avcb_vigilancia',
        tipoPessoa: 'PJ',
        frenteId: 'pj_operacional_estrutural',
        frenteTitulo: '7. Operacional, Suprimentos & Estrutural (PJ)',
        categoria16Id: 'estrutural',
        titulo:
            'AVCB Bombeiros Vencido ou Autuação Vigilância Sanitária/Ambiental',
        complexidade: NivelComplexidade.moderada,
        custoPrestadorPadrao: 760.0,
        margemPlataformaPctPadrao: 120.0,
        taxaFixaPadrao: 150.0,
        documentosRecomendados: ['Último AVCB/CLCB ou auto sanitário'],
      ),
      MoldeProblema(
        id: 'pj_est_imovel',
        tipoPessoa: 'PJ',
        frenteId: 'pj_operacional_estrutural',
        frenteTitulo: '7. Operacional, Suprimentos & Estrutural (PJ)',
        categoria16Id: 'estrutural',
        titulo:
            'Regularização Estrutural, Ambiental ou Locatícia de Imóvel Comercial',
        complexidade: NivelComplexidade.moderada,
        custoPrestadorPadrao: 720.0,
        margemPlataformaPctPadrao: 120.0,
        taxaFixaPadrao: 140.0,
        documentosRecomendados: ['Contrato de locação e vistoria técnica'],
      ),
    ],
  ),
  FrenteCatalogo(
    id: 'pj_recuperacao_encerramento',
    tipoPessoa: 'PJ',
    titulo: '8. Recuperação Judicial, Encerramento & Casos Críticos (PJ)',
    descricao:
        'Recuperação judicial/extrajudicial (Lei 11.101/05), defesa falimentar e baixa ordenada de CNPJ.',
    itens: [
      MoldeProblema(
        id: 'pj_rec_judicial',
        tipoPessoa: 'PJ',
        frenteId: 'pj_recuperacao_encerramento',
        frenteTitulo:
            '8. Recuperação Judicial, Encerramento & Casos Críticos (PJ)',
        categoria16Id: 'recuperacao_atividades',
        titulo: 'Recuperação Judicial, Plano e Stay Period (Lei 11.101/05)',
        complexidade: NivelComplexidade.critica,
        custoPrestadorPadrao: 1950.0,
        margemPlataformaPctPadrao: 128.0,
        taxaFixaPadrao: 320.0,
        documentosRecomendados: [
          'Demonstrações contábeis 3 anos',
          'Relação nominal de credores',
        ],
      ),
      MoldeProblema(
        id: 'pj_rec_extrajudicial',
        tipoPessoa: 'PJ',
        frenteId: 'pj_recuperacao_encerramento',
        frenteTitulo:
            '8. Recuperação Judicial, Encerramento & Casos Críticos (PJ)',
        categoria16Id: 'recuperacao_atividades',
        titulo: 'Recuperação Extrajudicial e Acordo Coletivo com Credores',
        complexidade: NivelComplexidade.muitoAlta,
        custoPrestadorPadrao: 1550.0,
        margemPlataformaPctPadrao: 125.0,
        taxaFixaPadrao: 260.0,
        documentosRecomendados: [
          'Lista de credores por classe',
          'Fluxo de pagamento projetado',
        ],
      ),
      MoldeProblema(
        id: 'pj_rec_falencia_defesa',
        tipoPessoa: 'PJ',
        frenteId: 'pj_recuperacao_encerramento',
        frenteTitulo:
            '8. Recuperação Judicial, Encerramento & Casos Críticos (PJ)',
        categoria16Id: 'recuperacao_atividades',
        titulo: 'Defesa Urgente contra Pedido de Falência Requerido por Credor',
        complexidade: NivelComplexidade.critica,
        custoPrestadorPadrao: 1750.0,
        margemPlataformaPctPadrao: 128.0,
        taxaFixaPadrao: 290.0,
        documentosRecomendados: [
          'Mandado de citação do pedido de falência',
          'Título que embasa o pedido',
        ],
      ),
      MoldeProblema(
        id: 'pj_enc_baixa_cnpj',
        tipoPessoa: 'PJ',
        frenteId: 'pj_recuperacao_encerramento',
        frenteTitulo:
            '8. Recuperação Judicial, Encerramento & Casos Críticos (PJ)',
        categoria16Id: 'encerramento_empresarial',
        titulo: 'Baixa Ordenada / Encerramento Regular de CNPJ e Distrato Social',
        complexidade: NivelComplexidade.moderada,
        custoPrestadorPadrao: 740.0,
        margemPlataformaPctPadrao: 120.0,
        taxaFixaPadrao: 140.0,
        documentosRecomendados: [
          'Contrato Social',
          'Certificado digital / acesso e-CAC',
        ],
      ),
      MoldeProblema(
        id: 'pj_enc_liquidacao',
        tipoPessoa: 'PJ',
        frenteId: 'pj_recuperacao_encerramento',
        frenteTitulo:
            '8. Recuperação Judicial, Encerramento & Casos Críticos (PJ)',
        categoria16Id: 'encerramento_empresarial',
        titulo:
            'Liquidação Extrajudicial de Ativos e Proteção Patrimonial no Fechamento',
        complexidade: NivelComplexidade.alta,
        custoPrestadorPadrao: 1080.0,
        margemPlataformaPctPadrao: 122.0,
        taxaFixaPadrao: 190.0,
        documentosRecomendados: [
          'Inventário de bens e dívidas',
          'Extrato de passivos dos sócios',
        ],
      ),
    ],
  ),
];

const List<FrenteCatalogo> kCatalogoFrentesPF = [
  FrenteCatalogo(
    id: 'pf_financeiro_credito',
    tipoPessoa: 'PF',
    titulo: '1. Dívidas Bancárias, Superendividamento & Crédito (PF)',
    descricao:
        'Reorganização de dívidas pessoais (Lei 14.181/21), revisão de juros, veículos e análise de crédito PF.',
    itens: [
      MoldeProblema(
        id: 'pf_fin_superendividamento',
        tipoPessoa: 'PF',
        frenteId: 'pf_financeiro_credito',
        frenteTitulo: '1. Dívidas Bancárias, Superendividamento & Crédito (PF)',
        categoria16Id: 'financeiro',
        titulo: 'Superendividamento Pessoal e Renegociação Global (Lei 14.181/21)',
        complexidade: NivelComplexidade.moderada,
        custoPrestadorPadrao: 460.0,
        margemPlataformaPctPadrao: 120.0,
        taxaFixaPadrao: 95.0,
        documentosRecomendados: [
          'Extrato de empréstimos/cartões',
          'Comprovante de renda mensal',
        ],
      ),
      MoldeProblema(
        id: 'pf_fin_cartao_consignado',
        tipoPessoa: 'PF',
        frenteId: 'pf_financeiro_credito',
        frenteTitulo: '1. Dívidas Bancárias, Superendividamento & Crédito (PF)',
        categoria16Id: 'financeiro',
        titulo:
            'Juros Abusivos em Cartão, Cheque Especial ou Empréstimo Consignado',
        complexidade: NivelComplexidade.moderada,
        custoPrestadorPadrao: 440.0,
        margemPlataformaPctPadrao: 120.0,
        taxaFixaPadrao: 90.0,
        documentosRecomendados: ['Faturas recentes / contrato bancário'],
      ),
      MoldeProblema(
        id: 'pf_fin_busca_apreensao',
        tipoPessoa: 'PF',
        frenteId: 'pf_financeiro_credito',
        frenteTitulo: '1. Dívidas Bancárias, Superendividamento & Crédito (PF)',
        categoria16Id: 'juridico',
        titulo:
            'Risco de Busca e Apreensão de Veículo / Financiamento em Atraso',
        complexidade: NivelComplexidade.alta,
        custoPrestadorPadrao: 690.0,
        margemPlataformaPctPadrao: 122.0,
        taxaFixaPadrao: 140.0,
        documentosRecomendados: [
          'Contrato de alienação fiduciária',
          'Notificação extrajudicial / citação',
        ],
      ),
      MoldeProblema(
        id: 'pf_cred_pessoal_emprestimo',
        tipoPessoa: 'PF',
        frenteId: 'pf_financeiro_credito',
        frenteTitulo: '1. Dívidas Bancárias, Superendividamento & Crédito (PF)',
        categoria16Id: 'credito_financiamento',
        titulo: 'Encaminhamento p/ Análise de Crédito Pessoal / Consignado (PF)',
        complexidade: NivelComplexidade.moderada,
        isCredito: true,
        custoPrestadorPadrao: 380.0,
        margemPlataformaPctPadrao: 122.0,
        taxaFixaPadrao: 95.0,
        documentosRecomendados: [
          'Documento com foto e CPF',
          'Comprovante de renda e residência',
        ],
      ),
      MoldeProblema(
        id: 'pf_cred_garantia_imovel_veic',
        tipoPessoa: 'PF',
        frenteId: 'pf_financeiro_credito',
        frenteTitulo: '1. Dívidas Bancárias, Superendividamento & Crédito (PF)',
        categoria16Id: 'credito_financiamento',
        titulo:
            'Encaminhamento p/ Crédito com Garantia de Imóvel ou Veículo (PF)',
        complexidade: NivelComplexidade.alta,
        isCredito: true,
        custoPrestadorPadrao: 620.0,
        margemPlataformaPctPadrao: 124.0,
        taxaFixaPadrao: 140.0,
        documentosRecomendados: [
          'Matrícula do imóvel ou CRLV do veículo',
          'Comprovante de renda',
        ],
      ),
    ],
  ),
  FrenteCatalogo(
    id: 'pf_juridico_nome',
    tipoPessoa: 'PF',
    titulo: '2. Negativação, Protestos & Defesa Pessoal (PF)',
    descricao:
        'Restrições em birôs, bloqueio em conta (SISBAJUD), fraudes bancárias e questões imobiliárias.',
    itens: [
      MoldeProblema(
        id: 'pf_jur_limpa_nome',
        tipoPessoa: 'PF',
        frenteId: 'pf_juridico_nome',
        frenteTitulo: '2. Negativação, Protestos & Defesa Pessoal (PF)',
        categoria16Id: 'juridico',
        titulo: 'Protestos em Cartório e Negativação Indevida (Serasa / SPC)',
        complexidade: NivelComplexidade.baixa,
        custoPrestadorPadrao: 390.0,
        margemPlataformaPctPadrao: 120.0,
        taxaFixaPadrao: 85.0,
        documentosRecomendados: [
          'Consulta Serasa/SPC atualizada',
          'Print/protocolo de contestação',
        ],
      ),
      MoldeProblema(
        id: 'pf_jur_bloqueio_sisbajud',
        tipoPessoa: 'PF',
        frenteId: 'pf_juridico_nome',
        frenteTitulo: '2. Negativação, Protestos & Defesa Pessoal (PF)',
        categoria16Id: 'juridico',
        titulo:
            'Penhora / Bloqueio Judicial de Conta ou Salário (SISBAJUD PF)',
        complexidade: NivelComplexidade.alta,
        custoPrestadorPadrao: 680.0,
        margemPlataformaPctPadrao: 122.0,
        taxaFixaPadrao: 135.0,
        documentosRecomendados: [
          'Comprovante do bloqueio bancário',
          'Comprovante de conta-salário/pensão',
        ],
      ),
      MoldeProblema(
        id: 'pf_jur_fraude_golpe',
        tipoPessoa: 'PF',
        frenteId: 'pf_juridico_nome',
        frenteTitulo: '2. Negativação, Protestos & Defesa Pessoal (PF)',
        categoria16Id: 'juridico',
        titulo:
            'Fraude Bancária, Golpe Digital / Pix ou Empréstimo Não Reconhecido',
        complexidade: NivelComplexidade.alta,
        custoPrestadorPadrao: 620.0,
        margemPlataformaPctPadrao: 122.0,
        taxaFixaPadrao: 125.0,
        documentosRecomendados: [
          'Boletim de Ocorrência',
          'Protocolo MED / reclamação BACEN',
        ],
      ),
      MoldeProblema(
        id: 'pf_jur_imovel_locacao',
        tipoPessoa: 'PF',
        frenteId: 'pf_juridico_nome',
        frenteTitulo: '2. Negativação, Protestos & Defesa Pessoal (PF)',
        categoria16Id: 'juridico',
        titulo:
            'Despejo Residencial, Leilão de Imóvel ou Revisão de Contrato',
        complexidade: NivelComplexidade.alta,
        custoPrestadorPadrao: 720.0,
        margemPlataformaPctPadrao: 122.0,
        taxaFixaPadrao: 140.0,
        documentosRecomendados: ['Contrato / notificação de leilão ou despejo'],
      ),
    ],
  ),
  FrenteCatalogo(
    id: 'pf_fiscal_documental',
    tipoPessoa: 'PF',
    titulo: '3. IRPF, CPF & Documentação Cartorária (PF)',
    descricao:
        'Malha fina do Imposto de Renda, CPF irregular, certidões e atos em cartório para Pessoa Física.',
    itens: [
      MoldeProblema(
        id: 'pf_trib_malha_irpf',
        tipoPessoa: 'PF',
        frenteId: 'pf_fiscal_documental',
        frenteTitulo: '3. IRPF, CPF & Documentação Cartorária (PF)',
        categoria16Id: 'tributario',
        titulo: 'Malha Fina IRPF, Dívida Ativa Federal (CPF) ou Carnê-Leão',
        complexidade: NivelComplexidade.moderada,
        custoPrestadorPadrao: 450.0,
        margemPlataformaPctPadrao: 120.0,
        taxaFixaPadrao: 95.0,
        documentosRecomendados: [
          'Recibo da declaração IRPF',
          'Extrato e-CAC da Pessoa Física',
        ],
      ),
      MoldeProblema(
        id: 'pf_cad_cpf_irregular',
        tipoPessoa: 'PF',
        frenteId: 'pf_fiscal_documental',
        frenteTitulo: '3. IRPF, CPF & Documentação Cartorária (PF)',
        categoria16Id: 'cadastral',
        titulo:
            'CPF Pendente de Regularização, Suspenso ou Divergência Cadastral',
        complexidade: NivelComplexidade.baixa,
        custoPrestadorPadrao: 340.0,
        margemPlataformaPctPadrao: 120.0,
        taxaFixaPadrao: 80.0,
        documentosRecomendados: [
          'Comprovante de Situação Cadastral no CPF',
          'RG/CNH e título de eleitor',
        ],
      ),
      MoldeProblema(
        id: 'pf_doc_certidoes_cartorio',
        tipoPessoa: 'PF',
        frenteId: 'pf_fiscal_documental',
        frenteTitulo: '3. IRPF, CPF & Documentação Cartorária (PF)',
        categoria16Id: 'documental',
        titulo:
            'Certidões Pessoais, Procurações, Inventário ou Escritura em Cartório',
        complexidade: NivelComplexidade.moderada,
        custoPrestadorPadrao: 520.0,
        margemPlataformaPctPadrao: 120.0,
        taxaFixaPadrao: 110.0,
        documentosRecomendados: [
          'Documentos pessoais e certidões anteriores',
        ],
      ),
    ],
  ),
  FrenteCatalogo(
    id: 'pf_trabalhista_prev',
    tipoPessoa: 'PF',
    titulo: '4. Direitos Trabalhistas & Previdenciário INSS (PF)',
    descricao:
        'Cálculo rescisório, FGTS, benefícios do INSS, aposentadoria e revisão previdenciária.',
    itens: [
      MoldeProblema(
        id: 'pf_trab_direitos_rescisao',
        tipoPessoa: 'PF',
        frenteId: 'pf_trabalhista_prev',
        frenteTitulo: '4. Direitos Trabalhistas & Previdenciário INSS (PF)',
        categoria16Id: 'trabalhista',
        titulo:
            'Rescisão Contratual, Verbas Trabalhistas ou FGTS não Depositado',
        complexidade: NivelComplexidade.moderada,
        custoPrestadorPadrao: 480.0,
        margemPlataformaPctPadrao: 120.0,
        taxaFixaPadrao: 95.0,
        documentosRecomendados: [
          'CTPS / TRCT',
          'Extrato analítico do FGTS',
        ],
      ),
      MoldeProblema(
        id: 'pf_prev_inss_beneficio',
        tipoPessoa: 'PF',
        frenteId: 'pf_trabalhista_prev',
        frenteTitulo: '4. Direitos Trabalhistas & Previdenciário INSS (PF)',
        categoria16Id: 'documental',
        titulo:
            'Regularização Previdenciária (INSS), Benefício Negado ou Revisão',
        complexidade: NivelComplexidade.moderada,
        custoPrestadorPadrao: 510.0,
        margemPlataformaPctPadrao: 120.0,
        taxaFixaPadrao: 105.0,
        documentosRecomendados: [
          'CNIS completo (Meu INSS)',
          'Carta de indeferimento / concessão',
        ],
      ),
    ],
  ),
];

const MoldeProblema kOutrosFallbackPJ = MoldeProblema(
  id: 'pj_outros_especifico',
  tipoPessoa: 'PJ',
  frenteId: 'pj_outros',
  frenteTitulo: 'Outros / Caso Específico (PJ)',
  categoria16Id: 'outros',
  titulo: 'Outros / Caso Específico Empresarial (PJ)',
  complexidade: NivelComplexidade.moderada,
  custoPrestadorPadrao: 650.0,
  margemPlataformaPctPadrao: 120.0,
  taxaFixaPadrao: 130.0,
  documentosRecomendados: [
    'Relato sucinto dos fatos e documentos comprobatórios',
  ],
);

const MoldeProblema kOutrosFallbackPF = MoldeProblema(
  id: 'pf_outros_especifico',
  tipoPessoa: 'PF',
  frenteId: 'pf_outros',
  frenteTitulo: 'Outros / Caso Específico (PF)',
  categoria16Id: 'outros',
  titulo: 'Outros / Caso Específico Pessoa Física (PF)',
  complexidade: NivelComplexidade.moderada,
  custoPrestadorPadrao: 420.0,
  margemPlataformaPctPadrao: 120.0,
  taxaFixaPadrao: 90.0,
  documentosRecomendados: [
    'Documento de identificação e resumo da demanda',
  ],
);

List<FrenteCatalogo> obterFrentesPorPerfil(String tipoPessoa) {
  final tp = tipoPessoa.trim().toUpperCase() == 'PF' ? 'PF' : 'PJ';
  if (tp == 'PF') {
    return [
      ...kCatalogoFrentesPF,
      const FrenteCatalogo(
        id: 'pf_outros',
        tipoPessoa: 'PF',
        titulo: 'Outros / Caso Específico (PF)',
        descricao:
            'Demandas atípicas ou solicitações não listadas acima para Pessoa Física.',
        itens: [kOutrosFallbackPF],
      ),
    ];
  }
  return [
    ...kCatalogoFrentesPJ,
    const FrenteCatalogo(
      id: 'pj_outros',
      tipoPessoa: 'PJ',
      titulo: 'Outros / Caso Específico (PJ)',
      descricao:
          'Demandas corporativas atípicas, mediações sob medida ou solicitações não listadas acima.',
      itens: [kOutrosFallbackPJ],
    ),
  ];
}

Map<String, MoldeProblema> obterMoldesIndexados() {
  final map = <String, MoldeProblema>{};
  for (final f in [...kCatalogoFrentesPJ, ...kCatalogoFrentesPF]) {
    for (final item in f.itens) {
      map[item.id] = item;
    }
  }
  map[kOutrosFallbackPJ.id] = kOutrosFallbackPJ;
  map[kOutrosFallbackPF.id] = kOutrosFallbackPF;
  return map;
}

List<MoldeProblema> obterMoldesLegado16() {
  return kCategoriasProblemas.map((cat) {
    final comp = cat.complexidadeBase;
    final double custo;
    final double margem;
    final double taxa;
    switch (comp) {
      case NivelComplexidade.baixa:
        custo = 480.0;
        margem = 120.0;
        taxa = 110.0;
        break;
      case NivelComplexidade.alta:
        custo = 960.0;
        margem = 130.0;
        taxa = 180.0;
        break;
      case NivelComplexidade.muitoAlta:
        custo = 1380.0;
        margem = 135.0;
        taxa = 240.0;
        break;
      case NivelComplexidade.critica:
        custo = 1850.0;
        margem = 145.0;
        taxa = 320.0;
        break;
      case NivelComplexidade.moderada:
        custo = 680.0;
        margem = 125.0;
        taxa = 140.0;
        break;
    }
    return MoldeProblema(
      id: 'leg_cat_${cat.id}',
      tipoPessoa: cat.id == 'pf_consumidor' ? 'PF' : 'PJ',
      frenteId: 'legado_${cat.id}',
      frenteTitulo: 'Catálogo Geral Pré-Existente (16 Categorias)',
      categoria16Id: cat.id,
      titulo: '[Base Legado] ${cat.titulo}',
      complexidade: comp,
      isCredito: cat.id == 'credito_financiamento',
      custoPrestadorPadrao: custo,
      margemPlataformaPctPadrao: margem,
      taxaFixaPadrao: taxa,
      documentosRecomendados: cat.documentosRecomendados,
    );
  }).toList();
}

Map<String, MoldeProblema> obterTodosMoldesIndexados() {
  final map = Map<String, MoldeProblema>.from(obterMoldesIndexados());
  for (final leg in obterMoldesLegado16()) {
    map[leg.id] = leg;
  }
  return map;
}

MoldeProblema? buscarMoldeProblema(String problemaId) {
  if (problemaId.trim().isEmpty) return null;
  return obterTodosMoldesIndexados()[problemaId.trim()];
}

bool problemaEhCredito(
  String problemaId, {
  String categoriaId = '',
  String subcategoria = '',
}) {
  final m = buscarMoldeProblema(problemaId);
  if (m != null) return m.isCredito;
  if (categoriaId.trim().toLowerCase() == 'credito_financiamento') return true;
  final n = normalizarBusca('$problemaId $subcategoria');
  const kws = [
    'credito',
    'emprestimo',
    'financiamento',
    'capital de giro',
    'dip financing',
    'securitizacao',
  ];
  return kws.any((kw) => n.contains(kw));
}

List<MoldeProblema> buscarMoldesCatalogo({
  required String tipoPessoa,
  required String query,
}) {
  final q = normalizarBusca(query);
  final frentes = obterFrentesPorPerfil(tipoPessoa);
  final todos = frentes.expand((f) => f.itens).toList();
  if (q.isEmpty) return todos;
  final tokens = q.split(' ').where((t) => t.isNotEmpty).toList();

  final scored = <({MoldeProblema item, int score})>[];
  for (final item in todos) {
    final titleNorm = normalizarBusca(item.titulo);
    final frenteNorm = normalizarBusca(item.frenteTitulo);
    final docsNorm = normalizarBusca(item.documentosRecomendados.join(' '));
    final catNorm = normalizarBusca(item.categoria16Id);
    final full = '$titleNorm $frenteNorm $docsNorm $catNorm';

    var s = 0;
    if (titleNorm == q) s += 100;
    if (titleNorm.startsWith(q)) s += 50;
    if (titleNorm.contains(q)) s += 30;
    if (full.contains(q)) s += 15;

    var matchedTokens = 0;
    for (final tk in tokens) {
      if (titleNorm.contains(tk)) {
        s += 12;
        matchedTokens++;
      } else if (full.contains(tk)) {
        s += 6;
        matchedTokens++;
      }
    }
    if (tokens.length > 1 && matchedTokens == tokens.length) {
      s += 25;
    }
    if (s > 0) {
      scored.add((item: item, score: s));
    }
  }
  scored.sort((a, b) => b.score.compareTo(a.score));
  return scored.map((e) => e.item).toList();
}

Map<String, RegraPrecificacaoMolde> gerarMoldesPrecificacaoPadrao() {
  final map = <String, RegraPrecificacaoMolde>{};
  for (final e in obterMoldesIndexados().entries) {
    map[e.key] = RegraPrecificacaoMolde.fromMolde(
      e.value,
      origemCatalogo: 'CATALOGO_PJ_PF',
    );
  }
  for (final leg in obterMoldesLegado16()) {
    map[leg.id] = RegraPrecificacaoMolde.fromMolde(
      leg,
      origemCatalogo: 'LEGADO_16',
    );
  }
  return map;
}

