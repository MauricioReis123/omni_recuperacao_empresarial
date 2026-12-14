import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/catalogo_problemas_data.dart';
import '../services/ai_engine_service.dart';
import '../theme/omni_theme.dart';
import '../tools/formularios_service.dart';
import '../tools/i18n.dart';
import '../tools/recuperacao_empresarial_api_service.dart';

class Etapa2AnaliseScreen extends StatefulWidget {
  const Etapa2AnaliseScreen({super.key});

  @override
  State<Etapa2AnaliseScreen> createState() => _Etapa2AnaliseScreenState();
}

class _Etapa2AnaliseScreenState extends State<Etapa2AnaliseScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _spinController;
  bool _analisandoCredito = false;
  Map<String, dynamic>? _creditPrediction;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
    OmniRecAiEngineService.instance.loadPreferences();
  }

  Future<void> _executarPredicaoCredito(
    RecuperacaoEmpresarialApiService api,
  ) async {
    setState(() => _analisandoCredito = true);
    final res = await OmniRecAiEngineService.instance.analisarCreditoPreditivo(
      documento: api.empresa.cnpj,
      tipoPessoa: api.isPessoaFisica ? 'PF' : 'PJ',
      faturamentoOuRenda: api.empresa.faturamentoMensal,
      passivoTotal: api.empresa.endividamentoTotal,
      valorSolicitado: api.precificacao.valorFinal > 0
          ? api.precificacao.valorFinal
          : api.empresa.endividamentoTotal * 0.25,
    );
    if (!mounted) return;
    setState(() {
      _analisandoCredito = false;
      _creditPrediction = res;
    });
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final api = context.watch<RecuperacaoEmpresarialApiService>();
    final diag = api.diagnostico;

    if (api.carregandoAnalise) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 96,
                  height: 96,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: OmniTheme.slateBorder,
                            width: 4,
                          ),
                        ),
                      ),
                      RotationTransition(
                        turns: _spinController,
                        child: Container(
                          width: 96,
                          height: 96,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: SweepGradient(
                              colors: [
                                Colors.transparent,
                                OmniTheme.neonPrimary,
                              ],
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Container(
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: OmniTheme.darkBg,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: OmniTheme.neonPrimary.withOpacity(0.1),
                        ),
                        child: const Icon(
                          Icons.memory_rounded,
                          size: 30,
                          color: OmniTheme.neonPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'ANALISANDO O CASO...',
                  textAlign: TextAlign.center,
                  style: OmniTheme.heading(
                    fontSize: 20,
                    color: Colors.white,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Processando inteligência e roteiro de reestruturação...',
                  textAlign: TextAlign.center,
                  style: OmniTheme.mono(
                    fontSize: 12,
                    color: OmniTheme.neonPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'O motor de inteligência corporativa OMNI está cruzando as informações declaradas, a urgência informada e as exigências regulatórias.',
                  textAlign: TextAlign.center,
                  style: OmniTheme.body(
                    fontSize: 12,
                    color: OmniTheme.textMuted,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (diag == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.report_problem_outlined,
                size: 46,
                color: OmniTheme.amber,
              ),
              const SizedBox(height: 12),
              Text(
                'Falha na Análise',
                style: OmniTheme.heading(fontSize: 16, color: Colors.white),
              ),
              const SizedBox(height: 6),
              Text(
                'Não foi possível concluir o diagnóstico automatizado. Toque para tentar novamente.',
                textAlign: TextAlign.center,
                style: OmniTheme.body(fontSize: 12, color: OmniTheme.textMuted),
              ),
              const SizedBox(height: 18),
              FormulariosService.botaoNeonPrimario(
                texto: 'Reprocessar Diagnóstico',
                onPressed: api.executarAnalise,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1020),
                child: FormulariosService.sectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Cabeçalho do Diagnóstico
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isNarrow = constraints.maxWidth < 620;
                          final titleBlock = Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.verified_user_outlined,
                                    size: 20,
                                    color: OmniTheme.neonPrimary,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Diagnóstico Preliminar de Crise & Reestruturação',
                                      style: OmniTheme.heading(
                                        fontSize: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                () {
                                  final prof = OmniI18nService.profileFor(
                                    api.empresa.paisCodigo,
                                  );
                                  final docRotulo = prof.code == 'BR'
                                      ? (api.isPessoaFisica ? 'CPF' : 'CNPJ')
                                      : prof.taxIdLabel;
                                  final perfil = api.isPessoaFisica ? 'PF' : 'PJ';
                                  return '${api.empresa.razaoSocial} ($perfil · $docRotulo: ${api.empresa.cnpj}) · Demanda: ${api.subcategoriaSelecionada}';
                                }(),
                                style: OmniTheme.body(
                                  fontSize: 11.5,
                                  color: OmniTheme.textMuted,
                                ),
                              ),
                            ],
                          );

                          final badges = Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (diag.geradoPorIA)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: OmniTheme.neonPrimary
                                        .withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: OmniTheme.neonPrimary
                                          .withOpacity(0.35),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.auto_awesome_rounded,
                                        size: 13,
                                        color: OmniTheme.neonPrimary,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        'IA Gemini 3.8',
                                        style: OmniTheme.mono(
                                          fontSize: 11,
                                          color: OmniTheme.neonPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: diag.complexidade.bgColor,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: diag.complexidade.textColor
                                        .withOpacity(0.5),
                                  ),
                                ),
                                child: Text(
                                  'COMPLEXIDADE: ${diag.complexidade.codigo}',
                                  style: OmniTheme.mono(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: diag.complexidade.textColor,
                                  ),
                                ),
                              ),
                            ],
                          );

                          if (isNarrow) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                titleBlock,
                                const SizedBox(height: 12),
                                badges,
                              ],
                            );
                          }
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: titleBlock),
                              const SizedBox(width: 12),
                              badges,
                            ],
                          );
                        },
                      ),

                      const SizedBox(height: 14),
                      const Divider(height: 1, color: OmniTheme.slateBorder),
                      const SizedBox(height: 16),

                      // Predição de Crédito & Chave de Bureaus Externos
                      AnimatedBuilder(
                        animation: OmniRecAiEngineService.instance,
                        builder: (context, _) {
                          final extCred = OmniRecAiEngineService
                              .instance.useExternalCreditApis;
                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: OmniTheme.inputBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: OmniTheme.neonPrimary.withOpacity(0.35),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.query_stats_rounded,
                                      size: 18,
                                      color: OmniTheme.neonPrimary,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'PREDIÇÃO DE CRÉDITO & SCORE CADASTRAL',
                                        style: OmniTheme.heading(
                                          fontSize: 12,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    ElevatedButton.icon(
                                      onPressed: _analisandoCredito
                                          ? null
                                          : () => _executarPredicaoCredito(api),
                                      icon: Icon(
                                        _analisandoCredito
                                            ? Icons.hourglass_top
                                            : Icons.analytics_outlined,
                                        size: 14,
                                      ),
                                      label: Text(
                                        _analisandoCredito
                                            ? 'Analisando...'
                                            : 'Calcular Score',
                                        style: const TextStyle(fontSize: 11.5),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                SwitchListTile(
                                  value: extCred,
                                  onChanged: (v) async {
                                    await OmniRecAiEngineService.instance
                                        .setUseExternalCreditApis(v);
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          v
                                              ? 'Consultas a bureaus externos ativadas.'
                                              : 'Consultas externas desativadas; usando apenas modelo preditivo interno.',
                                        ),
                                      ),
                                    );
                                  },
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  activeColor: OmniTheme.neonPrimary,
                                  title: Text(
                                    'Usar APIs externas de Crédito (Serasa / Boa Vista / SPC / Quod / TransUnion / Assertiva)',
                                    style: OmniTheme.body(
                                      fontSize: 11.5,
                                      color: OmniTheme.textPrimary,
                                    ),
                                  ),
                                  subtitle: Text(
                                    extCred
                                        ? 'Ativo: calibra o score com bureaus externos configurados pelo servidor.'
                                        : 'Desativado: cálculo 100% pelo modelo preditivo interno sem chamadas externas.',
                                    style: OmniTheme.body(
                                      fontSize: 10.5,
                                      color: OmniTheme.textMuted,
                                    ),
                                  ),
                                ),
                                if (_creditPrediction != null &&
                                    _creditPrediction!['sucesso'] == true) ...[
                                  const Divider(color: OmniTheme.slateBorder),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 8,
                                    children: [
                                      Chip(
                                        label: Text(
                                          'Score: ${_creditPrediction!['score_preditivo'] ?? '--'}',
                                        ),
                                      ),
                                      Chip(
                                        label: Text(
                                          'Risco: ${_creditPrediction!['classificacao_risco'] ?? '--'}',
                                        ),
                                      ),
                                      Chip(
                                        label: Text(
                                          'Inadimplência est.: ${_creditPrediction!['probabilidade_inadimplencia_pct'] ?? '--'}%',
                                        ),
                                      ),
                                    ],
                                  ),
                                  if ((_creditPrediction!['aviso'] ?? '')
                                      .toString()
                                      .isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Text(
                                        _creditPrediction!['aviso'].toString(),
                                        style: OmniTheme.body(
                                          fontSize: 11,
                                          color: OmniTheme.textSecondary,
                                        ),
                                      ),
                                    ),
                                ],
                              ],
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 16),

                      // Resumo Executivo
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: OmniTheme.inputBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: OmniTheme.slateBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              api.isPessoaFisica
                                  ? 'RESUMO DO CENÁRIO (PESSOA FÍSICA - PF):'
                                  : 'RESUMO DO CENÁRIO EMPRESARIAL (PJ):',
                              style: OmniTheme.heading(
                                fontSize: 11,
                                color: OmniTheme.textMuted,
                                letterSpacing: 0.7,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              diag.resumoExecutivo,
                              style: OmniTheme.body(
                                fontSize: 12.5,
                                color: OmniTheme.textPrimary,
                                height: 1.55,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (api.isDemandaCredito) ...[
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: OmniTheme.amberBg.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: OmniTheme.amber.withOpacity(0.75),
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
                      const SizedBox(height: 14),

                      // Pontos Críticos vs Caminhos Viáveis
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final cols = constraints.maxWidth >= 640 ? 2 : 1;
                          const gap = 14.0;
                          final w = (constraints.maxWidth - gap * (cols - 1)) /
                              cols;

                          return Wrap(
                            spacing: gap,
                            runSpacing: gap,
                            children: [
                              SizedBox(
                                width: w,
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: OmniTheme.inputBg
                                        .withOpacity(0.65),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: OmniTheme.roseBorder
                                          .withOpacity(0.7),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.gpp_bad_outlined,
                                            size: 16,
                                            color: OmniTheme.rose,
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              'PONTOS CRÍTICOS & RISCOS IMEDIATOS',
                                              style: OmniTheme.heading(
                                                fontSize: 11.5,
                                                color: OmniTheme.rose,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      ...diag.pontosCriticos.map(
                                        (p) => Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 7),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '› ',
                                                style: OmniTheme.body(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700,
                                                  color: OmniTheme.rose,
                                                ),
                                              ),
                                              Expanded(
                                                child: Text(
                                                  p,
                                                  style: OmniTheme.body(
                                                    fontSize: 12,
                                                    color:
                                                        OmniTheme.textSecondary,
                                                    height: 1.4,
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
                              ),
                              SizedBox(
                                width: w,
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: OmniTheme.inputBg
                                        .withOpacity(0.65),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: OmniTheme.emeraldBorder
                                          .withOpacity(0.7),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.check_circle_outline_rounded,
                                            size: 16,
                                            color: OmniTheme.emerald,
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              'CAMINHOS & SOLUÇÕES VIÁVEIS',
                                              style: OmniTheme.heading(
                                                fontSize: 11.5,
                                                color: OmniTheme.emerald,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      ...diag.caminhosPossiveis.map(
                                        (c) => Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 7),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '✓ ',
                                                style: OmniTheme.body(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                  color: OmniTheme.emerald,
                                                ),
                                              ),
                                              Expanded(
                                                child: Text(
                                                  c,
                                                  style: OmniTheme.body(
                                                    fontSize: 12,
                                                    color:
                                                        OmniTheme.textSecondary,
                                                    height: 1.4,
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
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 14),

                      // Especialidades e Documentos Pendentes
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final cols = constraints.maxWidth >= 640 ? 2 : 1;
                          const gap = 14.0;
                          final w = (constraints.maxWidth - gap * (cols - 1)) /
                              cols;

                          return Wrap(
                            spacing: gap,
                            runSpacing: gap,
                            children: [
                              SizedBox(
                                width: w,
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: OmniTheme.inputBg,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: OmniTheme.slateBorder,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.how_to_reg_outlined,
                                            size: 16,
                                            color: OmniTheme.neonPrimary,
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              'ESPECIALIDADES NECESSÁRIAS',
                                              style: OmniTheme.heading(
                                                fontSize: 11.5,
                                                color: OmniTheme.textSecondary,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: diag.especialidadesNecessarias
                                            .map(
                                              (esp) => Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 10,
                                                  vertical: 5,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: OmniTheme.slateBorder,
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                  border: Border.all(
                                                    color:
                                                        OmniTheme.inputBorder,
                                                  ),
                                                ),
                                                child: Text(
                                                  esp,
                                                  style: OmniTheme.body(
                                                    fontSize: 11.5,
                                                    fontWeight: FontWeight.w500,
                                                    color: OmniTheme.textPrimary,
                                                  ),
                                                ),
                                              ),
                                            )
                                            .toList(),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'A plataforma OMNI intermediará a distribuição para prestadores credenciados e habilitados nessas áreas.',
                                        style: OmniTheme.body(
                                          fontSize: 11,
                                          color: OmniTheme.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: w,
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: OmniTheme.inputBg,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: OmniTheme.slateBorder,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.file_present_outlined,
                                            size: 16,
                                            color: OmniTheme.amber,
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              'DOCUMENTOS ADICIONAIS RECOMENDADOS',
                                              style: OmniTheme.heading(
                                                fontSize: 11.5,
                                                color: OmniTheme.amber,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      ...diag.documentosPendentes.map(
                                        (doc) => Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 6),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                margin:
                                                    const EdgeInsets.only(top: 5),
                                                width: 6,
                                                height: 6,
                                                decoration: const BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: OmniTheme.amber,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  doc,
                                                  style: OmniTheme.body(
                                                    fontSize: 12,
                                                    color: const Color(
                                                      0xFFFDE68A,
                                                    ),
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
                              ),
                            ],
                          );
                        },
                      ),

                      const SizedBox(height: 16),

                      // Nota de Conformidade Obrigatória
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: OmniTheme.headerBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: OmniTheme.slateBorder),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.help_outline_rounded,
                              size: 17,
                              color: OmniTheme.neonPrimary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: RichText(
                                text: TextSpan(
                                  style: OmniTheme.body(
                                    fontSize: 11,
                                    color: OmniTheme.textMuted,
                                    height: 1.45,
                                  ),
                                  children: const [
                                    TextSpan(
                                      text:
                                          'Nota de Conformidade e Transparência: ',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: OmniTheme.textSecondary,
                                      ),
                                    ),
                                    TextSpan(
                                      text: kAvisoIntermediacaoTecnologica,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),

        // RODAPÉ FIXO DE NAVEGAÇÃO
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            color: OmniTheme.headerBg,
            border: Border(top: BorderSide(color: OmniTheme.slateBorder)),
          ),
          child: SafeArea(
            top: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1020),
                child: Row(
                  children: [
                    TextButton(
                      onPressed: () => api.selecionarEtapa(0),
                      child: Text(
                        '← Voltar',
                        style: OmniTheme.body(
                          fontSize: 12,
                          color: OmniTheme.textMuted,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Flexible(
                      child: FormulariosService.botaoNeonPrimario(
                        texto: 'GERAR PROPOSTA E PROTOCOLO →',
                        onPressed: api.avancarParaProposta,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
