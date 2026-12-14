import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../data/catalogo_problemas_data.dart';
import '../models/omni_models.dart';
import '../services/inteligence_hardwares_service.dart';
import '../services/pdf_service.dart';
import '../theme/omni_theme.dart';
import '../tools/formularios_service.dart';
import '../tools/i18n.dart';
import '../tools/mercadopago_service.dart';
import '../tools/recuperacao_empresarial_api_service.dart';
import '../tools/validadores_omni_service.dart';

class Etapa4CheckoutScreen extends StatefulWidget {
  const Etapa4CheckoutScreen({super.key});

  @override
  State<Etapa4CheckoutScreen> createState() => _Etapa4CheckoutScreenState();
}

class _Etapa4CheckoutScreenState extends State<Etapa4CheckoutScreen> {
  String _metodo = 'PIX'; // PIX | CARTAO
  int _tempoRestante = 1800; // 30 minutos
  Timer? _timer;
  bool _copiadoPix = false;
  int _parcelas = 1;

  late TextEditingController _cartaoNumCtrl;
  late TextEditingController _cartaoNomeCtrl;
  late TextEditingController _cartaoValCtrl;
  late TextEditingController _cartaoCvvCtrl;

  @override
  void initState() {
    super.initState();
    final api = context.read<RecuperacaoEmpresarialApiService>();
    final mp = context.read<MercadoPagoService>();

    _cartaoNumCtrl = TextEditingController();
    _cartaoNomeCtrl = TextEditingController(
      text: api.empresa.representanteNome.trim().isNotEmpty
          ? api.empresa.representanteNome.toUpperCase()
          : '',
    );
    _cartaoValCtrl = TextEditingController();
    _cartaoCvvCtrl = TextEditingController();

    mp.resetar();
    mp.gerarCobrancaPix(
      protocolo: api.protocoloAtual,
      valor: api.precificacao.valorFinal,
      cnpj: api.empresa.cnpj,
      email: api.empresa.email,
    );

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_tempoRestante > 0 && !mp.pagamentoConfirmado) {
        setState(() => _tempoRestante--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _cartaoNumCtrl.dispose();
    _cartaoNomeCtrl.dispose();
    _cartaoValCtrl.dispose();
    _cartaoCvvCtrl.dispose();
    super.dispose();
  }

  String _formatarTempo(int seg) {
    final m = (seg ~/ 60).toString().padLeft(2, '0');
    final s = (seg % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _copiarPix(String codigo) {
    Clipboard.setData(ClipboardData(text: codigo));
    setState(() => _copiadoPix = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Código Pix Copia e Cola copiado.'),
        backgroundColor: OmniTheme.darkSurface,
        duration: Duration(seconds: 2),
      ),
    );
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copiadoPix = false);
    });
  }

  Future<void> _verificarPagamentoPix(
    RecuperacaoEmpresarialApiService api,
    MercadoPagoService mp,
  ) async {
    final res = await mp.verificarStatusPix(
      protocolo: api.protocoloAtual,
      valor: api.precificacao.valorFinal,
      categoriaNome: api.categoriaAtual.titulo,
      subcategoria: api.subcategoriaSelecionada,
      cnpj: api.empresa.cnpj,
      margemPercentual: api.margemPadrao,
    );
    if (!mounted) return;
    if (res != null && res['sucesso'] == true) {
      api.concluirPagamentoNoCaso(
        pagamento: res['pagamento'] as PagamentoInfo,
        ordemServico: res['ordemServico'] as OrdemServico,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            mp.ultimoErro ??
                'Pagamento Pix ainda aguardando liquidação bancária.',
          ),
          backgroundColor: OmniTheme.darkSurface,
        ),
      );
    }
  }

  Future<void> _confirmarPagamento(
    RecuperacaoEmpresarialApiService api,
    MercadoPagoService mp,
  ) async {
    String? last4;
    String? holder;
    if (_metodo == 'CARTAO') {
      final numLimpo =
          ValidadoresOmniService.apenasDigitos(_cartaoNumCtrl.text);
      if (!ValidadoresOmniService.validarCartaoLuhn(numLimpo)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Número do cartão inválido (falha na verificação Luhn).'),
            backgroundColor: OmniTheme.roseBg,
          ),
        );
        return;
      }
      if (_cartaoNomeCtrl.text.trim().length < 3) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Informe o nome completo gravado no cartão.'),
            backgroundColor: OmniTheme.roseBg,
          ),
        );
        return;
      }
      if (!ValidadoresOmniService.validarValidadeCartao(_cartaoValCtrl.text)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Validade do cartão inválida ou expirada (use MM/AA).'),
            backgroundColor: OmniTheme.roseBg,
          ),
        );
        return;
      }
      if (!ValidadoresOmniService.validarCvvCartao(_cartaoCvvCtrl.text)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Código CVV inválido (3 ou 4 dígitos).'),
            backgroundColor: OmniTheme.roseBg,
          ),
        );
        return;
      }
      last4 = numLimpo.substring(numLimpo.length - 4);
      holder = _cartaoNomeCtrl.text.trim().toUpperCase();
    }

    final res = await mp.confirmarPagamento(
      protocolo: api.protocoloAtual,
      metodo: _metodo,
      valor: api.precificacao.valorFinal,
      categoriaNome: api.categoriaAtual.titulo,
      subcategoria: api.subcategoriaSelecionada,
      parcelas: _parcelas,
      cnpj: api.empresa.cnpj,
      margemPercentual: api.margemPadrao,
      cardLast4: last4,
      cardHolder: holder,
    );
    if (!mounted) return;
    if (res != null && res['sucesso'] == true) {
      api.concluirPagamentoNoCaso(
        pagamento: res['pagamento'] as PagamentoInfo,
        ordemServico: res['ordemServico'] as OrdemServico,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            mp.ultimoErro ?? 'Não foi possível confirmar o pagamento no servidor.',
          ),
          backgroundColor: OmniTheme.roseBg,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final api = context.watch<RecuperacaoEmpresarialApiService>();
    final mp = context.watch<MercadoPagoService>();
    final prec = api.precificacao;

    if (mp.pagamentoConfirmado) {
      return SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: OmniTheme.cardBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: OmniTheme.neonPrimary.withOpacity(0.45),
                ),
                boxShadow: [
                  BoxShadow(
                    color: OmniTheme.neonPrimary.withOpacity(0.14),
                    blurRadius: 28,
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: OmniTheme.neonPrimary.withOpacity(0.18),
                      border: Border.all(
                        color: OmniTheme.neonPrimary,
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: OmniTheme.neonPrimary.withOpacity(0.35),
                          blurRadius: 18,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 36,
                      color: OmniTheme.neonPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'PAGAMENTO CONFIRMADO!',
                    textAlign: TextAlign.center,
                    style: OmniTheme.heading(
                      fontSize: 21,
                      color: Colors.white,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'A transação foi validada e conciliada com sucesso pelo Mercado Pago.',
                    textAlign: TextAlign.center,
                    style: OmniTheme.body(
                      fontSize: 12,
                      color: OmniTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Comprovante Oficial
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: OmniTheme.inputBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: OmniTheme.slateBorder),
                    ),
                    child: Column(
                      children: [
                        _linhaComprovante(
                          'Protocolo do Caso:',
                          api.protocoloAtual,
                          destaqueNeon: true,
                        ),
                        const Divider(color: OmniTheme.slateBorder, height: 18),
                        _linhaComprovante(
                          'Ordem de Serviço (OS):',
                          mp.ordemServicoGerada?.id ?? 'Em processamento',
                        ),
                        const Divider(color: OmniTheme.slateBorder, height: 18),
                        _linhaComprovante(
                          'Valor Pago:',
                          FormulariosService.formatarMoeda(prec.valorFinal),
                        ),
                        const Divider(color: OmniTheme.slateBorder, height: 18),
                        _linhaComprovante(
                          'Forma de Pagamento:',
                          _metodo == 'PIX'
                              ? 'PIX Instantâneo'
                              : 'Cartão de Crédito',
                        ),
                        const Divider(color: OmniTheme.slateBorder, height: 18),
                        _linhaComprovante(
                          'ID da Transação:',
                          mp.transacaoId ?? 'Aguardando confirmação',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () {
                          final pdf = PdfService.instance.buildDocument(
                            type: RecPdfTemplateType.recibo,
                            title: 'Comprovante ${api.protocoloAtual}',
                            protocol: api.protocoloAtual,
                            fields: {
                              'OS': mp.ordemServicoGerada?.id ?? 'Processando',
                              'Valor Pago': FormulariosService.formatarMoeda(prec.valorFinal),
                              'Metodo': _metodo,
                              'Transacao': mp.transacaoId ?? '-',
                            },
                          );
                          PdfService.instance.showPdfPreview(context, pdf);
                        },
                        icon: const Icon(Icons.picture_as_pdf_outlined, size: 15, color: OmniTheme.neonPrimary),
                        label: const Text('Comprovante em PDF', style: TextStyle(fontSize: 12)),
                      ),
                      RecHardwarePrintActionButton(
                        documentTitle: 'Comprovante ${api.protocoloAtual}',
                        documentContent:
                            'Protocolo: ${api.protocoloAtual}\nValor: ${FormulariosService.formatarMoeda(prec.valorFinal)}\nMetodo: $_metodo\nTransacao: ${mp.transacaoId ?? ''}',
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  FormulariosService.botaoNeonPrimario(
                    texto: 'ACESSAR ACOMPANHAMENTO DE CASOS E OS →',
                    expandido: true,
                    onPressed: () =>
                        api.mudarAba(AbaPrincipalOmni.gestaoCrise),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: FormulariosService.sectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Cabeçalho do Checkout
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isNarrow = constraints.maxWidth < 500;
                    final title = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.credit_card_rounded,
                              size: 20,
                              color: OmniTheme.neonPrimary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                api.tr('Checkout Oficial — Mercado Pago'),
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
                          'Ambiente criptografado e seguro. Protocolo: ${api.protocoloAtual}',
                          style: OmniTheme.body(
                            fontSize: 12,
                            color: OmniTheme.textMuted,
                          ),
                        ),
                      ],
                    );

                    final totalBox = Column(
                      crossAxisAlignment: isNarrow
                          ? CrossAxisAlignment.start
                          : CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Total a Pagar',
                          style: OmniTheme.body(
                            fontSize: 11,
                            color: OmniTheme.textMuted,
                          ),
                        ),
                        Text(
                          FormulariosService.formatarMoeda(prec.valorFinal),
                          style: OmniTheme.mono(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: OmniTheme.neonPrimary,
                          ),
                        ),
                        if (OmniI18nService.instance.isForeignActive)
                          Text(
                            'Liquidação base BRL: R\$ ${prec.valorFinal.toStringAsFixed(2)} (${OmniI18nService.instance.activeProfile.currencyCode})',
                            style: OmniTheme.mono(
                              fontSize: 10,
                              color: OmniTheme.textMuted,
                            ),
                          ),
                      ],
                    );

                    if (isNarrow) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          title,
                          const SizedBox(height: 10),
                          totalBox,
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: title),
                        const SizedBox(width: 12),
                        totalBox,
                      ],
                    );
                  },
                ),
                const SizedBox(height: 14),
                const Divider(height: 1, color: OmniTheme.slateBorder),
                const SizedBox(height: 12),
                Text(
                  kAvisoIntermediacaoTecnologica,
                  style: OmniTheme.body(
                    fontSize: 10.5,
                    color: OmniTheme.textMuted,
                    height: 1.35,
                  ),
                ),
                if (api.isDemandaCredito) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: OmniTheme.amberBg.withOpacity(0.45),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: OmniTheme.amber.withOpacity(0.7),
                      ),
                    ),
                    child: Text(
                      kAvisoCreditoNaoGarantia,
                      style: OmniTheme.body(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFFDE68A),
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),

                // Seletor PIX / CARTÃO
                Row(
                  children: [
                    Expanded(
                      child: _metodoBtn(
                        selecionado: _metodo == 'PIX',
                        icone: Icons.qr_code_2_rounded,
                        titulo: 'PIX (Instantâneo)',
                        onTap: () => setState(() => _metodo = 'PIX'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _metodoBtn(
                        selecionado: _metodo == 'CARTAO',
                        icone: Icons.credit_card_rounded,
                        titulo: 'Cartão (Até 12x)',
                        onTap: () => setState(() => _metodo = 'CARTAO'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                if (_metodo == 'PIX') _buildAbaPix(api, mp),
                if (_metodo == 'CARTAO') _buildAbaCartao(api, mp, prec),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _linhaComprovante(
    String rotulo,
    String valor, {
    bool destaqueNeon = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            rotulo,
            style: OmniTheme.mono(fontSize: 11.5, color: OmniTheme.textMuted),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            valor,
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
            style: OmniTheme.mono(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: destaqueNeon ? OmniTheme.neonPrimary : Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _metodoBtn({
    required bool selecionado,
    required IconData icone,
    required String titulo,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        decoration: BoxDecoration(
          color: selecionado
              ? OmniTheme.neonPrimary.withOpacity(0.14)
              : OmniTheme.inputBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selecionado ? OmniTheme.neonPrimary : OmniTheme.slateBorder,
          ),
          boxShadow: selecionado
              ? [
                  BoxShadow(
                    color: OmniTheme.neonPrimary.withOpacity(0.18),
                    blurRadius: 12,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icone,
              size: 16,
              color: selecionado ? OmniTheme.neonPrimary : OmniTheme.textMuted,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                titulo,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: OmniTheme.body(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color:
                      selecionado ? OmniTheme.neonPrimary : OmniTheme.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAbaPix(
    RecuperacaoEmpresarialApiService api,
    MercadoPagoService mp,
  ) {
    final copiaCola = mp.pixCopiaCola ?? 'Gerando payload Pix...';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: OmniTheme.inputBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: OmniTheme.slateBorder),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 620;

          final qrCol = Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: OmniTheme.neonPrimary, width: 2),
                ),
                child: QrImageView(
                  data: copiaCola,
                  version: QrVersions.auto,
                  size: 155,
                  backgroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.access_time_rounded,
                    size: 14,
                    color: OmniTheme.amber,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'Expira em: ${_formatarTempo(_tempoRestante)}',
                    style: OmniTheme.mono(fontSize: 12, color: OmniTheme.amber),
                  ),
                ],
              ),
            ],
          );

          final infoCol = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Pix Copia e Cola:',
                style: OmniTheme.body(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: OmniTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: OmniTheme.deepestBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: OmniTheme.inputBorder),
                      ),
                      child: Text(
                        copiaCola,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: OmniTheme.mono(
                          fontSize: 11.5,
                          color: OmniTheme.textSecondary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: mp.pixCopiaCola != null
                        ? () => _copiarPix(mp.pixCopiaCola!)
                        : null,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: OmniTheme.slateBorder,
                      foregroundColor: OmniTheme.neonPrimary,
                      side: BorderSide(
                        color: OmniTheme.neonPrimary.withOpacity(0.35),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 11,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: Icon(
                      _copiadoPix ? Icons.check_rounded : Icons.copy_rounded,
                      size: 15,
                    ),
                    label: Text(_copiadoPix ? 'Copiado!' : 'Copiar'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: OmniTheme.deepestBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: OmniTheme.slateBorder),
                ),
                child: Text(
                  'Abra o aplicativo do seu banco, escolha Pix e selecione Pagar com QR Code ou Pix Copia e Cola. O backend conciliará a confirmação em tempo real.',
                  style: OmniTheme.body(
                    fontSize: 11.5,
                    color: OmniTheme.textMuted,
                    height: 1.45,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              FormulariosService.botaoNeonPrimario(
                texto: mp.processandoPagamento
                    ? 'CONSULTANDO GATEWAY...'
                    : 'VERIFICAR CONFIRMAÇÃO DO PIX',
                icone: Icons.verified_outlined,
                expandido: true,
                carregando: mp.processandoPagamento,
                onPressed: () => _verificarPagamentoPix(api, mp),
              ),
            ],
          );

          if (isNarrow) {
            return Column(
              children: [
                qrCol,
                const SizedBox(height: 20),
                infoCol,
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              qrCol,
              const SizedBox(width: 24),
              Expanded(child: infoCol),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAbaCartao(
    RecuperacaoEmpresarialApiService api,
    MercadoPagoService mp,
    Precificacao prec,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: OmniTheme.inputBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: OmniTheme.slateBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 560 ? 2 : 1;
              const gap = 12.0;
              final w = (constraints.maxWidth - gap * (cols - 1)) / cols;
              return Wrap(
                spacing: gap,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: w,
                    child: _cardInput(
                      'Número do Cartão',
                      _cartaoNumCtrl,
                      mono: true,
                      hintText: '0000 0000 0000 0000',
                      keyboardType: TextInputType.number,
                      maxLength: 23,
                    ),
                  ),
                  SizedBox(
                    width: w,
                    child: _cardInput(
                      'Nome Gravado no Cartão',
                      _cartaoNomeCtrl,
                      hintText: 'NOME COMO NO CARTÃO',
                    ),
                  ),
                  SizedBox(
                    width: w,
                    child: _cardInput(
                      'Validade (MM/AA)',
                      _cartaoValCtrl,
                      mono: true,
                      hintText: 'MM/AA',
                      keyboardType: TextInputType.datetime,
                      maxLength: 5,
                    ),
                  ),
                  SizedBox(
                    width: w,
                    child: _cardInput(
                      'Código de Segurança (CVV)',
                      _cartaoCvvCtrl,
                      mono: true,
                      hintText: '000',
                      keyboardType: TextInputType.number,
                      maxLength: 4,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          FormulariosService.campoDropdown<int>(
            label: 'Opções de Parcelamento',
            value: _parcelas,
            items: [
              DropdownMenuItem(
                value: 1,
                child: Text(
                  '1x de ${FormulariosService.formatarMoeda(prec.valorFinal)} (Sem Juros)',
                ),
              ),
              DropdownMenuItem(
                value: 3,
                child: Text(
                  '3x de ${FormulariosService.formatarMoeda(prec.valorFinal / 3)} (Sem Juros)',
                ),
              ),
              DropdownMenuItem(
                value: 6,
                child: Text(
                  '6x de ${FormulariosService.formatarMoeda(prec.valorFinal / 6)} (Sem Juros)',
                ),
              ),
              DropdownMenuItem(
                value: 12,
                child: Text(
                  '12x de ${FormulariosService.formatarMoeda((prec.valorFinal / 12) * 1.05)} (Com Encargos)',
                ),
              ),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _parcelas = v);
            },
          ),
          const SizedBox(height: 18),
          FormulariosService.botaoNeonPrimario(
            texto: mp.processandoPagamento
                ? 'PROCESSANDO CARTÃO...'
                : 'PAGAR COM CARTÃO DE CRÉDITO',
            icone: Icons.lock_outline_rounded,
            expandido: true,
            carregando: mp.processandoPagamento,
            onPressed: () => _confirmarPagamento(api, mp),
          ),
        ],
      ),
    );
  }

  Widget _cardInput(
    String label,
    TextEditingController ctrl, {
    bool mono = false,
    String? hintText,
    TextInputType? keyboardType,
    int? maxLength,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: OmniTheme.body(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: OmniTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: ctrl,
          keyboardType: keyboardType,
          maxLength: maxLength,
          decoration: InputDecoration(
            hintText: hintText,
            counterText: '',
          ),
          style: mono
              ? OmniTheme.mono(fontSize: 12, color: Colors.white)
              : OmniTheme.body(fontSize: 12, color: Colors.white),
        ),
      ],
    );
  }
}
