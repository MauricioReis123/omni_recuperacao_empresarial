import 'package:shared_preferences/shared_preferences.dart';

/// Contrato unificado de roteamento entre Flutter -> recuperacaoEmpresarial-backend.php
/// seguindo o padrão canônico `omni_global_router` + `omni_get_router_nonce` + cache HTTP/HTTPS.
class OmniRouterConfig {
  static const String prefBackendDomainKey = 'omni_rec_backend_domain_v1';
  static const String prefBackendSchemeKey = 'omni_rec_backend_scheme_v1';

  static const String defaultScheme = 'http';
  static const String defaultDomain = '192.168.12.9/servshop';
  static const String backendFile = 'recuperacaoEmpresarial-backend.php';
  static const String backendClassName = 'Omni_Recuperacao_Empresarial_Backend';
  static const String routerAction = 'omni_global_router';
  static const String nonceAction = 'omni_get_router_nonce';

  static const Duration connectionTestTimeout = Duration(seconds: 12);
  static const Duration defaultTimeout = Duration(seconds: 18);

  static String normalizeScheme(String? rawScheme) {
    final clean = (rawScheme ?? '').trim().toLowerCase();
    return clean == 'https' ? 'https' : 'http';
  }

  static bool isIpOrLocalHost(String host) {
    final lower = host.toLowerCase().trim();
    if (lower == 'localhost' || lower.startsWith('localhost:')) return true;
    return RegExp(r'^\d{1,3}(\.\d{1,3}){3}(:\d+)?$').hasMatch(lower);
  }

  static String normalizeBackendDomain(
    String rawInput, {
    String preferredScheme = defaultScheme,
  }) {
    var s = rawInput.trim();
    if (s.isEmpty) return defaultDomain;

    String? explicitScheme;
    final schemeMatch = RegExp(r'^(https?)://', caseSensitive: false).firstMatch(s);
    if (schemeMatch != null) {
      explicitScheme = schemeMatch.group(1)!.toLowerCase();
      s = s.substring(schemeMatch.end);
    }
    s = s.replaceAll(RegExp(r'^/+'), '');
    s = s.replaceAll(RegExp(r'/wp-admin/admin-ajax\.php.*$', caseSensitive: false), '');
    s = s.replaceAll(RegExp(r'/recuperacaoEmpresarial-backend\.php.*$', caseSensitive: false), '');
    s = s.replaceAll(RegExp(r'/+$'), '');
    if (s.isEmpty) return defaultDomain;

    final scheme = explicitScheme ?? normalizeScheme(preferredScheme);
    return '$scheme://$s';
  }

  static bool isValidBackendDomainInput(
    String rawInput, {
    String preferredScheme = defaultScheme,
  }) {
    final normalized = normalizeBackendDomain(rawInput, preferredScheme: preferredScheme);
    final uri = Uri.tryParse(normalized);
    if (uri == null || uri.host.trim().isEmpty) return false;
    return uri.scheme == 'http' || uri.scheme == 'https';
  }

  static String extractSchemeFromDomain(
    String rawInput, {
    String fallbackScheme = defaultScheme,
  }) {
    final m = RegExp(r'^(https?)://', caseSensitive: false).firstMatch(rawInput.trim());
    if (m != null) return normalizeScheme(m.group(1));
    return normalizeScheme(fallbackScheme);
  }

  static String resolveAjaxEndpointFromDomain(
    String rawDomain, {
    String preferredScheme = defaultScheme,
  }) {
    final normalized = normalizeBackendDomain(rawDomain, preferredScheme: preferredScheme);
    return '$normalized/wp-admin/admin-ajax.php';
  }

  static String resolveStandaloneEndpointFromDomain(
    String rawDomain, {
    String preferredScheme = defaultScheme,
  }) {
    final normalized = normalizeBackendDomain(rawDomain, preferredScheme: preferredScheme);
    return '$normalized/$backendFile';
  }

  static List<String> candidateAjaxEndpoints(
    String rawDomain, {
    String preferredScheme = defaultScheme,
  }) {
    final scheme = normalizeScheme(preferredScheme);
    final normalized = normalizeBackendDomain(rawDomain, preferredScheme: scheme);
    final list = <String>[
      resolveAjaxEndpointFromDomain(normalized, preferredScheme: scheme),
      '$normalized/wp-content/plugins/omni-multidropshipping-core/includes/integrations/$backendFile',
      resolveStandaloneEndpointFromDomain(normalized, preferredScheme: scheme),
    ];
    return list.toSet().toList();
  }

  static String resolveAdminPanelUrlFromDomain(
    String rawDomain, {
    String preferredScheme = defaultScheme,
  }) {
    final normalized = normalizeBackendDomain(rawDomain, preferredScheme: preferredScheme);
    return '$normalized/painelRecuperacaoEmpresarial.php';
  }

  static String get baseUrl => resolveAjaxEndpointFromDomain(defaultDomain, preferredScheme: defaultScheme);

  static Future<Map<String, String>> loadCachedDomainConfig() async {
    final prefs = await SharedPreferences.getInstance();
    final savedScheme = normalizeScheme(prefs.getString(prefBackendSchemeKey));
    final savedDomain = normalizeBackendDomain(
      prefs.getString(prefBackendDomainKey) ?? defaultDomain,
      preferredScheme: savedScheme,
    );
    return {
      'scheme': savedScheme,
      'domain': savedDomain,
      'ajaxUrl': resolveAjaxEndpointFromDomain(savedDomain, preferredScheme: savedScheme),
      'standaloneUrl': resolveStandaloneEndpointFromDomain(savedDomain, preferredScheme: savedScheme),
    };
  }
}
