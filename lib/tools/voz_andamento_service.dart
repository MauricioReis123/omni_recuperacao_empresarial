import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'backends_service.dart';

/// Serviço de alerta sonoro + sintetização de voz ao vivo (TTS pt-BR gratuito pré-selecionado ou Cloud TTS pago via servidor PHP).
class VozAndamentoService {
  VozAndamentoService._();
  static final VozAndamentoService instance = VozAndamentoService._();

  static const String _prefPresetKey = 'omni_rec_tts_preset_v1';
  static const String _prefModeKey = 'omni_rec_tts_mode_v1';
  static const String _prefBeepKey = 'omni_rec_beep_enabled_v1';
  static const String _prefMutedKey = 'omni_rec_tts_muted_v1';

  static const List<Map<String, String>> defaultVoiceCatalog = [
    {
      'id': 'free_pt_br_padrao',
      'label': 'Gratuita Padrão · Português Brasil (Pré-selecionada)',
      'mode': 'free_device_tts',
    },
    {
      'id': 'free_pt_br_feminina_clara',
      'label': 'Gratuita Feminina Clara · pt-BR',
      'mode': 'free_device_tts',
    },
    {
      'id': 'free_pt_br_masculina_executiva',
      'label': 'Gratuita Masculina Executiva · pt-BR',
      'mode': 'free_device_tts',
    },
    {
      'id': 'free_pt_br_lenta_didatica',
      'label': 'Gratuita Cadenciada Didática · pt-BR',
      'mode': 'free_device_tts',
    },
    {
      'id': 'paid_google_wavenet_a',
      'label': 'Paga em Nuvem · Google Cloud WaveNet Feminina',
      'mode': 'paid_cloud_tts',
    },
    {
      'id': 'paid_google_neural2_b',
      'label': 'Paga em Nuvem · Google Cloud Neural2 Masculina',
      'mode': 'paid_cloud_tts',
    },
    {
      'id': 'paid_openai_nova',
      'label': 'Paga em Nuvem · OpenAI TTS-1HD Nova',
      'mode': 'paid_cloud_tts',
    },
    {
      'id': 'paid_openai_onyx',
      'label': 'Paga em Nuvem · OpenAI TTS-1HD Onyx',
      'mode': 'paid_cloud_tts',
    },
    {
      'id': 'paid_azure_francisca',
      'label': 'Paga em Nuvem · Azure Speech Francisca Neural',
      'mode': 'paid_cloud_tts',
    },
    {
      'id': 'paid_azure_antonio',
      'label': 'Paga em Nuvem · Azure Speech Antonio Neural',
      'mode': 'paid_cloud_tts',
    },
    {
      'id': 'paid_elevenlabs_ptbr',
      'label': 'Paga em Nuvem · ElevenLabs Multilingual v2',
      'mode': 'paid_cloud_tts',
    },
  ];

  final AudioPlayer _audioPlayer = AudioPlayer();
  final FlutterTts _tts = FlutterTts();

  bool _initialized = false;
  bool beepEnabled = true;
  bool muted = false;
  String engineMode = 'free_device_tts';
  String selectedPresetId = 'free_pt_br_padrao';
  List<Map<String, dynamic>> remoteVoiceCatalog =
      List<Map<String, dynamic>>.from(defaultVoiceCatalog);
  Uint8List? _cachedChimeWav;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      beepEnabled = prefs.getBool(_prefBeepKey) ?? true;
      muted = prefs.getBool(_prefMutedKey) ?? false;
      engineMode = prefs.getString(_prefModeKey) ?? 'free_device_tts';
      selectedPresetId =
          prefs.getString(_prefPresetKey) ?? 'free_pt_br_padrao';

      await _tts.setLanguage('pt-BR');
      await _tts.setVolume(1.0);
      await _applyPresetAcousticProfile(selectedPresetId);
      await _selectBestPtBrVoice();
    } catch (e) {
      debugPrint('[OMNI Voz] init fallback: $e');
    }
  }

  Future<void> _selectBestPtBrVoice() async {
    try {
      final raw = await _tts.getVoices;
      if (raw is! List) return;
      final ptBr = <Map<String, String>>[];
      for (final item in raw) {
        if (item is Map) {
          final locale = (item['locale'] ?? '').toString();
          final name = (item['name'] ?? '').toString();
          if (locale.toLowerCase().contains('pt-br') ||
              locale.toLowerCase().contains('pt_br') ||
              name.toLowerCase().contains('pt-br')) {
            ptBr.add({'name': name, 'locale': locale});
          }
        }
      }
      if (ptBr.isNotEmpty) {
        final chosen = ptBr.firstWhere(
          (v) =>
              (v['name'] ?? '').toLowerCase().contains('local') ||
              (v['name'] ?? '').toLowerCase().contains('x-ptd') ||
              (v['name'] ?? '').toLowerCase().contains('language'),
          orElse: () => ptBr.first,
        );
        if ((chosen['name'] ?? '').isNotEmpty) {
          await _tts.setVoice({
            'name': chosen['name']!,
            'locale': chosen['locale'] ?? 'pt-BR',
          });
        }
      }
    } catch (_) {}
  }

  Future<void> _applyPresetAcousticProfile(String presetId) async {
    try {
      double rate = 0.48;
      double pitch = 1.02;
      if (presetId == 'free_pt_br_feminina_clara') {
        rate = 0.50;
        pitch = 1.12;
      } else if (presetId == 'free_pt_br_masculina_executiva') {
        rate = 0.46;
        pitch = 0.88;
      } else if (presetId == 'free_pt_br_lenta_didatica') {
        rate = 0.42;
        pitch = 1.00;
      }
      await _tts.setSpeechRate(rate);
      await _tts.setPitch(pitch);
    } catch (_) {}
  }

  void updateCatalogFromBackend(List<dynamic>? catalog) {
    if (catalog == null || catalog.isEmpty) return;
    final parsed = <Map<String, dynamic>>[];
    for (final item in catalog) {
      if (item is Map) {
        parsed.add(Map<String, dynamic>.from(item));
      }
    }
    if (parsed.isNotEmpty) {
      remoteVoiceCatalog = parsed;
    }
  }

  Future<void> setPresetVoice(String presetId, {bool save = true}) async {
    selectedPresetId = presetId.isNotEmpty ? presetId : 'free_pt_br_padrao';
    if (selectedPresetId.startsWith('paid_')) {
      engineMode = 'paid_cloud_tts';
    } else {
      engineMode = 'free_device_tts';
      await _applyPresetAcousticProfile(selectedPresetId);
    }
    if (save) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_prefPresetKey, selectedPresetId);
        await prefs.setString(_prefModeKey, engineMode);
      } catch (_) {}
    }
  }

  Future<void> setMuted(bool value) async {
    muted = value;
    if (muted) {
      try {
        await _tts.stop();
        await _audioPlayer.stop();
      } catch (_) {}
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefMutedKey, muted);
    } catch (_) {}
  }

  Future<void> setBeepEnabled(bool value) async {
    beepEnabled = value;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefBeepKey, beepEnabled);
    } catch (_) {}
  }

  Uint8List _buildChimeWavBytes() {
    if (_cachedChimeWav != null) return _cachedChimeWav!;
    const int sampleRate = 22050;
    const double durationSec = 0.36;
    final int numSamples = (sampleRate * durationSec).round();
    final int byteCount = numSamples * 2;
    final buffer = ByteData(44 + byteCount);

    void writeAscii(int offset, String s) {
      for (var i = 0; i < s.length; i++) {
        buffer.setUint8(offset + i, s.codeUnitAt(i));
      }
    }

    writeAscii(0, 'RIFF');
    buffer.setUint32(4, 36 + byteCount, Endian.little);
    writeAscii(8, 'WAVE');
    writeAscii(12, 'fmt ');
    buffer.setUint32(16, 16, Endian.little);
    buffer.setUint16(20, 1, Endian.little);
    buffer.setUint16(22, 1, Endian.little);
    buffer.setUint32(24, sampleRate, Endian.little);
    buffer.setUint32(28, sampleRate * 2, Endian.little);
    buffer.setUint16(32, 2, Endian.little);
    buffer.setUint16(34, 16, Endian.little);
    writeAscii(36, 'data');
    buffer.setUint32(40, byteCount, Endian.little);

    for (var i = 0; i < numSamples; i++) {
      final t = i / sampleRate;
      final env = math.exp(-t * 7.5);
      final freq = t < 0.16 ? 784.0 : 1046.5;
      final sample = math.sin(2 * math.pi * freq * t) * 0.42 * env;
      final intVal = (sample * 32767).round().clamp(-32767, 32767);
      buffer.setInt16(44 + i * 2, intVal, Endian.little);
    }
    _cachedChimeWav = buffer.buffer.asUint8List();
    return _cachedChimeWav!;
  }

  Future<void> playChime() async {
    if (!beepEnabled || muted) return;
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(BytesSource(_buildChimeWavBytes()), volume: 0.9);
      await HapticFeedback.mediumImpact();
    } catch (_) {}
  }

  Future<void> stopAll() async {
    try {
      await _tts.stop();
      await _audioPlayer.stop();
    } catch (_) {}
  }

  Future<void> speak(String texto, {bool withChime = false}) async {
    await speakText(texto, withChime: withChime);
  }

  Future<void> speakText(
    String texto, {
    String language = 'pt-BR',
    double speechRate = 1.0,
    String? presetOverride,
    bool withChime = false,
  }) async {
    final clean = texto.trim();
    if (clean.isEmpty || muted) return;
    await init();
    await stopAll();
    if (withChime) {
      await playChime();
    }
    final activePreset = (presetOverride != null && presetOverride.isNotEmpty)
        ? presetOverride
        : selectedPresetId;
    final useCloud =
        engineMode == 'paid_cloud_tts' || activePreset.startsWith('paid_');
    if (useCloud) {
      try {
        final res = await OmniBackendUniversal.executar(
          targetMethod: 'tts_sintetizar_cloud',
          arguments: {
            'texto': clean,
            'voice_preset': activePreset,
            'language': language,
            'speaking_rate': speechRate.clamp(0.75, 1.35),
          },
          timeout: const Duration(seconds: 12),
        );
        final b64 = (res['audio_base64'] ?? '').toString();
        if (res['sucesso'] == true && b64.isNotEmpty) {
          final bytes = base64Decode(b64);
          await _audioPlayer.stop();
          await _audioPlayer.play(BytesSource(bytes), volume: 1.0);
          return;
        }
      } catch (e) {
        debugPrint('[OMNI Voz] fallback cloud->pt-BR gratuito: $e');
      }
    }
    try {
      await _tts.stop();
      await _tts.setLanguage(language.isNotEmpty ? language : 'pt-BR');
      await _applyPresetAcousticProfile(activePreset);
      if ((speechRate - 1.0).abs() > 0.02) {
        await _tts.setSpeechRate((0.48 * speechRate).clamp(0.32, 0.72));
      }
      await _tts.speak(clean);
    } catch (e) {
      debugPrint('[OMNI Voz] erro speak: $e');
    }
  }

  Future<void> anunciarAndamentoTempoReal({
    required String protocolo,
    required String indicadorStatus,
    required String mensagem,
    String? textoVozCustom,
  }) async {
    final frase = (textoVozCustom != null && textoVozCustom.trim().isNotEmpty)
        ? textoVozCustom.trim()
        : 'Atualização em tempo real do caso $protocolo. Status: $indicadorStatus. $mensagem';
    await speak(frase, withChime: true);
  }
}
