import '../tools/backends_service.dart';
import '../tools/ponte_sincronizacao_service.dart';
import '../tools/validadores_omni_service.dart';

/// Blindagem Anti-Fuga de PII, autenticação e validação fiscal (PJ e PF).
class OmniRecSegurancaAcessoService {
  OmniRecSegurancaAcessoService._();
  static final OmniRecSegurancaAcessoService instance =
      OmniRecSegurancaAcessoService._();

  bool get possuiSessaoAtiva =>
      (OmniBackendUniversal.tokenSessao ?? '').isNotEmpty;

  String blindarTexto(
    String texto, {
    List<String> extraTerms = const [],
  }) =>
      PonteSincronizacaoService.blindarTexto(texto, extraTerms: extraTerms);

  bool validarDocumento(String doc, {String countryCode = 'BR'}) =>
      ValidadoresOmniService.validarDocumentoFiscalPorPais(doc, countryCode);
}
