import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../data/catalogo_problemas_data.dart';
import '../data/termos_blindagem_juridica.dart';
import '../services/inteligence_hardwares_service.dart';
import '../services/pdf_service.dart';
import '../theme/omni_theme.dart';
import '../tools/formularios_service.dart';
import '../tools/i18n.dart';
import '../tools/recuperacao_empresarial_api_service.dart';
import '../tools/validadores_omni_service.dart';

class Etapa3PropostaScreen extends StatefulWidget {
  const Etapa3PropostaScreen({super.key});

  @override
  State<Etapa3PropostaScreen> createState() => _Etapa3PropostaScreenState();
}

class _Etapa3PropostaScreenState extends State<Etapa3PropostaScreen> {
  bool _copiado = false;
  bool _aceitouTermos = false;
  bool _declarouPoderes = false;
  bool _aceitouRegressoForo = false;
  late TextEditingController _nomeCtrl;
  late TextEditingController _cpfCtrl;
  late TextEditingController _cargoCtrl;

  @override
  void initState() {
    super.initState();
    final api = context.read<RecuperacaoEmpresarialApiService>();
    final emp = api.empresa;
    final isPF = api.isPessoaFisica;
    _nomeCtrl = TextEditingController(
      text: emp.representanteNome.trim().isNotEmpty
          ? emp.representanteNome
          : (isPF ? emp.razaoSocial : ''),
    );
    _cpfCtrl = TextEditingController(
      text: emp.representanteCpf.trim().isNotEmpty
          ? emp.representanteCpf
          : (isPF ? emp.cnpj : ''),
    );
    _cargoCtrl = TextEditingController(
      text: isPF
          ? 'Titular (Pessoa Física)'
          : (emp.representanteCargo.isNotEmpty
              ? emp.representanteCargo
              : 'Sócio-Administrador'),
    );
  }

  @override
  void dispose() {
    _nomeCtrl.dispose();
    _cpfCtrl.dispose();
    _cargoCtrl.dispose();
    super.dispose();
  }

  void _copiarProtocolo(String protocolo) {
    Clipboard.setData(ClipboardData(text: protocolo));
    setState(() => _copiado = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Protocolo $protocolo copiado.'),
        backgroundColor: OmniTheme.darkSurface,
        duration: const Duration(seconds: 2),
      ),
    );
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copiado = false);
    });
  }

  void _abrirTermosCompletosModal(String paisCodigo) {
    final versao = obterVersaoTermosPorPais(paisCodigo);
    FormulariosService.abrirModalControlado(
      context: context,
      titulo: 'Blindagem Jurídica & Termos de Intermediação ($versao)',
      conteudo: _buildTextoClausulas(paisCodigo),
    );
  }

  Widget _buildTextoClausulas(String paisCodigo) {
    final clausulas = obterClausulasBlindagemPorPais(paisCodigo);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < clausulas.length; i++) ...[
          _clausula(
            '${clausulas[i].numero} — ${clausulas[i].titulo}: ',
            clausulas[i].texto,
          ),
          if (i < clausulas.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _clausula(String titulo, String texto) {
    return RichText(
      text: TextSpan(
        style: OmniTheme.body(
          fontSize: 12,
          color: OmniTheme.textSecondary,
          height: 1.5,
        ),
        children: [
          TextSpan(
            text: titulo,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          TextSpan(text: texto),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final api = context.watch<RecuperacaoEmpresarialApiService>();
    final empresa = api.empresa;
    final diag = api.diagnostico;
    final prec = api.precificacao;

    final prof = OmniI18nService.profileFor(empresa.paisCodigo);
    final isBr = prof.code == 'BR';
    final versaoTermos = obterVersaoTermosPorPais(empresa.paisCodigo);

    final podeEnviar = _aceitouTermos &&
        _declarouPoderes &&
        _aceitouRegressoForo &&
        _nomeCtrl.text.trim().isNotEmpty &&
        _cpfCtrl.text.trim().isNotEmpty &&
        !api.registrandoAceite;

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
                    // 1. PROTOCOLO E COMPOSIÇÃO TRANSPARENTE
                    FormulariosService.sectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final isNarrow = constraints.maxWidth < 580;
                              final protoCol = Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    api.tr('PROPOSTA COMERCIAL FORMAL'),
                                    style: OmniTheme.heading(
                                      fontSize: 11,
                                      color: OmniTheme.textMuted,
                                      letterSpacing: 0.7,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 6,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        api.protocoloAtual,
                                        style: OmniTheme.mono(
                                          fontSize: 19,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () => _copiarProtocolo(
                                          api.protocoloAtual,
                                        ),
                                        borderRadius: BorderRadius.circular(6),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 3,
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                _copiado
                                                    ? Icons.check_rounded
                                                    : Icons.copy_rounded,
                                                size: 14,
                                                color: OmniTheme.neonPrimary,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                _copiado
                                                    ? 'Copiado!'
                                                    : 'Copiar Protocolo',
                                                style: OmniTheme.body(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: OmniTheme.neonPrimary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              );

                              final empCol = Column(
                                crossAxisAlignment: isNarrow
                                    ? CrossAxisAlignment.start
                                    : CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    api.isPessoaFisica
                                        ? 'Solicitante Titular (PF)'
                                        : 'Empresa Contratante (PJ)',
                                    style: OmniTheme.body(
                                      fontSize: 11,
                                      color: OmniTheme.textMuted,
                                    ),
                                  ),
                                  Text(
                                    empresa.razaoSocial,
                                    style: OmniTheme.body(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: OmniTheme.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    '${isBr ? (api.isPessoaFisica ? 'CPF' : 'CNPJ') : prof.taxIdLabel}: ${empresa.cnpj}',
                                    style: OmniTheme.mono(
                                      fontSize: 11,
                                      color: OmniTheme.textMuted,
                                    ),
                                  ),
                                ],
                              );

                              if (isNarrow) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    protoCol,
                                    const SizedBox(height: 12),
                                    empCol,
                                  ],
                                );
                              }
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: protoCol),
                                  const SizedBox(width: 16),
                                  Expanded(child: empCol),
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              OutlinedButton.icon(
                                onPressed: () {
                                  final pdf = PdfService.instance.buildDocument(
                                    type: RecPdfTemplateType.proposta,
                                    title: 'Proposta Formal ${api.protocoloAtual}',
                                    protocol: api.protocoloAtual,
                                    fields: {
                                      'Titular / Razao Social': empresa.razaoSocial,
                                      'CPF/CNPJ': empresa.cnpj,
                                      'Demanda': api.subcategoriaSelecionada,
                                      'Valor Final': FormulariosService.formatarMoeda(prec.valorFinal),
                                    },
                                    body: diag?.resumoExecutivo ?? '',
                                  );
                                  PdfService.instance.showPdfPreview(context, pdf);
                                },
                                icon: const Icon(Icons.picture_as_pdf_outlined, size: 15, color: OmniTheme.neonPrimary),
                                label: const Text('Visualizar Proposta PDF', style: TextStyle(fontSize: 12)),
                              ),
                              RecHardwarePrintActionButton(
                                documentTitle: 'Proposta ${api.protocoloAtual}',
                                documentContent:
                                    'Protocolo: ${api.protocoloAtual}\nSolicitante: ${empresa.razaoSocial}\nDocumento: ${empresa.cnpj}\nDemanda: ${api.subcategoriaSelecionada}\nValor Final: ${FormulariosService.formatarMoeda(prec.valorFinal)}',
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          const Divider(height: 1, color: OmniTheme.slateBorder),
                          const SizedBox(height: 14),

                          // Escopo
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
                                  'ESCOPO DO SERVIÇO INTERMEDIADO',
                                  style: OmniTheme.heading(
                                    fontSize: 11.5,
                                    color: OmniTheme.neonPrimary,
                                    letterSpacing: 0.7,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                RichText(
                                  text: TextSpan(
                                    style: OmniTheme.body(
                                      fontSize: 12,
                                      color: OmniTheme.textSecondary,
                                      height: 1.55,
                                    ),
                                    children: [
                                      const TextSpan(
                                        text:
                                            'Intermediação tecnológica, auditoria de dados e encaminhamento operacional especializado para a demanda de ',
                                      ),
                                      TextSpan(
                                        text:
                                            '${api.categoriaAtual.titulo} (${api.subcategoriaSelecionada})',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const TextSpan(text: ', com complexidade '),
                                      TextSpan(
                                        text:
                                            diag?.complexidade.codigo ??
                                                'MODERADA',
                                        style: OmniTheme.mono(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: OmniTheme.neonPrimary,
                                        ),
                                      ),
                                      const TextSpan(
                                        text:
                                            '. Inclui triagem, geração de protocolo único, designação de prestador homologado, acompanhamento na esteira de Gestão de Crise e emissão de relatórios de conformidade.',
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          if (api.isDemandaCredito) ...[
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
                            const SizedBox(height: 14),
                          ],

                          // Composição Transparente
                          Row(
                            children: [
                              const Icon(
                                Icons.attach_money_rounded,
                                size: 17,
                                color: OmniTheme.neonPrimary,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'COMPOSIÇÃO TRANSPARENTE DE CUSTOS E HONORÁRIOS',
                                  style: OmniTheme.heading(
                                    fontSize: 11.5,
                                    color: OmniTheme.textSecondary,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final cols = constraints.maxWidth >= 820
                                  ? 6
                                  : (constraints.maxWidth >= 500 ? 3 : 2);
                              const gap = 10.0;
                              final w =
                                  (constraints.maxWidth - gap * (cols - 1)) /
                                      cols;

                              Widget item(
                                String label,
                                double valor, {
                                bool neon = false,
                                bool destaqueTotal = false,
                              }) {
                                return SizedBox(
                                  width: w,
                                  child: Container(
                                    padding: const EdgeInsets.all(11),
                                    decoration: BoxDecoration(
                                      color: destaqueTotal
                                          ? OmniTheme.neonPrimary
                                              .withOpacity(0.12)
                                          : OmniTheme.inputBg,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: destaqueTotal
                                            ? OmniTheme.neonPrimary
                                                .withOpacity(0.55)
                                            : OmniTheme.slateBorder,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          label,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: OmniTheme.body(
                                            fontSize: 10.5,
                                            fontWeight: destaqueTotal
                                                ? FontWeight.w700
                                                : FontWeight.w400,
                                            color: destaqueTotal
                                                ? OmniTheme.neonPrimary
                                                : OmniTheme.textMuted,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          FormulariosService.formatarMoeda(
                                            valor,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: OmniTheme.mono(
                                            fontSize: destaqueTotal ? 13 : 12,
                                            fontWeight: FontWeight.w700,
                                            color: (neon || destaqueTotal)
                                                ? OmniTheme.neonPrimary
                                                : OmniTheme.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }

                              return Wrap(
                                spacing: gap,
                                runSpacing: gap,
                                children: [
                                  item(
                                    'Custo Prestador',
                                    prec.custoPrestador,
                                  ),
                                  item(
                                    'Custos Adm.',
                                    prec.custosAdministrativos,
                                  ),
                                  item(
                                    'Taxas Operacionais',
                                    prec.taxasOperacionais,
                                  ),
                                  item(
                                    'Tributos e Encargos',
                                    prec.tributosAplicaveis,
                                  ),
                                  item(
                                    'Margem (${prec.margemComercialPercentual.toStringAsFixed(0)}%)',
                                    prec.margemComercialValor,
                                    neon: true,
                                  ),
                                  item(
                                    api.tr('Valor Total'),
                                    prec.valorFinal,
                                    destaqueTotal: true,
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // 2. TERMOS DE INTERMEDIAÇÃO
                    FormulariosService.sectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.balance_rounded,
                                size: 19,
                                color: OmniTheme.neonPrimary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Termos de Intermediação & Cláusulas Obrigatórias',
                                  style: OmniTheme.heading(
                                    fontSize: 15,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () => _abrirTermosCompletosModal(
                                  empresa.paisCodigo,
                                ),
                                child: Text(
                                  'Expandir',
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
                          const Divider(height: 1, color: OmniTheme.slateBorder),
                          const SizedBox(height: 12),
                          Container(
                            constraints: const BoxConstraints(maxHeight: 200),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: OmniTheme.deepestBg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: OmniTheme.slateBorder),
                            ),
                            child: SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              child: _buildTextoClausulas(empresa.paisCodigo),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // 3. INSTRUMENTO DE ACEITE ELETRÔNICO
                    FormulariosService.sectionCard(
                      neonBorder: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.lock_outline_rounded,
                                size: 20,
                                color: OmniTheme.neonPrimary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Instrumento de Aceite Eletrônico Formal',
                                      style: OmniTheme.heading(
                                        fontSize: 15,
                                        color: Colors.white,
                                      ),
                                    ),
                                    Text(
                                      'Identificação do representante com poderes de representação e concordância expressa.',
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
                          const SizedBox(height: 14),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final cols = constraints.maxWidth >= 680 ? 3 : 1;
                              const gap = 12.0;
                              final w =
                                  (constraints.maxWidth - gap * (cols - 1)) /
                                      cols;

                              return Wrap(
                                spacing: gap,
                                runSpacing: 12,
                                children: [
                                  SizedBox(
                                    width: w,
                                    child: _ctrlInput(
                                      'Nome do Representante *',
                                      _nomeCtrl,
                                    ),
                                  ),
                                  SizedBox(
                                    width: w,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _ctrlInput(
                                          isBr
                                              ? 'CPF do Representante *'
                                              : 'ID / ${prof.taxIdLabel} do Representante *',
                                          _cpfCtrl,
                                          mono: true,
                                        ),
                                        if (_cpfCtrl.text.trim().isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Builder(
                                            builder: (_) {
                                              final ok = ValidadoresOmniService
                                                  .validarTaxIdRepresentantePorPais(
                                                _cpfCtrl.text,
                                                empresa.paisCodigo,
                                              );
                                              return Text(
                                                isBr
                                                    ? (ok
                                                        ? '✓ CPF válido (Módulo-11)'
                                                        : 'ℹ Confira os 11 dígitos (Módulo-11)')
                                                    : (ok
                                                        ? '✓ Documento válido (${prof.code})'
                                                        : 'ℹ Informe ID válido'),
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
                                    ),
                                  ),
                                  SizedBox(
                                    width: w,
                                    child: _ctrlInput(
                                      'Cargo / Poder de Representação *',
                                      _cargoCtrl,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 16),
                          const Divider(height: 1, color: OmniTheme.slateBorder),
                          const SizedBox(height: 10),
                          CheckboxListTile(
                            value: _declarouPoderes,
                            onChanged: (v) =>
                                setState(() => _declarouPoderes = v ?? false),
                            controlAffinity: ListTileControlAffinity.leading,
                            contentPadding: EdgeInsets.zero,
                            activeColor: OmniTheme.neonPrimary,
                            checkColor: OmniTheme.darkBg,
                            title: RichText(
                              text: TextSpan(
                                style: OmniTheme.body(
                                  fontSize: 12,
                                  color: OmniTheme.textSecondary,
                                  height: 1.4,
                                ),
                                children: [
                                  TextSpan(
                                    text: api.isPessoaFisica
                                        ? 'Declaro expressamente que sou o(a) titular ou procurador(a) legalmente constituído(a) para contratar em nome de '
                                        : 'Declaro expressamente que possuo poderes societários ou procuratórios para representar formalmente a empresa ',
                                  ),
                                  TextSpan(
                                    text: empresa.razaoSocial,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const TextSpan(
                                    text: ' perante a plataforma OMNI.',
                                  ),
                                ],
                              ),
                            ),
                          ),
                          CheckboxListTile(
                            value: _aceitouTermos,
                            onChanged: (v) =>
                                setState(() => _aceitouTermos = v ?? false),
                            controlAffinity: ListTileControlAffinity.leading,
                            contentPadding: EdgeInsets.zero,
                            activeColor: OmniTheme.neonPrimary,
                            checkColor: OmniTheme.darkBg,
                            title: RichText(
                              text: TextSpan(
                                style: OmniTheme.body(
                                  fontSize: 12,
                                  color: OmniTheme.textSecondary,
                                  height: 1.4,
                                ),
                                children: [
                                  const TextSpan(
                                    text: 'Li e concordo integralmente com os ',
                                  ),
                                  const TextSpan(
                                    text:
                                        'Termos de Intermediação Tecnológica (Blindagem Jurídica)',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const TextSpan(
                                    text:
                                        ', ciência da ausência de consultoria direta ou garantia de resultado, independência de parceiros (inclusive de marketplaces externos) e o valor de ',
                                  ),
                                  TextSpan(
                                    text: FormulariosService.formatarMoeda(
                                      prec.valorFinal,
                                    ),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: OmniTheme.neonPrimary,
                                    ),
                                  ),
                                  const TextSpan(
                                    text: '.',
                                  ),
                                ],
                              ),
                            ),
                          ),
                          CheckboxListTile(
                            value: _aceitouRegressoForo,
                            onChanged: (v) => setState(
                              () => _aceitouRegressoForo = v ?? false,
                            ),
                            controlAffinity: ListTileControlAffinity.leading,
                            contentPadding: EdgeInsets.zero,
                            activeColor: OmniTheme.neonPrimary,
                            checkColor: OmniTheme.darkBg,
                            title: RichText(
                              text: TextSpan(
                                style: OmniTheme.body(
                                  fontSize: 12,
                                  color: OmniTheme.textSecondary,
                                  height: 1.4,
                                ),
                                children: const [
                                  TextSpan(
                                    text:
                                        'Assumo responsabilidade pela veracidade documental, cumprimento da LGPD e regras antifraude (com bloqueio e retenção preventiva), além da ',
                                  ),
                                  TextSpan(
                                    text:
                                        'Cláusula de Indenização/Regresso e Eleição de Foro',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        ', autorizando a auditoria de IP, Device ID, geolocalização e hash SHA-256.',
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Versão contratual: $versaoTermos · Registro auditável (${isBr ? 'MP 2.200-2/2001 & CPC Art. 425' : prof.intermediationComplianceNote})',
                            style: OmniTheme.mono(
                              fontSize: 10.5,
                              color: OmniTheme.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),

        // RODAPÉ FIXO DE ACEITE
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
                      onPressed: () => api.selecionarEtapa(1),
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
                        texto: api.registrandoAceite
                            ? 'REGISTRANDO ACEITE...'
                            : api.tr('ACEITAR PROPOSTA E CONTINUAR →'),
                        carregando: api.registrandoAceite,
                        onPressed: podeEnviar
                            ? () {
                                api.registrarAceite(
                                  nomeRepresentante: _nomeCtrl.text.trim(),
                                  cpf: _cpfCtrl.text.trim(),
                                  cargo: _cargoCtrl.text.trim(),
                                  aceiteRegressoIndenizacao:
                                      _aceitouRegressoForo,
                                  aceiteForo: _aceitouRegressoForo,
                                );
                              }
                            : null,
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

  Widget _ctrlInput(
    String label,
    TextEditingController ctrl, {
    bool mono = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: OmniTheme.body(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: OmniTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: ctrl,
          onChanged: (_) => setState(() {}),
          style: mono
              ? OmniTheme.mono(fontSize: 12, color: Colors.white)
              : OmniTheme.body(fontSize: 12, color: Colors.white),
        ),
      ],
    );
  }
}
