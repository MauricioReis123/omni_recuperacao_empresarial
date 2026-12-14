import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/omni_theme.dart';
import 'backends_service.dart';

enum RecAdSegment { institutional, service, realEstate, vehicle }

class RecMarketingChannelConfig {
  final String channel;
  final String label;
  final double strategicFeeBrl;
  bool enabled;
  bool userAuthorizedRpa;
  bool connected;

  RecMarketingChannelConfig({
    required this.channel,
    required this.label,
    this.strategicFeeBrl = 0.0,
    this.enabled = false,
    this.userAuthorizedRpa = false,
    this.connected = false,
  });

  factory RecMarketingChannelConfig.fromJson(Map<String, dynamic> j) => RecMarketingChannelConfig(
        channel: (j['channel'] ?? '').toString(),
        label: (j['label'] ?? j['channel'] ?? '').toString(),
        strategicFeeBrl: (j['strategic_fee_brl'] as num?)?.toDouble() ?? 0.0,
      );

  Map<String, dynamic> toJson() => {
        'channel': channel,
        'enabled': enabled,
        'user_authorized_rpa': userAuthorizedRpa,
        'strategic_fee_brl': strategicFeeBrl,
      };
}

class RecInteligenceMarketingService extends ChangeNotifier {
  RecInteligenceMarketingService._();
  static final RecInteligenceMarketingService instance = RecInteligenceMarketingService._();
  static const MethodChannel _osShareChannel = MethodChannel('omni/os_share');
  static const String _prefConnKey = 'omni_rec_mkt_connections_v1';

  List<RecMarketingChannelConfig> _channels = [
    RecMarketingChannelConfig(channel: 'instagram', label: 'Instagram Institucional', strategicFeeBrl: 0),
    RecMarketingChannelConfig(channel: 'google_business_profile', label: 'Google Perfil da Empresa', strategicFeeBrl: 0),
    RecMarketingChannelConfig(channel: 'meta_ads', label: 'Meta Ads (Comunicados)', strategicFeeBrl: 0),
    RecMarketingChannelConfig(channel: 'google_ads', label: 'Google Ads (Rede de Pesquisa)', strategicFeeBrl: 0),
    RecMarketingChannelConfig(channel: 'tiktok', label: 'TikTok Institucional', strategicFeeBrl: 0),
    RecMarketingChannelConfig(channel: 'whatsapp', label: 'WhatsApp Direto / Broadcast', strategicFeeBrl: 0),
  ];
  bool _busy = false;
  List<Map<String, dynamic>> _lastResults = [];

  List<RecMarketingChannelConfig> get channels => List.unmodifiable(_channels);
  bool get busy => _busy;
  List<Map<String, dynamic>> get lastResults => List.unmodifiable(_lastResults);

  Future<void> syncFromBackend() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_prefConnKey);
      final Map<String, bool> connMap = {};
      if (saved != null && saved.isNotEmpty) {
        final dec = jsonDecode(saved) as Map<String, dynamic>;
        dec.forEach((k, v) => connMap[k] = v == true);
      }
      final resp = await OmniBackendUniversal.executar(
        targetMethod: 'marketing_config_obter',
        arguments: const {},
      );
      if (resp['ok'] == true && resp['channels'] is List) {
        final list = (resp['channels'] as List)
            .map((e) => RecMarketingChannelConfig.fromJson(Map<String, dynamic>.from(e as Map)))
            .where((c) => c.channel != 'direct_marketplace')
            .toList();
        if (list.isNotEmpty) _channels = list;
      }
      for (final c in _channels) {
        c.connected = connMap[c.channel] ?? false;
      }
    } catch (_) {}
    notifyListeners();
  }

  Future<void> toggleConnect(String channel) async {
    final prefs = await SharedPreferences.getInstance();
    final map = <String, bool>{};
    for (final c in _channels) {
      if (c.channel == channel) c.connected = true;
      map[c.channel] = c.connected;
    }
    await prefs.setString(_prefConnKey, jsonEncode(map));
    try {
      await OmniBackendUniversal.executar(
        targetMethod: 'marketing_conectar_canal',
        arguments: {
          'channel': channel,
          'account_label': 'Conta Dono ($channel)',
        },
      );
    } catch (_) {}
    notifyListeners();
  }

  Future<bool> shareWithNativeOs({
    required String title,
    required String text,
    String url = '',
  }) async {
    try {
      final ok = await _osShareChannel.invokeMethod<bool>('shareText', {
        'title': title,
        'text': text,
        'url': url,
      });
      if (ok == true) return true;
    } catch (_) {}
    final encoded = Uri.encodeComponent('$title\n$text ${url.isNotEmpty ? "\n$url" : ""}');
    final uri = Uri.parse('https://wa.me/?text=$encoded');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return true;
    }
    return false;
  }

  Future<List<Map<String, dynamic>>> publishOwnerAnnouncement({
    required String title,
    required String description,
    required String whatsappContactsCsv,
    String aiProviderId = 'gemini_hydrogen',
    bool aiGenerateCopy = true,
    String whatsappMode = 'manual',
    double paidDailyBudgetBrl = 30.0,
    bool paidBudgetConfirmed = false,
  }) async {
    _busy = true;
    notifyListeners();
    try {
      final enabledChannels = _channels.where((c) => c.enabled).map((c) {
        final j = c.toJson();
        if (c.channel == 'meta_ads' || c.channel == 'google_ads') {
          j['sponsored_config'] = {
            'enabled': true,
            'daily_budget_brl': paidDailyBudgetBrl,
            'budget_confirmed': paidBudgetConfirmed,
          };
        }
        return j;
      }).toList();

      final resp = await OmniBackendUniversal.executar(
        targetMethod: 'marketing_publicar',
        arguments: {
          'listing': {
            'listing_id': 'REC-AVISO-${DateTime.now().millisecondsSinceEpoch}',
            'publisher_role': 'owner_app',
            'segment': 'institutional',
            'title': title,
            'description': description,
            'publish_in_own_marketplace': false,
            'ai_generate_copy': aiGenerateCopy,
            'ai_provider_id': aiProviderId,
            'whatsapp_mode': whatsappMode,
            'whatsapp_contacts': whatsappContactsCsv
                .split(',')
                .map((s) => s.trim())
                .where((s) => s.isNotEmpty)
                .toList(),
          },
          'channels': enabledChannels,
        },
      );
      _lastResults = ((resp['results'] as List?) ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      return _lastResults;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}

Future<void> showRecOwnerMarketingSheet(
  BuildContext context, {
  String initialTitle = 'Reestruturação & Regularização PJ/PF — Atendimento Especializado',
  String initialDescription = 'Análise completa de passivos, regularização fiscal/bancária e intermediação com especialistas homologados.',
}) async {
  final svc = RecInteligenceMarketingService.instance;
  await svc.syncFromBackend();
  if (!context.mounted) return;

  final titleCtrl = TextEditingController(text: initialTitle);
  final descCtrl = TextEditingController(text: initialDescription);
  final waCtrl = TextEditingController();
  final budgetCtrl = TextEditingController(text: '30.00');
  bool useAi = true;
  String aiProvider = 'gemini_hydrogen';
  String waMode = 'manual';
  bool paidConfirmed = false;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: OmniTheme.cardBg,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModalState) {
        final hasPaidChannel = svc.channels.any((c) => c.enabled && (c.channel == 'meta_ads' || c.channel == 'google_ads'));
        final hasWhatsApp = svc.channels.any((c) => c.enabled && c.channel == 'whatsapp');
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.86,
          builder: (ctx, scrollCtrl) => ListView(
            controller: scrollCtrl,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 26),
            children: [
              Row(
                children: [
                  const Icon(Icons.campaign_rounded, color: OmniTheme.neonPrimary),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text('Divulgação Institucional do App (Anti-Ban)',
                        style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close, color: OmniTheme.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: titleCtrl,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: const InputDecoration(labelText: 'Título do Comunicado'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: descCtrl,
                maxLines: 3,
                style: const TextStyle(color: Colors.white, fontSize: 12),
                decoration: const InputDecoration(labelText: 'Mensagem Institucional / Campanha'),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: useAi,
                activeColor: OmniTheme.neonPrimary,
                title: const Text('Adaptar texto automaticamente por canal com IA', style: TextStyle(color: Colors.white, fontSize: 12)),
                onChanged: (v) => setModalState(() => useAi = v),
              ),
              if (useAi) ...[
                DropdownButtonFormField<String>(
                  value: aiProvider,
                  dropdownColor: OmniTheme.inputBg,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                  decoration: const InputDecoration(labelText: 'Provedor / Modelo de IA'),
                  items: const [
                    DropdownMenuItem(value: 'gemini_hydrogen', child: Text('Gemini Flash (Rápido / Econômico)')),
                    DropdownMenuItem(value: 'gemini_neon', child: Text('Gemini Pro (Alta Persuasão)')),
                    DropdownMenuItem(value: 'openai_gpt4o_mini', child: Text('OpenAI GPT-4o Mini')),
                    DropdownMenuItem(value: 'groq_llama', child: Text('Groq Llama 3.3 70B')),
                    DropdownMenuItem(value: 'local_template', child: Text('Template Local Instantâneo')),
                  ],
                  onChanged: (v) {
                    if (v != null) setModalState(() => aiProvider = v);
                  },
                ),
                const SizedBox(height: 8),
              ],
              ...svc.channels.map((ch) => CheckboxListTile(
                    value: ch.enabled,
                    activeColor: OmniTheme.neonPrimary,
                    title: Text(ch.label, style: const TextStyle(color: Colors.white, fontSize: 12.5)),
                    subtitle: Text(
                      ch.connected ? 'Conta do Dono conectada' : 'Clique em Conectar ou use RPA assistido',
                      style: const TextStyle(color: OmniTheme.textMuted, fontSize: 11),
                    ),
                    secondary: TextButton(
                      onPressed: () async {
                        await svc.toggleConnect(ch.channel);
                        setModalState(() {});
                      },
                      child: Text(ch.connected ? 'OK' : 'Conectar'),
                    ),
                    onChanged: (v) => setModalState(() => ch.enabled = v ?? false),
                  )),
              if (hasPaidChannel) ...[
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: OmniTheme.inputBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: OmniTheme.amber.withOpacity(0.55)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Tráfego Pago (Meta Ads / Google Ads)', style: TextStyle(color: OmniTheme.amber, fontSize: 12, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: budgetCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                        decoration: const InputDecoration(labelText: 'Orçamento diário desejado (R\$)'),
                      ),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: paidConfirmed,
                        activeColor: OmniTheme.amber,
                        title: const Text('Confirmo explicitamente investir o orçamento acima em mídia paga', style: TextStyle(color: Colors.white, fontSize: 11.5)),
                        onChanged: (v) => setModalState(() => paidConfirmed = v ?? false),
                      ),
                    ],
                  ),
                ),
              ],
              if (hasWhatsApp) ...[
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: waMode,
                  dropdownColor: OmniTheme.inputBg,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                  decoration: const InputDecoration(labelText: 'Modo de Disparo WhatsApp (Anti-Ban)'),
                  items: const [
                    DropdownMenuItem(value: 'manual', child: Text('Contatos Selecionados (Manual)')),
                    DropdownMenuItem(value: 'all', child: Text('Lista Completa (Cadência Humanizada)')),
                    DropdownMenuItem(value: 'funnel', child: Text('Funil Segmentado por Estágio')),
                  ],
                  onChanged: (v) {
                    if (v != null) setModalState(() => waMode = v);
                  },
                ),
                const SizedBox(height: 6),
              ],
              TextField(
                controller: waCtrl,
                style: const TextStyle(color: Colors.white, fontSize: 12),
                decoration: const InputDecoration(labelText: 'Contatos WhatsApp (opcional, separados por vírgula)'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => svc.shareWithNativeOs(title: titleCtrl.text, text: descCtrl.text),
                      icon: const Icon(Icons.share_rounded, size: 16),
                      label: const Text('Compartilhar com...'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: svc.busy
                          ? null
                          : () async {
                              await svc.publishOwnerAnnouncement(
                                title: titleCtrl.text.trim(),
                                description: descCtrl.text.trim(),
                                whatsappContactsCsv: waCtrl.text.trim(),
                                aiProviderId: aiProvider,
                                aiGenerateCopy: useAi,
                                whatsappMode: waMode,
                                paidDailyBudgetBrl: double.tryParse(budgetCtrl.text.replaceAll(',', '.')) ?? 30.0,
                                paidBudgetConfirmed: paidConfirmed,
                              );
                              setModalState(() {});
                            },
                      icon: const Icon(Icons.send_rounded, size: 16),
                      label: Text(svc.busy ? 'Enviando...' : 'Publicar'),
                    ),
                  ),
                ],
              ),
              if (svc.lastResults.isNotEmpty) ...[
                const SizedBox(height: 12),
                ...svc.lastResults.map((r) => Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: OmniTheme.inputBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '[${r['status']}] ${r['channel']}: ${r['message']}',
                        style: const TextStyle(color: Colors.white, fontSize: 11.5),
                      ),
                    )),
              ],
            ],
          ),
        );
      },
    ),
  );
}
