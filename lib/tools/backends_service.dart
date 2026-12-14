import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/omni_router_config.dart';

/// Cliente universal de comunicação segura com o backend PHP `recuperacaoEmpresarial-backend.php`.
/// Compatível 100% com `functions.php` (`omni_get_router_nonce` + `omni_global_dynamic_router` via
/// `$_POST['nonce']` + `$_POST['payload']`) e execução standalone PHP direta.
/// Nenhuma credencial sensível, chave de API ou chave Pix permanece neste arquivo.
class OmniBackendUniversal {
  OmniBackendUniversal._();

  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  static const String _prefTokenKey = 'omni_rec_session_jwt_v1';
  static const String _prefOutboxKey = 'omni_rec_offline_outbox_v1';

  static String _configuredScheme = OmniRouterConfig.defaultScheme;
  static String _configuredDomain = OmniRouterConfig.defaultDomain;
  static String _ajaxUrl = OmniRouterConfig.baseUrl;
  static String _urlAjaxBase = OmniRouterConfig.baseUrl;
  static String _urlStandaloneBase =
      OmniRouterConfig.resolveStandaloneEndpointFromDomain(
    OmniRouterConfig.defaultDomain,
  );
  static String _urlRestBase = OmniRouterConfig.normalizeBackendDomain(
    OmniRouterConfig.defaultDomain,
  );

  static bool _hasCustomDomain = false;
  static String? _tokenSessao;
  static String? _cachedNonce;
  static String? _cachedNonceEndpoint;
  static DateTime? _nonceFetchedAt;
  static String? _lastWorkingEndpoint;
  static int _endpointEpoch = 0;
  static int _timeoutSegundos = 25;

  static String get urlRestBase => _urlRestBase;
  static String get urlAjaxBase => _urlAjaxBase;
  static String get resolvedAjaxUrl => _ajaxUrl;
  static String get configuredScheme => _configuredScheme;
  static String get configuredDomain => _configuredDomain;
  static bool get hasCustomDomain => _hasCustomDomain;
  static String? get tokenSessao => _tokenSessao;

  static bool _isLocalOrConfiguredHost(String host) {
    final lower = host.trim().toLowerCase();
    if (lower.isEmpty) return false;
    final cfgHost = (Uri.tryParse(_configuredDomain)?.host ?? '').toLowerCase();
    if (cfgHost.isNotEmpty && lower == cfgHost) return true;
    if (lower == 'localhost' || lower == '127.0.0.1' || lower == '10.0.2.2') {
      return true;
    }
    if (lower.startsWith('192.168.') || lower.startsWith('10.')) return true;
    final m172 = RegExp(r'^172\.(\d{1,3})\.').firstMatch(lower);
    if (m172 != null) {
      final second = int.tryParse(m172.group(1) ?? '') ?? 0;
      if (second >= 16 && second <= 31) return true;
    }
    if (lower.endsWith('.local') ||
        lower.endsWith('.test') ||
        lower.endsWith('.lan') ||
        lower.endsWith('.home')) {
      return true;
    }
    return false;
  }

  static HttpClient _newRawClient({Duration? connectTimeout}) {
    return HttpClient()
      ..connectionTimeout = connectTimeout ?? const Duration(seconds: 5)
      ..idleTimeout = const Duration(seconds: 25)
      ..autoUncompress = true
      ..findProxy = ((Uri uri) {
        if (_isLocalOrConfiguredHost(uri.host)) return 'DIRECT';
        return HttpClient.findProxyFromEnvironment(uri);
      })
      ..badCertificateCallback = (X509Certificate cert, String host, int port) {
        return _isLocalOrConfiguredHost(host);
      };
  }

  static Uri _rewriteLoopbackRedirect(Uri currentUri, String locationHeader) {
    final redirected = currentUri.resolve(locationHeader.trim());
    final hostLower = redirected.host.trim().toLowerCase();
    final isLoopbackOrLocalAlias = hostLower == 'localhost' ||
        hostLower == '127.0.0.1' ||
        hostLower == '::1' ||
        hostLower.endsWith('.test') ||
        hostLower.endsWith('.local') ||
        hostLower.endsWith('.lan') ||
        hostLower.endsWith('.home');
    if (isLoopbackOrLocalAlias && hostLower != currentUri.host.toLowerCase()) {
      return redirected.replace(
        scheme: currentUri.scheme,
        host: currentUri.host,
        port: currentUri.hasPort ? currentUri.port : null,
      );
    }
    return redirected;
  }

  static dynamic _decodeJsonSafely(String rawBody) {
    var clean = rawBody.trim();
    if (clean.isEmpty) return null;
    if (clean.codeUnitAt(0) == 0xFEFF) {
      clean = clean.substring(1).trim();
    }
    try {
      return jsonDecode(clean);
    } catch (_) {
      final start = clean.indexOf('{');
      final end = clean.lastIndexOf('}');
      if (start >= 0 && end > start) {
        try {
          return jsonDecode(clean.substring(start, end + 1));
        } catch (_) {}
      }
      return null;
    }
  }

  static String _cleanBase(String raw) {
    final t = raw.trim();
    return t.endsWith('/') ? t.substring(0, t.length - 1) : t;
  }

  static Future<void> configurarAmbiente({
    required String urlProducao,
    String? urlDesenvolvimento,
    bool isDev = false,
    int timeoutSegundos = 25,
  }) async {
    _timeoutSegundos = timeoutSegundos;
    final defaultRaw =
        isDev && urlDesenvolvimento != null ? urlDesenvolvimento : urlProducao;
    await loadConfiguredDomain(fallbackRaw: defaultRaw);
    await loadSessionToken();
  }

  static Future<void> definirTokenSessao(String? token) async {
    _tokenSessao =
        (token != null && token.trim().isNotEmpty) ? token.trim() : null;
    try {
      if (_tokenSessao == null) {
        await _secureStorage.delete(key: _prefTokenKey);
      } else {
        await _secureStorage.write(key: _prefTokenKey, value: _tokenSessao!);
      }
    } catch (_) {
      final prefs = await SharedPreferences.getInstance();
      if (_tokenSessao == null) {
        await prefs.remove(_prefTokenKey);
      } else {
        await prefs.setString(_prefTokenKey, _tokenSessao!);
      }
    }
  }

  static Future<String?> loadSessionToken() async {
    if (_tokenSessao != null && _tokenSessao!.isNotEmpty) return _tokenSessao;
    try {
      _tokenSessao = await _secureStorage.read(key: _prefTokenKey);
    } catch (_) {
      final prefs = await SharedPreferences.getInstance();
      _tokenSessao = prefs.getString(_prefTokenKey);
    }
    return _tokenSessao;
  }

  static Future<void> loadConfiguredDomain({String? fallbackRaw}) async {
    final prefs = await SharedPreferences.getInstance();
    final savedDomain = prefs.getString(OmniRouterConfig.prefBackendDomainKey);
    final savedScheme = prefs.getString(OmniRouterConfig.prefBackendSchemeKey);

    if (savedDomain != null && savedDomain.trim().isNotEmpty) {
      _hasCustomDomain = true;
      _configuredScheme = OmniRouterConfig.normalizeScheme(savedScheme);
      _applyDomainState(savedDomain, scheme: _configuredScheme);
      return;
    }

    _hasCustomDomain = false;
    final baseRaw = (fallbackRaw != null && fallbackRaw.trim().isNotEmpty)
        ? fallbackRaw
        : OmniRouterConfig.defaultDomain;
    _configuredScheme = OmniRouterConfig.extractSchemeFromDomain(baseRaw);
    _applyDomainState(baseRaw, scheme: _configuredScheme);
  }

  static void _applyDomainState(String rawDomain, {String? scheme}) {
    final chosenScheme =
        OmniRouterConfig.normalizeScheme(scheme ?? _configuredScheme);
    final normalized = OmniRouterConfig.normalizeBackendDomain(
      rawDomain,
      preferredScheme: chosenScheme,
    );
    _configuredScheme = OmniRouterConfig.extractSchemeFromDomain(
      normalized,
      fallbackScheme: chosenScheme,
    );
    _configuredDomain = normalized;
    _urlRestBase = _cleanBase(normalized);
    _urlAjaxBase = OmniRouterConfig.resolveAjaxEndpointFromDomain(
      normalized,
      preferredScheme: _configuredScheme,
    );
    _ajaxUrl = _urlAjaxBase;
    _urlStandaloneBase = OmniRouterConfig.resolveStandaloneEndpointFromDomain(
      normalized,
      preferredScheme: _configuredScheme,
    );
    ++_endpointEpoch;
    _cachedNonce = null;
    _cachedNonceEndpoint = null;
    _nonceFetchedAt = null;
    _lastWorkingEndpoint = null;
  }

  static Future<Map<String, String>> setConfiguredScheme(
    String scheme, {
    String? currentRawDomain,
  }) async {
    final normalizedScheme = OmniRouterConfig.normalizeScheme(scheme);
    final targetInput =
        (currentRawDomain != null && currentRawDomain.trim().isNotEmpty)
            ? currentRawDomain.trim()
            : _configuredDomain;
    final withoutScheme = targetInput.replaceFirst(
      RegExp(r'^https?://', caseSensitive: false),
      '',
    );
    return saveConfiguredDomain(
      '$normalizedScheme://$withoutScheme',
      scheme: normalizedScheme,
      prewarm: false,
    );
  }

  static Future<Map<String, String>> saveConfiguredDomain(
    String rawDomain, {
    String? scheme,
    bool prewarm = true,
  }) async {
    final normalizedScheme = OmniRouterConfig.normalizeScheme(
      scheme ??
          OmniRouterConfig.extractSchemeFromDomain(
            rawDomain,
            fallbackScheme: _configuredScheme,
          ),
    );
    if (!OmniRouterConfig.isValidBackendDomainInput(
      rawDomain,
      preferredScheme: normalizedScheme,
    )) {
      throw const FormatException(
        'Informe um domínio ou IP válido (ex: 192.168.12.9/servshop).',
      );
    }
    final normalized = OmniRouterConfig.normalizeBackendDomain(
      rawDomain,
      preferredScheme: normalizedScheme,
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      OmniRouterConfig.prefBackendSchemeKey,
      normalizedScheme,
    );
    await prefs.setString(OmniRouterConfig.prefBackendDomainKey, normalized);
    _hasCustomDomain = true;
    _applyDomainState(normalized, scheme: normalizedScheme);

    if (prewarm) {
      unawaited(_prewarmBestCandidate());
    }
    return {
      'scheme': _configuredScheme,
      'domain': _configuredDomain,
      'ajaxUrl': _urlAjaxBase,
      'standaloneUrl': _urlStandaloneBase,
    };
  }

  static Future<Map<String, String>> resetConfiguredDomain() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(OmniRouterConfig.prefBackendDomainKey);
    await prefs.setString(
      OmniRouterConfig.prefBackendSchemeKey,
      OmniRouterConfig.defaultScheme,
    );
    _hasCustomDomain = false;
    _applyDomainState(
      OmniRouterConfig.defaultDomain,
      scheme: OmniRouterConfig.defaultScheme,
    );
    return {
      'scheme': _configuredScheme,
      'domain': _configuredDomain,
      'ajaxUrl': _urlAjaxBase,
      'standaloneUrl': _urlStandaloneBase,
    };
  }

  static List<String> _buildEndpointCandidates() {
    final list = <String>[];
    if (_lastWorkingEndpoint != null &&
        _lastWorkingEndpoint!.isNotEmpty &&
        Uri.tryParse(_lastWorkingEndpoint!)?.scheme.toLowerCase() ==
            _configuredScheme) {
      list.add(_lastWorkingEndpoint!);
    }
    for (final ep in OmniRouterConfig.candidateAjaxEndpoints(
      _configuredDomain,
      preferredScheme: _configuredScheme,
    )) {
      if (!list.contains(ep)) list.add(ep);
    }
    return list;
  }

  static Future<void> _prewarmBestCandidate() async {
    await testRouterConnection();
  }

  static Future<
      ({
        String? nonce,
        int? statusCode,
        String? error,
        bool tcpReachable,
        String? resolvedEndpoint,
      })> _probeNonceAtEndpoint(
    String target, {
    Duration? timeout,
  }) async {
    final totalTimeout = timeout ?? const Duration(seconds: 6);
    final parsedBase = Uri.tryParse(target);
    if (parsedBase == null || parsedBase.host.isEmpty) {
      return (
        nonce: null,
        statusCode: null,
        error: 'Endpoint inválido: $target',
        tcpReachable: false,
        resolvedEndpoint: null,
      );
    }

    if (kIsWeb) {
      try {
        final sep = target.contains('?') ? '&' : '?';
        final ts = DateTime.now().millisecondsSinceEpoch;
        final uri =
            Uri.parse('$target${sep}action=${OmniRouterConfig.nonceAction}&_t=$ts');
        final res = await http.get(
          uri,
          headers: const {
            'Accept': 'application/json',
            'Cache-Control': 'no-cache',
          },
        ).timeout(totalTimeout);
        if (res.statusCode >= 200 && res.statusCode < 300) {
          final parsed = _decodeJsonSafely(res.body);
          if (parsed is Map) {
            final data = parsed['data'];
            final nonce = (data is Map ? data['nonce'] : null) ?? parsed['nonce'];
            final nonceStr = nonce?.toString().trim() ?? '';
            if (nonceStr.isNotEmpty) {
              return (
                nonce: nonceStr,
                statusCode: res.statusCode,
                error: null,
                tcpReachable: true,
                resolvedEndpoint: target,
              );
            }
          }
        }
        return (
          nonce: null,
          statusCode: res.statusCode,
          error: 'HTTP ${res.statusCode}',
          tcpReachable: true,
          resolvedEndpoint: null,
        );
      } catch (e) {
        return (
          nonce: null,
          statusCode: null,
          error: e.toString(),
          tcpReachable: false,
          resolvedEndpoint: null,
        );
      }
    }

    final budgetSw = Stopwatch()..start();
    Duration remainingBudget() {
      final left = totalTimeout - budgetSw.elapsed;
      return left > const Duration(milliseconds: 500)
          ? left
          : const Duration(milliseconds: 500);
    }

    final connectCap = totalTimeout < const Duration(seconds: 4)
        ? totalTimeout
        : const Duration(seconds: 4);
    final probeClient = _newRawClient(connectTimeout: connectCap);
    var sawHttpResponse = false;

    try {
      final sep = target.contains('?') ? '&' : '?';
      final ts = DateTime.now().millisecondsSinceEpoch;
      var currentUri =
          Uri.parse('$target${sep}action=${OmniRouterConfig.nonceAction}&_t=$ts');

      for (var hop = 0; hop < 3; hop++) {
        if (budgetSw.elapsed >= totalTimeout) {
          return (
            nonce: null,
            statusCode: null,
            error: 'Tempo esgotado em $target',
            tcpReachable: sawHttpResponse,
            resolvedEndpoint: null,
          );
        }

        final request =
            await probeClient.getUrl(currentUri).timeout(remainingBudget());
        request.followRedirects = false;
        request.headers.set(HttpHeaders.acceptHeader, 'application/json');
        request.headers.set(
          HttpHeaders.cacheControlHeader,
          'no-cache, no-store, must-revalidate',
        );
        request.headers.set('Pragma', 'no-cache');
        request.headers.set(HttpHeaders.connectionHeader, 'close');
        request.headers.set('X-App-Client', 'omni_recuperacao_flutter');

        final response = await request.close().timeout(remainingBudget());
        sawHttpResponse = true;

        if (response.statusCode >= 300 &&
            response.statusCode < 400 &&
            response.headers.value(HttpHeaders.locationHeader) != null) {
          await response
              .drain<void>()
              .timeout(const Duration(seconds: 2))
              .catchError((_) {});
          final loc = response.headers.value(HttpHeaders.locationHeader)!;
          final nextUri = _rewriteLoopbackRedirect(currentUri, loc);
          if (nextUri == currentUri) break;
          currentUri = nextUri;
          continue;
        }

        final body = await utf8.decoder
            .bind(response)
            .join()
            .timeout(remainingBudget());

        if (response.statusCode >= 200 && response.statusCode < 300) {
          final parsed = _decodeJsonSafely(body);
          if (parsed is Map) {
            final data = parsed['data'];
            final nonce = (data is Map ? data['nonce'] : null) ?? parsed['nonce'];
            final nonceStr = nonce?.toString().trim() ?? '';
            if (nonceStr.isNotEmpty) {
              final cleanResolved = currentUri
                  .replace(
                    queryParameters:
                        Map<String, String>.from(currentUri.queryParameters)
                          ..remove('action')
                          ..remove('_t'),
                  )
                  .toString()
                  .replaceFirst(RegExp(r'\?$'), '');
              return (
                nonce: nonceStr,
                statusCode: response.statusCode,
                error: null,
                tcpReachable: true,
                resolvedEndpoint: cleanResolved,
              );
            }
          }
          return (
            nonce: null,
            statusCode: response.statusCode,
            error: 'HTTP ${response.statusCode} sem nonce válido em $target',
            tcpReachable: true,
            resolvedEndpoint: null,
          );
        }

        return (
          nonce: null,
          statusCode: response.statusCode,
          error: 'HTTP ${response.statusCode}',
          tcpReachable: true,
          resolvedEndpoint: null,
        );
      }

      return (
        nonce: null,
        statusCode: 302,
        error: 'Excesso de redirecionamentos em $target',
        tcpReachable: true,
        resolvedEndpoint: null,
      );
    } on SocketException catch (e) {
      final port = parsedBase.hasPort
          ? parsedBase.port
          : (parsedBase.scheme == 'https' ? 443 : 80);
      return (
        nonce: null,
        statusCode: null,
        error: 'Porta $port inacessível em ${parsedBase.host} (${e.message})',
        tcpReachable: false,
        resolvedEndpoint: null,
      );
    } on TimeoutException {
      return (
        nonce: null,
        statusCode: null,
        error: 'Tempo esgotado aguardando $target',
        tcpReachable: sawHttpResponse,
        resolvedEndpoint: null,
      );
    } catch (e) {
      return (
        nonce: null,
        statusCode: null,
        error: e.toString(),
        tcpReachable: sawHttpResponse,
        resolvedEndpoint: null,
      );
    } finally {
      try {
        probeClient.close(force: true);
      } catch (_) {}
    }
  }

  static String _encodeFormBody(Map<String, String> fields) {
    return fields.entries
        .map(
          (e) =>
              '${Uri.encodeQueryComponent(e.key)}=${Uri.encodeQueryComponent(e.value)}',
        )
        .join('&');
  }

  static Future<({int statusCode, String body, String resolvedUrl})>
      _postFormPreservingBody(
    String endpointUrl, {
    required Map<String, String> headers,
    required Map<String, String> formBody,
    required Duration timeout,
  }) async {
    if (kIsWeb) {
      final res = await http
          .post(Uri.parse(endpointUrl), headers: headers, body: formBody)
          .timeout(timeout);
      return (
        statusCode: res.statusCode,
        body: res.body,
        resolvedUrl: endpointUrl,
      );
    }

    final sw = Stopwatch()..start();
    Duration remaining() {
      final left = timeout - sw.elapsed;
      return left > const Duration(milliseconds: 500)
          ? left
          : const Duration(milliseconds: 500);
    }

    final encodedBytes = utf8.encode(_encodeFormBody(formBody));
    final client = _newRawClient(
      connectTimeout: timeout < const Duration(seconds: 5)
          ? timeout
          : const Duration(seconds: 5),
    );
    var currentUri = Uri.parse(endpointUrl);

    try {
      for (var hop = 0; hop < 3; hop++) {
        final req = await client.postUrl(currentUri).timeout(remaining());
        req.followRedirects = false;
        headers.forEach((k, v) {
          req.headers.set(k, v);
        });
        req.headers.contentLength = encodedBytes.length;
        req.add(encodedBytes);

        final resp = await req.close().timeout(remaining());
        if (resp.statusCode >= 300 &&
            resp.statusCode < 400 &&
            resp.headers.value(HttpHeaders.locationHeader) != null) {
          await resp
              .drain<void>()
              .timeout(const Duration(seconds: 2))
              .catchError((_) {});
          final loc = resp.headers.value(HttpHeaders.locationHeader)!;
          final nextUri = _rewriteLoopbackRedirect(currentUri, loc);
          if (nextUri == currentUri) {
            return (
              statusCode: resp.statusCode,
              body: '',
              resolvedUrl: currentUri.toString(),
            );
          }
          currentUri = nextUri;
          continue;
        }

        final bodyText =
            await utf8.decoder.bind(resp).join().timeout(remaining());
        return (
          statusCode: resp.statusCode,
          body: bodyText,
          resolvedUrl: currentUri.toString(),
        );
      }
      return (
        statusCode: 302,
        body: '',
        resolvedUrl: currentUri.toString(),
      );
    } finally {
      try {
        client.close(force: true);
      } catch (_) {}
    }
  }

  static Future<String?> fetchRouterNonce({
    String? endpointUrl,
    Duration? timeout,
    bool forceRefresh = false,
  }) async {
    final reqEpoch = _endpointEpoch;
    final now = DateTime.now();
    if (!forceRefresh &&
        _cachedNonce != null &&
        _cachedNonce!.isNotEmpty &&
        _nonceFetchedAt != null &&
        now.difference(_nonceFetchedAt!).inMinutes < 10 &&
        (endpointUrl == null || endpointUrl == _cachedNonceEndpoint)) {
      return _cachedNonce;
    }

    final targets =
        endpointUrl != null ? [endpointUrl] : _buildEndpointCandidates();
    for (final target in targets) {
      final fetched = await _probeNonceAtEndpoint(target, timeout: timeout);
      if (reqEpoch != _endpointEpoch) return null;
      if (fetched.nonce != null && fetched.nonce!.isNotEmpty) {
        final effectiveEp = fetched.resolvedEndpoint ?? target;
        _cachedNonce = fetched.nonce;
        _cachedNonceEndpoint = effectiveEp;
        _nonceFetchedAt = DateTime.now();
        _ajaxUrl = effectiveEp;
        _lastWorkingEndpoint = effectiveEp;
        return _cachedNonce;
      }
    }
    return null;
  }

  static Future<Map<String, dynamic>> testRouterConnection() async {
    final candidates = _buildEndpointCandidates();
    final errors = <String>[];

    for (final endpoint in candidates) {
      try {
        final probe = await _probeNonceAtEndpoint(
          endpoint,
          timeout: const Duration(seconds: 6),
        );
        if (probe.nonce == null || probe.nonce!.isEmpty) {
          errors.add('$endpoint -> ${probe.error ?? 'sem nonce'}');
          continue;
        }

        final targetEp = probe.resolvedEndpoint ?? endpoint;
        _cachedNonce = probe.nonce;
        _cachedNonceEndpoint = targetEp;
        _nonceFetchedAt = DateTime.now();

        final resp = await executar(
          targetMethod: 'ping',
          arguments: const {'source': 'connection_test'},
          endpointOverride: targetEp,
          timeout: OmniRouterConfig.connectionTestTimeout,
          forceRefreshNonce: false,
        );
        if (resp['sucesso'] == true || resp['success'] == true) {
          _lastWorkingEndpoint = targetEp;
          _ajaxUrl = targetEp;
          return {
            'ok': true,
            'scheme': _configuredScheme,
            'domain': _configuredDomain,
            'ajaxUrl': targetEp,
            'message':
                'Conexão autenticada via omni_global_router em $targetEp (${_configuredScheme.toUpperCase()}).',
          };
        }
        errors.add(
          '$targetEp -> ${resp['mensagem'] ?? resp['erro'] ?? 'sem resposta'}',
        );
      } catch (e) {
        errors.add('$endpoint -> $e');
      }
    }

    return {
      'ok': false,
      'scheme': _configuredScheme,
      'domain': _configuredDomain,
      'ajaxUrl': _urlAjaxBase,
      'message':
          'Servidor PHP inacessível (${_configuredScheme.toUpperCase()} em $_configuredDomain). Modo offline independente continua operante. Detalhe: ${errors.take(2).join(' | ')}',
    };
  }

  static String _normalizeMethodName(String rawMethod) {
    return rawMethod
        .trim()
        .replaceAll('.', '_')
        .replaceAll('-', '_')
        .toLowerCase();
  }

  static String? _extractServerErrorMessage(dynamic decoded) {
    if (decoded is! Map) return null;
    final data = decoded['data'];
    return (data is Map ? data['message'] : null)?.toString() ??
        decoded['message']?.toString() ??
        decoded['mensagem']?.toString() ??
        decoded['erro']?.toString();
  }

  /// Execução canônica compatível com `omni_global_dynamic_router` (`functions.php`) e standalone PHP:
  /// envia `action=omni_global_router`, `nonce` (`omni_get_router_nonce`) e `payload` JSON com
  /// `backend_file`, `class_name`, `target_method` e `args`.
  static Future<Map<String, dynamic>> executar({
    String? targetMethod,
    Map<String, dynamic>? arguments,
    String? action,
    Map<String, dynamic>? payload,
    String backendFile = OmniRouterConfig.backendFile,
    String className = OmniRouterConfig.backendClassName,
    String? endpointOverride,
    Duration? timeout,
    bool queueIfOffline = false,
    bool forceRefreshNonce = false,
  }) async {
    final method = (targetMethod ?? action ?? '').trim();
    if (method.isEmpty) {
      return {
        'sucesso': false,
        'success': false,
        'erro': 'Método de destino não informado.',
      };
    }

    final safeMethod = _normalizeMethodName(method);
    final args = Map<String, dynamic>.from(arguments ?? payload ?? const {});
    final token = _tokenSessao ?? await loadSessionToken();
    if (token != null &&
        token.isNotEmpty &&
        (args['session_token'] == null ||
            args['session_token'].toString().trim().isEmpty)) {
      args['session_token'] = token;
    }

    final primaryPayloadJson = jsonEncode({
      'backend_file': backendFile,
      'class_name': className,
      'target_method': safeMethod,
      'args': args,
    });

    final candidates = endpointOverride != null
        ? [endpointOverride]
        : _buildEndpointCandidates();
    final effectiveTimeout = timeout ?? Duration(seconds: _timeoutSegundos);
    final reqEpoch = _endpointEpoch;

    String? lastError;

    for (final ep in candidates) {
      try {
        String? nonce = await fetchRouterNonce(
          endpointUrl: ep,
          timeout: const Duration(seconds: 6),
          forceRefresh: forceRefreshNonce || _cachedNonceEndpoint != ep,
        );
        if (reqEpoch != _endpointEpoch && endpointOverride == null) {
          break;
        }
        final activeEp = (_cachedNonceEndpoint != null &&
                _cachedNonceEndpoint!.isNotEmpty &&
                (endpointOverride == null || _cachedNonceEndpoint == ep))
            ? _cachedNonceEndpoint!
            : ep;

        final idemp =
            'idemp_${DateTime.now().millisecondsSinceEpoch}_${safeMethod.hashCode}';
        final headers = <String, String>{
          'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8',
          'Accept': 'application/json',
          'Cache-Control': 'no-cache',
          'X-Idempotency-Key': idemp,
          'X-App-Client': 'omni_recuperacao_flutter',
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        };

        final formBody = <String, String>{
          'action': OmniRouterConfig.routerAction,
          if (nonce != null && nonce.isNotEmpty) 'nonce': nonce,
          'payload': primaryPayloadJson,
        };

        var response = await _postFormPreservingBody(
          activeEp,
          headers: headers,
          formBody: formBody,
          timeout: effectiveTimeout,
        );

        // HTTP 403 pode indicar nonce expirado — renova uma única vez no mesmo endpoint
        if (response.statusCode == 403) {
          _cachedNonce = null;
          nonce = await fetchRouterNonce(
            endpointUrl: activeEp,
            timeout: const Duration(seconds: 6),
            forceRefresh: true,
          );
          if (nonce != null && nonce.isNotEmpty) {
            formBody['nonce'] = nonce;
            response = await _postFormPreservingBody(
              activeEp,
              headers: headers,
              formBody: formBody,
              timeout: effectiveTimeout,
            );
          }
        }

        // Compatibilidade caso o arquivo PHP no servidor ainda use apenas `dispatch(array $p)`
        if (response.statusCode == 404) {
          final errCheck = _decodeJsonSafely(response.body);
          final errMsg = (_extractServerErrorMessage(errCheck) ?? '').toLowerCase();
          if (errMsg.contains('nao existe') || errMsg.contains('não existe')) {
            final dispatchPayloadJson = jsonEncode({
              'backend_file': backendFile,
              'class_name': className,
              'target_method': 'dispatch',
              'args': <String, dynamic>{
                ...args,
                'operacao': safeMethod,
                'target_method': safeMethod,
                'method': safeMethod,
              },
            });
            response = await _postFormPreservingBody(
              activeEp,
              headers: headers,
              formBody: {
                'action': OmniRouterConfig.routerAction,
                if (nonce != null && nonce.isNotEmpty) 'nonce': nonce,
                'payload': dispatchPayloadJson,
              },
              timeout: effectiveTimeout,
            );
          }
        }

        final decoded = _decodeJsonSafely(response.body);
        if (response.statusCode >= 200 && response.statusCode < 300) {
          if (decoded is Map<String, dynamic>) {
            _lastWorkingEndpoint = response.resolvedUrl;
            _ajaxUrl = response.resolvedUrl;
            if (decoded.containsKey('success') &&
                !decoded.containsKey('sucesso')) {
              decoded['sucesso'] = decoded['success'];
            }
            if (decoded.containsKey('sucesso') &&
                !decoded.containsKey('success')) {
              decoded['success'] = decoded['sucesso'];
            }
            return decoded;
          }
          if (decoded != null) {
            _lastWorkingEndpoint = response.resolvedUrl;
            _ajaxUrl = response.resolvedUrl;
            return {'sucesso': true, 'success': true, 'data': decoded};
          }
        }

        final serverMsg = _extractServerErrorMessage(decoded);
        lastError =
            'HTTP ${response.statusCode}${serverMsg != null && serverMsg.isNotEmpty ? ' ($serverMsg)' : ''} em $activeEp';
      } on TimeoutException {
        lastError =
            'Tempo limite excedido (${effectiveTimeout.inSeconds}s) em $ep';
      } catch (e) {
        lastError = 'Falha de rede ($ep): $e';
      }
    }

    if (queueIfOffline) {
      await _enqueueOfflineCall(method: safeMethod, args: args);
    }

    return {
      'sucesso': false,
      'success': false,
      'offline_fallback': true,
      'erro': lastError ?? 'Backend PHP indisponível no momento.',
      'mensagem': lastError ?? 'Backend PHP indisponível no momento.',
    };
  }

  static Future<void> _enqueueOfflineCall({
    required String method,
    required Map<String, dynamic> args,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefOutboxKey);
      final list = raw != null && raw.isNotEmpty
          ? (jsonDecode(raw) as List).cast<Map<String, dynamic>>()
          : <Map<String, dynamic>>[];
      list.add({
        'method': method,
        'args': args,
        'ts': DateTime.now().toIso8601String(),
      });
      await prefs.setString(_prefOutboxKey, jsonEncode(list.take(30).toList()));
    } catch (e) {
      debugPrint('[OmniBackendUniversal] Erro outbox: $e');
    }
  }

  static Future<int> flushOfflineOutbox() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefOutboxKey);
      if (raw == null || raw.isEmpty) return 0;
      final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      if (list.isEmpty) return 0;

      final remaining = <Map<String, dynamic>>[];
      var sent = 0;
      for (final item in list) {
        final res = await executar(
          targetMethod: item['method']?.toString() ?? '',
          arguments: Map<String, dynamic>.from(item['args'] ?? const {}),
        );
        if (res['sucesso'] == true) {
          sent++;
        } else {
          remaining.add(item);
        }
      }
      await prefs.setString(_prefOutboxKey, jsonEncode(remaining));
      return sent;
    } catch (_) {
      return 0;
    }
  }
}
