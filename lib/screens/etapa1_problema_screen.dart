import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/catalogo_problemas_data.dart';
import '../models/omni_models.dart';
import '../theme/omni_theme.dart';
import '../tools/formularios_service.dart';
import '../tools/i18n.dart';
import '../tools/recuperacao_empresarial_api_service.dart';
import '../tools/validadores_omni_service.dart';

class Etapa1ProblemaScreen extends StatefulWidget {
  const Etapa1ProblemaScreen({super.key});

  @override
  State<Etapa1ProblemaScreen> createState() => _Etapa1ProblemaScreenState();
}

class _Etapa1ProblemaScreenState extends State<Etapa1ProblemaScreen> {
  String _buscaCategoria = '';
  String _buscaMolde = '';
  final TextEditingController _docNomeController = TextEditingController();
  String _novoDocTipo = 'Balanço Patrimonial';

  @override
  void dispose() {
    _docNomeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final api = context.watch<RecuperacaoEmpresarialApiService>();
    final empresa = api.empresa;
    final categoriaAtual = api.categoriaAtual;
    final perguntasAtuais =
        kPerguntasPorCategoria[api.categoriaSelecionadaId] ?? [];

    final categoriasFiltradas = kCategoriasProblemas.where((c) {
      if (_buscaCategoria.trim().isEmpty) return true;
      final q = _buscaCategoria.toLowerCase();
      return c.titulo.toLowerCase().contains(q) ||
          c.descricao.toLowerCase().contains(q) ||
          c.subcategorias.any((s) => s.toLowerCase().contains(q));
    }).toList();

    final podeAvancar = api.empresaConfirmada &&
        ValidadoresOmniService.validarDocumentoPorTipo(
          empresa.cnpj,
          empresa.tipoPessoa,
          empresa.paisCodigo,
        ) &&
        empresa.razaoSocial.trim().length >= 3;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1020),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. CADASTRO EMPRESARIAL & QUALIFICAÇÃO
                    _buildSecaoEmpresa(api, empresa),
                    const SizedBox(height: 20),

                    // 2. CATÁLOGO DE PROBLEMAS & TRIAGEM INICIAL
                    Opacity(
                      opacity: api.empresaConfirmada ? 1.0 : 0.45,
                      child: IgnorePointer(
                        ignoring: !api.empresaConfirmada,
                        child: _buildSecaoCatalogo(
                          api,
                          categoriaAtual,
                          categoriasFiltradas,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 3. QUESTIONÁRIO DINÂMICO ESPECÍFICO
                    if (perguntasAtuais.isNotEmpty) ...[
                      _buildSecaoQuestionario(
                        api,
                        categoriaAtual,
                        perguntasAtuais,
                      ),
                      const SizedBox(height: 20),
                    ],

                    // 4. DOCUMENTOS & EVIDÊNCIAS DO CASO
                    _buildSecaoDocumentos(api, categoriaAtual),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),

        // RODAPÉ FIXO DE AÇÃO (Garante acesso ao botão em qualquer celular)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            color: OmniTheme.headerBg,
            border: Border(
              top: BorderSide(color: OmniTheme.slateBorder),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1020),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isNarrow = constraints.maxWidth < 600;
                    if (isNarrow) {
                      return FormulariosService.botaoNeonPrimario(
                        texto: api.tr('CADASTRAR CASO E INICIAR ANÁLISE →'),
                        expandido: true,
                        onPressed: podeAvancar ? api.avancarParaAnalise : null,
                      );
                    }
                    return Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Após cadastrar, o motor de IA avaliará a complexidade e gerará a análise preliminar.',
                            style: OmniTheme.body(
                              fontSize: 12,
                              color: OmniTheme.textMuted,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        FormulariosService.botaoNeonPrimario(
                          texto: api.tr('CADASTRAR CASO E INICIAR ANÁLISE →'),
                          onPressed:
                              podeAvancar ? api.avancarParaAnalise : null,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSecaoEmpresa(
    RecuperacaoEmpresarialApiService api,
    Empresa empresa,
  ) {
    final isPF = api.isPessoaFisica;
    return FormulariosService.sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header responsivo da seção
          LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 560;
              final headerTitle = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        isPF
                            ? Icons.person_outline_rounded
                            : Icons.apartment_rounded,
                        size: 20,
                        color: OmniTheme.neonPrimary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          api.tr(
                            isPF
                                ? '1. Identificação & Qualificação (Pessoa Física - PF)'
                                : '1. Identificação & Qualificação (Pessoa Jurídica - PJ)',
                          ),
                          style: OmniTheme.heading(
                            fontSize: 15,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isPF
                        ? 'Informe seus dados pessoais, CPF e situação financeira para triagem e intermediação.'
                        : 'Informe a situação corporativa, faturamento e representação legal para triagem.',
                    style: OmniTheme.body(
                      fontSize: 12,
                      color: OmniTheme.textMuted,
                    ),
                  ),
                ],
              );

              final actions = Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: api.limparFormularioEmpresa,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: OmniTheme.textSecondary,
                      side: const BorderSide(color: OmniTheme.slateBorder),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.cleaning_services_outlined, size: 14),
                    label: Text(
                      'Limpar Formulário',
                      style: OmniTheme.body(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: OmniTheme.textSecondary,
                      ),
                    ),
                  ),
                  if (api.empresaConfirmada)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: OmniTheme.emeraldBg.withOpacity(0.55),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: OmniTheme.emeraldBorder.withOpacity(0.7),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.check_circle_outline_rounded,
                            size: 14,
                            color: OmniTheme.emerald,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Confirmada',
                            style: OmniTheme.body(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: OmniTheme.emerald,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              );

              if (isNarrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    headerTitle,
                    const SizedBox(height: 12),
                    actions,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: headerTitle),
                  const SizedBox(width: 12),
                  actions,
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: OmniTheme.slateBorder),
          const SizedBox(height: 14),

          // Seletor Prioritário: Pessoa Jurídica (PJ) vs Pessoa Física (PF)
          Text(
            'PERFIL DE ATENDIMENTO (SELEÇÃO PRIORITÁRIA)',
            style: OmniTheme.heading(
              fontSize: 11,
              color: OmniTheme.neonPrimary,
              letterSpacing: 0.7,
            ),
          ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, c) {
              final isNarrow = c.maxWidth < 560;
              Widget btnTipo(
                String tipo,
                String titulo,
                String sub,
                IconData icon,
              ) {
                final ativo = empresa.tipoPessoa.toUpperCase() == tipo;
                return InkWell(
                  onTap: () => api.selecionarTipoPessoa(tipo),
                  borderRadius: BorderRadius.circular(10),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: ativo
                          ? OmniTheme.neonPrimary.withOpacity(0.14)
                          : OmniTheme.inputBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: ativo
                            ? OmniTheme.neonPrimary
                            : OmniTheme.slateBorder,
                        width: ativo ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          icon,
                          size: 18,
                          color: ativo
                              ? OmniTheme.neonPrimary
                              : OmniTheme.textMuted,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                titulo,
                                style: OmniTheme.heading(
                                  fontSize: 12.5,
                                  color: ativo
                                      ? OmniTheme.neonPrimary
                                      : Colors.white,
                                ),
                              ),
                              Text(
                                sub,
                                style: OmniTheme.body(
                                  fontSize: 11,
                                  color: OmniTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (ativo)
                          const Icon(
                            Icons.check_circle_rounded,
                            size: 16,
                            color: OmniTheme.neonPrimary,
                          ),
                      ],
                    ),
                  ),
                );
              }

              if (isNarrow) {
                return Column(
                  children: [
                    btnTipo(
                      'PJ',
                      'Pessoa Jurídica (PJ)',
                      'Empresas, MEI, LTDA, S/A · Cadastro via CNPJ',
                      Icons.business_center_outlined,
                    ),
                    const SizedBox(height: 8),
                    btnTipo(
                      'PF',
                      'Pessoa Física (PF)',
                      'Cidadão, autônomo ou consumidor · Cadastro via CPF',
                      Icons.person_outline_rounded,
                    ),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(
                    child: btnTipo(
                      'PJ',
                      'Pessoa Jurídica (PJ)',
                      'Empresas, MEI, LTDA, S/A · Cadastro via CNPJ',
                      Icons.business_center_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: btnTipo(
                      'PF',
                      'Pessoa Física (PF)',
                      'Cidadão, autônomo ou consumidor · Cadastro via CPF',
                      Icons.person_outline_rounded,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),

          // Campos Cadastrais Responsivos
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 760
                  ? 3
                  : (constraints.maxWidth >= 480 ? 2 : 1);
              const gap = 12.0;
              final itemW = (constraints.maxWidth - gap * (cols - 1)) / cols;
              final wideW = cols >= 3
                  ? itemW * 2 + gap
                  : (cols == 2 ? constraints.maxWidth : itemW);

              final paisCode = empresa.paisCodigo.trim().isNotEmpty
                  ? empresa.paisCodigo.trim().toUpperCase()
                  : 'BR';
              final prof = OmniI18nService.profileFor(paisCode);
              final isBr = prof.code == 'BR';

              return Wrap(
                spacing: gap,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: itemW,
                    child: OmniCountryFlagDropdown(
                      value: paisCode,
                      label: isPF
                          ? 'País de Residência / Domicílio *'
                          : 'País de Constituição / Sede *',
                      onChanged: (v) {
                        empresa.paisCodigo = v;
                        api.atualizarEmpresa(empresa);
                      },
                    ),
                  ),
                  SizedBox(
                    width: itemW,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FormulariosService.campoTexto(
                          label: isPF
                              ? (isBr ? 'CPF *' : '${prof.taxIdLabel} *')
                              : (isBr ? 'CNPJ *' : '${prof.taxIdLabel} *'),
                          placeholder: isPF
                              ? (isBr ? '000.000.000-00' : prof.taxIdHint)
                              : (isBr ? '00.000.000/0000-00' : prof.taxIdHint),
                          value: empresa.cnpj,
                          mono: true,
                          keyboardType: isBr
                              ? TextInputType.number
                              : TextInputType.text,
                          revision: api.empresaRevision,
                          onChanged: (v) {
                            empresa.cnpj = v;
                            api.atualizarEmpresa(empresa);
                          },
                        ),
                        if (empresa.cnpj.trim().isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Builder(
                            builder: (_) {
                              final valido = ValidadoresOmniService
                                  .validarDocumentoPorTipo(
                                empresa.cnpj,
                                empresa.tipoPessoa,
                                paisCode,
                              );
                              final texto = isBr
                                  ? (valido
                                      ? (isPF
                                          ? '✓ CPF válido (Módulo-11 Receita Federal)'
                                          : '✓ CNPJ válido (Módulo-11 Receita Federal)')
                                      : (isPF
                                          ? '⚠ CPF incompleto (11 dígitos) ou inválido'
                                          : '⚠ CNPJ incompleto (14 dígitos) ou inválido'))
                                  : (valido
                                      ? '✓ ${prof.taxIdLabel} válido (${prof.code})'
                                      : '⚠ Informe ${prof.taxIdLabel} válido (ex: ${prof.taxIdHint})');
                              final cor = valido
                                  ? OmniTheme.emerald
                                  : OmniTheme.amber;
                              return Text(
                                texto,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: OmniTheme.mono(
                                  fontSize: 10,
                                  color: cor,
                                ),
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(
                    width: cols >= 3 ? itemW : wideW,
                    child: FormulariosService.campoTexto(
                      label: isPF ? 'Nome Completo *' : 'Razão Social *',
                      placeholder: isPF
                          ? 'Nome completo conforme documento'
                          : 'Nome empresarial formal',
                      value: empresa.razaoSocial,
                      revision: api.empresaRevision,
                      onChanged: (v) {
                        empresa.razaoSocial = v;
                        api.atualizarEmpresa(empresa);
                      },
                    ),
                  ),
                  if (!isPF) ...[
                    SizedBox(
                      width: itemW,
                      child: FormulariosService.campoTexto(
                        label: 'Nome Fantasia',
                        placeholder: 'Marca comercial',
                        value: empresa.nomeFantasia,
                        revision: api.empresaRevision,
                        onChanged: (v) {
                          empresa.nomeFantasia = v;
                          api.atualizarEmpresa(empresa);
                        },
                      ),
                    ),
                    SizedBox(
                      width: itemW,
                      child: FormulariosService.campoDropdown<String>(
                        label: 'Porte Empresarial',
                        value: const ['MEI', 'ME', 'EPP', 'MEDIO', 'GRANDE']
                                .contains(empresa.porte)
                            ? empresa.porte
                            : 'EPP',
                        items: const [
                          DropdownMenuItem(
                            value: 'MEI',
                            child: Text('MEI (Microempreendedor)'),
                          ),
                          DropdownMenuItem(
                            value: 'ME',
                            child: Text('ME (Microempresa)'),
                          ),
                          DropdownMenuItem(
                            value: 'EPP',
                            child: Text('EPP (Pequeno Porte)'),
                          ),
                          DropdownMenuItem(
                            value: 'MEDIO',
                            child: Text('Médio Porte'),
                          ),
                          DropdownMenuItem(
                            value: 'GRANDE',
                            child: Text('Grande Empresa'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            empresa.porte = v;
                            api.atualizarEmpresa(empresa);
                          }
                        },
                      ),
                    ),
                    SizedBox(
                      width: itemW,
                      child: FormulariosService.campoTexto(
                        label: 'CNAE Principal',
                        placeholder: '00.00-0-00 - Descrição',
                        value: empresa.cnae,
                        revision: api.empresaRevision,
                        onChanged: (v) {
                          empresa.cnae = v;
                          api.atualizarEmpresa(empresa);
                        },
                      ),
                    ),
                    SizedBox(
                      width: itemW,
                      child: FormulariosService.campoTexto(
                        label: 'Faturamento Mensal (${prof.currencySymbol})',
                        value: empresa.faturamentoMensal == 0
                            ? ''
                            : empresa.faturamentoMensal.toStringAsFixed(0),
                        keyboardType: TextInputType.number,
                        mono: true,
                        revision: api.empresaRevision,
                        onChanged: (v) {
                          empresa.faturamentoMensal = double.tryParse(v) ?? 0;
                          api.atualizarEmpresa(empresa);
                        },
                      ),
                    ),
                    SizedBox(
                      width: itemW,
                      child: FormulariosService.campoTexto(
                        label: 'Faturamento Anual (${prof.currencySymbol})',
                        value: empresa.faturamentoAnual == 0
                            ? ''
                            : empresa.faturamentoAnual.toStringAsFixed(0),
                        keyboardType: TextInputType.number,
                        mono: true,
                        revision: api.empresaRevision,
                        onChanged: (v) {
                          empresa.faturamentoAnual = double.tryParse(v) ?? 0;
                          api.atualizarEmpresa(empresa);
                        },
                      ),
                    ),
                  ],
                  SizedBox(
                    width: itemW,
                    child: FormulariosService.campoTexto(
                      label: isPF
                          ? 'Endividamento Pessoal Estimado (${prof.currencySymbol})'
                          : 'Endividamento Estimado (${prof.currencySymbol})',
                      value: empresa.endividamentoTotal == 0
                          ? ''
                          : empresa.endividamentoTotal.toStringAsFixed(0),
                      keyboardType: TextInputType.number,
                      mono: true,
                      highlightAmber: true,
                      revision: api.empresaRevision,
                      onChanged: (v) {
                        empresa.endividamentoTotal = double.tryParse(v) ?? 0;
                        api.atualizarEmpresa(empresa);
                      },
                    ),
                  ),
                  if (!isPF) ...[
                    SizedBox(
                      width: itemW,
                      child: FormulariosService.campoDropdown<String>(
                        label: 'Situação Operacional',
                        value: const [
                          'EM_ATIVIDADE',
                          'PARALISADA',
                          'RECUPERACAO_JUDICIAL',
                          'EM_ENCERRAMENTO',
                        ].contains(empresa.situacaoOperacional)
                            ? empresa.situacaoOperacional
                            : 'EM_ATIVIDADE',
                        items: const [
                          DropdownMenuItem(
                            value: 'EM_ATIVIDADE',
                            child: Text('Em Atividade Normal'),
                          ),
                          DropdownMenuItem(
                            value: 'PARALISADA',
                            child: Text('Operação Paralisada'),
                          ),
                          DropdownMenuItem(
                            value: 'RECUPERACAO_JUDICIAL',
                            child: Text('Em Recuperação Judicial'),
                          ),
                          DropdownMenuItem(
                            value: 'EM_ENCERRAMENTO',
                            child: Text('Processo de Encerramento'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            empresa.situacaoOperacional = v;
                            api.atualizarEmpresa(empresa);
                          }
                        },
                      ),
                    ),
                    SizedBox(
                      width: itemW,
                      child: FormulariosService.campoTexto(
                        label: 'Funcionários Ativos',
                        value: empresa.funcionariosQtd.toString(),
                        keyboardType: TextInputType.number,
                        mono: true,
                        revision: api.empresaRevision,
                        onChanged: (v) {
                          empresa.funcionariosQtd = int.tryParse(v) ?? 0;
                          api.atualizarEmpresa(empresa);
                        },
                      ),
                    ),
                  ],
                  SizedBox(
                    width: itemW,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          flex: 3,
                          child: FormulariosService.campoTexto(
                            label: 'Cidade / ${prof.regionLabel}',
                            placeholder: 'Cidade',
                            value: empresa.cidade,
                            revision: api.empresaRevision,
                            onChanged: (v) {
                              empresa.cidade = v;
                              api.atualizarEmpresa(empresa);
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 1,
                          child: FormulariosService.campoTexto(
                            label: prof.regionLabel,
                            placeholder: prof.regionLabel,
                            maxLength: isBr ? 2 : 16,
                            value: empresa.estado,
                            revision: api.empresaRevision,
                            onChanged: (v) {
                              empresa.estado = v.toUpperCase();
                              api.atualizarEmpresa(empresa);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: wideW,
                    child: FormulariosService.campoTexto(
                      label: isPF
                          ? 'Endereço / Logradouro Residencial'
                          : 'Endereço / Logradouro Corporativo',
                      placeholder: 'Rua, Avenida, Número, Complemento',
                      value: empresa.endereco,
                      revision: api.empresaRevision,
                      onChanged: (v) {
                        empresa.endereco = v;
                        api.atualizarEmpresa(empresa);
                      },
                    ),
                  ),
                  SizedBox(
                    width: itemW,
                    child: FormulariosService.campoTexto(
                      label: prof.postalLabel,
                      placeholder: prof.postalPlaceholder,
                      value: empresa.cep,
                      mono: true,
                      revision: api.empresaRevision,
                      onChanged: (v) {
                        empresa.cep = v;
                        api.atualizarEmpresa(empresa);
                      },
                    ),
                  ),
                ],
              );
            },
          ),

          if (!isPF) ...[
          const SizedBox(height: 18),
          const Divider(height: 1, color: OmniTheme.slateBorder),
          const SizedBox(height: 14),

          // Representante Legal
          Text(
            'REPRESENTANTE LEGAL & ASSINANTE',
            style: OmniTheme.heading(
              fontSize: 11.5,
              color: OmniTheme.neonPrimary,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 700 ? 3 : 1;
              const gap = 12.0;
              final itemW = (constraints.maxWidth - gap * (cols - 1)) / cols;
              return Wrap(
                spacing: gap,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: itemW,
                    child: FormulariosService.campoTexto(
                      label: 'Nome Completo *',
                      value: empresa.representanteNome,
                      revision: api.empresaRevision,
                      onChanged: (v) {
                        empresa.representanteNome = v;
                        api.atualizarEmpresa(empresa);
                      },
                    ),
                  ),
                  SizedBox(
                    width: itemW,
                    child: Builder(
                      builder: (_) {
                        final prof = OmniI18nService.profileFor(
                          empresa.paisCodigo,
                        );
                        final isBr = prof.code == 'BR';
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FormulariosService.campoTexto(
                              label: isBr
                                  ? 'CPF do Representante *'
                                  : 'ID / ${prof.taxIdLabel} do Representante *',
                              placeholder:
                                  isBr ? '000.000.000-00' : prof.taxIdHint,
                              value: empresa.representanteCpf,
                              mono: true,
                              keyboardType: isBr
                                  ? TextInputType.number
                                  : TextInputType.text,
                              revision: api.empresaRevision,
                              onChanged: (v) {
                                empresa.representanteCpf = v;
                                api.atualizarEmpresa(empresa);
                              },
                            ),
                            if (empresa.representanteCpf.trim().isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Builder(
                                builder: (_) {
                                  final dig =
                                      ValidadoresOmniService.apenasDigitos(
                                    empresa.representanteCpf,
                                  );
                                  final ok = ValidadoresOmniService
                                      .validarTaxIdRepresentantePorPais(
                                    empresa.representanteCpf,
                                    prof.code,
                                  );
                                  return Text(
                                    isBr
                                        ? (ok
                                            ? '✓ CPF válido (Módulo-11)'
                                            : (dig.length == 11
                                                ? 'ℹ Dígito ilustrativo / verifique CPF'
                                                : '⚠ Informe 11 dígitos do CPF'))
                                        : (ok
                                            ? '✓ Documento do representante válido (${prof.code})'
                                            : '⚠ Informe ID válido do representante'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: OmniTheme.mono(
                                      fontSize: 10,
                                      color: ok
                                          ? OmniTheme.emerald
                                          : OmniTheme.textMuted,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                  ),
                  SizedBox(
                    width: itemW,
                    child: FormulariosService.campoTexto(
                      label: 'Cargo / Função *',
                      placeholder: 'Ex: Sócio-Administrador',
                      value: empresa.representanteCargo,
                      revision: api.empresaRevision,
                      onChanged: (v) {
                        empresa.representanteCargo = v;
                        api.atualizarEmpresa(empresa);
                      },
                    ),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 18),
          const Divider(height: 1, color: OmniTheme.slateBorder),
          const SizedBox(height: 14),

          // Quadro Societário
          Row(
            children: [
              Expanded(
                child: Text(
                  'QUADRO SOCIETÁRIO (QSA)',
                  style: OmniTheme.heading(
                    fontSize: 11.5,
                    color: OmniTheme.textSecondary,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: api.adicionarSocio,
                icon: const Icon(
                  Icons.add_rounded,
                  size: 16,
                  color: OmniTheme.neonPrimary,
                ),
                label: Text(
                  'Adicionar Sócio',
                  style: OmniTheme.body(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: OmniTheme.neonPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...List.generate(empresa.socios.length, (idx) {
            final socio = empresa.socios[idx];
            return Container(
              key: ValueKey('socio_${api.empresaRevision}_$idx'),
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: OmniTheme.inputBg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: OmniTheme.slateBorder),
              ),
              child: LayoutBuilder(
                builder: (context, c) {
                  final isMobile = c.maxWidth < 520;
                  if (isMobile) {
                    return Column(
                      children: [
                        TextFormField(
                          initialValue: socio.nome,
                          onChanged: (v) => socio.nome = v,
                          style: OmniTheme.body(fontSize: 12),
                          decoration: const InputDecoration(
                            hintText: 'Nome do Sócio',
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: TextFormField(
                                initialValue: socio.cpf,
                                onChanged: (v) => socio.cpf = v,
                                style: OmniTheme.mono(fontSize: 12),
                                decoration: const InputDecoration(
                                  hintText: 'CPF',
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 72,
                              child: TextFormField(
                                initialValue: socio.participacao == 0
                                    ? ''
                                    : socio.participacao.toStringAsFixed(0),
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                onChanged: (v) =>
                                    socio.participacao = double.tryParse(v) ?? 0,
                                style: OmniTheme.mono(fontSize: 12),
                                decoration: const InputDecoration(
                                  hintText: '%',
                                  suffixText: '%',
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => api.removerSocio(idx),
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                                color: OmniTheme.rose,
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  }

                  return Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextFormField(
                          initialValue: socio.nome,
                          onChanged: (v) => socio.nome = v,
                          style: OmniTheme.body(fontSize: 12),
                          decoration: const InputDecoration(
                            hintText: 'Nome do Sócio',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          initialValue: socio.cpf,
                          onChanged: (v) => socio.cpf = v,
                          style: OmniTheme.mono(fontSize: 12),
                          decoration: const InputDecoration(hintText: 'CPF'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 76,
                        child: TextFormField(
                          initialValue: socio.participacao == 0
                              ? ''
                              : socio.participacao.toStringAsFixed(0),
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          onChanged: (v) =>
                              socio.participacao = double.tryParse(v) ?? 0,
                          style: OmniTheme.mono(fontSize: 12),
                          decoration: const InputDecoration(
                            hintText: '%',
                            suffixText: '%',
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        onPressed: () => api.removerSocio(idx),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                          color: OmniTheme.rose,
                        ),
                      ),
                    ],
                  );
                },
              ),
            );
          }),
          ],

          if (empresa.paisCodigo.trim().isNotEmpty &&
              empresa.paisCodigo.trim().toUpperCase() != 'BR') ...[
            const SizedBox(height: 12),
            Builder(
              builder: (_) {
                final prof = OmniI18nService.profileFor(empresa.paisCodigo);
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: OmniTheme.neonPrimary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: OmniTheme.neonPrimary.withOpacity(0.35),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${prof.flag} Regime Jurídico, Notarial & Cambial (${prof.namePt} · ${prof.currencyCode})',
                        style: OmniTheme.heading(
                          fontSize: 12,
                          color: OmniTheme.neonPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Insolvência: ${prof.insolvencyStatute}\nNotariado/Registro: ${prof.notarialAuthorityTitle}\nPrivacidade: ${prof.dataPrivacyStatute}',
                        style: OmniTheme.body(
                          fontSize: 11,
                          color: OmniTheme.textSecondary,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],

          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerRight,
            child: FormulariosService.botaoNeonPrimario(
              texto: api.empresaConfirmada
                  ? (isPF ? 'Atualizar Dados PF' : 'Atualizar Dados da Empresa')
                  : (isPF
                      ? 'CADASTRAR PF & LIBERAR CATÁLOGO'
                      : 'CADASTRAR EMPRESA & LIBERAR CATÁLOGO'),
              onPressed: () async {
                final erro = await api.confirmarCadastroEmpresa();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      erro ??
                          (isPF
                              ? 'Cadastro Pessoa Física (PF) validado e sincronizado com sucesso.'
                              : 'Cadastro empresarial (PJ) validado e sincronizado com sucesso.'),
                    ),
                    backgroundColor:
                        erro != null ? OmniTheme.roseBg : OmniTheme.emeraldBg,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecaoCatalogo(
    RecuperacaoEmpresarialApiService api,
    CategoriaProblema categoriaAtual,
    List<CategoriaProblema> categoriasFiltradas,
  ) {
    return FormulariosService.sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 600;
              final title = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        size: 20,
                        color: OmniTheme.neonPrimary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          api.tr('2. Catálogo de Problemas & Triagem Inicial'),
                          style: OmniTheme.heading(
                            fontSize: 15,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Selecione o eixo central da demanda para abrir o questionário dinâmico.',
                    style: OmniTheme.body(
                      fontSize: 12,
                      color: OmniTheme.textMuted,
                    ),
                  ),
                ],
              );

              final searchBox = SizedBox(
                width: isNarrow ? double.infinity : 250,
                child: TextField(
                  onChanged: (v) => setState(() => _buscaCategoria = v),
                  style: OmniTheme.body(fontSize: 12),
                  decoration: const InputDecoration(
                    hintText: 'Buscar categoria...',
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      size: 18,
                      color: OmniTheme.textMuted,
                    ),
                  ),
                ),
              );

              if (isNarrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [title, const SizedBox(height: 12), searchBox],
                );
              }
              return Row(
                children: [
                  Expanded(child: title),
                  const SizedBox(width: 12),
                  searchBox,
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: OmniTheme.slateBorder),
          const SizedBox(height: 14),

          // Aviso Permanente de Intermediação Tecnológica
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: OmniTheme.neonPrimary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: OmniTheme.neonPrimary.withOpacity(0.35),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.verified_user_outlined,
                  size: 18,
                  color: OmniTheme.neonPrimary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    kAvisoIntermediacaoTecnologica,
                    style: OmniTheme.body(
                      fontSize: 11.5,
                      color: OmniTheme.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Busca Inteligente + Cascata (Frente -> Problema Específico PJ/PF)
          Builder(
            builder: (context) {
              final frentes = obterFrentesPorPerfil(api.empresa.tipoPessoa);
              final frenteAtual = frentes.firstWhere(
                (f) => f.id == api.frenteSelecionadaId,
                orElse: () => frentes.first,
              );
              final moldeAtual = frenteAtual.itens.firstWhere(
                (m) => m.id == api.problemaSelecionadoId,
                orElse: () => frenteAtual.itens.first,
              );
              final resultadosBusca = _buscaMolde.trim().isNotEmpty
                  ? buscarMoldesCatalogo(
                      tipoPessoa: api.empresa.tipoPessoa,
                      query: _buscaMolde,
                    )
                  : const <MoldeProblema>[];

              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: OmniTheme.deepestBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: OmniTheme.neonPrimary.withOpacity(0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SELEÇÃO GUIADA EM CASCATA (${api.empresa.tipoPessoa}) & BUSCA INTELIGENTE',
                      style: OmniTheme.heading(
                        fontSize: 11.5,
                        color: OmniTheme.neonPrimary,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      onChanged: (v) => setState(() => _buscaMolde = v),
                      style: OmniTheme.body(fontSize: 12, color: Colors.white),
                      decoration: InputDecoration(
                        hintText: api.isPessoaFisica
                            ? 'Pesquise seu problema PF (ex: nome sujo, empréstimo, inventário, INSS...)'
                            : 'Pesquise seu problema PJ (ex: dívida ativa, simples, empréstimo, trabalhista...)',
                        prefixIcon: const Icon(
                          Icons.manage_search_rounded,
                          size: 18,
                          color: OmniTheme.neonPrimary,
                        ),
                        suffixIcon: _buscaMolde.isNotEmpty
                            ? IconButton(
                                icon: const Icon(
                                  Icons.clear_rounded,
                                  size: 16,
                                  color: OmniTheme.textMuted,
                                ),
                                onPressed: () =>
                                    setState(() => _buscaMolde = ''),
                              )
                            : null,
                      ),
                    ),
                    if (_buscaMolde.trim().isNotEmpty) ...[
                      const SizedBox(height: 10),
                      if (resultadosBusca.isEmpty)
                        Text(
                          'Nenhum molde específico encontrado para "$_buscaMolde". Utilize "Outros / Caso Específico" na cascata abaixo.',
                          style: OmniTheme.body(
                            fontSize: 11.5,
                            color: OmniTheme.amber,
                          ),
                        )
                      else
                        Container(
                          constraints: const BoxConstraints(maxHeight: 220),
                          decoration: BoxDecoration(
                            color: OmniTheme.inputBg,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: OmniTheme.slateBorder),
                          ),
                          child: ListView.separated(
                            shrinkWrap: true,
                            itemCount: resultadosBusca.length > 8
                                ? 8
                                : resultadosBusca.length,
                            separatorBuilder: (_, __) => const Divider(
                              height: 1,
                              color: OmniTheme.slateBorder,
                            ),
                            itemBuilder: (_, idx) {
                              final item = resultadosBusca[idx];
                              final sel = item.id == api.problemaSelecionadoId;
                              return ListTile(
                                dense: true,
                                selected: sel,
                                onTap: () {
                                  api.selecionarMoldeProblema(item);
                                  setState(() => _buscaMolde = '');
                                },
                                title: Text(
                                  item.titulo,
                                  style: OmniTheme.body(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: sel
                                        ? OmniTheme.neonPrimary
                                        : Colors.white,
                                  ),
                                ),
                                subtitle: Text(
                                  item.frenteTitulo,
                                  style: OmniTheme.body(
                                    fontSize: 10.5,
                                    color: OmniTheme.textMuted,
                                  ),
                                ),
                                trailing: item.isCredito
                                    ? Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: OmniTheme.amberBg,
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          border: Border.all(
                                            color: OmniTheme.amber,
                                          ),
                                        ),
                                        child: Text(
                                          'CRÉDITO',
                                          style: OmniTheme.mono(
                                            fontSize: 9.5,
                                            color: OmniTheme.amber,
                                          ),
                                        ),
                                      )
                                    : Icon(
                                        Icons.arrow_forward_ios_rounded,
                                        size: 13,
                                        color: sel
                                            ? OmniTheme.neonPrimary
                                            : OmniTheme.textMuted,
                                      ),
                              );
                            },
                          ),
                        ),
                    ],
                    const SizedBox(height: 12),
                    LayoutBuilder(
                      builder: (context, c) {
                        final isNarrow = c.maxWidth < 640;
                        final dropFrente = FormulariosService.campoDropdown<String>(
                          label: '1º Nível — Frente de Atuação (${api.empresa.tipoPessoa})',
                          value: frenteAtual.id,
                          items: frentes
                              .map(
                                (f) => DropdownMenuItem(
                                  value: f.id,
                                  child: Text(
                                    f.titulo,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) api.selecionarFrenteCatalogo(v);
                          },
                        );
                        final dropMolde = FormulariosService.campoDropdown<String>(
                          label: '2º Nível — Problema / Molde Específico',
                          value: moldeAtual.id,
                          items: frenteAtual.itens
                              .map(
                                (m) => DropdownMenuItem(
                                  value: m.id,
                                  child: Text(
                                    m.isCredito
                                        ? '${m.titulo} [Análise de Crédito]'
                                        : m.titulo,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              final escolhido = frenteAtual.itens.firstWhere(
                                (m) => m.id == v,
                                orElse: () => frenteAtual.itens.first,
                              );
                              api.selecionarMoldeProblema(escolhido);
                            }
                          },
                        );
                        if (isNarrow) {
                          return Column(
                            children: [
                              dropFrente,
                              const SizedBox(height: 12),
                              dropMolde,
                            ],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(flex: 4, child: dropFrente),
                            const SizedBox(width: 12),
                            Expanded(flex: 6, child: dropMolde),
                          ],
                        );
                      },
                    ),
                    if (api.isDemandaCredito) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: OmniTheme.amberBg.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: OmniTheme.amber.withOpacity(0.7),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.warning_amber_rounded,
                              size: 18,
                              color: OmniTheme.amber,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                kAvisoCreditoNaoGarantia,
                                style: OmniTheme.body(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFFFDE68A),
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 16),

          // Grade responsiva usando Wrap (zero clip / zero overflow)
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 880
                  ? 4
                  : (constraints.maxWidth >= 560 ? 2 : 1);
              const gap = 12.0;
              final cardW = (constraints.maxWidth - gap * (cols - 1)) / cols;

              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: categoriasFiltradas.map((cat) {
                  final selecionado = cat.id == api.categoriaSelecionadaId;
                  return SizedBox(
                    width: cardW,
                    child: InkWell(
                      onTap: () => api.selecionarCategoria(
                        cat.id,
                        cat.subcategorias.first,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: selecionado
                              ? OmniTheme.neonPrimary.withOpacity(0.1)
                              : OmniTheme.inputBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selecionado
                                ? OmniTheme.neonPrimary
                                : OmniTheme.slateBorder,
                            width: selecionado ? 1.5 : 1,
                          ),
                          boxShadow: selecionado
                              ? [
                                  BoxShadow(
                                    color: OmniTheme.neonPrimary
                                        .withOpacity(0.14),
                                    blurRadius: 14,
                                  ),
                                ]
                              : null,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: selecionado
                                        ? OmniTheme.neonPrimary
                                        : OmniTheme.slateBorder,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    cat.icone,
                                    size: 17,
                                    color: selecionado
                                        ? OmniTheme.darkBg
                                        : OmniTheme.textSecondary,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: OmniTheme.deepestBg,
                                    borderRadius: BorderRadius.circular(5),
                                    border: Border.all(
                                      color: OmniTheme.slateBorder,
                                    ),
                                  ),
                                  child: Text(
                                    cat.complexidadeBase.codigo,
                                    style: OmniTheme.mono(
                                      fontSize: 9.5,
                                      color: OmniTheme.textMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              cat.titulo,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: OmniTheme.heading(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: selecionado
                                    ? OmniTheme.neonPrimary
                                    : Colors.white,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              cat.descricao,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: OmniTheme.body(
                                fontSize: 11,
                                color: OmniTheme.textMuted,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),

          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: OmniTheme.inputBg.withOpacity(0.7),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: OmniTheme.slateBorder),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isNarrow = constraints.maxWidth < 620;
                final subField = FormulariosService.campoDropdown<String>(
                  label: 'Especificação do Problema (${categoriaAtual.titulo}):',
                  value: categoriaAtual.subcategorias
                          .contains(api.subcategoriaSelecionada)
                      ? api.subcategoriaSelecionada
                      : categoriaAtual.subcategorias.first,
                  items: categoriaAtual.subcategorias
                      .map(
                        (s) => DropdownMenuItem(
                          value: s,
                          child: Text(
                            s,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      api.selecionarCategoria(categoriaAtual.id, v);
                    }
                  },
                );

                final urgenciaField = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Grau de Urgência Informado:',
                      style: OmniTheme.body(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: OmniTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: ['BAIXA', 'MEDIA', 'ALTA', 'CRITICA'].map((u) {
                        final ativo = api.urgencia == u;
                        Color border = OmniTheme.slateBorder;
                        Color bg = OmniTheme.headerBg;
                        Color fg = OmniTheme.textMuted;

                        if (ativo) {
                          if (u == 'CRITICA') {
                            bg = OmniTheme.roseBg;
                            border = OmniTheme.rose;
                            fg = OmniTheme.rose;
                          } else if (u == 'ALTA') {
                            bg = OmniTheme.amberBg;
                            border = OmniTheme.amber;
                            fg = OmniTheme.amber;
                          } else {
                            bg = OmniTheme.neonPrimary.withOpacity(0.18);
                            border = OmniTheme.neonPrimary;
                            fg = OmniTheme.neonPrimary;
                          }
                        }

                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: u == 'CRITICA' ? 0 : 6,
                            ),
                            child: InkWell(
                              onTap: () => api.atualizarUrgencia(u),
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 9,
                                  horizontal: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: bg,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: border),
                                ),
                                child: Text(
                                  u,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: OmniTheme.mono(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: fg,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                );

                if (isNarrow) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      subField,
                      const SizedBox(height: 14),
                      urgenciaField,
                    ],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: subField),
                    const SizedBox(width: 16),
                    Expanded(child: urgenciaField),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecaoQuestionario(
    RecuperacaoEmpresarialApiService api,
    CategoriaProblema categoriaAtual,
    List<PerguntaDinamica> perguntas,
  ) {
    return FormulariosService.sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.assignment_outlined,
                size: 20,
                color: OmniTheme.neonPrimary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '3. Questionário Específico — ${categoriaAtual.titulo}',
                  style: OmniTheme.heading(fontSize: 15, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: OmniTheme.slateBorder),
          const SizedBox(height: 14),
          ...perguntas.map((perg) {
            final valorAtual = api.respostasQuestionario[perg.id] ?? '';
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: OmniTheme.inputBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: OmniTheme.slateBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      style: OmniTheme.body(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: OmniTheme.textPrimary,
                      ),
                      children: [
                        TextSpan(text: perg.pergunta),
                        if (perg.obrigatoria)
                          const TextSpan(
                            text: ' *',
                            style: TextStyle(color: OmniTheme.neonPrimary),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (perg.tipo == TipoPergunta.texto)
                    TextFormField(
                      key: ValueKey('q_${perg.id}'),
                      initialValue: valorAtual,
                      onChanged: (v) => api.atualizarResposta(perg.id, v),
                      style: OmniTheme.body(fontSize: 12),
                      decoration: const InputDecoration(
                        hintText: 'Sua resposta detalhada...',
                      ),
                    ),
                  if (perg.tipo == TipoPergunta.numero)
                    SizedBox(
                      width: 180,
                      child: TextFormField(
                        key: ValueKey('q_${perg.id}'),
                        initialValue: valorAtual,
                        keyboardType: TextInputType.number,
                        onChanged: (v) => api.atualizarResposta(perg.id, v),
                        style: OmniTheme.mono(fontSize: 12),
                      ),
                    ),
                  if (perg.tipo == TipoPergunta.simNao)
                    Row(
                      children: ['Sim', 'Não'].map((opt) {
                        final ativo = valorAtual == opt;
                        return Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: InkWell(
                            onTap: () => api.atualizarResposta(perg.id, opt),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: ativo
                                    ? OmniTheme.neonPrimary
                                        .withOpacity(0.18)
                                    : OmniTheme.headerBg,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: ativo
                                      ? OmniTheme.neonPrimary
                                      : OmniTheme.slateBorder,
                                ),
                              ),
                              child: Text(
                                opt,
                                style: OmniTheme.body(
                                  fontSize: 12,
                                  fontWeight: ativo
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: ativo
                                      ? OmniTheme.neonPrimary
                                      : OmniTheme.textMuted,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  if (perg.tipo == TipoPergunta.selecao && perg.opcoes != null)
                    LayoutBuilder(
                      builder: (context, c) {
                        final cols = c.maxWidth >= 500 ? 2 : 1;
                        const gap = 8.0;
                        final w = (c.maxWidth - gap * (cols - 1)) / cols;
                        return Wrap(
                          spacing: gap,
                          runSpacing: gap,
                          children: perg.opcoes!.map((opcao) {
                            final ativo = valorAtual == opcao;
                            return SizedBox(
                              width: w,
                              child: InkWell(
                                onTap: () =>
                                    api.atualizarResposta(perg.id, opcao),
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: ativo
                                        ? OmniTheme.neonPrimary
                                            .withOpacity(0.18)
                                        : OmniTheme.headerBg,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: ativo
                                          ? OmniTheme.neonPrimary
                                          : OmniTheme.slateBorder,
                                    ),
                                  ),
                                  child: Text(
                                    opcao,
                                    style: OmniTheme.body(
                                      fontSize: 12,
                                      fontWeight: ativo
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                      color: ativo
                                          ? OmniTheme.neonPrimary
                                          : OmniTheme.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSecaoDocumentos(
    RecuperacaoEmpresarialApiService api,
    CategoriaProblema categoriaAtual,
  ) {
    return FormulariosService.sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.folder_shared_outlined,
                size: 20,
                color: OmniTheme.neonPrimary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '4. Documentos & Evidências do Caso',
                      style:
                          OmniTheme.heading(fontSize: 15, color: Colors.white),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Anexe certidões, balanços, intimações ou contratos relevantes para a triagem.',
                      style: OmniTheme.body(
                        fontSize: 11.5,
                        color: OmniTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: OmniTheme.slateBorder),
          const SizedBox(height: 12),

          // Documentos Recomendados
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: OmniTheme.darkSurface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: OmniTheme.slateBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DOCUMENTOS RECOMENDADOS PARA ${categoriaAtual.titulo.toUpperCase()}:',
                  style: OmniTheme.heading(
                    fontSize: 11,
                    color: OmniTheme.textSecondary,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 6),
                ...((api.problemaAtual != null &&
                            api.problemaAtual!.documentosRecomendados.isNotEmpty)
                        ? api.problemaAtual!.documentosRecomendados
                        : categoriaAtual.documentosRecomendados)
                    .map(
                  (doc) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 5),
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: OmniTheme.neonPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            doc,
                            style: OmniTheme.body(
                              fontSize: 11.5,
                              color: OmniTheme.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Formulário de Anexo
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: OmniTheme.inputBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: OmniTheme.slateBorder),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isNarrow = constraints.maxWidth < 600;
                final nomeInput = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nome do Documento',
                      style: OmniTheme.body(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: OmniTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    TextField(
                      controller: _docNomeController,
                      style: OmniTheme.body(fontSize: 12),
                      decoration: const InputDecoration(
                        hintText: 'Ex: Certidao_Receita_2026.pdf',
                      ),
                    ),
                  ],
                );

                final tipoDrop = FormulariosService.campoDropdown<String>(
                  label: 'Tipo de Documento',
                  value: _novoDocTipo,
                  items: const [
                    DropdownMenuItem(
                      value: 'Balanço Patrimonial',
                      child: Text('Balanço / DRE'),
                    ),
                    DropdownMenuItem(
                      value: 'Certidão Negativa',
                      child: Text('Certidão (CND/CPEN)'),
                    ),
                    DropdownMenuItem(
                      value: 'Execução Fiscal / Intimação',
                      child: Text('Intimação Judicial'),
                    ),
                    DropdownMenuItem(
                      value: 'Extrato Bancário',
                      child: Text('Extrato Bancário'),
                    ),
                    DropdownMenuItem(
                      value: 'Contrato Social',
                      child: Text('Contrato Social'),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _novoDocTipo = v);
                  },
                );

                final btn = Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () async {
                        final res = await FilePicker.platform.pickFiles(
                          withData: true,
                          type: FileType.custom,
                          allowedExtensions: ValidadoresOmniService
                              .extensoesPermitidas.keys
                              .toList(),
                        );
                        if (res == null || res.files.isEmpty) return;
                        final file = res.files.first;
                        final bytes = file.bytes;
                        final kb = bytes != null && bytes.isNotEmpty
                            ? (bytes.length / 1024).ceil()
                            : (file.size > 0 ? (file.size / 1024).ceil() : 1);
                        final digest = bytes != null && bytes.isNotEmpty
                            ? sha256.convert(bytes).toString()
                            : null;
                        final b64 = (bytes != null && bytes.length <= 2 * 1024 * 1024)
                            ? base64Encode(bytes)
                            : null;
                        final nomeExibicao = _docNomeController.text.trim().isNotEmpty
                            ? _docNomeController.text.trim()
                            : file.name;
                        final erro = api.adicionarDocumento(
                          nomeExibicao,
                          _novoDocTipo,
                          tamanhoKb: kb,
                          hashSha256: digest,
                          conteudoBase64: b64,
                        );
                        if (!context.mounted) return;
                        if (erro != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(erro),
                              backgroundColor: OmniTheme.roseBg,
                            ),
                          );
                        } else {
                          _docNomeController.clear();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Arquivo ${file.name} anexado com integridade SHA-256.',
                              ),
                              backgroundColor: OmniTheme.emeraldBg,
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: OmniTheme.neonPrimary,
                        foregroundColor: OmniTheme.darkBg,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: const Icon(Icons.attach_file_rounded, size: 16),
                      label: const Text(
                        'Selecionar Arquivo Real',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                );

                if (isNarrow) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      nomeInput,
                      const SizedBox(height: 10),
                      tipoDrop,
                      const SizedBox(height: 12),
                      btn,
                    ],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(flex: 2, child: nomeInput),
                    const SizedBox(width: 12),
                    Expanded(flex: 1, child: tipoDrop),
                    const SizedBox(width: 12),
                    btn,
                  ],
                );
              },
            ),
          ),

          if (api.documentos.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...api.documentos.map(
              (doc) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: OmniTheme.inputBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: OmniTheme.slateBorder),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.description_outlined,
                      size: 18,
                      color: OmniTheme.neonPrimary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            doc.nome,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: OmniTheme.body(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            '${doc.categoriaDoc} · ${(doc.tamanhoKb / 1024).toStringAsFixed(2)} MB · ${FormulariosService.formatarData(doc.dataUpload)}'
                            '${doc.hashSha256 != null ? ' · SHA256:${doc.hashSha256!.substring(0, 10)}...' : ''}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: OmniTheme.body(
                              fontSize: 11,
                              color: OmniTheme.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => api.removerDocumento(doc.id),
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: OmniTheme.rose,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
