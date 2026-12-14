import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../data/catalogo_problemas_data.dart';
import '../models/omni_models.dart';
import '../theme/omni_theme.dart';
import '../tools/formularios_service.dart';
import '../tools/recuperacao_empresarial_api_service.dart';
import '../services/inteligence_hardwares_service.dart';
import '../services/inteligence_marketing_service.dart';

class GestaoCriseHubScreen extends StatefulWidget {
  const GestaoCriseHubScreen({super.key});

  @override
  State<GestaoCriseHubScreen> createState() => _GestaoCriseHubScreenState();
}

class _GestaoCriseHubScreenState extends State<GestaoCriseHubScreen> {
  String _busca = '';
  String _filtroStatus = 'TODOS';
  String? _protocoloSelecionado;
  bool _mobileMostrandoDetalhe = false;
  String? _parceiroMatchSelecionado;
  final TextEditingController _notaCtrl = TextEditingController();

  @override
  void dispose() {
    _notaCtrl.dispose();
    super.dispose();
  }

  void _copiarProtocolo(String protocolo) {
    Clipboard.setData(ClipboardData(text: protocolo));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Protocolo $protocolo copiado.'),
        backgroundColor: OmniTheme.darkSurface,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final api = context.watch<RecuperacaoEmpresarialApiService>();
    final casosFiltrados = api.casos.where((c) {
      final q = _busca.toLowerCase();
      final matchBusca = q.isEmpty ||
          c.protocolo.toLowerCase().contains(q) ||
          c.empresa.razaoSocial.toLowerCase().contains(q) ||
          c.categoriaNome.toLowerCase().contains(q);
      final matchStatus =
          _filtroStatus == 'TODOS' || c.status.codigo == _filtroStatus;
      return matchBusca && matchStatus;
    }).toList();

    CasoRecuperacao? casoSelecionado;
    if (casosFiltrados.isNotEmpty) {
      casoSelecionado = casosFiltrados.firstWhere(
        (c) => c.protocolo == _protocoloSelecionado,
        orElse: () => casosFiltrados.first,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isSplit = constraints.maxWidth >= 900;

        if (!isSplit && _mobileMostrandoDetalhe && casoSelecionado != null) {
          return Column(
            children: [
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: const BoxDecoration(
                  color: OmniTheme.headerBg,
                  border: Border(
                    bottom: BorderSide(color: OmniTheme.slateBorder),
                  ),
                ),
                child: Row(
                  children: [
                    TextButton.icon(
                      onPressed: () =>
                          setState(() => _mobileMostrandoDetalhe = false),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        size: 16,
                        color: OmniTheme.neonPrimary,
                      ),
                      label: Text(
                        'Voltar para Lista de Casos',
                        style: OmniTheme.body(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: OmniTheme.neonPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(14),
                  child: _buildDetalheCaso(api, casoSelecionado),
                ),
              ),
            ],
          );
        }

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeaderFiltros(api.casos.length, constraints.maxWidth),
                  const SizedBox(height: 18),
                  if (isSplit)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: _buildListaCasos(
                            api,
                            casosFiltrados,
                            casoSelecionado,
                            isSplit: true,
                          ),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          flex: 7,
                          child: casoSelecionado != null
                              ? _buildDetalheCaso(api, casoSelecionado)
                              : _buildEmptyDetalhe(api),
                        ),
                      ],
                    )
                  else
                    _buildListaCasos(
                      api,
                      casosFiltrados,
                      casoSelecionado,
                      isSplit: false,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeaderFiltros(int totalCasos, double maxWidth) {
    final isNarrow = maxWidth < 740;

    final titulo = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.show_chart_rounded,
              size: 20,
              color: OmniTheme.neonPrimary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Casos & Ordens de Serviço (PJ e PF)',
                style: OmniTheme.heading(fontSize: 17, color: Colors.white),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Controle de ponta a ponta dos protocolos (Pessoa Jurídica e Pessoa Física) em atendimento, transição dos 16 status e esteira de prestadores parceiros.',
          style: OmniTheme.body(fontSize: 12, color: OmniTheme.textMuted),
        ),
      ],
    );

    final filtros = Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        SizedBox(
          width: isNarrow ? double.infinity : 230,
          child: TextField(
            onChanged: (v) => setState(() => _busca = v),
            style: OmniTheme.body(fontSize: 12),
            decoration: const InputDecoration(
              hintText: 'Buscar protocolo, empresa...',
              prefixIcon: Icon(
                Icons.search_rounded,
                size: 18,
                color: OmniTheme.textMuted,
              ),
            ),
          ),
        ),
        SizedBox(
          width: isNarrow ? double.infinity : 210,
          child: DropdownButtonFormField<String>(
            value: _filtroStatus,
            isExpanded: true,
            dropdownColor: OmniTheme.inputBg,
            style: OmniTheme.body(fontSize: 12, color: Colors.white),
            decoration: const InputDecoration(),
            items: [
              DropdownMenuItem(
                value: 'TODOS',
                child: Text('Todos os Status ($totalCasos)'),
              ),
              ...StatusCaso.values.map(
                (st) => DropdownMenuItem(
                  value: st.codigo,
                  child: Text(st.rotulo, overflow: TextOverflow.ellipsis),
                ),
              ),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _filtroStatus = v);
            },
          ),
        ),
        OutlinedButton.icon(
          onPressed: () => showRecOwnerMarketingSheet(context),
          icon: const Icon(Icons.campaign_rounded, size: 16, color: OmniTheme.neonPrimary),
          label: Text(
            'Divulgar & Compartilhar',
            style: OmniTheme.body(fontSize: 12, fontWeight: FontWeight.w700, color: OmniTheme.neonPrimary),
          ),
        ),
        OutlinedButton.icon(
          onPressed: () => showRecHardwareCenterModal(context),
          icon: const Icon(Icons.print_rounded, size: 16, color: OmniTheme.neonPrimary),
          label: Text(
            'Central de Hardwares',
            style: OmniTheme.body(fontSize: 12, fontWeight: FontWeight.w700, color: OmniTheme.neonPrimary),
          ),
        ),
      ],
    );

    return FormulariosService.sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          isNarrow
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [titulo, const SizedBox(height: 14), filtros],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: titulo),
                    const SizedBox(width: 16),
                    filtros,
                  ],
                ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: OmniTheme.slateBorder),
          const SizedBox(height: 10),
          Builder(
            builder: (context) {
              final api = context.watch<RecuperacaoEmpresarialApiService>();
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        api.isVisaoBlindada
                            ? Icons.visibility_off_outlined
                            : Icons.verified_user_outlined,
                        size: 15,
                        color: api.isVisaoBlindada
                            ? OmniTheme.amber
                            : OmniTheme.neonPrimary,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          api.isVisaoBlindada
                              ? 'Blindagem de Identidade Ativa (Visão Empresa)'
                              : 'Modo Operação Admin (Distribuição, Match & Escrow)',
                          style: OmniTheme.body(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: api.isVisaoBlindada
                                ? OmniTheme.amber
                                : OmniTheme.textSecondary,
                          ),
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
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildListaCasos(
    RecuperacaoEmpresarialApiService api,
    List<CasoRecuperacao> casosFiltrados,
    CasoRecuperacao? casoSelecionado, {
    required bool isSplit,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CASOS EM ANDAMENTO (${casosFiltrados.length})',
          style: OmniTheme.heading(
            fontSize: 11.5,
            color: OmniTheme.textMuted,
            letterSpacing: 0.7,
          ),
        ),
        const SizedBox(height: 10),
        if (casosFiltrados.isEmpty)
          FormulariosService.sectionCard(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Nenhum caso registrado ou localizado com os critérios atuais.',
                      textAlign: TextAlign.center,
                      style: OmniTheme.body(
                        fontSize: 12,
                        color: OmniTheme.textMuted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FormulariosService.botaoNeonPrimario(
                      texto: 'Iniciar Novo Caso de Crise',
                      icone: Icons.add_circle_outline_rounded,
                      onPressed: api.iniciarNovoCaso,
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          ...casosFiltrados.map((caso) {
            final isSel =
                isSplit && casoSelecionado?.protocolo == caso.protocolo;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: () {
                  setState(() {
                    _protocoloSelecionado = caso.protocolo;
                    if (!isSplit) _mobileMostrandoDetalhe = true;
                  });
                },
                borderRadius: BorderRadius.circular(12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isSel ? OmniTheme.inputBg : OmniTheme.cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color:
                          isSel ? OmniTheme.neonPrimary : OmniTheme.slateBorder,
                      width: isSel ? 1.5 : 1,
                    ),
                    boxShadow: isSel
                        ? [
                            BoxShadow(
                              color:
                                  OmniTheme.neonPrimary.withOpacity(0.14),
                              blurRadius: 14,
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              caso.protocolo,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: OmniTheme.mono(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: OmniTheme.neonPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: caso.status.bgColor,
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(
                                color: caso.status.borderColor,
                              ),
                            ),
                            child: Text(
                              caso.status.rotulo,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: OmniTheme.body(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: caso.status.textColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${caso.tipoPessoa == 'PF' ? '[PF] ' : '[PJ] '}${caso.empresa.razaoSocial}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: OmniTheme.body(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Divider(height: 1, color: OmniTheme.slateBorder),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              caso.categoriaNome,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: OmniTheme.body(
                                fontSize: 11,
                                color: OmniTheme.textMuted,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            FormulariosService.formatarMoeda(
                              caso.precificacao?.valorFinal ?? 0,
                            ),
                            style: OmniTheme.mono(
                              fontSize: 11.5,
                              color: OmniTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildDetalheCaso(
    RecuperacaoEmpresarialApiService api,
    CasoRecuperacao caso,
  ) {
    return FormulariosService.sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header do Caso Selecionado
          LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 520;

              final infoCol = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          caso.protocolo,
                          overflow: TextOverflow.ellipsis,
                          style: OmniTheme.mono(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: () => _copiarProtocolo(caso.protocolo),
                        child: const Padding(
                          padding: EdgeInsets.all(4),
                          child: Icon(
                            Icons.copy_rounded,
                            size: 15,
                            color: OmniTheme.neonPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    caso.empresa.razaoSocial,
                    style: OmniTheme.body(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: OmniTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${caso.tipoPessoa == 'PF' ? 'PF · CPF' : 'PJ · CNPJ'}: ${caso.empresa.cnpj} · ${caso.tipoPessoa == 'PF' ? 'Titular' : 'Resp'}: ${caso.empresa.representanteNome}',
                    style: OmniTheme.mono(
                      fontSize: 11,
                      color: OmniTheme.textMuted,
                    ),
                  ),
                ],
              );

              final statusCol = Column(
                crossAxisAlignment: isNarrow
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.end,
                children: [
                  Text(
                    'Status Operacional:',
                    style: OmniTheme.body(
                      fontSize: 11,
                      color: OmniTheme.textMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (api.isVisaoBlindada)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: caso.status.bgColor,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: caso.status.borderColor),
                      ),
                      child: Text(
                        caso.status.rotulo,
                        style: OmniTheme.body(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: caso.status.textColor,
                        ),
                      ),
                    )
                  else
                    SizedBox(
                      width: isNarrow ? double.infinity : 220,
                      child: DropdownButtonFormField<StatusCaso>(
                        value: caso.status,
                        isExpanded: true,
                        dropdownColor: OmniTheme.inputBg,
                        style: OmniTheme.body(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: OmniTheme.neonPrimary,
                        ),
                        decoration: InputDecoration(
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: OmniTheme.neonPrimary.withOpacity(0.45),
                            ),
                          ),
                        ),
                        items: StatusCaso.values
                            .map(
                              (st) => DropdownMenuItem(
                                value: st,
                                child: Text(
                                  st.rotulo,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (novo) {
                          if (novo != null) {
                            api.atualizarStatusCaso(
                              caso.protocolo,
                              novo,
                              'Status alterado pelo operador no Hub de Crise.',
                            );
                          }
                        },
                      ),
                    ),
                ],
              );

              if (isNarrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    infoCol,
                    const SizedBox(height: 12),
                    statusCol,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: infoCol),
                  const SizedBox(width: 14),
                  statusCol,
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: OmniTheme.slateBorder),
          const SizedBox(height: 14),
          if (caso.isCredito) ...[
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: OmniTheme.amberBg.withOpacity(0.45),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: OmniTheme.amber.withOpacity(0.7)),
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

          // Ordem de Serviço (OS)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: OmniTheme.inputBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: OmniTheme.slateBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.shield_outlined,
                          size: 16,
                          color: OmniTheme.neonPrimary,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Ordem de Serviço (OS): ${caso.ordemServico?.id ?? 'OS-2026-PENDENTE'}',
                            style: OmniTheme.heading(
                              fontSize: 12.5,
                              color: Colors.white,
                            ),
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
                        color: OmniTheme.neonPrimary.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(
                          color: OmniTheme.neonPrimary.withOpacity(0.35),
                        ),
                      ),
                      child: Text(
                        caso.ordemServico?.statusExecucao ?? 'EM PREPARAÇÃO',
                        style: OmniTheme.mono(
                          fontSize: 10.5,
                          color: OmniTheme.neonPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Divider(height: 1, color: OmniTheme.slateBorder),
                const SizedBox(height: 10),
                LayoutBuilder(
                  builder: (context, c) {
                    final cols = c.maxWidth >= 460 ? 2 : 1;
                    const gap = 12.0;
                    final w = (c.maxWidth - gap * (cols - 1)) / cols;
                    return Wrap(
                      spacing: gap,
                      runSpacing: 10,
                      children: [
                        SizedBox(
                          width: w,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Especialidade Alocada:',
                                style: OmniTheme.body(
                                  fontSize: 11,
                                  color: OmniTheme.textMuted,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                caso.ordemServico?.especialidade ??
                                    caso.categoriaNome,
                                style: OmniTheme.body(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: w,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Prestador Responsável:',
                                style: OmniTheme.body(
                                  fontSize: 11,
                                  color: OmniTheme.textMuted,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                api.nomePrestadorVisivel(caso),
                                style: OmniTheme.body(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: api.isVisaoBlindada
                                      ? OmniTheme.amber
                                      : OmniTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
                if (!api.isVisaoBlindada) ...[
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: OmniTheme.slateBorder),
                  const SizedBox(height: 10),
                  _buildPainelDistribuicaoEscrow(api, caso),
                ],
                if (caso.ordemServico != null &&
                    caso.ordemServico!.entregaveis.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: OmniTheme.slateBorder),
                  const SizedBox(height: 10),
                  Text(
                    'Entregáveis Previstos:',
                    style: OmniTheme.body(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: OmniTheme.textMuted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ...caso.ordemServico!.entregaveis.map(
                    (ent) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.check_circle_outline_rounded,
                            size: 14,
                            color: OmniTheme.neonPrimary,
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              ent,
                              style: OmniTheme.body(
                                fontSize: 12,
                                color: OmniTheme.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Andamentos em Tempo Real (Ponte OMNI Profissionais -> Empresa Blindada)
          Builder(
            builder: (context) {
              final ands = api.andamentosDoCaso(caso.protocolo);
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: OmniTheme.neonPrimary.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: OmniTheme.neonPrimary.withOpacity(0.32),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.bolt_rounded,
                          size: 17,
                          color: OmniTheme.neonPrimary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'ANDAMENTOS DA SOLUÇÃO EM TEMPO REAL (${ands.length})',
                            style: OmniTheme.heading(
                              fontSize: 11.5,
                              color: OmniTheme.neonPrimary,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: api.sincronizandoAndamentos
                              ? null
                              : () => api.sincronizarAndamentosTempoReal(
                                    manual: true,
                                  ),
                          icon: const Icon(Icons.sync_rounded, size: 14),
                          label: Text(
                            api.sincronizandoAndamentos
                                ? 'Sincronizando...'
                                : 'Sincronizar',
                            style: const TextStyle(fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (ands.isEmpty)
                      Text(
                        'Assim que um especialista homologado aceitar este caso (em tempo real ou na fila) e registrar andamentos no OMNI Profissionais, as atualizações aparecerão aqui com aviso sonoro e voz ao vivo.',
                        style: OmniTheme.body(
                          fontSize: 11.5,
                          color: OmniTheme.textMuted,
                        ),
                      )
                    else
                      ...ands.take(6).map((a) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: OmniTheme.deepestBg,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(color: OmniTheme.slateBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${a.indicadorStatus} · ${a.especialistaRotulo}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: OmniTheme.mono(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: OmniTheme.emerald,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Ouvir em Viva Voz',
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    onPressed: () =>
                                        api.reproduzirAndamentoEmVoz(a),
                                    icon: const Icon(
                                      Icons.volume_up_rounded,
                                      size: 16,
                                      color: OmniTheme.neonPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                a.mensagem,
                                style: OmniTheme.body(
                                  fontSize: 12,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                FormulariosService.formatarDataHora(a.criadoEm),
                                style: OmniTheme.mono(
                                  fontSize: 9.5,
                                  color: OmniTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 16),

          // Histórico de Andamentos e Notas
          Row(
            children: [
              const Icon(
                Icons.chat_bubble_outline_rounded,
                size: 16,
                color: OmniTheme.neonPrimary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'HISTÓRICO DE ANDAMENTOS & COMUNICAÇÕES',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
          Container(
            constraints: const BoxConstraints(maxHeight: 240),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: OmniTheme.deepestBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: OmniTheme.slateBorder),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const BouncingScrollPhysics(),
              itemCount: caso.historicoStatus.length,
              separatorBuilder: (_, __) => const Divider(
                height: 14,
                color: OmniTheme.slateBorder,
              ),
              itemBuilder: (_, idx) {
                final hist = caso.historicoStatus[idx];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            hist.status.codigo,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: OmniTheme.mono(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: OmniTheme.neonPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          FormulariosService.formatarDataHora(hist.dataHora),
                          style: OmniTheme.mono(
                            fontSize: 10,
                            color: OmniTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      api.textoObservacaoVisivel(caso, hist.observacao),
                      style: OmniTheme.body(
                        fontSize: 12,
                        color: OmniTheme.textPrimary,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _notaCtrl,
                  style: OmniTheme.body(fontSize: 12),
                  decoration: const InputDecoration(
                    hintText: 'Adicionar nota operacional à OS...',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () {
                  if (_notaCtrl.text.trim().isEmpty) return;
                  api.adicionarNotaOS(caso.protocolo, _notaCtrl.text.trim());
                  _notaCtrl.clear();
                },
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
                icon: const Icon(Icons.send_rounded, size: 14),
                label: const Text('Registrar'),
              ),
            ],
          ),

          if (caso.documentos.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Divider(height: 1, color: OmniTheme.slateBorder),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.description_outlined,
                  size: 16,
                  color: OmniTheme.neonPrimary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'DOCUMENTOS ANEXADOS AO PROTOCOLO',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: OmniTheme.heading(
                      fontSize: 11.5,
                      color: OmniTheme.textSecondary,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (context, c) {
                final cols = c.maxWidth >= 480 ? 2 : 1;
                const gap = 8.0;
                final w = (c.maxWidth - gap * (cols - 1)) / cols;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: caso.documentos
                      .map(
                        (doc) => SizedBox(
                          width: w,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: OmniTheme.inputBg,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: OmniTheme.slateBorder),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    doc.nome,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: OmniTheme.body(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w500,
                                      color: OmniTheme.textPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${(doc.tamanhoKb / 1024).toStringAsFixed(1)} MB',
                                  style: OmniTheme.mono(
                                    fontSize: 10.5,
                                    color: OmniTheme.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                      .toList(),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPainelDistribuicaoEscrow(
    RecuperacaoEmpresarialApiService api,
    CasoRecuperacao caso,
  ) {
    final recomendados = api.executarMatchParceiro(
      '${caso.categoriaNome} ${caso.subcategoria}',
    );
    final selectedId = (recomendados.any((p) => p.id == _parceiroMatchSelecionado))
        ? _parceiroMatchSelecionado
        : (caso.parceiroIdPhp != null &&
                recomendados.any((p) => p.id == caso.parceiroIdPhp))
            ? caso.parceiroIdPhp
            : (recomendados.isNotEmpty ? recomendados.first.id : null);

    final escrow = caso.transacaoEscrow;
    final stEscrow = escrow?.status ??
        (caso.pagamento != null ? 'RETIDO_ESCROW' : 'AGUARDANDO_PAGAMENTO');
    final escrowColor = stEscrow == 'LIBERADO_PARCEIRO'
        ? OmniTheme.emerald
        : (stEscrow == 'RETIDO_ESCROW' ? OmniTheme.amber : OmniTheme.textMuted);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: OmniTheme.deepestBg,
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
              Text(
                'MATCH DE PARCEIRO & CUSTÓDIA ESCROW',
                style: OmniTheme.heading(
                  fontSize: 10.5,
                  color: OmniTheme.neonPrimary,
                  letterSpacing: 0.6,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: escrowColor.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: escrowColor.withOpacity(0.5)),
                ),
                child: Text(
                  'ESCROW: $stEscrow',
                  style: OmniTheme.mono(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: escrowColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (recomendados.isNotEmpty)
            LayoutBuilder(
              builder: (context, c) {
                final narrow = c.maxWidth < 460;
                final drop = DropdownButtonFormField<String>(
                  value: selectedId,
                  isExpanded: true,
                  dropdownColor: OmniTheme.inputBg,
                  style: OmniTheme.body(fontSize: 11.5, color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: 'Parceiro recomendado',
                  ),
                  items: recomendados.map((p) {
                    return DropdownMenuItem(
                      value: p.id,
                      child: Text(
                        '${p.razaoSocialNome} (${p.categoria} · ${p.taxaComissaoPlataforma.toStringAsFixed(0)}%)',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (v) {
                    setState(() => _parceiroMatchSelecionado = v);
                  },
                );

                final btnDesignar = OutlinedButton.icon(
                  onPressed: selectedId == null
                      ? null
                      : () async {
                          await api.distribuirParceiroCaso(
                            protocolo: caso.protocolo,
                            parceiroId: selectedId,
                          );
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Parceiro designado e sincronizado na OS ${caso.protocolo}.',
                                ),
                                backgroundColor: OmniTheme.darkSurface,
                              ),
                            );
                          }
                        },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: OmniTheme.neonPrimary,
                    side: BorderSide(
                      color: OmniTheme.neonPrimary.withOpacity(0.45),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 11,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(Icons.hub_outlined, size: 15),
                  label: const Text('Designar'),
                );

                if (narrow) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [drop, const SizedBox(height: 8), btnDesignar],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: drop),
                    const SizedBox(width: 8),
                    btnDesignar,
                  ],
                );
              },
            ),
          if (stEscrow == 'RETIDO_ESCROW' || stEscrow == 'RETIDO_EM_GARANTIA') ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await api.liberarRepasseEscrow(caso.protocolo);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Repasse Escrow liberado e caso ${caso.protocolo} concluído.',
                        ),
                        backgroundColor: OmniTheme.emeraldBg,
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: OmniTheme.emerald,
                  foregroundColor: OmniTheme.darkBg,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: const Icon(Icons.lock_open_rounded, size: 15),
                label: Text(
                  'Liberar Repasse Escrow (${FormulariosService.formatarMoeda(escrow?.valorLiquidoParceiro ?? 0)})',
                  style: OmniTheme.body(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: OmniTheme.darkBg,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyDetalhe(RecuperacaoEmpresarialApiService api) {
    return FormulariosService.sectionCard(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                api.casos.isEmpty
                    ? 'Nenhum caso cadastrado até o momento. Inicie o cadastro de uma nova demanda.'
                    : 'Selecione um caso na lista para acompanhar a Gestão de Crise e Ordem de Serviço.',
                textAlign: TextAlign.center,
                style: OmniTheme.body(fontSize: 12, color: OmniTheme.textMuted),
              ),
              if (api.casos.isEmpty) ...[
                const SizedBox(height: 14),
                FormulariosService.botaoNeonPrimario(
                  texto: 'Iniciar Novo Caso de Crise',
                  icone: Icons.add_circle_outline_rounded,
                  onPressed: api.iniciarNovoCaso,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
