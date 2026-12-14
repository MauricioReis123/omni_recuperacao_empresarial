import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../tools/backends_service.dart';

/// Serviço centralizado de Firebase (FCM HTTP v1 + RTDB Bridges via servidor PHP).
class OmniRecFirebaseService {
  OmniRecFirebaseService._();
  static final OmniRecFirebaseService instance = OmniRecFirebaseService._();

  Future<String?> syncFcmToken() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null && token.isNotEmpty) {
        await OmniBackendUniversal.executar(
          targetMethod: 'fcm_registrar_token',
          arguments: {'fcm_token': token},
        );
      }
      return token;
    } catch (_) {
      return null;
    }
  }
}
