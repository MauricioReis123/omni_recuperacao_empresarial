import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../tools/i18n.dart';

class ClausulaJuridica {
  final String numero;
  final String titulo;
  final String texto;

  const ClausulaJuridica({
    required this.numero,
    required this.titulo,
    required this.texto,
  });
}

const String kVersaoTermosJuridicos = 'OMNI-BLINDAGEM-v3.1-PJ-PF-2026';

const List<ClausulaJuridica> kClausulasBlindagemJuridica = [
  ClausulaJuridica(
    numero: 'CLÁUSULA 1ª',
    titulo: 'NATUREZA ESTRITAMENTE TECNOLÓGICA E AUSÊNCIA DE CONSULTORIA (PJ E PF)',
    texto:
        'O Sistema de Intermediação para Reestruturação e Regularização (PJ e PF) OMNI, a empresa gestora e o proprietário do software atuam EXCLUSIVAMENTE como infraestrutura tecnológica de intermediação, triagem cadastral, organização documental e encaminhamento operacional entre solicitantes (Pessoas Jurídicas ou Pessoas Físicas) e profissionais liberais ou instituições independentes. O proprietário da plataforma e o software NÃO são advogados, contadores, economistas, consultores financeiros, despachantes, correspondentes bancários ou instituições financeiras, e NÃO prestam serviços jurídicos (Lei nº 8.906/1994 - OAB), contábeis/auditoriais (Decreto-Lei nº 9.295/1946 - CFC), econômicos (Lei nº 1.411/1951 - COFECON), financeiros/creditícios regulados pelo BACEN, nem conduzem diretamente recuperação judicial, extrajudicial ou negociação pessoal.',
  ),
  ClausulaJuridica(
    numero: 'CLÁUSULA 2ª',
    titulo: 'AUSÊNCIA ABSOLUTA DE GARANTIA DE RESULTADO OU APROVAÇÃO DE CRÉDITO',
    texto:
        'A contratação da intermediação no aplicativo NÃO constitui obrigação de resultado nem promessa ou garantia de recuperação financeira, aprovação de crédito, empréstimo, financiamento, capital de giro, liberação de valores, captação de recursos, negociação/permuta de bens, concessão de stay period (180 dias), deferimento de liminares, homologação de planos ou cancelamento de débitos legítimos. Demandas envolvendo crédito ou financiamento são encaminhadas exclusivamente para análise cadastral e política de risco das instituições parceiras independentes, sem garantia de aprovação. Todo desfecho econômico, jurídico, tributário, cartorário ou bancário depende exclusivamente de terceiros independentes, do Judiciário, da Administração Pública, dos credores e da real situação cadastral e financeira do solicitante (PJ ou PF).',
  ),
  ClausulaJuridica(
    numero: 'CLÁUSULA 3ª',
    titulo: 'SEPARAÇÃO DE RESPONSABILIDADES E MARKETPLACE EXTERNO',
    texto:
        'Existe separação jurídica, técnica, financeira e operacional absoluta entre a intermediação tecnológica do aplicativo e a execução técnica de serviços cartorários, advocatícios, contábeis, previdenciários, financeiros, de crédito/bens ou operacionais. Os profissionais liberais, escritórios, cartórios e parceiros independentes — inclusive aqueles oriundos do marketplace externo — respondem exclusiva e integralmente por sua habilitação legal, pareceres, análises de crédito, petições, cálculos, atos, omissões e danos, inexistindo vínculo de emprego, sociedade, representação comercial ou responsabilidade solidária/subsidiária do proprietário da plataforma ou da empresa gestora.',
  ),
  ClausulaJuridica(
    numero: 'CLÁUSULA 4ª',
    titulo: 'RESPONSABILIDADE EXCLUSIVA DO SOLICITANTE (PJ OU PF) E REPRESENTANTES',
    texto:
        'O solicitante (Pessoa Jurídica e seus representantes legais ou Pessoa Física titular do CPF) responde exclusiva e integralmente pela veracidade, exatidão, integridade e legalidade de todos os documentos, certidões, informações financeiras, fiscais, patrimoniais e cadastrais inseridos na plataforma, bem como pela legitimidade de seus poderes societários, civis ou procuratórios (Art. 662 do Código Civil).',
  ),
  ClausulaJuridica(
    numero: 'CLÁUSULA 5ª',
    titulo: 'VEDAÇÃO A FRAUDES, OCULTAÇÃO PATRIMONIAL E RETENÇÃO PREVENTIVA',
    texto:
        'É expressamente vedada a utilização do aplicativo para atos ilícitos, fraude contra credores, fraude à execução, ocultação patrimonial fraudulenta, simulação de negócios ou passivos, violação de deveres legais/fiduciários (Lei nº 11.101/2005 ou Lei nº 14.181/2021) ou lavagem de dinheiro (Lei nº 9.613/1998). Havendo indício de fraude, falsidade ou irregularidade grave, o software e a empresa gestora têm pleno direito de promover bloqueio, suspensão ou cancelamento imediato sem aviso prévio, preservar registros para autoridades competentes e realizar retenção preventiva de valores pagos para auditoria, prevenção a chargebacks e cobertura de prejuízos.',
  ),
  ClausulaJuridica(
    numero: 'CLÁUSULA 6ª',
    titulo: 'REGRAS FINANCEIRAS E NÃO ASSUNÇÃO DE DÍVIDAS DO SOLICITANTE',
    texto:
        'Os pagamentos efetuados no aplicativo remuneram estritamente a intermediação tecnológica, taxas operacionais, mensalidades ou comissões pactuadas, sujeitando-se às regras de estorno, chargeback e cancelamento previstas nesta contratação. A plataforma, a empresa gestora e seu proprietário não assumem, garantem, avalizam nem se sub-rogam em dívidas, tributos, passivos trabalhistas, empréstimos, financiamentos, garantias ou obrigações do solicitante (PJ ou PF).',
  ),
  ClausulaJuridica(
    numero: 'CLÁUSULA 7ª',
    titulo: 'TRATAMENTO DE DADOS SENSÍVEIS E CONFIDENCIALIDADE (LGPD)',
    texto:
        'Todos os dados pessoais (CPF, RG, renda, saúde/INSS), fiscais, bancários e empresariais sensíveis são tratados em conformidade com a Lei Geral de Proteção de Dados (Lei nº 13.709/2018 - LGPD), estritamente para fins de triagem, intermediação tecnológica, compartilhamento necessário com parceiros sob sigilo mediante desbloqueio autorizado, segurança, prevenção à fraude e guarda probatória legal.',
  ),
  ClausulaJuridica(
    numero: 'CLÁUSULA 8ª',
    titulo: 'VALIDADE DO ACEITE ELETRÔNICO E TRILHA DE AUDITORIA',
    texto:
        'O aceite eletrônico possui plena eficácia jurídica nos termos do Art. 10, § 2º da MP nº 2.200-2/2001, da Lei nº 14.063/2020 e do Art. 425 do CPC, vinculando assinatura digital simples com coleta de endereço IP, carimbo de data/hora oficial, identificador único do dispositivo (Device ID), geolocalização ou localidade operacional declarada/aproximada, identificação do representante ou titular PF, versão contratual e hash criptográfico SHA-256.',
  ),
  ClausulaJuridica(
    numero: 'CLÁUSULA 9ª',
    titulo: 'CLÁUSULA DE INDENIZAÇÃO E DIREITO DE REGRESSO',
    texto:
        'O solicitante (PJ e seus representantes legais ou PF titular) obriga-se a indenizar e manter indenes o proprietário da plataforma, os desenvolvedores do software e a empresa gestora contra quaisquer demandas judiciais, administrativas, fiscais ou de terceiros decorrentes de documentos, omissões, obrigações ou atos do solicitante ou de prestadores/instituições independentes, reembolsando integralmente condenações, multas, custas e honorários advocatícios, mediante direito de regresso imediato.',
  ),
  ClausulaJuridica(
    numero: 'CLÁUSULA 10ª',
    titulo: 'FORO DE ELEIÇÃO APLICÁVEL',
    texto:
        'Fica eleito o Foro Central da Comarca da sede administrativa da empresa gestora/proprietária da plataforma (São Paulo/SP ou comarca constante do seu ato constitutivo vigente) para dirimir controvérsias oriundas deste instrumento nas contratações B2B (Art. 63, § 1º do CPC), ressalvadas as disposições imperativas aplicáveis ao foro de domicílio quando configurada relação protegida por lei específica de Pessoa Física.',
  ),
];

String gerarTextoIntegralTermosJuridicos() {
  final buffer = StringBuffer(
    'INSTRUMENTO DE INTERMEDIAÇÃO TECNOLÓGICA E BLINDAGEM JURÍDICA ($kVersaoTermosJuridicos)\n\n',
  );
  for (final c in kClausulasBlindagemJuridica) {
    buffer.writeln('${c.numero} — ${c.titulo}: ${c.texto}\n');
  }
  return buffer.toString().trim();
}

String calcularHashTermosJuridicos() {
  final conteudo =
      '$kVersaoTermosJuridicos|${gerarTextoIntegralTermosJuridicos()}';
  return sha256.convert(utf8.encode(conteudo)).toString();
}

String obterVersaoTermosPorPais(String countryCode) {
  final cc = countryCode.trim().toUpperCase();
  if (cc.isEmpty || cc == 'BR') return kVersaoTermosJuridicos;
  return 'OMNI-GLOBAL-$cc-v3.0-2026';
}

List<ClausulaJuridica> obterClausulasBlindagemPorPais(String countryCode) {
  final cc = countryCode.trim().toUpperCase();
  if (cc.isEmpty || cc == 'BR') {
    return kClausulasBlindagemJuridica;
  }
  final prof = OmniI18nService.profileFor(cc);
  return [
    ClausulaJuridica(
      numero: 'CLÁUSULA 1ª',
      titulo: 'NATUREZA TECNOLÓGICA & REGIME REGULATÓRIO (${prof.namePt})',
      texto:
          'A plataforma OMNI e sua empresa gestora operam exclusivamente como infraestrutura tecnológica de intermediação B2B, não exercendo prática reservada a profissionais licenciados em ${prof.namePt} (${prof.professionalCouncilLabel}). Questões cartorárias/registrais seguem o sistema local: ${prof.notarialAuthorityTitle} — ${prof.notarialNatureDescription}',
    ),
    kClausulasBlindagemJuridica[1],
    kClausulasBlindagemJuridica[2],
    ClausulaJuridica(
      numero: 'CLÁUSULA 4ª',
      titulo: 'REPRESENTAÇÃO SOCIETÁRIA & LEGISLAÇÃO CIVIL/COMERCIAL LOCAL',
      texto:
          'A empresa contratante e seus representantes legais respondem integralmente pela veracidade documental e legitimidade de poderes societários nos termos do regime aplicável em ${prof.namePt}: ${prof.civilCommercialLaw}.',
    ),
    ClausulaJuridica(
      numero: 'CLÁUSULA 5ª',
      titulo: 'VEDAÇÃO A FRAUDES & REGIME DE INSOLVÊNCIA (${prof.code})',
      texto:
          'É terminantemente proibida a utilização da plataforma para fraude contra credores, ocultação patrimonial, violação de deveres fiduciários ou descumprimento do estatuto local de insolvência e reestruturação (${prof.insolvencyStatute}), autorizando bloqueio imediato e retenção preventiva de custódia para auditoria.',
    ),
    kClausulasBlindagemJuridica[5],
    ClausulaJuridica(
      numero: 'CLÁUSULA 7ª',
      titulo: 'PROTEÇÃO DE DADOS & PRIVACIDADE (${prof.code})',
      texto:
          'Todos os dados empresariais, fiscais (${prof.taxIdLabel}) e pessoais sensíveis são processados em estrita conformidade com ${prof.dataPrivacyStatute}, exclusivamente para triagem, intermediação segura sob sigilo e auditoria antifraude.',
    ),
    ClausulaJuridica(
      numero: 'CLÁUSULA 8ª',
      titulo: 'VALIDADE DO ACEITE ELETRÔNICO & COMPLIANCE LOCAL',
      texto:
          '${prof.intermediationComplianceNote} O aceite registra endereço IP, carimbo UTC, Device ID, geolocalização declarada, versão contratual e hash criptográfico SHA-256.',
    ),
    kClausulasBlindagemJuridica[8],
    ClausulaJuridica(
      numero: 'CLÁUSULA 10ª',
      titulo: 'FORO DE ELEIÇÃO & JURISDIÇÃO APLICÁVEL (${prof.code})',
      texto:
          'Em razão da natureza empresarial B2B transfronteiriça, aplica-se à operação local a jurisdição e foro: ${prof.disputeForum}, observadas as normas imperativas locais.',
    ),
  ];
}

String gerarTextoIntegralTermosPorPais(String countryCode) {
  final cc = countryCode.trim().toUpperCase();
  if (cc.isEmpty || cc == 'BR') return gerarTextoIntegralTermosJuridicos();
  final ver = obterVersaoTermosPorPais(cc);
  final clausulas = obterClausulasBlindagemPorPais(cc);
  final buffer = StringBuffer(
    'INSTRUMENTO DE INTERMEDIAÇÃO TECNOLÓGICA E BLINDAGEM JURÍDICA ($ver)\n\n',
  );
  for (final c in clausulas) {
    buffer.writeln('${c.numero} — ${c.titulo}: ${c.texto}\n');
  }
  return buffer.toString().trim();
}

String calcularHashTermosPorPais(String countryCode) {
  final cc = countryCode.trim().toUpperCase();
  if (cc.isEmpty || cc == 'BR') return calcularHashTermosJuridicos();
  final ver = obterVersaoTermosPorPais(cc);
  return sha256.convert(utf8.encode('$ver|${gerarTextoIntegralTermosPorPais(cc)}')).toString();
}

class AuditoriaDispositivoHelper {
  static const String _prefDeviceKey = 'omni_device_fingerprint_id';

  static Future<String> obterOuCriarDeviceId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final existente = prefs.getString(_prefDeviceKey);
      if (existente != null && existente.isNotEmpty) {
        return existente;
      }
      final semente =
          '${DateTime.now().microsecondsSinceEpoch}|${defaultTargetPlatform.name}|${kIsWeb ? 'WEB' : 'APP'}';
      final digest = sha256.convert(utf8.encode(semente)).toString();
      final novoId = 'OMNI-DEV-${digest.substring(0, 16).toUpperCase()}';
      await prefs.setString(_prefDeviceKey, novoId);
      return novoId;
    } catch (_) {
      return 'OMNI-DEV-${defaultTargetPlatform.name.toUpperCase()}';
    }
  }

  static String obterGeolocalizacaoContextual({String? cidadeUf}) {
    final tz = DateTime.now().timeZoneName;
    final offsetHoras = DateTime.now().timeZoneOffset.inHours;
    final sinal = offsetHoras >= 0 ? '+' : '';
    final plat = kIsWeb ? 'Web' : defaultTargetPlatform.name;
    if (cidadeUf != null && cidadeUf.trim().isNotEmpty) {
      return '$cidadeUf | TZ:$tz(UTC$sinal$offsetHoras) | Plat:$plat';
    }
    return 'TZ:$tz(UTC$sinal$offsetHoras) | Plat:$plat';
  }
}
