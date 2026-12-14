export '../tools/mercadopago_service.dart' show MercadoPagoService;
import '../tools/backends_service.dart';

/// Orquestrador de pagamentos Pix / Custódia Escrow e pacotes de expansão Live.
class OmniRecPaymentGatewayService {
  OmniRecPaymentGatewayService._();
  static final OmniRecPaymentGatewayService instance =
      OmniRecPaymentGatewayService._();

  Future<Map<String, dynamic>> checkoutExpansaoRecursos({
    String bundleId = '',
    List<String>? bundleIds,
    String planType = 'custom',
    required String usuarioId,
    String email = '',
  }) {
    final ids = (bundleIds != null && bundleIds.isNotEmpty)
        ? bundleIds
        : (bundleId.isNotEmpty ? [bundleId] : <String>[]);
    return OmniBackendUniversal.executar(
      targetMethod: 'recursos_checkout_pix',
      arguments: {
        if (bundleId.isNotEmpty) 'bundle_id': bundleId,
        if (ids.isNotEmpty) 'bundle_ids': ids,
        'plan_type': planType,
        'usuario_id': usuarioId,
        if (email.isNotEmpty) 'email': email,
      },
    );
  }
}
