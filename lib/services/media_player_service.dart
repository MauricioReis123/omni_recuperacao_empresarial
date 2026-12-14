export '../tools/voz_andamento_service.dart' show VozAndamentoService;
import '../tools/voz_andamento_service.dart';

/// Controlador unificado de voz e alertas sonoros para OMNI Recuperação (PJ e PF).
class OmniRecMediaPlayerService {
  OmniRecMediaPlayerService._();
  static final OmniRecMediaPlayerService instance =
      OmniRecMediaPlayerService._();

  VozAndamentoService get voz => VozAndamentoService.instance;

  Future<void> initialize() => voz.init();

  Future<void> speakText(
    String text, {
    String language = 'pt-BR',
    double speechRate = 1.0,
    String? presetOverride,
  }) =>
      voz.speakText(
        text,
        language: language,
        speechRate: speechRate,
        presetOverride: presetOverride,
      );

  Future<void> playAlertSound() => voz.playChime();

  Future<void> stopAll() => voz.stopAll();
}
