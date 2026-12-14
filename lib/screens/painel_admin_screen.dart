import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/catalogo_problemas_data.dart';
import '../models/omni_models.dart';
import '../theme/omni_theme.dart';
import '../tools/assistente_ajuda_service.dart';
import '../tools/formularios_service.dart';
import '../tools/i18n.dart';
import '../services/inteligence_hardwares_service.dart';
import '../services/inteligence_marketing_service.dart';
import '../tools/recuperacao_empresarial_api_service.dart';
import '../widgets/backend_domain_config_card.dart';

class PainelAdminScreen extends StatefulWidget {
  const PainelAdminScreen({super.key});

  @override
  State<PainelAdminScreen> createState() => _PainelAdminScreenState();
}

class _PainelAdminScreenState extends State<PainelAdminScreen> {
  late double _margemTemp;
  bool _salvo = false;
  String _filtroTipoMolde = 'TODOS';
  String _buscaMoldeAdmin = '';

  // Cadastro rápido de Parceiro Credenciado
  final _parcNomeCtrl = TextEditingController();
  final _parcDocCtrl = TextEditingController();
  final _parcEspCtrl = TextEditingController();
  final _parcPixCtrl = TextEditingController();
  String _parcCat = 'ADVOCACIA';
  String _parcPixType = 'CNPJ';
  double _parcComissao = 20;
  String? _erroParceiro;

  // Motor de Tradução (Spinozza pré-definida & Multi-provedor)
  late String _translationModeTemp;
  late TextEditingController _spinozzaEndpointCtrl;
  late TextEditingController _spinozzaModelCtrl;
  final _spinozzaKeyCtrl = TextEditingController();
  late TextEditingController _libreEndpointCtrl;
  final _libreKeyCtrl = TextEditingController();
  bool _salvandoTraducao = false;

  // Sandbox Isolado: Testar Internacionalização
  String _testCountryCode = 'US';
  final _testAddressCtrl = TextEditingController(text: '350 Fifth Avenue');
  final _testCityCtrl = TextEditingController(text: 'New York');
  final _testRegionCtrl = TextEditingController(text: 'NY');
  final _testPostalCtrl = TextEditingController(text: '10118');

  // Assistente de Ajuda Inteligente, Autoexecução Contextual & Voz (WP Admin)
  late bool _helpAssistantEnabledTemp;
  late bool _helpVoiceEnabledTemp;
  late bool _helpAutoexecEnabledTemp;
  late String _helpAiProviderTemp;
  late TextEditingController _helpAiModelCtrl;
  late String _helpVoicePresetTemp;
  late String _helpVoiceLangTemp;
  late String _helpVoiceRateTemp;
  late String _helpStrictModeTemp;
  final _helpGroqKeyCtrl = TextEditingController();
  final _helpOpenRouterKeyCtrl = TextEditingController();
  final _helpAnthropicKeyCtrl = TextEditingController();
  final _helpDeepseekKeyCtrl = TextEditingController();
  final _helpHfKeyCtrl = TextEditingController();
  final _helpAzureTtsKeyCtrl = TextEditingController();
  final _helpAzureTtsRegionCtrl = TextEditingController(text: 'brazilsouth');
  bool _salvandoAssistente = false;

  @override
  void initState() {
    super.initState();
    final api = context.read<RecuperacaoEmpresarialApiService>();
    _margemTemp = api.margemPadrao;
    _translationModeTemp = api.translationApiMode.isNotEmpty
        ? api.translationApiMode
        : 'spinozza';
    _spinozzaEndpointCtrl = TextEditingController(text: api.spinozzaEndpoint);
    _spinozzaModelCtrl = TextEditingController(
      text: api.spinozzaModel.isNotEmpty
          ? api.spinozzaModel
          : 'spinozza-translate-v2',
    );
    _libreEndpointCtrl = TextEditingController(
      text: api.libreTranslateEndpoint.isNotEmpty
          ? api.libreTranslateEndpoint
          : 'https://libretranslate.com/translate',
    );
    _helpAssistantEnabledTemp = api.helpAssistantEnabled;
    _helpVoiceEnabledTemp = api.helpVoiceEnabled;
    _helpAutoexecEnabledTemp = api.helpAutoexecEnabled;
    _helpAiProviderTemp = api.helpAiProvider;
    _helpAiModelCtrl = TextEditingController(text: api.helpAiModel);
    _helpVoicePresetTemp = api.helpVoicePreset;
    _helpVoiceLangTemp = api.helpVoiceLang;
    _helpVoiceRateTemp = api.helpVoiceRate.toString();
    _helpStrictModeTemp = api.helpStrictMode;
  }

  @override
  void dispose() {
    _parcNomeCtrl.dispose();
    _parcDocCtrl.dispose();
    _parcEspCtrl.dispose();
    _parcPixCtrl.dispose();
    _spinozzaEndpointCtrl.dispose();
    _spinozzaModelCtrl.dispose();
    _spinozzaKeyCtrl.dispose();
    _libreEndpointCtrl.dispose();
    _libreKeyCtrl.dispose();
    _testAddressCtrl.dispose();
    _testCityCtrl.dispose();
    _testRegionCtrl.dispose();
    _testPostalCtrl.dispose();
    _helpAiModelCtrl.dispose();
    _helpGroqKeyCtrl.dispose();
    _helpOpenRouterKeyCtrl.dispose();
    _helpAnthropicKeyCtrl.dispose();
    _helpDeepseekKeyCtrl.dispose();
    _helpHfKeyCtrl.dispose();
    _helpAzureTtsKeyCtrl.dispose();
    _helpAzureTtsRegionCtrl.dispose();
    super.dispose();
  }

  void _salvar(RecuperacaoEmpresarialApiService api) {
    api.atualizarMargem(_margemTemp);
    setState(() => _salvo = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _salvo = false);
    });
  }

  Future<void> _registrarNovoParceiro(
    RecuperacaoEmpresarialApiService api,
  ) async {
    final erro = await api.cadastrarParceiro(
      razaoSocialNome: _parcNomeCtrl.text,
      documento: _parcDocCtrl.text,
      categoria: _parcCat,
      especialidade: _parcEspCtrl.text.isNotEmpty
          ? _parcEspCtrl.text
          : 'Reestruturação & Atendimento Especializado',
      taxaComissao: _parcComissao,
      pixKeyType: _parcPixType,
      pixKey: _parcPixCtrl.text,
    );
    if (!mounted) return;
    if (erro != null) {
      setState(() => _erroParceiro = erro);
    } else {
      setState(() => _erroParceiro = null);
      _parcNomeCtrl.clear();
      _parcDocCtrl.clear();
      _parcEspCtrl.clear();
      _parcPixCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Parceiro cadastrado e enviado para aprovação e ponte.'),
          backgroundColor: OmniTheme.darkSurface,
        ),
      );
    }
  }

  Future<void> _abrirDialogoPix(
    RecuperacaoEmpresarialApiService api,
    ParceiroSolucao parceiro,
  ) async {
    var tipo = parceiro.pixKeyType;
    final ctrl = TextEditingController(text: parceiro.pixKey);
    String? erroLocal;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDlgState) {
            return AlertDialog(
              backgroundColor: OmniTheme.cardBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: OmniTheme.slateBorder),
              ),
              title: Text(
                'Chave Pix de Repasse — ${parceiro.razaoSocialNome}',
                style: OmniTheme.heading(fontSize: 14, color: Colors.white),
              ),
              content: SizedBox(
                width: 380,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<String>(
                      value: const ['CPF', 'CNPJ', 'EMAIL', 'PHONE', 'EVP']
                              .contains(tipo)
                          ? tipo
                          : 'CNPJ',
                      dropdownColor: OmniTheme.inputBg,
                      style: OmniTheme.body(fontSize: 12, color: Colors.white),
                      decoration:
                          const InputDecoration(labelText: 'Tipo da Chave Pix'),
                      items: const [
                        DropdownMenuItem(value: 'CNPJ', child: Text('CNPJ')),
                        DropdownMenuItem(value: 'CPF', child: Text('CPF')),
                        DropdownMenuItem(value: 'EMAIL', child: Text('E-mail')),
                        DropdownMenuItem(
                            value: 'PHONE', child: Text('Telefone (+55...)')),
                        DropdownMenuItem(
                            value: 'EVP', child: Text('Chave Aleatória (EVP)')),
                      ],
                      onChanged: (v) {
                        if (v != null) setDlgState(() => tipo = v);
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: ctrl,
                      style: OmniTheme.mono(fontSize: 12, color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Chave Pix *',
                        hintText: 'Informe a chave para validação BACEN',
                      ),
                    ),
                    if (erroLocal != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        erroLocal!,
                        style: OmniTheme.body(
                          fontSize: 11.5,
                          color: OmniTheme.rose,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: OmniTheme.neonPrimary,
                    foregroundColor: OmniTheme.darkBg,
                  ),
                  onPressed: () async {
                    final res = await api.configurarPixParceiro(
                      parceiro.id,
                      tipo,
                      ctrl.text,
                    );
                    if (res != null) {
                      setDlgState(() => erroLocal = res);
                    } else if (ctx.mounted) {
                      Navigator.of(ctx).pop();
                    }
                  },
                  child: const Text('Validar & Salvar'),
                ),
              ],
            );
          },
        );
      },
    );
    ctrl.dispose();
  }

  Future<void> _abrirDialogoEditarMolde(
    RecuperacaoEmpresarialApiService api,
    RegraPrecificacaoMolde regra,
  ) async {
    final custoCtrl =
        TextEditingController(text: regra.custoPrestador.toStringAsFixed(2));
    final margemCtrl = TextEditingController(
      text: regra.margemPlataformaPct.toStringAsFixed(1),
    );
    final taxaCtrl =
        TextEditingController(text: regra.taxaFixa.toStringAsFixed(2));
    final fixoLivreCtrl = TextEditingController(
      text: regra.valorFixoPersonalizado > 0
          ? regra.valorFixoPersonalizado.toStringAsFixed(2)
          : '',
    );
    final obsCtrl = TextEditingController(text: regra.observacaoAdmin);
    var usarFixoLivre = regra.modoPrecificacao.toUpperCase() == 'FIXO_EDITADO' &&
        regra.valorFixoPersonalizado > 0;
    var ativoTemp = regra.ativo;

    Map<String, double> calcPreview() {
      final custo =
          (double.tryParse(custoCtrl.text.replaceAll(',', '.')) ?? regra.custoPrestador)
              .clamp(1.0, 10000000.0);
      if (usarFixoLivre) {
        final total =
            (double.tryParse(fixoLivreCtrl.text.replaceAll(',', '.')) ??
                    regra.valorPadraoPredefinido)
                .clamp(1.0, 50000000.0);
        final repasse = custo < total * 0.72 ? custo : total * 0.42;
        final encargos = total * 0.17;
        final platLiq = (total - repasse - encargos).clamp(0.0, total);
        return {
          'custo': repasse,
          'platLiq': platLiq,
          'final': total,
        };
      }
      final margemPct =
          (double.tryParse(margemCtrl.text.replaceAll(',', '.')) ??
                  regra.margemPlataformaPct)
              .clamp(0.0, 500.0);
      final taxaFixa =
          (double.tryParse(taxaCtrl.text.replaceAll(',', '.')) ?? regra.taxaFixa)
              .clamp(0.0, 500000.0);
      final custoAdm = custo * 0.08;
      final taxasOp = custo * 0.05;
      final tributos = custo * 0.09;
      final margemBruta = custo * (margemPct / 100.0) + taxaFixa;
      final platLiq = margemBruta - (custoAdm + taxasOp + tributos);
      final finalVal = custo + margemBruta;
      return {
        'custo': custo,
        'platLiq': platLiq,
        'final': finalVal,
      };
    }

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDlgState) {
            final prev = calcPreview();
            return AlertDialog(
              backgroundColor: OmniTheme.cardBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: OmniTheme.slateBorder),
              ),
              title: Text(
                '[${regra.tipoPessoa}] ${regra.titulo}',
                style: OmniTheme.heading(fontSize: 13.5, color: Colors.white),
              ),
              content: SizedBox(
                width: 440,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: OmniTheme.deepestBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: OmniTheme.slateBorder),
                        ),
                        child: Text(
                          'Valor Padrão Pré-definido: ${FormulariosService.formatarMoeda(regra.valorPadraoPredefinido)} · Origem: ${regra.origemCatalogo}',
                          style: OmniTheme.mono(
                            fontSize: 10.5,
                            color: OmniTheme.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('Componentes (Repasse + % + Taxa)'),
                            selected: !usarFixoLivre,
                            onSelected: (_) =>
                                setDlgState(() => usarFixoLivre = false),
                          ),
                          ChoiceChip(
                            label: const Text('Preço Fixo Final Livre (R\$)'),
                            selected: usarFixoLivre,
                            onSelected: (_) {
                              if (fixoLivreCtrl.text.trim().isEmpty) {
                                fixoLivreCtrl.text =
                                    prev['final']!.toStringAsFixed(2);
                              }
                              setDlgState(() => usarFixoLivre = true);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (usarFixoLivre) ...[
                        TextField(
                          controller: fixoLivreCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (_) => setDlgState(() {}),
                          style: OmniTheme.mono(
                            fontSize: 13,
                            color: OmniTheme.neonPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Preço Fixo Final Combinado (R\$ — Livre)',
                            hintText: 'Ex: 3500.00',
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      TextField(
                        controller: custoCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => setDlgState(() {}),
                        style: OmniTheme.mono(fontSize: 12, color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Custo Base Prestador (R\$)',
                        ),
                      ),
                      if (!usarFixoLivre) ...[
                        const SizedBox(height: 10),
                        TextField(
                          controller: margemCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (_) => setDlgState(() {}),
                          style: OmniTheme.mono(fontSize: 12, color: Colors.white),
                          decoration: const InputDecoration(
                            labelText: 'Margem Plataforma (% — editável livremente)',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: taxaCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (_) => setDlgState(() {}),
                          style: OmniTheme.mono(fontSize: 12, color: Colors.white),
                          decoration: const InputDecoration(
                            labelText: 'Taxa Operacional Fixa (R\$)',
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      TextField(
                        controller: obsCtrl,
                        style: OmniTheme.body(fontSize: 12, color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Observação do Acordo / Justificativa Admin',
                          hintText: 'Ex: Desconto comercial para acordo parcelado',
                        ),
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Molde Ativo no Catálogo',
                          style: OmniTheme.body(
                            fontSize: 12,
                            color: Colors.white,
                          ),
                        ),
                        value: ativoTemp,
                        activeColor: OmniTheme.neonPrimary,
                        onChanged: (v) => setDlgState(() => ativoTemp = v),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: OmniTheme.deepestBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: OmniTheme.slateBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              usarFixoLivre
                                  ? 'Prévia — Preço Fixo Livre Definido pelo Dono:'
                                  : 'Prévia — Cálculo Híbrido por Componentes (Urgência Média):',
                              style: OmniTheme.mono(
                                fontSize: 10.5,
                                color: OmniTheme.neonPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Prestador: ${FormulariosService.formatarMoeda(prev['custo']!)} · Plataforma Líq.: ${FormulariosService.formatarMoeda(prev['platLiq']!)} · Final: ${FormulariosService.formatarMoeda(prev['final']!)}',
                              style: OmniTheme.mono(
                                fontSize: 11,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () async {
                    await api.restaurarMoldePrecificacaoPadrao(regra.problemaId);
                    if (ctx.mounted) Navigator.of(ctx).pop();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Padrão pré-definido restaurado para "${regra.titulo}".',
                          ),
                          backgroundColor: OmniTheme.darkSurface,
                        ),
                      );
                    }
                  },
                  child: const Text('Restaurar Padrão'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: OmniTheme.neonPrimary,
                    foregroundColor: OmniTheme.darkBg,
                  ),
                  onPressed: () async {
                    final custo = double.tryParse(
                          custoCtrl.text.replaceAll(',', '.'),
                        ) ??
                        regra.custoPrestador;
                    final margemPct = double.tryParse(
                          margemCtrl.text.replaceAll(',', '.'),
                        ) ??
                        regra.margemPlataformaPct;
                    final taxaFixa = double.tryParse(
                          taxaCtrl.text.replaceAll(',', '.'),
                        ) ??
                        regra.taxaFixa;
                    final fixoVal = usarFixoLivre
                        ? (double.tryParse(
                              fixoLivreCtrl.text.replaceAll(',', '.'),
                            ) ??
                            0.0)
                        : 0.0;
                    await api.atualizarMoldePrecificacao(
                      RegraPrecificacaoMolde(
                        problemaId: regra.problemaId,
                        tipoPessoa: regra.tipoPessoa,
                        frenteId: regra.frenteId,
                        categoria16Id: regra.categoria16Id,
                        titulo: regra.titulo,
                        isCredito: regra.isCredito,
                        complexidade: regra.complexidade,
                        custoPrestador: custo,
                        margemPlataformaPct: margemPct,
                        taxaFixa: taxaFixa,
                        ativo: ativoTemp,
                        origemCatalogo: regra.origemCatalogo,
                        valorFixoPersonalizado: fixoVal,
                        modoPrecificacao:
                            usarFixoLivre && fixoVal > 0 ? 'FIXO_EDITADO' : 'COMPONENTES',
                        observacaoAdmin: obsCtrl.text,
                        valorPadraoBase: regra.valorPadraoPredefinido,
                      ),
                    );
                    if (ctx.mounted) Navigator.of(ctx).pop();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Precificação híbrida de "${regra.titulo}" salva e sincronizada.',
                          ),
                          backgroundColor: OmniTheme.emeraldBg,
                        ),
                      );
                    }
                  },
                  child: const Text('Salvar Regra'),
                ),
              ],
            );
          },
        );
      },
    );
    custoCtrl.dispose();
    margemCtrl.dispose();
    taxaCtrl.dispose();
    fixoLivreCtrl.dispose();
    obsCtrl.dispose();
  }

  Future<void> _abrirDialogoEditarServico(
    RecuperacaoEmpresarialApiService api,
    CatalogoServicoItem item,
  ) async {
    final valCtrl =
        TextEditingController(text: item.valorEstimado.toStringAsFixed(2));
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: OmniTheme.cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: OmniTheme.slateBorder),
        ),
        title: Text(
          item.tituloSolucao,
          style: OmniTheme.heading(fontSize: 13.5, color: Colors.white),
        ),
        content: SizedBox(
          width: 380,
          child: TextField(
            controller: valCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: OmniTheme.mono(fontSize: 13, color: OmniTheme.neonPrimary),
            decoration: const InputDecoration(
              labelText: 'Valor Estimado da Solução (R\$)',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: OmniTheme.neonPrimary,
              foregroundColor: OmniTheme.darkBg,
            ),
            onPressed: () async {
              final novoVal =
                  double.tryParse(valCtrl.text.replaceAll(',', '.')) ??
                      item.valorEstimado;
              await api.atualizarPrecoServicoCatalogo(item.id, novoVal);
              if (ctx.mounted) Navigator.of(ctx).pop();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Valor de "${item.tituloSolucao}" atualizado para ${FormulariosService.formatarMoeda(novoVal)}.',
                    ),
                    backgroundColor: OmniTheme.emeraldBg,
                  ),
                );
              }
            },
            child: const Text('Salvar Valor'),
          ),
        ],
      ),
    );
    valCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final api = context.watch<RecuperacaoEmpresarialApiService>();
    final transacoes = api.transacoesEscrow;
    final pendentes = api.parceiros
        .where((p) => p.status.toUpperCase() == 'PENDENTE')
        .length;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Cabeçalho & Visão Operacional
              FormulariosService.sectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.tune_rounded,
                              size: 20,
                              color: OmniTheme.neonPrimary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Painel de Governança, Parceiros & Escrow',
                              style: OmniTheme.heading(
                                fontSize: 16.5,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        Wrap(
                          spacing: 6,
                          children: PerfilVisaoOmni.values.map((perfil) {
                            final ativo = api.perfilVisaoAtivo == perfil;
                            return InkWell(
                              onTap: () => api.alternarPerfilVisao(perfil),
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: ativo
                                      ? OmniTheme.neonPrimary.withOpacity(0.16)
                                      : OmniTheme.inputBg,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: ativo
                                        ? OmniTheme.neonPrimary
                                        : OmniTheme.slateBorder,
                                  ),
                                ),
                                child: Text(
                                  perfil.rotulo,
                                  style: OmniTheme.mono(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: ativo
                                        ? OmniTheme.neonPrimary
                                        : OmniTheme.textMuted,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Parâmetros administrativos, margem comercial, homologação de parceiros solucionadores com validação Pix BACEN e custódia Escrow.',
                      style: OmniTheme.body(
                        fontSize: 12,
                        color: OmniTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Métricas Principais
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 620 ? 3 : 1;
                  const gap = 12.0;
                  final w = (constraints.maxWidth - gap * (cols - 1)) / cols;

                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      SizedBox(
                        width: w,
                        child: _kpiCard(
                          label: 'CASOS EM ATENDIMENTO',
                          valor: '${api.casos.length}',
                          sub: 'Esteira de reestruturação ativa',
                        ),
                      ),
                      SizedBox(
                        width: w,
                        child: _kpiCard(
                          label: 'RECEITA INTERMEDIADA',
                          valor: FormulariosService.formatarMoeda(
                            api.totalReceita,
                          ),
                          sub: 'Volume transacionado Escrow / MP',
                          destaqueNeon: true,
                        ),
                      ),
                      SizedBox(
                        width: w,
                        child: _kpiCard(
                          label: 'MARGEM & PARCEIROS',
                          valor:
                              '${api.margemPadrao.toStringAsFixed(0)}% · ${api.parceiros.length}',
                          sub: pendentes > 0
                              ? '$pendentes parceiro(s) aguardando aprovação'
                              : 'Rede credenciada sincronizada',
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),

              // Ajuste de Margem Comercial
              FormulariosService.sectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ajuste da Margem Comercial Administrativa',
                      style: OmniTheme.heading(
                        fontSize: 15,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Defina o percentual de margem comercial (10% a 50%) sincronizado entre Flutter/Express, Firebase RTDB e Ponte PHP.',
                      style: OmniTheme.body(
                        fontSize: 12,
                        color: OmniTheme.textMuted,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Divider(height: 1, color: OmniTheme.slateBorder),
                    const SizedBox(height: 16),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Margem Configurada:',
                                style: OmniTheme.body(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: OmniTheme.textPrimary,
                                ),
                              ),
                              Text(
                                '${_margemTemp.toStringAsFixed(0)}%',
                                style: OmniTheme.mono(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: OmniTheme.neonPrimary,
                                ),
                              ),
                            ],
                          ),
                          Slider(
                            value: _margemTemp,
                            min: 10,
                            max: 50,
                            divisions: 40,
                            activeColor: OmniTheme.neonPrimary,
                            inactiveColor: OmniTheme.slateBorder,
                            onChanged: (v) => setState(() => _margemTemp = v),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '10% (Mínima)',
                                style: OmniTheme.mono(
                                  fontSize: 10.5,
                                  color: OmniTheme.textMuted,
                                ),
                              ),
                              Text(
                                '25% (Padrão)',
                                style: OmniTheme.mono(
                                  fontSize: 10.5,
                                  color: OmniTheme.textMuted,
                                ),
                              ),
                              Text(
                                '50% (Máxima)',
                                style: OmniTheme.mono(
                                  fontSize: 10.5,
                                  color: OmniTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Wrap(
                            spacing: 12,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              FormulariosService.botaoNeonPrimario(
                                texto: 'Salvar Margem Administrativa',
                                icone: Icons.check_rounded,
                                onPressed: () => _salvar(api),
                              ),
                              if (_salvo)
                                Text(
                                  '✓ Atualizado & sincronizado!',
                                  style: OmniTheme.body(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: OmniTheme.emerald,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Matriz Editável de Precificação por Caso (PJ e PF)
              _buildSecaoMatrizPrecificacao(api),
              const SizedBox(height: 16),

              // Custódia Escrow & Repasses Financeiros
              FormulariosService.sectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.account_balance_wallet_outlined,
                          size: 19,
                          color: OmniTheme.neonPrimary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Custódia Escrow & Repasses Financeiros (${transacoes.length})',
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
                      'Retenção de valores pagos (RETIDO_ESCROW) com liberação controlada ao parceiro (LIBERADO_PARCEIRO) após execução.',
                      style: OmniTheme.body(
                        fontSize: 12,
                        color: OmniTheme.textMuted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1, color: OmniTheme.slateBorder),
                    const SizedBox(height: 12),
                    if (transacoes.isEmpty)
                      Text(
                        'Nenhuma transação financeira liquidada até o momento.',
                        style: OmniTheme.body(
                          fontSize: 12,
                          color: OmniTheme.textMuted,
                        ),
                      )
                    else
                      ...transacoes.map((t) {
                        final retido = t.status == 'RETIDO_ESCROW' ||
                            t.status == 'RETIDO_EM_GARANTIA';
                        final corStatus =
                            retido ? OmniTheme.amber : OmniTheme.emerald;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: OmniTheme.inputBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: OmniTheme.slateBorder),
                          ),
                          child: Wrap(
                            spacing: 12,
                            runSpacing: 10,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${t.protocolo} · ${t.empresaNome}',
                                    style: OmniTheme.body(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    api.isVisaoBlindada
                                        ? 'Total: ${FormulariosService.formatarMoeda(t.valorTotal)} · Meio: ${t.formaPagamento}'
                                        : 'Total: ${FormulariosService.formatarMoeda(t.valorTotal)} · Plataforma: ${FormulariosService.formatarMoeda(t.taxaPlataforma)} · Repasse: ${FormulariosService.formatarMoeda(t.valorLiquidoParceiro)}',
                                    style: OmniTheme.mono(
                                      fontSize: 11,
                                      color: OmniTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: corStatus.withOpacity(0.14),
                                      borderRadius: BorderRadius.circular(5),
                                      border: Border.all(
                                        color: corStatus.withOpacity(0.5),
                                      ),
                                    ),
                                    child: Text(
                                      t.status,
                                      style: OmniTheme.mono(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: corStatus,
                                      ),
                                    ),
                                  ),
                                  if (retido && !api.isVisaoBlindada)
                                    ElevatedButton.icon(
                                      onPressed: () =>
                                          api.liberarRepasseEscrow(t.protocolo),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: OmniTheme.emerald,
                                        foregroundColor: OmniTheme.darkBg,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 8,
                                        ),
                                      ),
                                      icon: const Icon(
                                        Icons.lock_open_rounded,
                                        size: 14,
                                      ),
                                      label: const Text(
                                        'Liberar Repasse',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Rede de Parceiros Credenciados & Chaves Pix
              FormulariosService.sectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.handshake_outlined,
                          size: 19,
                          color: OmniTheme.neonPrimary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Rede de Parceiros Credenciados (${api.parceiros.length})',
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
                      'Homologação de parceiros independentes com validação Módulo-11 (CPF/CNPJ) e chave Pix oficial (CPF, CNPJ, EMAIL, PHONE ou EVP).',
                      style: OmniTheme.body(
                        fontSize: 12,
                        color: OmniTheme.textMuted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1, color: OmniTheme.slateBorder),
                    const SizedBox(height: 14),

                    // Formulário Novo Parceiro
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: OmniTheme.deepestBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: OmniTheme.slateBorder),
                      ),
                      child: LayoutBuilder(
                        builder: (context, c) {
                          final cols = c.maxWidth >= 600 ? 2 : 1;
                          const gap = 10.0;
                          final w = (c.maxWidth - gap * (cols - 1)) / cols;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'CREDENCIAÇÃO DE NOVO PARCEIRO',
                                style: OmniTheme.heading(
                                  fontSize: 11,
                                  color: OmniTheme.neonPrimary,
                                  letterSpacing: 0.6,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: gap,
                                runSpacing: 10,
                                children: [
                                  SizedBox(
                                    width: w,
                                    child: TextField(
                                      controller: _parcNomeCtrl,
                                      style: OmniTheme.body(
                                          fontSize: 12, color: Colors.white),
                                      decoration: const InputDecoration(
                                        labelText: 'Razão Social / Nome *',
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: w,
                                    child: TextField(
                                      controller: _parcDocCtrl,
                                      style: OmniTheme.mono(
                                          fontSize: 12, color: Colors.white),
                                      decoration: const InputDecoration(
                                        labelText: 'CPF ou CNPJ *',
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: w,
                                    child: DropdownButtonFormField<String>(
                                      value: _parcCat,
                                      dropdownColor: OmniTheme.inputBg,
                                      style: OmniTheme.body(
                                          fontSize: 12, color: Colors.white),
                                      decoration: const InputDecoration(
                                        labelText: 'Categoria',
                                      ),
                                      items: const [
                                        DropdownMenuItem(
                                            value: 'ADVOCACIA',
                                            child: Text('Advocacia')),
                                        DropdownMenuItem(
                                            value: 'CONTABILIDADE',
                                            child: Text('Contabilidade')),
                                        DropdownMenuItem(
                                            value: 'CARTORIO',
                                            child: Text('Cartório')),
                                        DropdownMenuItem(
                                            value: 'FINANCEIRA',
                                            child: Text('Financeira / FIDC')),
                                        DropdownMenuItem(
                                            value: 'GESTOR',
                                            child: Text('Gestor de Crise')),
                                      ],
                                      onChanged: (v) {
                                        if (v != null) {
                                          setState(() => _parcCat = v);
                                        }
                                      },
                                    ),
                                  ),
                                  SizedBox(
                                    width: w,
                                    child: TextField(
                                      controller: _parcEspCtrl,
                                      style: OmniTheme.body(
                                          fontSize: 12, color: Colors.white),
                                      decoration: const InputDecoration(
                                        labelText: 'Especialidade',
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: w,
                                    child: DropdownButtonFormField<String>(
                                      value: _parcPixType,
                                      dropdownColor: OmniTheme.inputBg,
                                      style: OmniTheme.body(
                                          fontSize: 12, color: Colors.white),
                                      decoration: const InputDecoration(
                                        labelText: 'Tipo Chave Pix',
                                      ),
                                      items: const [
                                        DropdownMenuItem(
                                            value: 'CNPJ', child: Text('CNPJ')),
                                        DropdownMenuItem(
                                            value: 'CPF', child: Text('CPF')),
                                        DropdownMenuItem(
                                            value: 'EMAIL',
                                            child: Text('E-mail')),
                                        DropdownMenuItem(
                                            value: 'PHONE',
                                            child: Text('Telefone')),
                                        DropdownMenuItem(
                                            value: 'EVP',
                                            child: Text('Chave Aleatória EVP')),
                                      ],
                                      onChanged: (v) {
                                        if (v != null) {
                                          setState(() => _parcPixType = v);
                                        }
                                      },
                                    ),
                                  ),
                                  SizedBox(
                                    width: w,
                                    child: TextField(
                                      controller: _parcPixCtrl,
                                      style: OmniTheme.mono(
                                          fontSize: 12, color: Colors.white),
                                      decoration: const InputDecoration(
                                        labelText: 'Chave Pix (Opcional)',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (_erroParceiro != null) ...[
                                const SizedBox(height: 8),
                                Text(
                                  _erroParceiro!,
                                  style: OmniTheme.body(
                                    fontSize: 11.5,
                                    color: OmniTheme.rose,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                              Align(
                                alignment: Alignment.centerRight,
                                child: FormulariosService.botaoNeonPrimario(
                                  texto: 'Cadastrar Parceiro',
                                  icone: Icons.person_add_alt_1_outlined,
                                  onPressed: () => _registrarNovoParceiro(api),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Lista de Parceiros
                    if (api.parceiros.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: OmniTheme.inputBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: OmniTheme.slateBorder),
                        ),
                        child: Text(
                          'Nenhum parceiro homologado encontrado ainda. Utilize o formulário acima para credenciar um especialista.',
                          style: OmniTheme.body(
                            fontSize: 12,
                            color: OmniTheme.textMuted,
                          ),
                        ),
                      )
                    else
                      ...api.parceiros.map((p) {
                      final st = p.status.toUpperCase();
                      final cor = st == 'APROVADO'
                          ? OmniTheme.emerald
                          : (st == 'REJEITADO'
                              ? OmniTheme.rose
                              : OmniTheme.amber);
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: OmniTheme.inputBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: OmniTheme.slateBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.razaoSocialNome,
                                      style: OmniTheme.body(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                    Text(
                                      '${p.categoria} · Doc: ${p.documento} · Comissão: ${p.taxaComissaoPlataforma.toStringAsFixed(0)}%',
                                      style: OmniTheme.mono(
                                        fontSize: 10.5,
                                        color: OmniTheme.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: cor.withOpacity(0.14),
                                    borderRadius: BorderRadius.circular(5),
                                    border: Border.all(
                                      color: cor.withOpacity(0.5),
                                    ),
                                  ),
                                  child: Text(
                                    st,
                                    style: OmniTheme.mono(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: cor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              p.especialidade,
                              style: OmniTheme.body(
                                fontSize: 11.5,
                                color: OmniTheme.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  p.pixKey.isNotEmpty
                                      ? 'Pix (${p.pixKeyType}): ${p.pixKey}'
                                      : 'Pix não configurada',
                                  style: OmniTheme.mono(
                                    fontSize: 10.5,
                                    color: p.pixKey.isNotEmpty
                                        ? OmniTheme.neonPrimary
                                        : OmniTheme.amber,
                                  ),
                                ),
                                if (!api.isVisaoBlindada) ...[
                                  OutlinedButton(
                                    onPressed: () => _abrirDialogoPix(api, p),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: OmniTheme.neonPrimary,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                    ),
                                    child: const Text(
                                      'Configurar Pix',
                                      style: TextStyle(fontSize: 11),
                                    ),
                                  ),
                                  if (st != 'APROVADO')
                                    OutlinedButton(
                                      onPressed: () =>
                                          api.aprovarOuRejeitarParceiro(
                                        p.id,
                                        'APROVADO',
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: OmniTheme.emerald,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                      ),
                                      child: const Text(
                                        'Aprovar',
                                        style: TextStyle(fontSize: 11),
                                      ),
                                    ),
                                  if (st != 'REJEITADO')
                                    OutlinedButton(
                                      onPressed: () =>
                                          api.aprovarOuRejeitarParceiro(
                                        p.id,
                                        'REJEITADO',
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: OmniTheme.rose,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                      ),
                                      child: const Text(
                                        'Rejeitar',
                                        style: TextStyle(fontSize: 11),
                                      ),
                                    ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Governança de APIs do Servidor & Acesso ao Painel Web Admin
              FormulariosService.sectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.hub_outlined,
                              size: 19,
                              color: OmniTheme.neonPrimary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'APIs Ativas no Servidor PHP (Gratuitas vs Pagas)',
                              style: OmniTheme.heading(
                                fontSize: 15,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final uri = Uri.tryParse(
                              api.obterUrlPainelWebAdminComHandoff(),
                            );
                            if (uri != null) {
                              await launchUrl(
                                uri,
                                mode: LaunchMode.externalApplication,
                              );
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: OmniTheme.amber.withOpacity(0.55),
                            ),
                            foregroundColor: OmniTheme.amber,
                          ),
                          icon: const Icon(
                            Icons.open_in_new_rounded,
                            size: 15,
                          ),
                          label: const Text(
                            'Painel Web Admin (PHP)',
                            style: TextStyle(fontSize: 11.5),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Todas as chaves sensíveis e seleções de provedor são gerenciadas exclusivamente em painelRecuperacaoEmpresarial.php e executadas em recuperacaoEmpresarial-backend.php.',
                      style: OmniTheme.body(
                        fontSize: 11.5,
                        color: OmniTheme.textMuted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _apiChip('IA Diagnóstico', api.aiApiMode),
                        _apiChip('Tradução', api.translationApiMode),
                        _apiChip('Pagamentos', api.paymentApiMode),
                        _apiChip('Geolocalização', api.geoApiMode),
                        _apiChip('Voz (TTS)', api.ttsEngineMode),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Motor de Sintetização de Voz (TTS Gratuito pt-BR ou Pago Cloud)
              FormulariosService.sectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.record_voice_over_outlined,
                          size: 19,
                          color: OmniTheme.neonPrimary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Voz ao Vivo dos Andamentos (Gratuita pt-BR ou Paga Cloud)',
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
                      'A voz gratuita pt-BR vem pré-selecionada por padrão. Escolha entre perfis gratuitos do aparelho ou vozes pagas em nuvem (Google WaveNet/Neural2, OpenAI Nova/Onyx, ElevenLabs) com chaves protegidas no PHP.',
                      style: OmniTheme.body(
                        fontSize: 12,
                        color: OmniTheme.textMuted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: api.voiceCatalog.any(
                              (v) => v['id'] == api.selectedVoicePresetId)
                          ? api.selectedVoicePresetId
                          : 'free_pt_br_padrao',
                      isExpanded: true,
                      dropdownColor: OmniTheme.inputBg,
                      style: OmniTheme.body(fontSize: 12.5, color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Voz Ativa (Pré-selecionada: Gratuita pt-BR)',
                      ),
                      items: api.voiceCatalog.map((v) {
                        final id = (v['id'] ?? '').toString();
                        final label = (v['label'] ?? id).toString();
                        return DropdownMenuItem<String>(
                          value: id,
                          child: Text(label, overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          api.setTtsPresetVoice(val);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Switch(
                              value: !api.vozMutada,
                              activeColor: OmniTheme.neonPrimary,
                              onChanged: (v) => api.alternarMudoVoz(!v),
                            ),
                            Text(
                              api.vozMutada ? 'Voz Silenciada' : 'Voz ao Vivo Ativa',
                              style: OmniTheme.body(
                                fontSize: 12,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Switch(
                              value: api.beepAtivo,
                              activeColor: OmniTheme.emerald,
                              onChanged: (v) => api.alternarBeepVoz(v),
                            ),
                            Text(
                              'Alerta Sonoro Inicial',
                              style: OmniTheme.body(
                                fontSize: 12,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        OutlinedButton.icon(
                          onPressed: api.testarVozAoVivo,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: OmniTheme.neonPrimary,
                            side: BorderSide(
                              color: OmniTheme.neonPrimary.withOpacity(0.5),
                            ),
                          ),
                          icon: const Icon(Icons.volume_up_rounded, size: 15),
                          label: const Text(
                            'Testar Voz Agora',
                            style: TextStyle(fontSize: 11.5),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Motor de Tradução Global (Spinozza pré-definida & Multi-provedor)
              FormulariosService.sectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.translate_rounded,
                          size: 19,
                          color: OmniTheme.neonPrimary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Motor de Tradução Global (Spinozza Pré-definida & Multi-Provedor)',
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
                      'Spinozza vem pré-selecionada como motor principal no backend PHP (sem exigir arquivo PHP externo adicional). Regra Brasil (BR): zero tradução ou conversão monetária no fluxo padrão.',
                      style: OmniTheme.body(
                        fontSize: 12,
                        color: OmniTheme.textMuted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1, color: OmniTheme.slateBorder),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: const [
                        'spinozza',
                        'free_local',
                        'free_mymemory',
                        'free_libretranslate',
                        'paid_google',
                        'paid_deepl',
                        'paid_gemini',
                        'paid_openai',
                      ].contains(_translationModeTemp)
                          ? _translationModeTemp
                          : 'spinozza',
                      isExpanded: true,
                      dropdownColor: OmniTheme.inputBg,
                      style: OmniTheme.body(fontSize: 12.5, color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Provedor Ativo de Tradução',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'spinozza',
                          child: Text('Spinozza (Pré-definida · Neural Jurídico-Corporativo)'),
                        ),
                        DropdownMenuItem(
                          value: 'free_local',
                          child: Text('Local / Dicionário Corporativo Offline (Gratuito)'),
                        ),
                        DropdownMenuItem(
                          value: 'free_mymemory',
                          child: Text('MyMemory Translation API (Gratuito)'),
                        ),
                        DropdownMenuItem(
                          value: 'free_libretranslate',
                          child: Text('LibreTranslate Open-Source (Gratuito / Self-Hosted)'),
                        ),
                        DropdownMenuItem(
                          value: 'paid_google',
                          child: Text('Google Cloud Translation API (Pago)'),
                        ),
                        DropdownMenuItem(
                          value: 'paid_deepl',
                          child: Text('DeepL Pro / API (Pago)'),
                        ),
                        DropdownMenuItem(
                          value: 'paid_gemini',
                          child: Text('Gemini AI Translation (Pago via Servidor)'),
                        ),
                        DropdownMenuItem(
                          value: 'paid_openai',
                          child: Text('OpenAI Translation (Pago via Servidor)'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          setState(() => _translationModeTemp = v);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    LayoutBuilder(
                      builder: (context, c) {
                        final cols = c.maxWidth >= 600 ? 2 : 1;
                        const gap = 10.0;
                        final w = (c.maxWidth - gap * (cols - 1)) / cols;
                        return Wrap(
                          spacing: gap,
                          runSpacing: 10,
                          children: [
                            SizedBox(
                              width: w,
                              child: TextField(
                                controller: _spinozzaEndpointCtrl,
                                style: OmniTheme.mono(
                                  fontSize: 11.5,
                                  color: Colors.white,
                                ),
                                decoration: const InputDecoration(
                                  labelText: 'Endpoint Spinozza API (Opcional)',
                                  hintText: 'https://...',
                                ),
                              ),
                            ),
                            SizedBox(
                              width: w,
                              child: TextField(
                                controller: _spinozzaModelCtrl,
                                style: OmniTheme.mono(
                                  fontSize: 11.5,
                                  color: Colors.white,
                                ),
                                decoration: const InputDecoration(
                                  labelText: 'Modelo Spinozza',
                                  hintText: 'spinozza-translate-v2',
                                ),
                              ),
                            ),
                            SizedBox(
                              width: w,
                              child: TextField(
                                controller: _spinozzaKeyCtrl,
                                obscureText: true,
                                style: OmniTheme.mono(
                                  fontSize: 11.5,
                                  color: Colors.white,
                                ),
                                decoration: const InputDecoration(
                                  labelText: 'Chave Spinozza (enviada ao PHP)',
                                  hintText: 'Opcional · mantida no servidor',
                                ),
                              ),
                            ),
                            SizedBox(
                              width: w,
                              child: TextField(
                                controller: _libreEndpointCtrl,
                                style: OmniTheme.mono(
                                  fontSize: 11.5,
                                  color: Colors.white,
                                ),
                                decoration: const InputDecoration(
                                  labelText: 'Endpoint LibreTranslate',
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FormulariosService.botaoNeonPrimario(
                        texto: _salvandoTraducao
                            ? 'SALVANDO MOTOR...'
                            : 'Salvar Motor de Tradução no PHP',
                        icone: Icons.save_outlined,
                        carregando: _salvandoTraducao,
                        onPressed: () async {
                          setState(() => _salvandoTraducao = true);
                          final res = await api.salvarConfigTraducaoAdmin(
                            providerMode: _translationModeTemp,
                            spinozzaEndpointVal: _spinozzaEndpointCtrl.text,
                            spinozzaModelVal: _spinozzaModelCtrl.text,
                            spinozzaApiKeyVal: _spinozzaKeyCtrl.text,
                            libreEndpointVal: _libreEndpointCtrl.text,
                            libreApiKeyVal: _libreKeyCtrl.text,
                          );
                          if (!mounted) return;
                          setState(() => _salvandoTraducao = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                res['sucesso'] == true
                                    ? 'Provedor de tradução "${_translationModeTemp}" salvo com sucesso.'
                                    : (res['mensagem'] ?? 'Preferência salva localmente no app.')
                                        .toString(),
                              ),
                              backgroundColor: OmniTheme.darkSurface,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Ferramenta Isolada do Admin: Testar internacionalização
              Builder(
                builder: (_) {
                  final i18n = OmniI18nService.instance;
                  final testRes = i18n.lastAdminTestResult;
                  final profTest = OmniI18nService.profileFor(_testCountryCode);
                  return FormulariosService.sectionCard(
                    neonBorder: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.science_outlined,
                              size: 19,
                              color: OmniTheme.neonPrimary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Testar internacionalização (Sandbox Administrativo Isolado)',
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
                          'Simule qualquer país, endereço estrangeiro, conversão cambial, validação fiscal, notariado e leis de insolvência sem alterar o modo nativo Brasil (BR) dos usuários.',
                          style: OmniTheme.body(
                            fontSize: 12,
                            color: OmniTheme.textMuted,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Divider(height: 1, color: OmniTheme.slateBorder),
                        const SizedBox(height: 12),
                        OmniCountryFlagDropdown(
                          value: _testCountryCode,
                          label: 'País para Simulação Internacional',
                          onChanged: (val) =>
                              setState(() => _testCountryCode = val),
                        ),
                        const SizedBox(height: 10),
                        LayoutBuilder(
                          builder: (context, c) {
                            final cols = c.maxWidth >= 600 ? 2 : 1;
                            const gap = 10.0;
                            final w = (c.maxWidth - gap * (cols - 1)) / cols;
                            return Wrap(
                              spacing: gap,
                              runSpacing: 10,
                              children: [
                                SizedBox(
                                  width: w,
                                  child: TextField(
                                    controller: _testAddressCtrl,
                                    style: OmniTheme.body(
                                      fontSize: 12,
                                      color: Colors.white,
                                    ),
                                    decoration: const InputDecoration(
                                      labelText: 'Endereço Simulado',
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: w,
                                  child: TextField(
                                    controller: _testCityCtrl,
                                    style: OmniTheme.body(
                                      fontSize: 12,
                                      color: Colors.white,
                                    ),
                                    decoration: const InputDecoration(
                                      labelText: 'Cidade',
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: w,
                                  child: TextField(
                                    controller: _testRegionCtrl,
                                    style: OmniTheme.mono(
                                      fontSize: 12,
                                      color: Colors.white,
                                    ),
                                    decoration: InputDecoration(
                                      labelText: profTest.regionLabel,
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: w,
                                  child: TextField(
                                    controller: _testPostalCtrl,
                                    style: OmniTheme.mono(
                                      fontSize: 12,
                                      color: Colors.white,
                                    ),
                                    decoration: InputDecoration(
                                      labelText: profTest.postalLabel,
                                      hintText: profTest.postalPlaceholder,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            FormulariosService.botaoNeonPrimario(
                              texto: i18n.adminTesting
                                  ? 'EXECUTANDO SIMULAÇÃO...'
                                  : 'Testar internacionalização',
                              icone: Icons.play_arrow_rounded,
                              carregando: i18n.adminTesting,
                              onPressed: () => api.runAdminI18nTest(
                                countryCode: _testCountryCode,
                                streetAddress: _testAddressCtrl.text,
                                city: _testCityCtrl.text,
                                region: _testRegionCtrl.text,
                                postalCode: _testPostalCtrl.text,
                              ),
                            ),
                            if (testRes != null)
                              OutlinedButton.icon(
                                onPressed: api.clearAdminI18nTest,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: OmniTheme.textSecondary,
                                  side: const BorderSide(
                                    color: OmniTheme.slateBorder,
                                  ),
                                ),
                                icon: const Icon(Icons.clear_rounded, size: 15),
                                label: const Text('Limpar Resultado'),
                              ),
                          ],
                        ),
                        if (testRes != null) ...[
                          const SizedBox(height: 14),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: OmniTheme.deepestBg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: OmniTheme.neonPrimary.withOpacity(0.45),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${testRes.country.flag} ${testRes.country.namePt} (${testRes.country.code} · ${testRes.country.languageCode}) — Motor: ${testRes.providerUsed}',
                                  style: OmniTheme.heading(
                                    fontSize: 13,
                                    color: OmniTheme.neonPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Endereço Testado: ${testRes.testedAddress}\nMoeda & Valor Exemplo (R\$ 15.000): ${testRes.formattedSampleAmount}\nData Regional: ${testRes.formattedSampleDate}\nTax ID Local: ${testRes.country.taxIdLabel} (Ex: ${testRes.country.taxIdHint})',
                                  style: OmniTheme.mono(
                                    fontSize: 11,
                                    color: OmniTheme.textSecondary,
                                    height: 1.45,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'UI Traduzida: ${testRes.sampleUiTranslated}',
                                  style: OmniTheme.body(
                                    fontSize: 11.5,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Notariado: ${testRes.country.notarialAuthorityTitle} — ${testRes.country.notarialNatureDescription}',
                                  style: OmniTheme.body(
                                    fontSize: 11,
                                    color: OmniTheme.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Lei de Insolvência: ${testRes.country.insolvencyStatute} | Privacidade: ${testRes.country.dataPrivacyStatute} | Foro: ${testRes.country.disputeForum}',
                                  style: OmniTheme.body(
                                    fontSize: 11,
                                    color: OmniTheme.emerald,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Cláusula Adaptada: ${testRes.sampleLegalTranslated}',
                                  style: OmniTheme.body(
                                    fontSize: 11,
                                    color: OmniTheme.textMuted,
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

              // Assistente de Ajuda Inteligente, Autoexecução Contextual & Voz (WP Admin)
              _buildHelpAssistantAdminCard(api),
              const SizedBox(height: 16),

              // Central Universal de Hardwares & Divulgação Institucional Multicanal (Dono)
              FormulariosService.sectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.hub_rounded,
                          size: 19,
                          color: OmniTheme.neonPrimary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Periféricos, Impressão & Divulgação Institucional do Dono',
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
                      'Gerencie impressoras térmicas/A4, balanças, pinpads (com aviso de falha em Voz/Texto) e publique comunicados institucionais multicanal ou via compartilhamento nativo do celular.',
                      style: OmniTheme.body(
                        fontSize: 12,
                        color: OmniTheme.textMuted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => showRecHardwareCenterModal(context),
                          icon: const Icon(Icons.devices_other_rounded, size: 17),
                          label: const Text('Central de Hardwares & Periféricos'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => showRecOwnerMarketingSheet(context),
                          icon: const Icon(Icons.campaign_rounded, size: 17, color: OmniTheme.neonPrimary),
                          label: const Text('Divulgação Institucional do Dono (Multi-Canais)'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Configuração de Domínio / Servidor Backend (HTTP/HTTPS Cache)
              const BackendDomainConfigCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _apiChip(String titulo, String modo) {
    final pago = modo.startsWith('paid');
    final cor = pago ? OmniTheme.amber : OmniTheme.emerald;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: OmniTheme.inputBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: cor.withOpacity(0.45)),
      ),
      child: Text(
        '$titulo: $modo',
        style: OmniTheme.mono(fontSize: 10.5, color: cor),
      ),
    );
  }

  Widget _kpiCard({
    required String label,
    required String valor,
    required String sub,
    bool destaqueNeon = false,
  }) {
    return FormulariosService.sectionCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: OmniTheme.heading(
              fontSize: 11,
              color: OmniTheme.textMuted,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            valor,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: OmniTheme.mono(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: destaqueNeon ? OmniTheme.neonPrimary : Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: OmniTheme.body(fontSize: 10.5, color: OmniTheme.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildSecaoMatrizPrecificacao(RecuperacaoEmpresarialApiService api) {
    final todas = api.regrasPrecificacao.values.toList();
    final editadasCount = todas.where((r) => r.isPersonalizado).length;
    final qNorm = normalizarBusca(_buscaMoldeAdmin);
    final filtradas = todas.where((r) {
      if (_filtroTipoMolde == 'PJ' || _filtroTipoMolde == 'PF') {
        if (r.tipoPessoa.toUpperCase() != _filtroTipoMolde) return false;
      } else if (_filtroTipoMolde == 'LEGADO') {
        if (r.origemCatalogo.toUpperCase() != 'LEGADO_16') return false;
      } else if (_filtroTipoMolde == 'EDITADOS') {
        if (!r.isPersonalizado) return false;
      }
      if (qNorm.isNotEmpty) {
        final alvo = normalizarBusca(
          '${r.titulo} ${r.frenteId} ${r.problemaId} ${r.categoria16Id}',
        );
        if (!alvo.contains(qNorm)) return false;
      }
      return true;
    }).toList();

    return FormulariosService.sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.price_change_outlined,
                size: 19,
                color: OmniTheme.neonPrimary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Precificação Híbrida (WP Admin) — PJ, PF & Legado (${filtradas.length}/${todas.length} · $editadasCount editado(s))',
                  style: OmniTheme.heading(fontSize: 15, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Cada problema selecionável (PJ, PF e 16 categorias legadas) já nasce com valor padrão pré-definido aplicado automaticamente no diagnóstico e checkout. Aqui você pode ajustar livremente componentes ou fixar um preço final único de acordo, ou restaurar o padrão a qualquer instante.',
            style: OmniTheme.body(fontSize: 12, color: OmniTheme.textMuted),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, c) {
              final isNarrow = c.maxWidth < 680;
              final chips = Wrap(
                spacing: 6,
                runSpacing: 6,
                children: ['TODOS', 'PJ', 'PF', 'LEGADO', 'EDITADOS'].map((tp) {
                  final ativo = _filtroTipoMolde == tp;
                  return InkWell(
                    onTap: () => setState(() => _filtroTipoMolde = tp),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: ativo
                            ? OmniTheme.neonPrimary.withOpacity(0.16)
                            : OmniTheme.inputBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: ativo
                              ? OmniTheme.neonPrimary
                              : OmniTheme.slateBorder,
                        ),
                      ),
                      child: Text(
                        tp,
                        style: OmniTheme.mono(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color:
                              ativo ? OmniTheme.neonPrimary : OmniTheme.textMuted,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
              final buscaField = SizedBox(
                width: isNarrow ? double.infinity : 260,
                child: TextField(
                  onChanged: (v) => setState(() => _buscaMoldeAdmin = v),
                  style: OmniTheme.body(fontSize: 12, color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: 'Filtrar caso por nome ou ID...',
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      size: 16,
                      color: OmniTheme.textMuted,
                    ),
                  ),
                ),
              );
              if (isNarrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [chips, const SizedBox(height: 10), buscaField],
                );
              }
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: chips),
                  const SizedBox(width: 12),
                  buscaField,
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          Container(
            constraints: const BoxConstraints(maxHeight: 400),
            decoration: BoxDecoration(
              color: OmniTheme.deepestBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: OmniTheme.slateBorder),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: filtradas.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, color: OmniTheme.slateBorder),
              itemBuilder: (_, idx) {
                final r = filtradas[idx];
                final sim = api.calcularPrecificacaoPorMolde(
                  r.problemaId,
                  'MEDIA',
                  r.complexidade,
                  categoriaIdFallback: r.categoria16Id,
                );
                final isLegado = r.origemCatalogo.toUpperCase() == 'LEGADO_16';
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: r.tipoPessoa == 'PF'
                                        ? OmniTheme.purple.withOpacity(0.18)
                                        : OmniTheme.neonPrimary.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    r.tipoPessoa,
                                    style: OmniTheme.mono(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      color: r.tipoPessoa == 'PF'
                                          ? OmniTheme.purple
                                          : OmniTheme.neonPrimary,
                                    ),
                                  ),
                                ),
                                if (isLegado)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: OmniTheme.amberBg,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'LEGADO 16',
                                      style: OmniTheme.mono(
                                        fontSize: 9,
                                        color: OmniTheme.amber,
                                      ),
                                    ),
                                  ),
                                if (r.isPersonalizado)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: OmniTheme.emeraldBg,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      r.modoPrecificacao == 'FIXO_EDITADO'
                                          ? 'FIXO LIVRE'
                                          : 'EDITADO',
                                      style: OmniTheme.mono(
                                        fontSize: 9,
                                        color: OmniTheme.emerald,
                                      ),
                                    ),
                                  ),
                                if (r.isCredito)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: OmniTheme.amberBg,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'CRÉDITO',
                                      style: OmniTheme.mono(
                                        fontSize: 9,
                                        color: OmniTheme.amber,
                                      ),
                                    ),
                                  ),
                                Text(
                                  r.titulo,
                                  style: OmniTheme.body(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Padrão: ${FormulariosService.formatarMoeda(r.valorPadraoPredefinido)} · Prestador: ${FormulariosService.formatarMoeda(sim.custoPrestador)} · Final Ativo: ${FormulariosService.formatarMoeda(sim.valorFinal)}${r.observacaoAdmin.isNotEmpty ? ' · Obs: ${r.observacaoAdmin}' : ''}',
                              style: OmniTheme.mono(
                                fontSize: 10.5,
                                color: OmniTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Wrap(
                        spacing: 6,
                        children: [
                          if (r.isPersonalizado)
                            OutlinedButton.icon(
                              onPressed: () =>
                                  api.restaurarMoldePrecificacaoPadrao(
                                r.problemaId,
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: OmniTheme.amber,
                                side: BorderSide(
                                  color: OmniTheme.amber.withOpacity(0.45),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 6,
                                ),
                              ),
                              icon: const Icon(Icons.restore_rounded, size: 14),
                              label: const Text(
                                'Restaurar',
                                style: TextStyle(fontSize: 11),
                              ),
                            ),
                          OutlinedButton.icon(
                            onPressed: () => _abrirDialogoEditarMolde(api, r),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: OmniTheme.neonPrimary,
                              side: BorderSide(
                                color: OmniTheme.neonPrimary.withOpacity(0.45),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                            ),
                            icon: const Icon(Icons.edit_outlined, size: 14),
                            label: const Text(
                              'Editar Híbrido',
                              style: TextStyle(fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          if (api.catalogoServicos.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'Soluções do Catálogo de Parceiros Homologados (${api.catalogoServicos.length})',
              style: OmniTheme.heading(fontSize: 13, color: OmniTheme.sky),
            ),
            const SizedBox(height: 6),
            ...api.catalogoServicos.map(
              (srv) => Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: OmniTheme.deepestBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: OmniTheme.slateBorder),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            srv.tituloSolucao,
                            style: OmniTheme.body(
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${srv.categoria} · ${FormulariosService.formatarMoeda(srv.valorEstimado)}',
                            style: OmniTheme.mono(
                              fontSize: 10.5,
                              color: OmniTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _abrirDialogoEditarServico(api, srv),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: OmniTheme.sky,
                        side: BorderSide(color: OmniTheme.sky.withOpacity(0.45)),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                      ),
                      icon: const Icon(Icons.edit_outlined, size: 14),
                      label: const Text('Editar Valor', style: TextStyle(fontSize: 11)),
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

  Widget _buildHelpAssistantAdminCard(RecuperacaoEmpresarialApiService api) {
    final providers = api.helpAiProviders.isNotEmpty
        ? api.helpAiProviders
        : PonteAssistenteAjudaService.defaultAiProviders;
    final providerVal =
        providers.any((p) => p['id'] == _helpAiProviderTemp)
            ? _helpAiProviderTemp
            : providers.first['id'].toString();
    final voiceVal = api.voiceCatalog.any((v) => v['id'] == _helpVoicePresetTemp)
        ? _helpVoicePresetTemp
        : 'free_pt_br_padrao';

    return FormulariosService.sectionCard(
      neonBorder: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.support_agent_rounded,
                size: 20,
                color: OmniTheme.neonPrimary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Assistente de Ajuda Inteligente, Autoexecução & Voz (WP Admin)',
                  style: OmniTheme.heading(fontSize: 15, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Quando a caixa mestre estiver desmarcada, o botão e chat de ajuda ficam 100% ocultos no app e bloqueados no servidor PHP. A voz de boas-vindas e o botão alto-falante seguem sua caixa independente.',
            style: OmniTheme.body(fontSize: 12, color: OmniTheme.textMuted),
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Ativar Assistente de Ajuda Inteligente (Caixa Mestre)',
              style: OmniTheme.body(fontSize: 12.5, color: Colors.white),
            ),
            value: _helpAssistantEnabledTemp,
            activeColor: OmniTheme.neonPrimary,
            onChanged: (v) => setState(() => _helpAssistantEnabledTemp = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Ativar Voz do Assistente (Boas-vindas e Alto-falante)',
              style: OmniTheme.body(fontSize: 12.5, color: Colors.white),
            ),
            value: _helpVoiceEnabledTemp,
            activeColor: OmniTheme.emerald,
            onChanged: (v) => setState(() => _helpVoiceEnabledTemp = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Permitir Autoexecução de Ações na Tela',
              style: OmniTheme.body(fontSize: 12.5, color: Colors.white),
            ),
            value: _helpAutoexecEnabledTemp,
            activeColor: OmniTheme.sky,
            onChanged: (v) => setState(() => _helpAutoexecEnabledTemp = v),
          ),
          const Divider(height: 16, color: OmniTheme.slateBorder),
          DropdownButtonFormField<String>(
            value: providerVal,
            isExpanded: true,
            dropdownColor: OmniTheme.inputBg,
            style: OmniTheme.body(fontSize: 12.5, color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Provedor de IA do Assistente (Gratuito vs Pago)',
            ),
            items: providers
                .map(
                  (p) => DropdownMenuItem<String>(
                    value: p['id'].toString(),
                    child: Text(
                      p['label'].toString(),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) {
                final found = providers.firstWhere(
                  (e) => e['id'].toString() == v,
                  orElse: () => providers.first,
                );
                setState(() {
                  _helpAiProviderTemp = v;
                  _helpAiModelCtrl.text = (found['model'] ?? '').toString();
                });
              }
            },
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _helpAiModelCtrl,
            style: OmniTheme.mono(fontSize: 12, color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Modelo Selecionado no Servidor PHP',
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: voiceVal,
            isExpanded: true,
            dropdownColor: OmniTheme.inputBg,
            style: OmniTheme.body(fontSize: 12.5, color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Voz do Assistente (Gratuita Nativa vs Paga Cloud)',
            ),
            items: api.voiceCatalog
                .map(
                  (v) => DropdownMenuItem<String>(
                    value: v['id'].toString(),
                    child: Text(
                      v['label'].toString(),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _helpVoicePresetTemp = v);
            },
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              SizedBox(
                width: 190,
                child: DropdownButtonFormField<String>(
                  value: const ['pt-BR', 'en-US', 'es-ES']
                          .contains(_helpVoiceLangTemp)
                      ? _helpVoiceLangTemp
                      : 'pt-BR',
                  dropdownColor: OmniTheme.inputBg,
                  style: OmniTheme.body(fontSize: 12, color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Idioma da Voz'),
                  items: const [
                    DropdownMenuItem(value: 'pt-BR', child: Text('pt-BR')),
                    DropdownMenuItem(value: 'en-US', child: Text('en-US')),
                    DropdownMenuItem(value: 'es-ES', child: Text('es-ES')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _helpVoiceLangTemp = v);
                  },
                ),
              ),
              SizedBox(
                width: 190,
                child: DropdownButtonFormField<String>(
                  value: const ['0.85', '1.0', '1.15']
                          .contains(_helpVoiceRateTemp)
                      ? _helpVoiceRateTemp
                      : '1.0',
                  dropdownColor: OmniTheme.inputBg,
                  style: OmniTheme.body(fontSize: 12, color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Velocidade'),
                  items: const [
                    DropdownMenuItem(value: '0.85', child: Text('0.85x Didática')),
                    DropdownMenuItem(value: '1.0', child: Text('1.0x Normal')),
                    DropdownMenuItem(value: '1.15', child: Text('1.15x Dinâmica')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _helpVoiceRateTemp = v);
                  },
                ),
              ),
              SizedBox(
                width: 220,
                child: DropdownButtonFormField<String>(
                  value: const ['rigoroso', 'equilibrado']
                          .contains(_helpStrictModeTemp)
                      ? _helpStrictModeTemp
                      : 'rigoroso',
                  dropdownColor: OmniTheme.inputBg,
                  style: OmniTheme.body(fontSize: 12, color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Rigor'),
                  items: const [
                    DropdownMenuItem(
                        value: 'rigoroso', child: Text('Rigoroso')),
                    DropdownMenuItem(
                        value: 'equilibrado', child: Text('Equilibrado')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _helpStrictModeTemp = v);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              SizedBox(
                width: 200,
                child: TextField(
                  controller: _helpGroqKeyCtrl,
                  obscureText: true,
                  style: OmniTheme.mono(fontSize: 11.5, color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Groq API Key (Servidor PHP)',
                  ),
                ),
              ),
              SizedBox(
                width: 200,
                child: TextField(
                  controller: _helpOpenRouterKeyCtrl,
                  obscureText: true,
                  style: OmniTheme.mono(fontSize: 11.5, color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'OpenRouter API Key (Servidor PHP)',
                  ),
                ),
              ),
              SizedBox(
                width: 200,
                child: TextField(
                  controller: _helpAnthropicKeyCtrl,
                  obscureText: true,
                  style: OmniTheme.mono(fontSize: 11.5, color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Anthropic API Key (Servidor PHP)',
                  ),
                ),
              ),
              SizedBox(
                width: 200,
                child: TextField(
                  controller: _helpDeepseekKeyCtrl,
                  obscureText: true,
                  style: OmniTheme.mono(fontSize: 11.5, color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'DeepSeek API Key (Servidor PHP)',
                  ),
                ),
              ),
              SizedBox(
                width: 200,
                child: TextField(
                  controller: _helpHfKeyCtrl,
                  obscureText: true,
                  style: OmniTheme.mono(fontSize: 11.5, color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'HuggingFace Token (Servidor PHP)',
                  ),
                ),
              ),
              SizedBox(
                width: 200,
                child: TextField(
                  controller: _helpAzureTtsKeyCtrl,
                  obscureText: true,
                  style: OmniTheme.mono(fontSize: 11.5, color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Azure Speech TTS Key',
                  ),
                ),
              ),
              SizedBox(
                width: 160,
                child: TextField(
                  controller: _helpAzureTtsRegionCtrl,
                  style: OmniTheme.mono(fontSize: 11.5, color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Azure Region',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerRight,
            child: FormulariosService.botaoNeonPrimario(
              texto: _salvandoAssistente
                  ? 'SALVANDO...'
                  : 'Salvar Assistente & Voz no PHP',
              icone: Icons.save_rounded,
              carregando: _salvandoAssistente,
              onPressed: () async {
                setState(() => _salvandoAssistente = true);
                final payload = <String, dynamic>{
                  'help_assistant_enabled': _helpAssistantEnabledTemp ? '1' : '0',
                  'help_voice_enabled': _helpVoiceEnabledTemp ? '1' : '0',
                  'help_autoexec_enabled': _helpAutoexecEnabledTemp ? '1' : '0',
                  'help_ai_mode': _helpAiProviderTemp.startsWith('paid_')
                      ? 'paid'
                      : 'free',
                  'help_ai_provider': _helpAiProviderTemp,
                  'help_ai_model': _helpAiModelCtrl.text.trim(),
                  'help_voice_mode': _helpVoicePresetTemp.startsWith('paid_')
                      ? 'paid'
                      : 'free',
                  'help_voice_preset': _helpVoicePresetTemp,
                  'help_voice_lang': _helpVoiceLangTemp,
                  'help_voice_rate': _helpVoiceRateTemp,
                  'help_strict_mode': _helpStrictModeTemp,
                  'azure_tts_region': _helpAzureTtsRegionCtrl.text.trim(),
                  if (_helpGroqKeyCtrl.text.trim().isNotEmpty)
                    'groq_api_key': _helpGroqKeyCtrl.text.trim(),
                  if (_helpOpenRouterKeyCtrl.text.trim().isNotEmpty)
                    'openrouter_api_key': _helpOpenRouterKeyCtrl.text.trim(),
                  if (_helpAnthropicKeyCtrl.text.trim().isNotEmpty)
                    'anthropic_api_key': _helpAnthropicKeyCtrl.text.trim(),
                  if (_helpDeepseekKeyCtrl.text.trim().isNotEmpty)
                    'deepseek_api_key': _helpDeepseekKeyCtrl.text.trim(),
                  if (_helpHfKeyCtrl.text.trim().isNotEmpty)
                    'hf_api_key': _helpHfKeyCtrl.text.trim(),
                  if (_helpAzureTtsKeyCtrl.text.trim().isNotEmpty)
                    'azure_tts_api_key': _helpAzureTtsKeyCtrl.text.trim(),
                };
                final res = await api.saveAssistenteAdminConfig(payload);
                if (!mounted) return;
                setState(() => _salvandoAssistente = false);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      (res['mensagem'] ??
                              res['error'] ??
                              'Configuração salva no servidor.')
                          .toString(),
                    ),
                    backgroundColor: res['sucesso'] == true
                        ? OmniTheme.emeraldBg
                        : OmniTheme.rose,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
