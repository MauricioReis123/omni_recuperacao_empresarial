export '../tools/contratos_aceites_service.dart' show ContratosAceitesService;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/omni_theme.dart';
import '../tools/backends_service.dart';
import '../tools/i18n.dart';
import 'entitlements_and_billing_service.dart';
import 'payment_gateway_service.dart';

/// Conformidade LGPD/Global, aceite de termos e vitrine limpa de expansão opcional
/// (sem nunca exibir nomes internos de APIs externas ou credenciais ao usuário final).
class OmniRecCompilanceService extends ChangeNotifier {
  OmniRecCompilanceService._();
  static final OmniRecCompilanceService instance = OmniRecCompilanceService._();

  static const String _prefTermsAcceptedKey = 'omni_rec_terms_accepted_v1';
  static const String _prefTermsVersionKey = 'omni_rec_terms_version_v1';

  bool termsAccepted = false;
  String acceptedVersion = '2026.4-BR';

  Future<void> loadComplianceStatus() async {
    final prefs = await SharedPreferences.getInstance();
    termsAccepted = prefs.getBool(_prefTermsAcceptedKey) ?? false;
    acceptedVersion = prefs.getString(_prefTermsVersionKey) ?? '2026.4-BR';
  }

  String getPrivacyStatuteSummary(String countryCode) {
    final profile = OmniI18nService.profileFor(countryCode);
    return '${profile.dataPrivacyStatute} · Foro: ${profile.disputeForum}';
  }

  String _formatPrice(double finalPrice) {
    return OmniI18nService.instance.isForeignActive
        ? OmniI18nService.instance.formatMoneyFromBrl(finalPrice)
        : 'R\$ ${finalPrice.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  List<Map<String, dynamic>> getUserFriendlyResourceCatalog() {
    final billing = OmniRecEntitlementsAndBillingService.instance;
    return billing.capabilityBundles.map((item) {
      final custom = billing.customPerApiPricingEnabled;
      final finalPrice = custom
          ? (double.tryParse('${item['price_brl'] ?? billing.globalBundlePriceBrl}') ??
              billing.globalBundlePriceBrl)
          : billing.globalBundlePriceBrl;
      return {
        'id': (item['id'] ?? 'live_ai_pack').toString(),
        'title': (item['title'] ?? 'Pacote de Recursos Interativos').toString(),
        'description': (item['description'] ??
                'Amplia os recursos interativos sob demanda mantendo o marketplace livre.')
            .toString(),
        'turns': int.tryParse('${item['turns'] ?? 30}') ?? 30,
        'price_brl': finalPrice,
        'formatted_price': _formatPrice(finalPrice),
      };
    }).toList();
  }

  Future<void> showInteractiveUpgradeSheet(
    BuildContext context, {
    required String usuarioId,
    String email = '',
    String countryCode = 'BR',
  }) async {
    final billing = OmniRecEntitlementsAndBillingService.instance;
    await billing.syncFromServer();
    if (!context.mounted) return;

    final catalog = getUserFriendlyResourceCatalog();
    final selectedIds = <String>{
      if (catalog.isNotEmpty) catalog.first['id'].toString(),
    };
    String planType = billing.customPerApiPricingEnabled ? 'custom' : 'single_global';
    bool loading = false;
    Map<String, dynamic>? pixResult;
    String? errorMsg;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final totalBrl = billing.calculateUpgradeTotalBrl(
            selectedIds: selectedIds.toList(),
            planType: planType,
          );
          final monthlyLabel = _formatPrice(billing.monthlyUpgradePriceBrl);
          final lifetimeLabel = _formatPrice(billing.lifetimeUpgradePriceBrl);
          final globalLabel = _formatPrice(billing.globalBundlePriceBrl);

          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.88,
            ),
            padding: EdgeInsets.fromLTRB(
              16,
              14,
              16,
              16 + MediaQuery.of(ctx).viewInsets.bottom,
            ),
            decoration: const BoxDecoration(
              color: OmniTheme.cardBg,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              border: Border(top: BorderSide(color: OmniTheme.neonPrimary, width: 1.5)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Recursos Opcionais & Expansão de Turnos',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: const Icon(Icons.close, color: OmniTheme.textSecondary),
                      ),
                    ],
                  ),
                  const Text(
                    'Cadastro, diagnóstico PJ/PF, propostas e intermediação seguem 100% livres. Escolha abaixo caso deseje ampliar recursos opcionais sob demanda.',
                    style: TextStyle(color: OmniTheme.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    getPrivacyStatuteSummary(countryCode),
                    style: const TextStyle(color: OmniTheme.neonPrimary, fontSize: 11),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: Text(
                          billing.customPerApiPricingEnabled
                              ? 'Personalizar Recursos'
                              : 'Pacote Global · $globalLabel',
                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                        ),
                        selected: planType == 'custom' || planType == 'single_global',
                        selectedColor: OmniTheme.neonPrimary,
                        backgroundColor: OmniTheme.inputBg,
                        labelStyle: TextStyle(
                          color: (planType == 'custom' || planType == 'single_global')
                              ? OmniTheme.darkBg
                              : Colors.white,
                        ),
                        onSelected: (_) => setModalState(() {
                          planType = billing.customPerApiPricingEnabled
                              ? 'custom'
                              : 'single_global';
                          pixResult = null;
                        }),
                      ),
                      ChoiceChip(
                        label: Text(
                          'Plano Mensal · $monthlyLabel',
                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                        ),
                        selected: planType == 'monthly_full',
                        selectedColor: OmniTheme.neonPrimary,
                        backgroundColor: OmniTheme.inputBg,
                        labelStyle: TextStyle(
                          color: planType == 'monthly_full' ? OmniTheme.darkBg : Colors.white,
                        ),
                        onSelected: (_) => setModalState(() {
                          planType = 'monthly_full';
                          pixResult = null;
                        }),
                      ),
                      ChoiceChip(
                        label: Text(
                          'Vitalício · $lifetimeLabel',
                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                        ),
                        selected: planType == 'lifetime_full',
                        selectedColor: OmniTheme.neonPrimary,
                        backgroundColor: OmniTheme.inputBg,
                        labelStyle: TextStyle(
                          color: planType == 'lifetime_full' ? OmniTheme.darkBg : Colors.white,
                        ),
                        onSelected: (_) => setModalState(() {
                          planType = 'lifetime_full';
                          pixResult = null;
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (planType == 'custom' || planType == 'single_global') ...[
                    ...catalog.map((item) {
                      final id = item['id'].toString();
                      final checked = selectedIds.contains(id);
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: OmniTheme.inputBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: checked
                                ? OmniTheme.neonPrimary.withOpacity(0.75)
                                : OmniTheme.slateBorder,
                          ),
                        ),
                        child: CheckboxListTile(
                          value: checked,
                          activeColor: OmniTheme.neonPrimary,
                          checkColor: OmniTheme.darkBg,
                          dense: true,
                          title: Text(
                            billing.customPerApiPricingEnabled
                                ? '${item['title']} · ${item['formatted_price']}'
                                : '${item['title']}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                          subtitle: Text(
                            '${item['description']}',
                            style: const TextStyle(
                              color: OmniTheme.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                          onChanged: (v) {
                            setModalState(() {
                              if (v == true) {
                                selectedIds.add(id);
                              } else {
                                selectedIds.remove(id);
                              }
                              pixResult = null;
                            });
                          },
                        ),
                      );
                    }),
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: OmniTheme.inputBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: OmniTheme.neonPrimary.withOpacity(0.5)),
                      ),
                      child: Text(
                        planType == 'lifetime_full'
                            ? 'Acesso vitalício a todos os recursos adicionais disponíveis na plataforma com renovação dispensada.'
                            : 'Acesso mensal completo a todos os recursos adicionais disponíveis por 30 dias.',
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: OmniTheme.deepestBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: OmniTheme.slateBorder),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total estimado (Pix):',
                          style: TextStyle(color: OmniTheme.textSecondary, fontSize: 12),
                        ),
                        Text(
                          _formatPrice(totalBrl),
                          style: const TextStyle(
                            color: OmniTheme.neonPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (errorMsg != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      errorMsg!,
                      style: const TextStyle(color: OmniTheme.amber, fontSize: 11.5),
                    ),
                  ],
                  if (pixResult != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: OmniTheme.neonPrimary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: OmniTheme.neonPrimary.withOpacity(0.5)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Protocolo ${pixResult!['record_id'] ?? ''} · Código Pix gerado:',
                            style: const TextStyle(
                              color: OmniTheme.neonPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 11.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          SelectableText(
                            (pixResult!['pix_copia_cola'] ??
                                    pixResult!['qr_code'] ??
                                    pixResult!['codigo_pix'] ??
                                    pixResult!['mensagem'] ??
                                    '')
                                .toString(),
                            style: const TextStyle(color: Colors.white, fontSize: 11),
                          ),
                          const SizedBox(height: 6),
                          OutlinedButton.icon(
                            onPressed: () async {
                              final code = (pixResult!['pix_copia_cola'] ??
                                      pixResult!['qr_code'] ??
                                      pixResult!['codigo_pix'] ??
                                      '')
                                  .toString();
                              if (code.isNotEmpty) {
                                await Clipboard.setData(ClipboardData(text: code));
                              }
                            },
                            icon: const Icon(Icons.copy_rounded, size: 14),
                            label: const Text('Copiar Código Pix', style: TextStyle(fontSize: 11)),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: OmniTheme.neonPrimary,
                        foregroundColor: OmniTheme.darkBg,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: loading ||
                              ((planType == 'custom' || planType == 'single_global') &&
                                  selectedIds.isEmpty)
                          ? null
                          : () async {
                              setModalState(() {
                                loading = true;
                                errorMsg = null;
                              });
                              final res = await OmniRecPaymentGatewayService.instance
                                  .checkoutExpansaoRecursos(
                                bundleId: selectedIds.isNotEmpty
                                    ? selectedIds.first
                                    : planType,
                                bundleIds: selectedIds.toList(),
                                planType: planType,
                                usuarioId: usuarioId,
                                email: email,
                              );
                              if (!ctx.mounted) return;
                              setModalState(() {
                                loading = false;
                                if (res['sucesso'] == true) {
                                  pixResult = res;
                                } else {
                                  errorMsg = (res['mensagem'] ??
                                          'Não foi possível gerar a cobrança Pix neste momento.')
                                      .toString();
                                }
                              });
                            },
                      child: Text(
                        loading
                            ? 'Gerando Pix seguro...'
                            : 'Gerar Pix · ${_formatPrice(totalBrl)}',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<bool> acceptTerms({
    required String usuarioId,
    required String countryCode,
  }) async {
    final version = '2026.4-${OmniI18nService.profileFor(countryCode).code}';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefTermsAcceptedKey, true);
    await prefs.setString(_prefTermsVersionKey, version);
    termsAccepted = true;
    acceptedVersion = version;
    notifyListeners();

    await OmniBackendUniversal.executar(
      targetMethod: 'compliance_registrar_aceite',
      arguments: {
        'usuario_id': usuarioId,
        'versao_termos': version,
        'pais_codigo': countryCode,
      },
      queueIfOffline: true,
    );
    return true;
  }
}
