import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../tools/backends_service.dart';

/// Bureaus reais de crédito configuráveis no servidor PHP.
enum OmniRecCreditBureau {
  serasaExperian('serasa_experian', 'Serasa Experian'),
  boaVistaScpc('boa_vista_scpc', 'Boa Vista SCPC'),
  spcBrasil('spc_brasil', 'SPC Brasil'),
  quod('quod', 'Quod'),
  transUnion('transunion', 'TransUnion'),
  assertiva('assertiva', 'Assertiva');

  const OmniRecCreditBureau(this.id, this.label);
  final String id;
  final String label;
}

/// Motor de Inteligência Artificial (Diagnóstico + Predição de Crédito/Score + Gemini Live via PHP seguro).
class OmniRecAiEngineService extends ChangeNotifier {
  OmniRecAiEngineService._();
  static final OmniRecAiEngineService instance = OmniRecAiEngineService._();

  static const String _prefUseExternalCreditApisKey = 'omni_rec_use_external_credit_apis_v1';

  bool _useExternalCreditApis = true;
  bool _prefsLoaded = false;

  bool get useExternalCreditApis => _useExternalCreditApis;

  Future<void> loadPreferences() async {
    if (_prefsLoaded) return;
    final prefs = await SharedPreferences.getInstance();
    _useExternalCreditApis = prefs.getBool(_prefUseExternalCreditApisKey) ?? true;
    _prefsLoaded = true;
    notifyListeners();
  }

  /// Chave configurável pelo usuário para habilitar/desabilitar consultas a bureaus externos de crédito.
  Future<void> setUseExternalCreditApis(bool enabled) async {
    _useExternalCreditApis = enabled;
    _prefsLoaded = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefUseExternalCreditApisKey, enabled);
    notifyListeners();
    await OmniBackendUniversal.executar(
      targetMethod: 'credito_pref_usuario_salvar',
      arguments: {'usar_apis_credito_externas': enabled},
      queueIfOffline: true,
    );
  }

  Future<Map<String, dynamic>> analisarCreditoPreditivo({
    required String documento,
    required String tipoPessoa,
    required double faturamentoOuRenda,
    required double passivoTotal,
    double valorSolicitado = 0,
    List<OmniRecCreditBureau> bureaus = const [
      OmniRecCreditBureau.serasaExperian,
      OmniRecCreditBureau.boaVistaScpc,
      OmniRecCreditBureau.spcBrasil,
    ],
  }) async {
    await loadPreferences();
    return OmniBackendUniversal.executar(
      targetMethod: 'credito_analisar_bureaus',
      arguments: {
        'documento': documento,
        'tipo_pessoa': tipoPessoa,
        'faturamento_ou_renda': faturamentoOuRenda,
        'passivo_total': passivoTotal,
        'valor_solicitado': valorSolicitado,
        'usar_apis_externas': _useExternalCreditApis,
        'bureaus': bureaus.map((b) => b.id).toList(),
      },
    );
  }

  Future<Map<String, dynamic>> perguntarLive({
    required String pergunta,
    required String routeId,
    required String screenTitle,
    List<Map<String, String>> historico = const [],
    String tipoPessoa = 'PJ',
    String countryCode = 'BR',
  }) {
    return OmniBackendUniversal.executar(
      targetMethod: 'assistente_live_perguntar',
      arguments: {
        'pergunta': pergunta,
        'route_id': routeId,
        'screen_title': screenTitle,
        'tipo_pessoa': tipoPessoa,
        'country_code': countryCode,
        'live_mode': true,
        'historico': historico.take(10).toList(),
      },
    );
  }
}
