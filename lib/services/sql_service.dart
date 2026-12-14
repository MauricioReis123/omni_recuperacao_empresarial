import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../tools/backends_service.dart';

/// Cache local estruturado por tabela + consultas seguras no servidor PHP.
/// Nenhuma credencial SQL ou chave externa permanece no aplicativo Dart.
class OmniRecSqlService {
  OmniRecSqlService._();
  static final OmniRecSqlService instance = OmniRecSqlService._();

  static const String _prefix = 'omni_rec_sql_cache_';

  Future<void> saveTableSnapshot(
    String tableName,
    List<Map<String, dynamic>> rows,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      '$_prefix$tableName',
      jsonEncode({
        'updated_at': DateTime.now().toIso8601String(),
        'rows': rows,
      }),
    );
  }

  Future<List<Map<String, dynamic>>> loadTableSnapshot(String tableName) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_prefix$tableName');
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final list = decoded['rows'] as List? ?? [];
      return list
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>> queryRemoteAction({
    required String targetMethod,
    Map<String, dynamic> arguments = const {},
    String? cacheTableName,
  }) async {
    final res = await OmniBackendUniversal.executar(
      targetMethod: targetMethod,
      arguments: arguments,
    );
    if (res['sucesso'] == true &&
        cacheTableName != null &&
        res['itens'] is List) {
      final rows = (res['itens'] as List)
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      await saveTableSnapshot(cacheTableName, rows);
    }
    return res;
  }
}
