import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../config/omni_router_config.dart';
import '../tools/backends_service.dart';
import '../tools/i18n.dart';
import '../tools/voz_andamento_service.dart';
import 'entitlements_and_billing_service.dart';
import 'updates_service.dart';

/// Núcleo central de inicialização do aplicativo OMNI Recuperação & Regularização (PJ e PF).
class OmniRecuperacaoEmpresarialCoreService {
  OmniRecuperacaoEmpresarialCoreService._();
  static final OmniRecuperacaoEmpresarialCoreService instance =
      OmniRecuperacaoEmpresarialCoreService._();

  bool _bootstrapped = false;
  bool get isBootstrapped => _bootstrapped;

  Future<void> initializeAll() async {
    if (_bootstrapped) return;
    _bootstrapped = true;

    try {
      await OmniBackendUniversal.configurarAmbiente(
        urlProducao: OmniRouterConfig.defaultDomain,
        timeoutSegundos: 25,
      );
      await OmniI18nService.instance.init();
      await VozAndamentoService.instance.init();
      try {
        if (Firebase.apps.isEmpty) {
          await Firebase.initializeApp();
        }
      } catch (_) {}
      await OmniRecEntitlementsAndBillingService.instance.syncFromServer();
      await OmniRecUpdatesService.instance.checkForUpdates();
    } catch (e) {
      debugPrint('[OMNI Recuperação Core] Inicialização resiliente: $e');
    }
  }
}
