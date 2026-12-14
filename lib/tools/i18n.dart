import 'dart:async';
import 'dart:convert';
import 'dart:ui' show PlatformDispatcher;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/omni_theme.dart';
import 'backends_service.dart';

class OmniCountryProfile {
  final String code;
  final String flag;
  final String namePt;
  final String nativeName;
  final String languageCode;
  final String shortLang;
  final String intlLocale;
  final String currencyCode;
  final String currencySymbol;
  final double brlToLocalRate;
  final String thousandsSep;
  final String decimalSep;
  final String datePattern;
  final String postalLabel;
  final String postalPlaceholder;
  final String regionLabel;
  final String taxIdLabel;
  final String taxIdHint;
  final String taxIdPattern;
  final String phoneDialCode;
  final String professionalCouncilLabel;
  final String notarialAuthorityTitle;
  final String notarialNatureDescription;
  final String civilCommercialLaw;
  final String insolvencyStatute;
  final String dataPrivacyStatute;
  final String intermediationComplianceNote;
  final String disputeForum;

  const OmniCountryProfile({
    required this.code,
    required this.flag,
    required this.namePt,
    required this.nativeName,
    required this.languageCode,
    required this.shortLang,
    required this.intlLocale,
    required this.currencyCode,
    required this.currencySymbol,
    required this.brlToLocalRate,
    required this.thousandsSep,
    required this.decimalSep,
    required this.datePattern,
    required this.postalLabel,
    required this.postalPlaceholder,
    required this.regionLabel,
    required this.taxIdLabel,
    required this.taxIdHint,
    required this.taxIdPattern,
    required this.phoneDialCode,
    required this.professionalCouncilLabel,
    required this.notarialAuthorityTitle,
    required this.notarialNatureDescription,
    required this.civilCommercialLaw,
    required this.insolvencyStatute,
    required this.dataPrivacyStatute,
    required this.intermediationComplianceNote,
    required this.disputeForum,
  });

  String get displayWithFlag => '$flag $namePt ($code · $currencyCode)';
}

class OmniI18nAdminTestResult {
  final OmniCountryProfile country;
  final String testedAddress;
  final String providerUsed;
  final String sampleUiOriginal;
  final String sampleUiTranslated;
  final String sampleLegalOriginal;
  final String sampleLegalTranslated;
  final String formattedSampleAmount;
  final String formattedSampleDate;
  final String executedAt;

  const OmniI18nAdminTestResult({
    required this.country,
    required this.testedAddress,
    required this.providerUsed,
    required this.sampleUiOriginal,
    required this.sampleUiTranslated,
    required this.sampleLegalOriginal,
    required this.sampleLegalTranslated,
    required this.formattedSampleAmount,
    required this.formattedSampleDate,
    required this.executedAt,
  });
}

/// Motor Corporativo de Internacionalização (i18n), Geolocalização Gratuita,
/// Conversão Cambial, Regras Fiscais e Adaptação Jurídica / Falimentar / Notarial
/// para o OMNI Recuperação Empresarial.
///
/// REGRA ESTRITA DE ISENÇÃO DO BRASIL (BR):
/// Sempre que o país confirmado for 'BR' (Brasil), nenhuma tradução automática,
/// conversão monetária ou substituição de regras jurídicas brasileiras é executada no
/// fluxo padrão do aplicativo — EXCETO exclusivamente dentro da ferramenta isolada
/// "Testar internacionalização" no Painel Administrativo.
class OmniI18nService extends ChangeNotifier {
  OmniI18nService._();
  static final OmniI18nService instance = OmniI18nService._();

  static const String _prefCountryKey = 'omni_rec_i18n_country_v1';
  static const String _prefAddressKey = 'omni_rec_i18n_address_v1';
  static const String _prefCityKey = 'omni_rec_i18n_city_v1';
  static const String _prefRegionKey = 'omni_rec_i18n_region_v1';
  static const String _prefPostalKey = 'omni_rec_i18n_postal_v1';
  static const String _prefManualOverrideKey = 'omni_rec_i18n_manual_v1';
  static const String _prefTranslationProviderKey = 'omni_rec_i18n_provider_v1';

  static const List<OmniCountryProfile> countries = [
    OmniCountryProfile(
      code: 'BR',
      flag: '🇧🇷',
      namePt: 'Brasil',
      nativeName: 'Brasil',
      languageCode: 'pt-BR',
      shortLang: 'pt',
      intlLocale: 'pt_BR',
      currencyCode: 'BRL',
      currencySymbol: 'R\$',
      brlToLocalRate: 1.0,
      thousandsSep: '.',
      decimalSep: ',',
      datePattern: 'dd/MM/yyyy',
      postalLabel: 'CEP',
      postalPlaceholder: '01310-100',
      regionLabel: 'UF',
      taxIdLabel: 'CNPJ / CPF',
      taxIdHint: '00.000.000/0001-00',
      taxIdPattern: r'^(\d{11}|\d{14})$',
      phoneDialCode: '+55',
      professionalCouncilLabel: 'Conselho (OAB / CFC / COFECON / BACEN / CNJ)',
      notarialAuthorityTitle: 'Cartório Extrajudicial & Junta Comercial (CNJ)',
      notarialNatureDescription:
          'Notariado Latino com fé pública delegada pelo Judiciário (Lei nº 8.935/1994), protestos e certidões sob tabelas estaduais.',
      civilCommercialLaw: 'Código Civil (Lei nº 10.406/2002) & CPC',
      insolvencyStatute: 'Lei de Recuperação Judicial e Falências (Lei nº 11.101/2005)',
      dataPrivacyStatute: 'LGPD (Lei nº 13.709/2018)',
      intermediationComplianceNote:
          'Aceite eletrônico com validade ICP-Brasil (MP nº 2.200-2/2001, Lei nº 14.063/2020 e Art. 425 do CPC) e custódia Escrow.',
      disputeForum: 'Foro Central da Comarca de São Paulo/SP (Art. 63, § 1º do CPC)',
    ),
    OmniCountryProfile(
      code: 'US',
      flag: '🇺🇸',
      namePt: 'Estados Unidos',
      nativeName: 'United States',
      languageCode: 'en-US',
      shortLang: 'en',
      intlLocale: 'en_US',
      currencyCode: 'USD',
      currencySymbol: '\$',
      brlToLocalRate: 0.18,
      thousandsSep: ',',
      decimalSep: '.',
      datePattern: 'MM/dd/yyyy',
      postalLabel: 'ZIP Code',
      postalPlaceholder: '10001',
      regionLabel: 'State',
      taxIdLabel: 'EIN / SSN',
      taxIdHint: '12-3456789',
      taxIdPattern: r'^\d{2}-?\d{7}$|^\d{3}-?\d{2}-?\d{4}$',
      phoneDialCode: '+1',
      professionalCouncilLabel: 'Regulatory Body (State Bar / AICPA / SEC / OCC)',
      notarialAuthorityTitle: 'Notary Public & Secretary of State Corporate Division',
      notarialNatureDescription:
          'Common Law Notary Public commissioned by the State Secretary of State (identity verification & sworn affidavits without Latin-notary civil monopoly).',
      civilCommercialLaw: 'Uniform Commercial Code (UCC) & State Corporate Law',
      insolvencyStatute: 'U.S. Bankruptcy Code Title 11 (Chapter 11 Reorganization / Subchapter V)',
      dataPrivacyStatute: 'CCPA / CPRA, GLBA & FTC Safeguards Rule',
      intermediationComplianceNote:
          'Electronic execution under ESIGN Act & UETA, 1099-K IRS reporting and Ring-Fenced Escrow Custody.',
      disputeForum: 'U.S. Federal/State Courts or AAA Commercial Arbitration (Delaware / New York)',
    ),
    OmniCountryProfile(
      code: 'PT',
      flag: '🇵🇹',
      namePt: 'Portugal',
      nativeName: 'Portugal',
      languageCode: 'pt-PT',
      shortLang: 'pt',
      intlLocale: 'pt_PT',
      currencyCode: 'EUR',
      currencySymbol: '€',
      brlToLocalRate: 0.165,
      thousandsSep: ' ',
      decimalSep: ',',
      datePattern: 'dd/MM/yyyy',
      postalLabel: 'Código Postal',
      postalPlaceholder: '1100-148',
      regionLabel: 'Distrito',
      taxIdLabel: 'NIPC / NIF',
      taxIdHint: '500100200 (9 dígitos)',
      taxIdPattern: r'^\d{9}$',
      phoneDialCode: '+351',
      professionalCouncilLabel: 'Ordem Profissional (OA / OCC / OROC / Banco de Portugal)',
      notarialAuthorityTitle: 'Conservatória do Registo Comercial & Cartório Notarial (IRN)',
      notarialNatureDescription:
          'Notariado Latino tutelado pelo Ministério da Justiça (Estatuto do Notariado DL 26/2004) e Conservatórias do Registo Comercial.',
      civilCommercialLaw: 'Código Civil Português & Código das Sociedades Comerciais',
      insolvencyStatute: 'CIRE & PER — Processo Especial de Revitalização (DL 53/2004)',
      dataPrivacyStatute: 'RGPD (Regulamento UE 2016/679) & Lei n.º 58/2019 (CNPD)',
      intermediationComplianceNote:
          'Assinatura eletrónica eIDAS (UE 910/2014), prevenção de branqueamento Lei 83/2017 e custódia PSD2.',
      disputeForum: 'Tribunal do Comércio de Lisboa / Centro de Arbitragem Comercial (CAC)',
    ),
    OmniCountryProfile(
      code: 'ES',
      flag: '🇪🇸',
      namePt: 'Espanha',
      nativeName: 'España',
      languageCode: 'es-ES',
      shortLang: 'es',
      intlLocale: 'es_ES',
      currencyCode: 'EUR',
      currencySymbol: '€',
      brlToLocalRate: 0.165,
      thousandsSep: '.',
      decimalSep: ',',
      datePattern: 'dd/MM/yyyy',
      postalLabel: 'Código Postal',
      postalPlaceholder: '28001',
      regionLabel: 'Provincia',
      taxIdLabel: 'CIF / NIF',
      taxIdHint: 'B12345678',
      taxIdPattern: r'^[A-HJNP-SUVW]\d{7}[0-9A-J]$|^[0-9XYZ]\d{7}[A-Z]$',
      phoneDialCode: '+34',
      professionalCouncilLabel: 'Colegio Profesional (ICAM / REA / ROAC / Banco de España)',
      notarialAuthorityTitle: 'Notaría Pública (CGN) & Registro Mercantil Provincial',
      notarialNatureDescription:
          'Notariado Latino regulado por la Ley del Notariado y la Dirección General de Seguridad Jurídica y Fe Pública.',
      civilCommercialLaw: 'Código de Comercio Español & Ley de Sociedades de Capital',
      insolvencyStatute: 'Texto Refundido de la Ley Concursal (RDL 1/2020 & Ley 16/2022)',
      dataPrivacyStatute: 'RGPD (UE 2016/679) & LOPDGDD (LO 3/2018 - AEPD)',
      intermediationComplianceNote:
          'Firma electrónica conforme al Reglamento eIDAS y Ley 34/2002 (LSSI-CE), con cumplimiento AML Ley 10/2010.',
      disputeForum: 'Juzgados de lo Mercantil de Madrid / Corte de Arbitraje CIMA',
    ),
    OmniCountryProfile(
      code: 'FR',
      flag: '🇫🇷',
      namePt: 'França',
      nativeName: 'France',
      languageCode: 'fr-FR',
      shortLang: 'fr',
      intlLocale: 'fr_FR',
      currencyCode: 'EUR',
      currencySymbol: '€',
      brlToLocalRate: 0.165,
      thousandsSep: ' ',
      decimalSep: ',',
      datePattern: 'dd/MM/yyyy',
      postalLabel: 'Code Postal',
      postalPlaceholder: '75008',
      regionLabel: 'Département',
      taxIdLabel: 'SIREN / SIRET',
      taxIdHint: '123456789 (9 ou 14 dígitos)',
      taxIdPattern: r'^\d{9}$|^\d{14}$',
      phoneDialCode: '+33',
      professionalCouncilLabel: 'Ordre Professionnel (CNB / Ordre des Experts-Comptables / ACPR)',
      notarialAuthorityTitle: 'Notaire (CSN) & Greffe du Tribunal de Commerce (Infogreffe)',
      notarialNatureDescription:
          'Notariat Latin exerçant une délégation d’autorité publique pour les actes authentiques et formalités au RNE.',
      civilCommercialLaw: 'Code Civil Français & Code de Commerce',
      insolvencyStatute: 'Livre VI du Code de Commerce (Sauvegarde, Redressement et Liquidation Judiciaire)',
      dataPrivacyStatute: 'RGPD (UE 2016/679) & Loi Informatique et Libertés (CNIL)',
      intermediationComplianceNote:
          'Signature électronique qualifiée eIDAS / Art. 1367 Code Civil et lutte LCB-FT (Tracfin).',
      disputeForum: 'Tribunal des Activités Économiques de Paris / Arbitrage CMAP',
    ),
    OmniCountryProfile(
      code: 'DE',
      flag: '🇩🇪',
      namePt: 'Alemanha',
      nativeName: 'Deutschland',
      languageCode: 'de-DE',
      shortLang: 'de',
      intlLocale: 'de_DE',
      currencyCode: 'EUR',
      currencySymbol: '€',
      brlToLocalRate: 0.165,
      thousandsSep: '.',
      decimalSep: ',',
      datePattern: 'dd.MM.yyyy',
      postalLabel: 'Postleitzahl',
      postalPlaceholder: '10117',
      regionLabel: 'Bundesland',
      taxIdLabel: 'USt-IdNr / Steuernummer',
      taxIdHint: 'DE123456789',
      taxIdPattern: r'^(DE\d{9}|\d{10,13})$',
      phoneDialCode: '+49',
      professionalCouncilLabel: 'Kammer (BRAK / WPK / StBK / BaFin)',
      notarialAuthorityTitle: 'Notariat (BNotK) & Handelsregister (Amtsgericht)',
      notarialNatureDescription:
          'Lateinisches Notariat nach der Bundesnotarordnung mit Beurkundungspflicht im Handelsregister.',
      civilCommercialLaw: 'Bürgerliches Gesetzbuch (BGB) & Handelsgesetzbuch (HGB)',
      insolvencyStatute: 'Insolvenzordnung (InsO) & StaRUG (Unternehmensstabilisierung)',
      dataPrivacyStatute: 'DSGVO (EU 2016/679) & Bundesdatenschutzgesetz (BDSG)',
      intermediationComplianceNote:
          'Elektronische Signatur nach eIDAS/VDG, GwG-Geldwäscheprävention und Treuhand-Escrow.',
      disputeForum: 'Landgericht Frankfurt am Main / DIS Schiedsgerichtsbarkeit',
    ),
    OmniCountryProfile(
      code: 'GB',
      flag: '🇬🇧',
      namePt: 'Reino Unido',
      nativeName: 'United Kingdom',
      languageCode: 'en-GB',
      shortLang: 'en',
      intlLocale: 'en_GB',
      currencyCode: 'GBP',
      currencySymbol: '£',
      brlToLocalRate: 0.142,
      thousandsSep: ',',
      decimalSep: '.',
      datePattern: 'dd/MM/yyyy',
      postalLabel: 'Postcode',
      postalPlaceholder: 'SW1A 1AA',
      regionLabel: 'County',
      taxIdLabel: 'Company No. / UTR',
      taxIdHint: '12345678 / 1234567890',
      taxIdPattern: r'^[A-Z0-9]{8,12}$',
      phoneDialCode: '+44',
      professionalCouncilLabel: 'Regulator (SRA / ICAEW / IPA / FCA)',
      notarialAuthorityTitle: 'Scrivener Notary (Faculty Office) & Companies House',
      notarialNatureDescription:
          'Common Law Notaries regulated by the Master of the Faculties alongside Companies House corporate filings.',
      civilCommercialLaw: 'Companies Act 2006 & English Contract Law',
      insolvencyStatute: 'UK Insolvency Act 1986 & Corporate Insolvency and Governance Act 2020',
      dataPrivacyStatute: 'UK GDPR & Data Protection Act 2018 (ICO)',
      intermediationComplianceNote:
          'Electronic Execution per Electronic Communications Act 2000 & FCA safeguarded client escrow.',
      disputeForum: 'Business and Property Courts of England & Wales (London) / LCIA',
    ),
    OmniCountryProfile(
      code: 'IT',
      flag: '🇮🇹',
      namePt: 'Itália',
      nativeName: 'Italia',
      languageCode: 'it-IT',
      shortLang: 'it',
      intlLocale: 'it_IT',
      currencyCode: 'EUR',
      currencySymbol: '€',
      brlToLocalRate: 0.165,
      thousandsSep: '.',
      decimalSep: ',',
      datePattern: 'dd/MM/yyyy',
      postalLabel: 'CAP',
      postalPlaceholder: '00187',
      regionLabel: 'Provincia',
      taxIdLabel: 'Partita IVA / Codice Fiscale',
      taxIdHint: '12345678901 (11 dígitos)',
      taxIdPattern: r'^(\d{11}|[A-Z0-9]{16})$',
      phoneDialCode: '+39',
      professionalCouncilLabel: 'Ordine (CNF / ODCEC / Banca d’Italia)',
      notarialAuthorityTitle: 'Notaio (CNN) & Registro delle Imprese (Camera di Commercio)',
      notarialNatureDescription:
          'Notariato Latino con atti pubblici ai sensi della Legge Notarile e deposito nel Registro delle Imprese.',
      civilCommercialLaw: 'Codice Civile Italiano (Libro Quinto)',
      insolvencyStatute: 'Codice della Crisi d’Impresa e dell’Insolvenza (D.Lgs. 14/2019)',
      dataPrivacyStatute: 'RGPD (UE 2016/679) & Codice Privacy D.Lgs. 196/2003 (Garante)',
      intermediationComplianceNote:
          'Firma digitale CAD / eIDAS e tracciabilità antiriciclaggio D.Lgs. 231/2007.',
      disputeForum: 'Tribunale delle Imprese di Milano / Camera Arbitrale di Milano',
    ),
    OmniCountryProfile(
      code: 'CA',
      flag: '🇨🇦',
      namePt: 'Canadá',
      nativeName: 'Canada',
      languageCode: 'en-CA',
      shortLang: 'en',
      intlLocale: 'en_CA',
      currencyCode: 'CAD',
      currencySymbol: 'CA\$',
      brlToLocalRate: 0.25,
      thousandsSep: ',',
      decimalSep: '.',
      datePattern: 'yyyy-MM-dd',
      postalLabel: 'Postal Code',
      postalPlaceholder: 'M5V 2T6',
      regionLabel: 'Province',
      taxIdLabel: 'CRA Business Number (BN)',
      taxIdHint: '123456789RC0001',
      taxIdPattern: r'^\d{9}([A-Z]{2}\d{4})?$',
      phoneDialCode: '+1',
      professionalCouncilLabel: 'Law Society / CPA Canada / OSB',
      notarialAuthorityTitle: 'Notary Public / Notaire (Quebec) & Corporations Canada',
      notarialNatureDescription:
          'Bijural system: Common Law Notary Public in English provinces and Civil Law Notaire in Quebec.',
      civilCommercialLaw: 'Canada Business Corporations Act & Provincial Corporate Law',
      insolvencyStatute: 'BIA (Bankruptcy and Insolvency Act) & CCAA (Companies’ Creditors Arrangement Act)',
      dataPrivacyStatute: 'PIPEDA & Quebec Law 25 Privacy Framework',
      intermediationComplianceNote:
          'PIPEDA digital signature audit trail & FINTRAC anti-fraud compliance.',
      disputeForum: 'Ontario Superior Court of Justice (Commercial List) / ADR Institute',
    ),
    OmniCountryProfile(
      code: 'MX',
      flag: '🇲🇽',
      namePt: 'México',
      nativeName: 'México',
      languageCode: 'es-MX',
      shortLang: 'es',
      intlLocale: 'es_MX',
      currencyCode: 'MXN',
      currencySymbol: 'MX\$',
      brlToLocalRate: 3.45,
      thousandsSep: ',',
      decimalSep: '.',
      datePattern: 'dd/MM/yyyy',
      postalLabel: 'Código Postal',
      postalPlaceholder: '06500',
      regionLabel: 'Estado',
      taxIdLabel: 'RFC (SAT)',
      taxIdHint: 'ABC010203XYZ (12-13 chars)',
      taxIdPattern: r'^[A-ZÑ&]{3,4}\d{6}[A-Z0-9]{3}$',
      phoneDialCode: '+52',
      professionalCouncilLabel: 'Colegio / IMCP / CNBV / IFECOM',
      notarialAuthorityTitle: 'Notaría Pública / Correduría Pública & RPC',
      notarialNatureDescription:
          'Notariado Latino estatal y Correduría Pública federal con inscripción en el Registro Público de Comercio.',
      civilCommercialLaw: 'Código de Comercio & Ley General de Sociedades Mercantiles',
      insolvencyStatute: 'Ley de Concursos Mercantiles (LCM)',
      dataPrivacyStatute: 'LFPDPPP (Protección de Datos Personales)',
      intermediationComplianceNote:
          'Firma electrónica según Código de Comercio Art. 89 & NOM-151.',
      disputeForum: 'Juzgados de Distrito en Materia Concursal (CDMX) / Arbitraje CAM',
    ),
    OmniCountryProfile(
      code: 'AR',
      flag: '🇦🇷',
      namePt: 'Argentina',
      nativeName: 'Argentina',
      languageCode: 'es-AR',
      shortLang: 'es',
      intlLocale: 'es_AR',
      currencyCode: 'ARS',
      currencySymbol: 'AR\$',
      brlToLocalRate: 185.0,
      thousandsSep: '.',
      decimalSep: ',',
      datePattern: 'dd/MM/yyyy',
      postalLabel: 'Código Postal (CPA)',
      postalPlaceholder: 'C1001',
      regionLabel: 'Provincia',
      taxIdLabel: 'CUIT / CUIL (AFIP)',
      taxIdHint: '30-12345678-9 (11 dígitos)',
      taxIdPattern: r'^\d{2}-?\d{8}-?\d{1}$',
      phoneDialCode: '+54',
      professionalCouncilLabel: 'Colegio Público / CPCE / IGJ / BCRA',
      notarialAuthorityTitle: 'Escribanía Pública (Colegio de Escribanos) & IGJ',
      notarialNatureDescription:
          'Notariado Latino ejercido por Escribanos Públicos con registro en la Inspección General de Justicia.',
      civilCommercialLaw: 'Código Civil y Comercial de la Nación & Ley 19.550',
      insolvencyStatute: 'Ley de Concursos y Quiebras (Ley nº 24.522)',
      dataPrivacyStatute: 'Ley nº 25.326 de Protección de Datos Personales (AAIP)',
      intermediationComplianceNote:
          'Firma electrónica bajo Ley 25.506 y trazabilidad antilavado UIF.',
      disputeForum: 'Juzgados Nacionales en lo Comercial (CABA)',
    ),
    OmniCountryProfile(
      code: 'CL',
      flag: '🇨🇱',
      namePt: 'Chile',
      nativeName: 'Chile',
      languageCode: 'es-CL',
      shortLang: 'es',
      intlLocale: 'es_CL',
      currencyCode: 'CLP',
      currencySymbol: 'CLP\$',
      brlToLocalRate: 168.0,
      thousandsSep: '.',
      decimalSep: ',',
      datePattern: 'dd-MM-yyyy',
      postalLabel: 'Código Postal',
      postalPlaceholder: '8320000',
      regionLabel: 'Región',
      taxIdLabel: 'RUT Empresarial (SII)',
      taxIdHint: '76.123.456-K',
      taxIdPattern: r'^\d{7,8}-?[\dkK]$',
      phoneDialCode: '+56',
      professionalCouncilLabel: 'Colegio de Abogados / Colegio de Contadores / Superir',
      notarialAuthorityTitle: 'Notaría y Conservador de Bienes Raíces y Comercio',
      notarialNatureDescription:
          'Notariado Latino y Conservadores de Comercio supervisados por la Corte de Apelaciones.',
      civilCommercialLaw: 'Código de Comercio de Chile & Ley Sociedades Anónimas',
      insolvencyStatute: 'Ley nº 20.720 de Reorganización y Liquidación de Empresas',
      dataPrivacyStatute: 'Ley nº 19.628 & Ley nº 21.719 de Protección de Datos',
      intermediationComplianceNote:
          'Firma electrónica acreditada bajo Ley nº 19.799 y UAF compliance.',
      disputeForum: 'Tribunales Civiles de Santiago / CAM Santiago',
    ),
    OmniCountryProfile(
      code: 'CO',
      flag: '🇨🇴',
      namePt: 'Colômbia',
      nativeName: 'Colombia',
      languageCode: 'es-CO',
      shortLang: 'es',
      intlLocale: 'es_CO',
      currencyCode: 'COP',
      currencySymbol: 'COP\$',
      brlToLocalRate: 740.0,
      thousandsSep: '.',
      decimalSep: ',',
      datePattern: 'dd/MM/yyyy',
      postalLabel: 'Código Postal',
      postalPlaceholder: '110111',
      regionLabel: 'Departamento',
      taxIdLabel: 'NIT / RUT (DIAN)',
      taxIdHint: '900123456-7',
      taxIdPattern: r'^\d{8,10}-?\d?$',
      phoneDialCode: '+57',
      professionalCouncilLabel: 'Consejo Superior / JCC / Supersociedades',
      notarialAuthorityTitle: 'Notaría Pública (SNR) & Registro Mercantil (Cámara de Comercio)',
      notarialNatureDescription:
          'Notariado Latino vigilado por la Superintendencia de Notariado y Registro.',
      civilCommercialLaw: 'Código de Comercio Colombiano & Ley 1258 (SAS)',
      insolvencyStatute: 'Régimen de Insolvencia Empresarial (Ley 1116 de 2006)',
      dataPrivacyStatute: 'Ley Estatutaria 1581 de 2012 (SIC Habeas Data)',
      intermediationComplianceNote:
          'Mensajes de datos y firma electrónica bajo Ley 527 de 1999 y SAGRILAFT.',
      disputeForum: 'Superintendencia de Sociedades / Centro de Arbitraje CCB (Bogotá)',
    ),
    OmniCountryProfile(
      code: 'UY',
      flag: '🇺🇾',
      namePt: 'Uruguai',
      nativeName: 'Uruguay',
      languageCode: 'es-UY',
      shortLang: 'es',
      intlLocale: 'es_UY',
      currencyCode: 'UYU',
      currencySymbol: '\$U',
      brlToLocalRate: 7.45,
      thousandsSep: '.',
      decimalSep: ',',
      datePattern: 'dd/MM/yyyy',
      postalLabel: 'Código Postal',
      postalPlaceholder: '11000',
      regionLabel: 'Departamento',
      taxIdLabel: 'RUT (DGI)',
      taxIdHint: '211234560019 (12 dígitos)',
      taxIdPattern: r'^\d{12}$',
      phoneDialCode: '+598',
      professionalCouncilLabel: 'Colegio de Abogados / CCEA / BCU / DGR',
      notarialAuthorityTitle: 'Escribanía Pública (AEA) & Registro Nacional de Comercio',
      notarialNatureDescription:
          'Notariado Latino mediante Escribanos Públicos y Registro Nacional de Comercio (DGR).',
      civilCommercialLaw: 'Código de Comercio & Ley nº 16.060 de Sociedades Comerciales',
      insolvencyStatute: 'Ley nº 18.387 de Declaración Judicial del Concurso y Reorganización',
      dataPrivacyStatute: 'Ley nº 18.331 de Protección de Datos Personales (URCDP)',
      intermediationComplianceNote:
          'Documento electrónico según Ley nº 18.600 y prevención SENACLAFT.',
      disputeForum: 'Juzgados Letrados de Concursos de Montevideo',
    ),
    OmniCountryProfile(
      code: 'CH',
      flag: '🇨🇭',
      namePt: 'Suíça',
      nativeName: 'Schweiz / Suisse',
      languageCode: 'de-CH',
      shortLang: 'de',
      intlLocale: 'de_CH',
      currencyCode: 'CHF',
      currencySymbol: 'CHF ',
      brlToLocalRate: 0.158,
      thousandsSep: "'",
      decimalSep: '.',
      datePattern: 'dd.MM.yyyy',
      postalLabel: 'PLZ / NPA',
      postalPlaceholder: '8001',
      regionLabel: 'Kanton / Canton',
      taxIdLabel: 'UID / IDE / TVA',
      taxIdHint: 'CHE-123.456.789',
      taxIdPattern: r'^CHE-?\d{3}\.?\d{3}\.?\d{3}$',
      phoneDialCode: '+41',
      professionalCouncilLabel: 'SAV / EXPERTsuisse / FINMA',
      notarialAuthorityTitle: 'Notariat / Notaire & Handelsregister (Zefix)',
      notarialNatureDescription:
          'Cantonal notarial system for corporate deeds and Zefix commercial registry filings.',
      civilCommercialLaw: 'Swiss Code of Obligations (OR / CO)',
      insolvencyStatute: 'Swiss Debt Enforcement and Bankruptcy Act (SchKG / LP - Nachlassverfahren)',
      dataPrivacyStatute: 'Swiss Federal Act on Data Protection (FADP / DSG - FDPIC)',
      intermediationComplianceNote:
          'ZertES electronic signatures and FINMA-compliant escrow safeguards.',
      disputeForum: 'Handelsgericht Zürich / Swiss Arbitration Centre',
    ),
    OmniCountryProfile(
      code: 'JP',
      flag: '🇯🇵',
      namePt: 'Japão',
      nativeName: '日本',
      languageCode: 'ja-JP',
      shortLang: 'ja',
      intlLocale: 'ja_JP',
      currencyCode: 'JPY',
      currencySymbol: '¥',
      brlToLocalRate: 27.2,
      thousandsSep: ',',
      decimalSep: '.',
      datePattern: 'yyyy/MM/dd',
      postalLabel: '郵便番号',
      postalPlaceholder: '100-0005',
      regionLabel: '都道府県',
      taxIdLabel: '法人番号 (Corporate Number)',
      taxIdHint: '1234567890123 (13 dígitos)',
      taxIdPattern: r'^\d{13}$|^\d{12}$',
      phoneDialCode: '+81',
      professionalCouncilLabel: 'JFBA (弁護士) / JICPA (公認会計士) / 金融庁',
      notarialAuthorityTitle: '公証役場 (Notary Public) & 法務局商業登記',
      notarialNatureDescription:
          'Civil-law Notary Public appointed by the Ministry of Justice and Legal Affairs Bureau Registry.',
      civilCommercialLaw: 'Japanese Companies Act (会社法) & Civil Code',
      insolvencyStatute: 'Civil Rehabilitation Act (民事再生法) & Corporate Reorganization Act',
      dataPrivacyStatute: 'APPI (Act on Protection of Personal Information - PPC)',
      intermediationComplianceNote:
          'Electronic Signatures and Certification Business Act & Payment Services Act escrow.',
      disputeForum: 'Tokyo District Court / JCAA Arbitration',
    ),
    OmniCountryProfile(
      code: 'AU',
      flag: '🇦🇺',
      namePt: 'Austrália',
      nativeName: 'Australia',
      languageCode: 'en-AU',
      shortLang: 'en',
      intlLocale: 'en_AU',
      currencyCode: 'AUD',
      currencySymbol: 'A\$',
      brlToLocalRate: 0.275,
      thousandsSep: ',',
      decimalSep: '.',
      datePattern: 'dd/MM/yyyy',
      postalLabel: 'Postcode',
      postalPlaceholder: '2000',
      regionLabel: 'State',
      taxIdLabel: 'ABN / ACN',
      taxIdHint: '12 345 678 901 (11 dígitos)',
      taxIdPattern: r'^\d{11}$|^\d{9}$',
      phoneDialCode: '+61',
      professionalCouncilLabel: 'Law Council / CPA Australia / ASIC',
      notarialAuthorityTitle: 'Public Notary & ASIC Business Registry',
      notarialNatureDescription:
          'Common Law Public Notary appointed by State Supreme Courts alongside ASIC registry filings.',
      civilCommercialLaw: 'Corporations Act 2001 (Cth)',
      insolvencyStatute: 'Corporations Act 2001 Ch. 5 (Voluntary Administration / Small Business Restructuring)',
      dataPrivacyStatute: 'Privacy Act 1988 (Cth) & Australian Privacy Principles (OAIC)',
      intermediationComplianceNote:
          'Electronic Transactions Act 1999 & AFSL-aligned escrow administration.',
      disputeForum: 'Federal Court of Australia (Sydney) / ACICA',
    ),
    OmniCountryProfile(
      code: 'AE',
      flag: '🇦🇪',
      namePt: 'Emirados Árabes Unidos',
      nativeName: 'الإمارات العربية المتحدة',
      languageCode: 'ar-AE',
      shortLang: 'ar',
      intlLocale: 'ar_AE',
      currencyCode: 'AED',
      currencySymbol: 'AED ',
      brlToLocalRate: 0.66,
      thousandsSep: ',',
      decimalSep: '.',
      datePattern: 'dd/MM/yyyy',
      postalLabel: 'P.O. Box',
      postalPlaceholder: '00000',
      regionLabel: 'Emirate',
      taxIdLabel: 'TRN (Tax Registration No.)',
      taxIdHint: '100123456789012 (15 dígitos)',
      taxIdPattern: r'^\d{15}$',
      phoneDialCode: '+971',
      professionalCouncilLabel: 'MOJ Legal Affairs / DIFC / ADGM / CBUAE',
      notarialAuthorityTitle: 'Notary Public (MOJ / Dubai Courts) & DED Registry',
      notarialNatureDescription:
          'Civil-code Notary Public in onshore courts and Common-Law DIFC/ADGM commercial registries.',
      civilCommercialLaw: 'UAE Federal Decree-Law No. 32/2021 (Commercial Companies)',
      insolvencyStatute: 'UAE Federal Decree-Law No. 51/2023 (Financial & Bankruptcy Restructuring)',
      dataPrivacyStatute: 'UAE Federal Decree-Law No. 45/2021 (PDPL)',
      intermediationComplianceNote:
          'Electronic Transactions Federal Decree-Law No. 46/2021 & CBUAE escrow oversight.',
      disputeForum: 'Dubai Commercial Courts / DIFC-LCIA Arbitration',
    ),
  ];

  // Dicionário de termos principais do fluxo de Recuperação Empresarial
  static const Map<String, Map<String, String>> _uiDictionary = {
    'Diagnóstico & Esteira': {
      'en': 'Diagnosis & Pipeline',
      'es': 'Diagnóstico y Flujo',
      'fr': 'Diagnostic & Processus',
      'de': 'Diagnose & Ablauf',
      'it': 'Diagnosi & Flusso',
      'ja': '診断・パイプライン',
      'ar': 'التشخيص والمسار',
    },
    'Gestão de Crise': {
      'en': 'Crisis Management',
      'es': 'Gestión de Crisis',
      'fr': 'Gestion de Crise',
      'de': 'Krisenmanagement',
      'it': 'Gestione Crisi',
      'ja': '危機管理',
      'ar': 'إدارة الأزمات',
    },
    'Painel de Margens & Regras': {
      'en': 'Margins & Rules Panel',
      'es': 'Panel de Márgenes y Reglas',
      'fr': 'Panneau Marges & Règles',
      'de': 'Margen- & Regelpanel',
      'it': 'Pannello Margini & Regole',
      'ja': 'マージン・ルール管理',
      'ar': 'لوحة الهوامش والقواعد',
    },
    'Repositório de Fontes (Flutter & PHP)': {
      'en': 'Source Repository (Flutter & PHP)',
      'es': 'Repositorio de Fuentes (Flutter & PHP)',
      'fr': 'Dépôt de Sources (Flutter & PHP)',
      'de': 'Quellcode-Repository (Flutter & PHP)',
      'it': 'Repository Sorgenti (Flutter & PHP)',
      'ja': 'ソースリポジトリ',
      'ar': 'مستودع المصادر',
    },
    'Novo Atendimento': {
      'en': 'New Case',
      'es': 'Nuevo Caso',
      'fr': 'Nouveau Dossier',
      'de': 'Neuer Fall',
      'it': 'Nuova Pratica',
      'ja': '新規案件',
      'ar': 'طلب جديد',
    },
    '1. Cadastro Empresarial & Qualificação': {
      'en': '1. Corporate Registration & Qualification',
      'es': '1. Registro Empresarial y Calificación',
      'fr': '1. Enregistrement d’Entreprise & Qualification',
      'de': '1. Unternehmensregistrierung & Qualifizierung',
      'it': '1. Registrazione Aziendale & Qualifica',
      'ja': '1. 企業登録・適格性評価',
      'ar': '1. تسجيل الشركة والتأهيل',
    },
    '2. Catálogo de Problemas & Triagem Inicial': {
      'en': '2. Corporate Crisis Catalog & Triage',
      'es': '2. Catálogo de Crisis y Triaje Inicial',
      'fr': '2. Catalogue des Problèmes & Triage',
      'de': '2. Problemkatalog & Ersttriage',
      'it': '2. Catalogo Criticità & Triage',
      'ja': '2. 課題カタログ・初期トリアージ',
      'ar': '2. كتالوج المشكلات والفرز الأولي',
    },
    'PROPOSTA COMERCIAL FORMAL': {
      'en': 'FORMAL COMMERCIAL PROPOSAL',
      'es': 'PROPUESTA COMERCIAL FORMAL',
      'fr': 'PROPOSITION COMMERCIALE FORMELLE',
      'de': 'FORMELLES GESCHÄFTSANGEBOT',
      'it': 'PROPOSTA COMMERCIALE FORMALE',
      'ja': '正式商談提案書',
      'ar': 'عرض تجاري رسمي',
    },
    'Valor Total': {
      'en': 'Total Amount',
      'es': 'Importe Total',
      'fr': 'Montant Total',
      'de': 'Gesamtbetrag',
      'it': 'Importo Totale',
      'ja': '合計金額',
      'ar': 'المبلغ الإجمالي',
    },
    'ACEITAR PROPOSTA E CONTINUAR →': {
      'en': 'ACCEPT PROPOSAL & CONTINUE →',
      'es': 'ACEPTAR PROPUESTA Y CONTINUAR →',
      'fr': 'ACCEPTER ET CONTINUER →',
      'de': 'ANGEBOT ANNEHMEN & WEITER →',
      'it': 'ACCETTA PROPOSTA E CONTINUA →',
      'ja': '提案を承諾して続行 →',
      'ar': 'قبول العرض والمتابعة →',
    },
    'CADASTRAR CASO E INICIAR ANÁLISE →': {
      'en': 'SUBMIT CASE & START ANALYSIS →',
      'es': 'REGISTRAR CASO E INICIAR ANÁLISIS →',
      'fr': 'ENREGISTRER ET ANALYSER →',
      'de': 'FALL EINREICHEN & ANALYSIEREN →',
      'it': 'INVIA CASO E AVVIA ANALISI →',
      'ja': '案件を登録して分析開始 →',
      'ar': 'تسجيل الحالة وبدء التحليل →',
    },
    'Checkout Oficial — Mercado Pago': {
      'en': 'Official Checkout & Escrow Settlement',
      'es': 'Checkout Oficial y Custodia Escrow',
      'fr': 'Paiement Officiel & Séquestre Escrow',
      'de': 'Offizieller Checkout & Treuhand-Escrow',
      'it': 'Checkout Ufficiale & Custodia Escrow',
      'ja': '公式決済・エスクロー管理',
      'ar': 'الدفع الرسمي وحساب الضمان',
    },
  };

  String _confirmedCountryCode = 'BR';
  String _confirmedAddress = '';
  String _confirmedCity = '';
  String _confirmedRegion = '';
  String _confirmedPostal = '';
  bool _manualOverride = false;
  String _detectedIpCountryCode = 'BR';
  String _geoSource = 'Brasil padrão nativo (BR)';
  String _translationProvider = 'spinozza'; // Spinozza pré-definida

  final Map<String, double> _fxRates = {
    for (final c in countries) c.code: c.brlToLocalRate,
  };
  final Map<String, String> _remoteCache = {};
  final Set<String> _pendingTranslations = {};
  bool _initialized = false;
  bool _fxFetched = false;

  OmniI18nAdminTestResult? lastAdminTestResult;
  bool adminTesting = false;

  String get confirmedCountryCode => _confirmedCountryCode;
  OmniCountryProfile get activeProfile => profileFor(_confirmedCountryCode);
  bool get isBrazilExempt => _confirmedCountryCode == 'BR';
  bool get isForeignActive => _confirmedCountryCode != 'BR';
  String get confirmedAddress => _confirmedAddress;
  String get confirmedCity => _confirmedCity;
  String get confirmedRegion => _confirmedRegion;
  String get confirmedPostal => _confirmedPostal;
  String get detectedIpCountryCode => _detectedIpCountryCode;
  String get geoSource => _geoSource;
  String get translationProvider => _translationProvider;

  static OmniCountryProfile profileFor(String code) {
    final norm = code.trim().toUpperCase();
    for (final c in countries) {
      if (c.code == norm) return c;
    }
    return countries.first;
  }

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedCountry = prefs.getString(_prefCountryKey);
      _confirmedAddress = prefs.getString(_prefAddressKey) ?? '';
      _confirmedCity = prefs.getString(_prefCityKey) ?? '';
      _confirmedRegion = prefs.getString(_prefRegionKey) ?? '';
      _confirmedPostal = prefs.getString(_prefPostalKey) ?? '';
      _manualOverride = prefs.getBool(_prefManualOverrideKey) ?? false;
      final savedProvider = prefs.getString(_prefTranslationProviderKey);
      if (savedProvider != null && savedProvider.isNotEmpty) {
        _translationProvider = savedProvider;
      }

      if (savedCountry != null && savedCountry.trim().isNotEmpty) {
        _confirmedCountryCode = profileFor(savedCountry).code;
      }
      if (!_manualOverride) {
        await detectFreeGeolocation(applyIfNotManual: true);
      }
      if (isForeignActive) {
        unawaited(refreshLiveExchangeRates());
      }
    } catch (_) {}
    notifyListeners();
  }

  Future<void> setTranslationProvider(String provider, {bool notify = true}) async {
    final clean = provider.trim().toLowerCase();
    if (clean.isEmpty) return;
    _translationProvider = clean;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefTranslationProviderKey, clean);
    } catch (_) {}
    if (notify) notifyListeners();
  }

  Future<void> confirmCountryAndAddress({
    required String countryCode,
    String address = '',
    String city = '',
    String region = '',
    String postalCode = '',
    bool manual = true,
  }) async {
    final profile = profileFor(countryCode);
    _confirmedCountryCode = profile.code;
    if (address.trim().isNotEmpty) _confirmedAddress = address.trim();
    if (city.trim().isNotEmpty) _confirmedCity = city.trim();
    if (region.trim().isNotEmpty) _confirmedRegion = region.trim();
    if (postalCode.trim().isNotEmpty) _confirmedPostal = postalCode.trim();
    _manualOverride = manual;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefCountryKey, _confirmedCountryCode);
      await prefs.setString(_prefAddressKey, _confirmedAddress);
      await prefs.setString(_prefCityKey, _confirmedCity);
      await prefs.setString(_prefRegionKey, _confirmedRegion);
      await prefs.setString(_prefPostalKey, _confirmedPostal);
      await prefs.setBool(_prefManualOverrideKey, _manualOverride);
    } catch (_) {}

    if (isForeignActive) {
      unawaited(refreshLiveExchangeRates());
    }
    notifyListeners();
  }

  Future<Map<String, dynamic>> detectFreeGeolocation({
    bool applyIfNotManual = false,
  }) async {
    String detectedCode = '';
    String source = '';
    String city = '';
    String region = '';
    String postal = '';

    // 1. Consulta gratuita via ipwho.is
    try {
      final resp = await http
          .get(Uri.parse('https://ipwho.is/?fields=success,country_code,city,region_code,postal'))
          .timeout(const Duration(seconds: 4));
      if (resp.statusCode == 200) {
        final dec = jsonDecode(resp.body);
        if (dec is Map && dec['success'] == true) {
          detectedCode = (dec['country_code'] ?? '').toString().toUpperCase();
          city = (dec['city'] ?? '').toString();
          region = (dec['region_code'] ?? '').toString();
          postal = (dec['postal'] ?? '').toString();
          source = 'Geo IP Gratuita (ipwho.is)';
        }
      }
    } catch (_) {}

    // 2. Fallback gratuito via backend PHP (`geo_info_obter`)
    if (detectedCode.isEmpty) {
      try {
        final srv = await OmniBackendUniversal.executar(
          targetMethod: 'geo_info_obter',
          timeout: const Duration(seconds: 4),
        );
        if (srv['sucesso'] == true &&
            (srv['country_code'] ?? '').toString().isNotEmpty) {
          detectedCode = srv['country_code'].toString().toUpperCase();
          city = (srv['cidade'] ?? '').toString();
          region = (srv['estado'] ?? '').toString();
          source = 'Servidor PHP (${srv['source'] ?? 'Headers/Geo'})';
        }
      } catch (_) {}
    }

    // 3. Fallback nativo do dispositivo
    if (detectedCode.isEmpty) {
      final loc = PlatformDispatcher.instance.locale;
      final cc = (loc.countryCode ?? '').toUpperCase();
      detectedCode = cc.isNotEmpty ? cc : 'BR';
      source = 'Locale nativo do sistema';
    }

    _detectedIpCountryCode = profileFor(detectedCode).code;
    _geoSource = source;

    if (applyIfNotManual && !_manualOverride) {
      _confirmedCountryCode = _detectedIpCountryCode;
      if (city.isNotEmpty && _confirmedCity.isEmpty) _confirmedCity = city;
      if (region.isNotEmpty && _confirmedRegion.isEmpty) _confirmedRegion = region;
      if (postal.isNotEmpty && _confirmedPostal.isEmpty) _confirmedPostal = postal;
    }

    notifyListeners();
    return {
      'country_code': _detectedIpCountryCode,
      'city': city,
      'region': region,
      'postal': postal,
      'source': source,
      'brazil_exempt': _detectedIpCountryCode == 'BR',
    };
  }

  Future<void> refreshLiveExchangeRates() async {
    if (_fxFetched) return;
    try {
      final resp = await http
          .get(Uri.parse('https://open.er-api.com/v6/latest/BRL'))
          .timeout(const Duration(seconds: 5));
      if (resp.statusCode == 200) {
        final dec = jsonDecode(resp.body);
        if (dec is Map && dec['rates'] is Map) {
          final rates = dec['rates'] as Map;
          for (final c in countries) {
            final v = rates[c.currencyCode];
            if (v is num && v > 0) {
              _fxRates[c.code] = v.toDouble();
            }
          }
          _fxRates['BR'] = 1.0;
          _fxFetched = true;
          notifyListeners();
        }
      }
    } catch (_) {}
  }

  String tr(String ptBrText, {String? forceCountryCode}) {
    final targetCode = (forceCountryCode ?? _confirmedCountryCode).toUpperCase();
    // Regra estrita: no fluxo normal do Brasil (BR) NADA é traduzido.
    if (targetCode == 'BR') return ptBrText;

    final prof = profileFor(targetCode);
    if (prof.shortLang == 'pt') {
      // Português de Portugal / variação pt-PT preserva legibilidade sem sobrecarga
      return ptBrText;
    }

    final dictEntry = _uiDictionary[ptBrText];
    if (dictEntry != null && dictEntry[prof.shortLang] != null) {
      return dictEntry[prof.shortLang]!;
    }

    final cacheKey = '${prof.code}|$ptBrText';
    final cached = _remoteCache[cacheKey];
    if (cached != null && cached.isNotEmpty) return cached;

    if (!_pendingTranslations.contains(cacheKey)) {
      _pendingTranslations.add(cacheKey);
      unawaited(translateRemote(ptBrText, targetCountryCode: prof.code, isAdminTest: forceCountryCode != null));
    }
    return ptBrText;
  }

  Future<(String translated, String providerUsed)> translateRemote(
    String text, {
    required String targetCountryCode,
    bool isAdminTest = false,
  }) async {
    final prof = profileFor(targetCountryCode);
    // Isenção estrita Brasil fora do Admin Test Sandbox
    if (prof.code == 'BR' && !isAdminTest) {
      return (text, 'Brasil Isento (pt-BR Nativo)');
    }

    final dictEntry = _uiDictionary[text];
    if (dictEntry != null && dictEntry[prof.shortLang] != null) {
      final hit = dictEntry[prof.shortLang]!;
      _remoteCache['${prof.code}|$text'] = hit;
      return (hit, 'Dicionário Jurídico-Corporativo Local OMNI');
    }

    try {
      final res = await OmniBackendUniversal.executar(
        targetMethod: 'traduzir_texto',
        arguments: {
          'texto': text,
          'origem': 'pt',
          'destino': prof.shortLang,
          'pais': prof.code,
          'provedor': _translationProvider,
          'admin_test': isAdminTest ? 1 : 0,
        },
        timeout: const Duration(seconds: 10),
      );
      if (res['sucesso'] == true &&
          res['traduzido'] != null &&
          res['traduzido'].toString().trim().isNotEmpty) {
        final out = res['traduzido'].toString();
        final prov = (res['provedor'] ?? _translationProvider).toString();
        _remoteCache['${prof.code}|$text'] = out;
        notifyListeners();
        return (out, prov);
      }
    } catch (_) {}

    return (text, 'Fallback Original ($targetCountryCode)');
  }

  double convertFromBrl(double brlAmount, {String? countryCode}) {
    final code = (countryCode ?? _confirmedCountryCode).toUpperCase();
    if (code == 'BR') return brlAmount;
    final rate = _fxRates[code] ?? profileFor(code).brlToLocalRate;
    return brlAmount * rate;
  }

  String formatMoneyFromBrl(double brlAmount, {String? countryCode}) {
    final code = (countryCode ?? _confirmedCountryCode).toUpperCase();
    if (code == 'BR') {
      return NumberFormat.currency(
        locale: 'pt_BR',
        symbol: 'R\$',
        decimalDigits: 2,
      ).format(brlAmount);
    }
    final prof = profileFor(code);
    final converted = convertFromBrl(brlAmount, countryCode: code);
    final decimals = prof.currencyCode == 'JPY' || prof.currencyCode == 'CLP' ? 0 : 2;
    try {
      return NumberFormat.currency(
        locale: prof.intlLocale,
        symbol: prof.currencySymbol,
        decimalDigits: decimals,
      ).format(converted);
    } catch (_) {
      return '${prof.currencySymbol}${converted.toStringAsFixed(decimals)}';
    }
  }

  String formatDate(String iso, {String? countryCode}) {
    final code = (countryCode ?? _confirmedCountryCode).toUpperCase();
    try {
      final dt = DateTime.parse(iso).toLocal();
      final pattern = profileFor(code).datePattern;
      return DateFormat(pattern).format(dt);
    } catch (_) {
      return iso;
    }
  }

  String formatDateTime(String iso, {String? countryCode}) {
    final code = (countryCode ?? _confirmedCountryCode).toUpperCase();
    try {
      final dt = DateTime.parse(iso).toLocal();
      final pattern = '${profileFor(code).datePattern} HH:mm';
      return DateFormat(pattern).format(dt);
    } catch (_) {
      return iso;
    }
  }

  /// Executa a ferramenta isolada **"Testar internacionalização"** exclusiva do Painel Administrativo,
  /// permitindo testar qualquer país e endereço sem alterar o fluxo dos usuários no Brasil.
  Future<OmniI18nAdminTestResult> runAdminInternationalizationTest({
    required String countryCode,
    required String streetAddress,
    required String city,
    required String region,
    required String postalCode,
  }) async {
    adminTesting = true;
    notifyListeners();

    final prof = profileFor(countryCode);
    await refreshLiveExchangeRates();

    const sampleUi =
        'Diagnóstico Preliminar de Recuperação Empresarial: proposta formal com custódia Escrow e proteção cadastral.';
    final sampleLegal =
        'Regime Jurídico Aplicável (${prof.namePt}): ${prof.insolvencyStatute} | Privacidade: ${prof.dataPrivacyStatute} | Notariado: ${prof.notarialAuthorityTitle}.';

    String uiOut = sampleUi;
    String legalOut = sampleLegal;
    String providerUsed = _translationProvider;

    try {
      final res = await OmniBackendUniversal.executar(
        targetMethod: 'admin_i18n_test',
        arguments: {
          'country_code': prof.code,
          'address': streetAddress.trim(),
          'city': city.trim(),
          'region': region.trim(),
          'postal_code': postalCode.trim(),
          'provedor': _translationProvider,
          'sample_ui': sampleUi,
          'sample_legal': sampleLegal,
        },
        timeout: const Duration(seconds: 12),
      );
      if (res['sucesso'] == true && res['data'] is Map) {
        final d = Map<String, dynamic>.from(res['data']);
        uiOut = (d['sample_ui_translated'] ?? uiOut).toString();
        legalOut = (d['sample_legal_translated'] ?? legalOut).toString();
        providerUsed = (d['provider_used'] ?? providerUsed).toString();
      } else {
        final (uTr, uPr) = await translateRemote(
          sampleUi,
          targetCountryCode: prof.code,
          isAdminTest: true,
        );
        final (lTr, _) = await translateRemote(
          sampleLegal,
          targetCountryCode: prof.code,
          isAdminTest: true,
        );
        uiOut = uTr;
        legalOut = lTr;
        providerUsed = uPr;
      }
    } catch (_) {
      final (uTr, uPr) = await translateRemote(
        sampleUi,
        targetCountryCode: prof.code,
        isAdminTest: true,
      );
      uiOut = uTr;
      providerUsed = uPr;
    }

    final addrParts = [
      streetAddress.trim(),
      city.trim(),
      region.trim(),
      postalCode.trim(),
      prof.namePt,
    ].where((e) => e.isNotEmpty).join(', ');

    final result = OmniI18nAdminTestResult(
      country: prof,
      testedAddress: addrParts,
      providerUsed: providerUsed,
      sampleUiOriginal: sampleUi,
      sampleUiTranslated: uiOut,
      sampleLegalOriginal: sampleLegal,
      sampleLegalTranslated: legalOut,
      formattedSampleAmount: formatMoneyFromBrl(15000.0, countryCode: prof.code),
      formattedSampleDate:
          formatDateTime(DateTime.now().toIso8601String(), countryCode: prof.code),
      executedAt: DateTime.now().toIso8601String(),
    );

    lastAdminTestResult = result;
    adminTesting = false;
    notifyListeners();
    return result;
  }

  void clearAdminTest() {
    lastAdminTestResult = null;
    notifyListeners();
  }
}

/// Combobox de Países com Bandeiras (Emojis) estilizado para o tema Dark Neon da OMNI Recuperação.
class OmniCountryFlagDropdown extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  final String label;

  const OmniCountryFlagDropdown({
    super.key,
    required this.value,
    required this.onChanged,
    this.label = 'País de Operação / Sede Corporativa',
  });

  @override
  Widget build(BuildContext context) {
    final selected = OmniI18nService.profileFor(value).code;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: OmniTheme.body(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: OmniTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 5),
        DropdownButtonFormField<String>(
          value: selected,
          isExpanded: true,
          dropdownColor: OmniTheme.inputBg,
          iconEnabledColor: OmniTheme.neonPrimary,
          style: OmniTheme.body(fontSize: 12, color: Colors.white),
          decoration: const InputDecoration(),
          items: OmniI18nService.countries
              .map(
                (c) => DropdownMenuItem<String>(
                  value: c.code,
                  child: Row(
                    children: [
                      Text(c.flag, style: const TextStyle(fontSize: 16)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${c.namePt} (${c.code} · ${c.currencyCode})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: OmniTheme.body(fontSize: 12, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ],
    );
  }
}
