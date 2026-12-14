import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import '../data/termos_blindagem_juridica.dart';
import '../models/omni_models.dart';
import 'backends_service.dart';

class ContratosAceitesService with ChangeNotifier {
  Future<Map<String, String>> coletarMetadadosAuditoria({
    String? cidadeUf,
    String? cep,
    String paisCodigo = 'BR',
  }) async {
    final deviceId = await AuditoriaDispositivoHelper.obterOuCriarDeviceId();
    var geo = AuditoriaDispositivoHelper.obterGeolocalizacaoContextual(
      cidadeUf: cidadeUf,
    );
    var ipDetectado = '127.0.0.1';

    final geoRes = await OmniBackendUniversal.executar(
      targetMethod: 'geo_info_obter',
      arguments: {
        if (cep != null && cep.trim().isNotEmpty) 'cep': cep.trim(),
        if (cidadeUf != null && cidadeUf.contains('/')) ...{
          'cidade': cidadeUf.split('/').first.trim(),
          'estado': cidadeUf.split('/').last.trim(),
        },
      },
    );
    if (geoRes['sucesso'] == true) {
      if ((geoRes['ip'] ?? '').toString().isNotEmpty) {
        ipDetectado = geoRes['ip'].toString();
      }
      final geoServer =
          (geoRes['geo_str'] ?? geoRes['geolocalizacao'] ?? '').toString();
      if (geoServer.isNotEmpty) {
        geo = '$geo | Rede:$geoServer';
      }
    }

    return {
      'deviceId': deviceId,
      'geolocalizacao': geo,
      'ip': ipDetectado,
      'userAgent': kIsWeb
          ? 'OMNI-Flutter-Web/${defaultTargetPlatform.name}'
          : 'OMNI-APK/${defaultTargetPlatform.name}',
      'versaoContrato': obterVersaoTermosPorPais(paisCodigo),
      'hashTermos': calcularHashTermosPorPais(paisCodigo),
    };
  }

  AceiteEletronico construirAceiteLocal({
    required String protocolo,
    required String nomeRepresentante,
    required String cpf,
    required String cargo,
    required Map<String, String> auditoria,
    bool declaracaoPoderes = true,
    bool aceiteTermosIntermediacao = true,
    bool aceiteRegressoIndenizacao = true,
    bool aceiteForo = true,
  }) {
    final timestamp = DateTime.now().toUtc().toIso8601String();
    final versao = auditoria['versaoContrato'] ?? kVersaoTermosJuridicos;
    final hashTermos = auditoria['hashTermos'] ?? calcularHashTermosJuridicos();
    final deviceId = auditoria['deviceId'] ?? '';
    final geo = auditoria['geolocalizacao'] ?? '';
    final ip = auditoria['ip'] ?? '127.0.0.1';
    final ua = auditoria['userAgent'] ?? 'OMNI-APK';

    final bytesParaHash = utf8.encode(
      '$protocolo|$cpf|$timestamp|$ip|$versao|$hashTermos|$deviceId|$geo',
    );
    final hashCalculado = sha256.convert(bytesParaHash).toString();

    return AceiteEletronico(
      id: 'aceite_${DateTime.now().millisecondsSinceEpoch}',
      protocolo: protocolo,
      nomeRepresentante: nomeRepresentante,
      cpf: cpf,
      cargo: cargo,
      declaracaoPoderes: declaracaoPoderes,
      aceiteTermosIntermediacao: aceiteTermosIntermediacao,
      aceiteRegressoIndenizacao: aceiteRegressoIndenizacao,
      aceiteForo: aceiteForo,
      dataHora: timestamp,
      ipServidor: ip,
      deviceId: deviceId,
      geolocalizacao: geo,
      userAgent: ua,
      versaoContrato: versao,
      hashTermos: hashTermos,
      hashAutenticidade: hashCalculado,
      sessaoId: 'sess_${DateTime.now().millisecondsSinceEpoch}',
    );
  }

  Future<Map<String, dynamic>> registrarAceiteFormal({
    required String protocolo,
    required String nomeRepresentante,
    required String cpf,
    required String cargo,
    String? cnpj,
    String? versaoContrato,
    String? cidadeUf,
    String paisCodigo = 'BR',
    bool aceiteRegressoIndenizacao = true,
    bool aceiteForo = true,
  }) async {
    final auditoria = await coletarMetadadosAuditoria(
      cidadeUf: cidadeUf,
      paisCodigo: paisCodigo,
    );
    final local = construirAceiteLocal(
      protocolo: protocolo,
      nomeRepresentante: nomeRepresentante,
      cpf: cpf,
      cargo: cargo,
      auditoria: auditoria,
      aceiteRegressoIndenizacao: aceiteRegressoIndenizacao,
      aceiteForo: aceiteForo,
    );

    final resposta = await OmniBackendUniversal.executar(
      targetMethod: 'aceite_registrar',
      arguments: {
        'aceite': {
          'protocolo': protocolo,
          'protocoloCaso': protocolo,
          if (cnpj != null && cnpj.isNotEmpty) 'cnpj': cnpj,
          'representanteNome': nomeRepresentante,
          'representanteCpf': cpf,
          'representanteCargo': cargo,
          'versaoContrato': versaoContrato ?? local.versaoContrato,
          'hashTermos': local.hashTermos,
          'deviceId': local.deviceId,
          'geolocalizacao': local.geolocalizacao,
          'userAgent': local.userAgent,
          'timestamp': local.dataHora,
          'hashLocal': local.hashAutenticidade,
          'aceiteClausulaRegresso': aceiteRegressoIndenizacao,
          'aceiteForoEleicao': aceiteForo,
        },
      },
      queueIfOffline: true,
    );

    return {
      ...resposta,
      'aceiteLocal': local,
    };
  }
}
