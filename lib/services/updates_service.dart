import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';
import '../tools/backends_service.dart';

/// Gerenciador de atualização segura de APK para o app de Reestruturação e Regularização.
class OmniRecUpdatesService extends ChangeNotifier {
  OmniRecUpdatesService._();
  static final OmniRecUpdatesService instance = OmniRecUpdatesService._();

  static const String currentAppVersion = '1.0.0+1';
  String latestVersion = currentAppVersion;
  String minSupportedVersion = '1.0.0';
  String apkDownloadUrl = '';
  bool updateAvailable = false;
  bool forceUpdate = false;

  int _compareSemver(String a, String b) {
    final pa = a.split('+').first.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final pb = b.split('+').first.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    for (int i = 0; i < 3; i++) {
      final va = i < pa.length ? pa[i] : 0;
      final vb = i < pb.length ? pb[i] : 0;
      if (va != vb) return va.compareTo(vb);
    }
    return 0;
  }

  Future<void> checkForUpdates() async {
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
        latestVersion = (cfg['apk_latest_version'] ?? currentAppVersion).toString();
        minSupportedVersion = (cfg['apk_min_version'] ?? '1.0.0').toString();
        apkDownloadUrl = (cfg['apk_download_url'] ?? '').toString().trim();
        updateAvailable = apkDownloadUrl.isNotEmpty &&
            _compareSemver(latestVersion, currentAppVersion) > 0;
        forceUpdate = apkDownloadUrl.isNotEmpty &&
            _compareSemver(currentAppVersion, minSupportedVersion) < 0;
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<bool> openDownloadUrl() async {
    if (apkDownloadUrl.isEmpty) return false;
    final uri = Uri.tryParse(apkDownloadUrl);
    if (uri == null) return false;
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
