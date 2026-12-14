import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/omni_theme.dart';
import '../tools/i18n.dart';
import '../tools/recuperacao_empresarial_api_service.dart';
import 'backend_domain_config_card.dart';

class TopBarOmni extends StatelessWidget {
  final AbaPrincipalOmni abaAtiva;
  final ValueChanged<AbaPrincipalOmni> aoMudarAba;
  final VoidCallback aoIniciarNovoCaso;
  final int totalCasos;

  const TopBarOmni({
    super.key,
    required this.abaAtiva,
    required this.aoMudarAba,
    required this.aoIniciarNovoCaso,
    required this.totalCasos,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 960;
    final isCompact = screenWidth < 380;
    final api = context.watch<RecuperacaoEmpresarialApiService>();
    final userName = (api.usuarioAtual?['nome'] ??
            api.usuarioAtual?['username'] ??
            (api.modoOfflineIndependente ? 'Offline' : 'Conta'))
        .toString();

    return Container(
      decoration: const BoxDecoration(
        color: OmniTheme.headerBg,
        border: Border(
          bottom: BorderSide(color: OmniTheme.slateBorder, width: 1),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isCompact ? 12 : 18,
                vertical: 11,
              ),
              child: Row(
                children: [
                  // Zona 1: Marca Wordmark (com Flexible para nunca estourar)
                  Flexible(
                    flex: isDesktop ? 0 : 1,
                    child: InkWell(
                      onTap: () => aoMudarAba(AbaPrincipalOmni.stepper),
                      borderRadius: BorderRadius.circular(8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: OmniTheme.neonPrimary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: OmniTheme.neonPrimary
                                    .withOpacity(0.45),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: OmniTheme.neonPrimary
                                      .withOpacity(0.18),
                                  blurRadius: 12,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.shield_outlined,
                              color: OmniTheme.neonPrimary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Flexible(
                            child: RichText(
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              text: TextSpan(
                                style: OmniTheme.heading(
                                  fontSize: isCompact ? 13.5 : 15,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                                children: const [
                                  TextSpan(text: 'OMNI '),
                                  TextSpan(
                                    text: 'INTERMEDIAÇÃO (PJ/PF)',
                                    style: TextStyle(
                                      color: OmniTheme.neonPrimary,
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

                  // Zona 2 (Desktop): Links centralizados
                  if (isDesktop) ...[
                    const SizedBox(width: 24),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        child: _buildNavLinks(api),
                      ),
                    ),
                    const SizedBox(width: 16),
                  ] else
                    const SizedBox(width: 10),

                  // Zona 3: Ação primária única + Menu Conta/Servidor
                  InkWell(
                    onTap: aoIniciarNovoCaso,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isCompact ? 10 : 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: OmniTheme.neonPrimary,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: OmniTheme.neonPrimary.withOpacity(0.25),
                            blurRadius: 14,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.add_circle_outline_rounded,
                            size: 16,
                            color: OmniTheme.darkBg,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isCompact ? 'Novo' : api.tr('Novo Atendimento'),
                            maxLines: 1,
                            style: OmniTheme.heading(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: OmniTheme.darkBg,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  PopupMenuButton<String>(
                    color: OmniTheme.cardBg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: OmniTheme.slateBorder),
                    ),
                    tooltip: 'Conta & Servidor ($userName)',
                    onSelected: (val) async {
                      if (val == 'region') {
                        await _showRegionAddressDialog(context, api);
                      } else if (val == 'domain') {
                        await showBackendDomainDialog(context);
                      } else if (val == 'admin_web') {
                        final uri = Uri.tryParse(
                          api.obterUrlPainelWebAdminComHandoff(),
                        );
                        if (uri != null) {
                          await launchUrl(
                            uri,
                            mode: LaunchMode.externalApplication,
                          );
                        }
                      } else if (val == 'logout') {
                        await api.logout();
                      }
                    },
                    itemBuilder: (ctx) => [
                      PopupMenuItem<String>(
                        enabled: false,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              userName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: OmniTheme.heading(
                                fontSize: 12.5,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              api.isOwnerAdmin
                                  ? 'Owner · WP Admin'
                                  : (api.modoOfflineIndependente
                                      ? 'Modo Offline Independente'
                                      : (api.isPessoaFisica
                                          ? 'Conta Pessoa Física (PF)'
                                          : 'Conta Empresarial (PJ)')),
                              style: OmniTheme.mono(
                                fontSize: 10,
                                color: api.isOwnerAdmin
                                    ? OmniTheme.amber
                                    : OmniTheme.neonPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const PopupMenuDivider(),
                      PopupMenuItem<String>(
                        value: 'region',
                        child: Row(
                          children: [
                            Text(
                              OmniI18nService.instance.activeProfile.flag,
                              style: const TextStyle(fontSize: 15),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Região & Endereço (${OmniI18nService.instance.confirmedCountryCode})',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const PopupMenuItem<String>(
                        value: 'domain',
                        child: Row(
                          children: [
                            Icon(
                              Icons.public_rounded,
                              size: 16,
                              color: OmniTheme.neonPrimary,
                            ),
                            SizedBox(width: 8),
                            Text('Domínio / Servidor PHP'),
                          ],
                        ),
                      ),
                      if (api.isOwnerAdmin)
                        const PopupMenuItem<String>(
                          value: 'admin_web',
                          child: Row(
                            children: [
                              Icon(
                                Icons.admin_panel_settings_outlined,
                                size: 16,
                                color: OmniTheme.amber,
                              ),
                              SizedBox(width: 8),
                              Text('Painel Web Admin (PHP)'),
                            ],
                          ),
                        ),
                      const PopupMenuItem<String>(
                        value: 'logout',
                        child: Row(
                          children: [
                            Icon(
                              Icons.logout_rounded,
                              size: 16,
                              color: OmniTheme.rose,
                            ),
                            SizedBox(width: 8),
                            Text('Trocar Conta / Sair'),
                          ],
                        ),
                      ),
                    ],
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: OmniTheme.inputBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: api.isOwnerAdmin
                              ? OmniTheme.amber.withOpacity(0.6)
                              : OmniTheme.slateBorder,
                        ),
                      ),
                      child: Icon(
                        api.isOwnerAdmin
                            ? Icons.admin_panel_settings_outlined
                            : Icons.account_circle_outlined,
                        size: 18,
                        color: api.isOwnerAdmin
                            ? OmniTheme.amber
                            : OmniTheme.neonPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Barra de Navegação Horizontal Fluida para Android/Mobile/Tablet
            if (!isDesktop)
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: OmniTheme.slateBorder.withOpacity(0.65),
                    ),
                  ),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: _buildNavLinks(api),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showRegionAddressDialog(
    BuildContext context,
    RecuperacaoEmpresarialApiService api,
  ) async {
    var selectedCountry = OmniI18nService.instance.confirmedCountryCode;
    final addrCtrl = TextEditingController(
      text: api.empresa.endereco.isNotEmpty
          ? api.empresa.endereco
          : OmniI18nService.instance.confirmedAddress,
    );
    final cityCtrl = TextEditingController(
      text: api.empresa.cidade.isNotEmpty
          ? api.empresa.cidade
          : OmniI18nService.instance.confirmedCity,
    );
    final regCtrl = TextEditingController(
      text: api.empresa.estado.isNotEmpty
          ? api.empresa.estado
          : OmniI18nService.instance.confirmedRegion,
    );
    final zipCtrl = TextEditingController(
      text: api.empresa.cep.isNotEmpty
          ? api.empresa.cep
          : OmniI18nService.instance.confirmedPostal,
    );
    var detecting = false;
    var geoMsg = OmniI18nService.instance.geoSource;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) {
          final prof = OmniI18nService.profileFor(selectedCountry);
          return AlertDialog(
            backgroundColor: OmniTheme.cardBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: OmniTheme.slateBorder),
            ),
            title: Text(
              api.isPessoaFisica
                  ? 'Região, Idioma & Endereço (PF)'
                  : 'Região, Idioma & Sede Corporativa (PJ)',
              style: OmniTheme.heading(fontSize: 15, color: Colors.white),
            ),
            content: SingleChildScrollView(
              child: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    OmniCountryFlagDropdown(
                      value: selectedCountry,
                      label: 'País Confirmado',
                      onChanged: (val) => setDlgState(() => selectedCountry = val),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: addrCtrl,
                      style: OmniTheme.body(fontSize: 12, color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Endereço / Logradouro',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: cityCtrl,
                            style: OmniTheme.body(
                              fontSize: 12,
                              color: Colors.white,
                            ),
                            decoration: const InputDecoration(labelText: 'Cidade'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: regCtrl,
                            style: OmniTheme.mono(
                              fontSize: 12,
                              color: Colors.white,
                            ),
                            decoration: InputDecoration(
                              labelText: prof.regionLabel,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: zipCtrl,
                      style: OmniTheme.mono(fontSize: 12, color: Colors.white),
                      decoration: InputDecoration(
                        labelText: prof.postalLabel,
                        hintText: prof.postalPlaceholder,
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: detecting
                          ? null
                          : () async {
                              setDlgState(() => detecting = true);
                              final res = await OmniI18nService.instance
                                  .detectFreeGeolocation(applyIfNotManual: false);
                              setDlgState(() {
                                detecting = false;
                                selectedCountry =
                                    (res['country_code'] ?? selectedCountry)
                                        .toString();
                                if ((res['city'] ?? '').toString().isNotEmpty) {
                                  cityCtrl.text = res['city'].toString();
                                }
                                if ((res['region'] ?? '').toString().isNotEmpty) {
                                  regCtrl.text = res['region'].toString();
                                }
                                if ((res['postal'] ?? '').toString().isNotEmpty) {
                                  zipCtrl.text = res['postal'].toString();
                                }
                                geoMsg = (res['source'] ?? '').toString();
                              });
                            },
                      icon: const Icon(Icons.my_location_rounded, size: 15),
                      label: Text(
                        detecting
                            ? 'Detectando localização...'
                            : 'Detectar Localização Gratuita (IP)',
                        style: const TextStyle(fontSize: 11.5),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      prof.code == 'BR'
                          ? 'Regra Brasil (BR): Idioma pt-BR, moeda BRL (R\$) e leis brasileiras preservadas sem tradução. Origem: $geoMsg'
                          : 'Modo Internacional (${prof.code}): ${prof.currencyCode} · ${prof.insolvencyStatute}. Origem: $geoMsg',
                      style: OmniTheme.mono(
                        fontSize: 10,
                        color: prof.code == 'BR'
                            ? OmniTheme.emerald
                            : OmniTheme.neonPrimary,
                      ),
                    ),
                  ],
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
                  await api.confirmarRegiaoEmpresa(
                    countryCode: selectedCountry,
                    address: addrCtrl.text,
                    city: cityCtrl.text,
                    region: regCtrl.text,
                    postalCode: zipCtrl.text,
                  );
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: const Text('Confirmar Região'),
              ),
            ],
          );
        },
      ),
    );
    addrCtrl.dispose();
    cityCtrl.dispose();
    regCtrl.dispose();
    zipCtrl.dispose();
  }

  Widget _buildNavLinks(RecuperacaoEmpresarialApiService api) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _navTab(
          aba: AbaPrincipalOmni.stepper,
          label: api.tr('Diagnóstico & Esteira'),
          icone: null,
        ),
        const SizedBox(width: 20),
        _navTab(
          aba: AbaPrincipalOmni.gestaoCrise,
          label: api.tr('Casos & Acompanhamento'),
          icone: Icons.show_chart_rounded,
          badgeCount: totalCasos,
        ),
        const SizedBox(width: 20),
        _navTab(
          aba: AbaPrincipalOmni.admin,
          label: api.tr('Painel de Margens & Regras'),
          icone: Icons.tune_rounded,
        ),
        const SizedBox(width: 20),
        _navTab(
          aba: AbaPrincipalOmni.fontes,
          label: api.tr('Repositório de Fontes (Flutter & PHP)'),
          icone: Icons.code_rounded,
        ),
      ],
    );
  }

  Widget _navTab({
    required AbaPrincipalOmni aba,
    required String label,
    IconData? icone,
    int? badgeCount,
  }) {
    final ativo = abaAtiva == aba;
    return InkWell(
      onTap: () => aoMudarAba(aba),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: ativo ? OmniTheme.neonPrimary : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icone != null) ...[
              Icon(
                icone,
                size: 14,
                color: ativo ? OmniTheme.neonPrimary : OmniTheme.textMuted,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              maxLines: 1,
              style: OmniTheme.body(
                fontSize: 12,
                fontWeight: ativo ? FontWeight.w600 : FontWeight.w500,
                color: ativo ? OmniTheme.neonPrimary : OmniTheme.textMuted,
              ),
            ),
            if (badgeCount != null && badgeCount > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: OmniTheme.slateBorder,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '$badgeCount',
                  style: OmniTheme.mono(
                    fontSize: 10,
                    color: OmniTheme.textSecondary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
