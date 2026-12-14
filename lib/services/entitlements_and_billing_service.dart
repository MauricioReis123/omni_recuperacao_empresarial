import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../tools/backends_service.dart';

/// Governança de Cotas e Cobrança para OMNI Recuperação & Regularização (PJ e PF).
///
/// REGRA DE NEGÓCIO (MARKETPLACE / INTERMEDIAÇÃO):
/// - NUNCA aplica paywall SaaS nas funções normais de triagem, diagnóstico,
///   proposta, aceite, custódia Escrow ou acompanhamento de OS.
/// - Aplica controle anti-abuso ESTRITO exclusivamente no Assistente Interativo
///   em Tempo Real (Gemini Live) para usuários comuns, com isenção total ao Dono/Admin.
class OmniRecEntitlementsAndBillingService extends ChangeNotifier {
  OmniRecEntitlementsAndBillingService._();
  static final OmniRecEntitlementsAndBillingService instance =
      OmniRecEntitlementsAndBillingService._();

  static const String _prefDateKey = 'omni_rec_live_quota_date_v1';
  static const String _prefTurnsKey = 'omni_rec_live_quota_turns_v1';
  static const String _prefExtraCreditsKey = 'omni_rec_live_extra_turns_v1';

  int maxLiveTurnsPerDay = 8;
  int maxLiveMinutesPerDay = 6;
  int usedLiveTurnsToday = 0;
  int extraLiveTurnsBalance = 0;
  bool customPerApiPricingEnabled = false;
  double globalBundlePriceBrl = 29.90;
  double monthlyUpgradePriceBrl = 49.90;
  double lifetimeUpgradePriceBrl = 299.90;
  List<Map<String, dynamic>> capabilityBundles = const [
    {
      'id': 'live_ai_pack',
      'title': 'Assistente Interativo ao Vivo (+30 turnos)',
      'description': 'Conversação contínua por voz em tempo real para orientação de casos PJ e PF.',
      'turns': 30,
      'price_brl': 29.90,
      'base_cost_brl': 12.00,
      'margin_pct': 149.17,
    },
    {
      'id': 'voice_pro_pack',
      'title': 'Voz Neural & Atendimento Estendido',
      'description': 'Narração contínua de andamentos e turnos adicionais de voz ao vivo.',
      'turns': 60,
      'price_brl': 49.90,
      'base_cost_brl': 20.00,
      'margin_pct': 149.50,
    },
    {
      'id': 'doc_ocr_extraction',
      'title': 'Leitura Inteligente & OCR de Documentos PDF',
      'description': 'Extração automática de texto e dados estruturados em PDFs e anexos.',
      'turns': 40,
      'price_brl': 19.90,
      'base_cost_brl': 7.50,
      'margin_pct': 165.33,
    },
    {
      'id': 'credit_bureaus_pack',
      'title': 'Consulta Multibureau de Crédito & Score (PJ/PF)',
      'description': 'Apuração ampliada de apontamentos financeiros e score corporativo.',
      'turns': 10,
      'price_brl': 39.90,
      'base_cost_brl': 18.00,
      'margin_pct': 121.67,
    },
    {
      'id': 'multichannel_marketing_pack',
      'title': 'Automação Multicanal de Divulgação',
      'description': 'Publicação inteligente de anúncios e acompanhamento de conversão.',
      'turns': 25,
      'price_brl': 59.90,
      'base_cost_brl': 22.00,
      'margin_pct': 172.27,
    },
  ];

  Future<void> _ensureTodayCounter() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final savedDate = prefs.getString(_prefDateKey) ?? '';
    if (savedDate != today) {
      await prefs.setString(_prefDateKey, today);
      await prefs.setInt(_prefTurnsKey, 0);
      usedLiveTurnsToday = 0;
    } else {
      usedLiveTurnsToday = prefs.getInt(_prefTurnsKey) ?? 0;
    }
    extraLiveTurnsBalance = prefs.getInt(_prefExtraCreditsKey) ?? 0;
  }

  Future<void> syncFromServer() async {
    await _ensureTodayCounter();
    try {
      final res = await OmniBackendUniversal.executar(
        targetMethod: 'config_publica_runtime',
        arguments: const {},
      );
      if (res['sucesso'] == true) {
        final cfg = (res['config'] is Map)
            ? Map<String, dynamic>.from(res['config'] as Map)
            : (res['data'] is Map)
                ? Map<String, dynamic>.from(res['data'] as Map)
                : res;
        maxLiveTurnsPerDay =
            int.tryParse('${cfg['live_ai_daily_turns_limit'] ?? 8}') ?? 8;
        maxLiveMinutesPerDay =
            int.tryParse('${cfg['live_ai_daily_minutes_limit'] ?? 6}') ?? 6;
        customPerApiPricingEnabled =
            cfg['custom_per_api_pricing'] == true ||
                '${cfg['custom_per_api_pricing']}' == '1';
        globalBundlePriceBrl =
            double.tryParse('${cfg['global_capability_price_brl'] ?? 29.90}') ??
                29.90;
        monthlyUpgradePriceBrl =
            double.tryParse('${cfg['monthly_upgrade_price_brl'] ?? 49.90}') ??
                49.90;
        lifetimeUpgradePriceBrl =
            double.tryParse('${cfg['lifetime_upgrade_price_brl'] ?? 299.90}') ??
                299.90;
        if (cfg['capability_bundles'] is List &&
            (cfg['capability_bundles'] as List).isNotEmpty) {
          capabilityBundles = (cfg['capability_bundles'] as List)
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
        notifyListeners();
      }
    } catch (_) {}
  }

  double calculateUpgradeTotalBrl({
    required List<String> selectedIds,
    required String planType,
  }) {
    if (planType == 'lifetime_full') return lifetimeUpgradePriceBrl;
    if (planType == 'monthly_full') return monthlyUpgradePriceBrl;
    if (selectedIds.isEmpty) return 0.0;
    if (!customPerApiPricingEnabled || planType == 'single_global') {
      return globalBundlePriceBrl;
    }
    var sum = 0.0;
    for (final b in capabilityBundles) {
      final id = (b['id'] ?? '').toString();
      if (selectedIds.contains(id)) {
        final px = double.tryParse('${b['price_brl'] ?? globalBundlePriceBrl}') ??
            globalBundlePriceBrl;
        sum += px;
      }
    }
    return sum > 0 ? double.parse(sum.toStringAsFixed(2)) : globalBundlePriceBrl;
  }

  bool canUseMarketplaceFeature() => true;

  Future<({bool allowed, int remainingTurns, String reason})> checkLiveAiQuota({
    required bool isOwnerAdmin,
  }) async {
    await _ensureTodayCounter();
    if (isOwnerAdmin) {
      return (
        allowed: true,
        remainingTurns: 9999,
        reason: 'Modo Administrador/Dono ativo sem restrição de cota.',
      );
    }
    final dailyLeft = (maxLiveTurnsPerDay - usedLiveTurnsToday).clamp(0, 9999);
    final totalLeft = dailyLeft + extraLiveTurnsBalance;
    if (totalLeft > 0) {
      return (
        allowed: true,
        remainingTurns: totalLeft,
        reason: 'Cota diária disponível.',
      );
    }
    return (
      allowed: false,
      remainingTurns: 0,
      reason:
          'Limite diário anti-abuso do Assistente ao Vivo ($maxLiveTurnsPerDay interações/dia) atingido. O guia gratuito e todas as funções de intermediação continuam liberados.',
    );
  }

  Future<void> consumeLiveAiTurn({required bool isOwnerAdmin}) async {
    if (isOwnerAdmin) return;
    await _ensureTodayCounter();
    final prefs = await SharedPreferences.getInstance();
    if (usedLiveTurnsToday < maxLiveTurnsPerDay) {
      usedLiveTurnsToday += 1;
      await prefs.setInt(_prefTurnsKey, usedLiveTurnsToday);
    } else if (extraLiveTurnsBalance > 0) {
      extraLiveTurnsBalance -= 1;
      await prefs.setInt(_prefExtraCreditsKey, extraLiveTurnsBalance);
    }
    notifyListeners();
  }

  Future<void> creditExtraTurns(int turns) async {
    if (turns <= 0) return;
    final prefs = await SharedPreferences.getInstance();
    extraLiveTurnsBalance += turns;
    await prefs.setInt(_prefExtraCreditsKey, extraLiveTurnsBalance);
    notifyListeners();
  }
}
