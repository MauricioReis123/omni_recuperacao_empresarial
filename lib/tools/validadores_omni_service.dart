import 'i18n.dart';

class ResultadoValidacaoAnexo {
  final bool valido;
  final String erro;
  final String mimeType;
  final String extensao;

  const ResultadoValidacaoAnexo({
    required this.valido,
    this.erro = '',
    this.mimeType = 'application/pdf',
    this.extensao = 'pdf',
  });
}

/// Validadores oficiais alinhados com a lógica do sistema PHP (Modulo-11, BACEN Pix, Parse Moeda BR e MIME).
class ValidadoresOmniService {
  static const Map<String, String> extensoesPermitidas = {
    'pdf': 'application/pdf',
    'doc': 'application/msword',
    'docx':
        'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
    'gif': 'image/gif',
    'tif': 'image/tiff',
    'tiff': 'image/tiff',
    'mp4': 'video/mp4',
    'webm': 'video/webm',
    'mov': 'video/quicktime',
    'avi': 'video/x-msvideo',
    'mkv': 'video/x-matroska',
  };

  static String apenasDigitos(String valor) {
    return valor.replaceAll(RegExp(r'\D+'), '');
  }

  static bool validarCnpj(String cnpj) {
    final d = apenasDigitos(cnpj);
    if (d.length != 14) return false;
    if (RegExp(r'^(\d)\1{13}$').hasMatch(d)) return false;

    const pesos1 = [5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];
    const pesos2 = [6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];

    var soma = 0;
    for (var i = 0; i < 12; i++) {
      soma += int.parse(d[i]) * pesos1[i];
    }
    var resto = soma % 11;
    final dv1 = resto < 2 ? 0 : 11 - resto;
    if (int.parse(d[12]) != dv1) return false;

    soma = 0;
    for (var i = 0; i < 13; i++) {
      soma += int.parse(d[i]) * pesos2[i];
    }
    resto = soma % 11;
    final dv2 = resto < 2 ? 0 : 11 - resto;
    return int.parse(d[13]) == dv2;
  }

  static bool validarCpf(String cpf) {
    final d = apenasDigitos(cpf);
    if (d.length != 11) return false;
    if (RegExp(r'^(\d)\1{10}$').hasMatch(d)) return false;

    for (var t = 9; t < 11; t++) {
      var soma = 0;
      for (var c = 0; c < t; c++) {
        soma += int.parse(d[c]) * ((t + 1) - c);
      }
      final dv = ((10 * soma) % 11) % 10;
      if (int.parse(d[t]) != dv) return false;
    }
    return true;
  }

  static bool validarDocumentoPorTipo(
    String doc,
    String tipoPessoa,
    String countryCode,
  ) {
    final cc = countryCode.trim().toUpperCase();
    final trimmed = doc.trim();
    if (trimmed.isEmpty) return false;
    if (cc.isEmpty || cc == 'BR') {
      final dig = apenasDigitos(trimmed);
      final tp = tipoPessoa.trim().toUpperCase();
      return tp == 'PF' ? validarCpf(dig) : validarCnpj(dig);
    }
    return validarTaxIdPorPais(trimmed, cc);
  }

  /// Valida documento fiscal corporativo de acordo com o país de origem.
  /// Para Brasil ('BR'), exige validação estrita Módulo-11 (CNPJ ou CPF).
  static bool validarTaxIdPorPais(String taxId, String countryCode) {
    final cc = countryCode.trim().toUpperCase();
    final trimmed = taxId.trim();
    if (trimmed.isEmpty) return false;
    if (cc.isEmpty || cc == 'BR') {
      final dig = apenasDigitos(trimmed);
      return validarCnpj(dig) || validarCpf(dig);
    }
    final prof = OmniI18nService.profileFor(cc);
    final normalized = trimmed.toUpperCase().replaceAll(RegExp(r'[\s\.\/]'), '');
    if (RegExp(prof.taxIdPattern).hasMatch(normalized)) {
      return true;
    }
    final cleanAlnum = normalized.replaceAll(RegExp(r'[^A-Z0-9]'), '');
    return cleanAlnum.length >= 6 && cleanAlnum.length <= 24;
  }

  static bool validarTaxIdRepresentantePorPais(String idDoc, String countryCode) {
    final cc = countryCode.trim().toUpperCase();
    if (cc.isEmpty || cc == 'BR') {
      return validarCpf(apenasDigitos(idDoc));
    }
    final clean = idDoc.trim().replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
    return clean.length >= 5 && clean.length <= 24;
  }

  static bool validarEmail(String email) {
    final e = email.trim();
    return RegExp(r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$')
        .hasMatch(e);
  }

  static (bool, String) validarChavePix(String tipo, String chave) {
    final t = tipo.trim().toUpperCase();
    final c = chave.trim();
    if (c.isEmpty) {
      return (false, 'Informe a chave Pix de recebimento.');
    }

    switch (t) {
      case 'CPF':
        if (!validarCpf(c)) {
          return (false, 'Chave Pix CPF inválida (dígito verificador incorreto).');
        }
        return (true, apenasDigitos(c));
      case 'CNPJ':
        if (!validarCnpj(c)) {
          return (false, 'Chave Pix CNPJ inválida (dígito verificador incorreto).');
        }
        return (true, apenasDigitos(c));
      case 'EMAIL':
        if (!validarEmail(c)) {
          return (false, 'Chave Pix E-mail inválida.');
        }
        return (true, c.toLowerCase());
      case 'PHONE':
        final fone = apenasDigitos(c);
        if (fone.length < 10 || fone.length > 13) {
          return (false, 'Chave Pix Telefone deve conter DDD + número (10 a 13 dígitos).');
        }
        final e164 = fone.startsWith('55') ? '+$fone' : '+55$fone';
        return (true, e164);
      case 'EVP':
        final uuidOk = RegExp(
          r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
        ).hasMatch(c);
        final hexOk = RegExp(r'^[0-9a-fA-F]{32}$').hasMatch(c);
        if (!uuidOk && !hexOk) {
          return (false, 'Chave aleatória (EVP) inválida. Utilize UUID de 36 caracteres.');
        }
        return (true, c.toLowerCase());
      default:
        return (false, 'Tipo de chave Pix inválido (use CPF, CNPJ, EMAIL, PHONE ou EVP).');
    }
  }

  static String formatarCnpj(String cnpj) {
    final d = apenasDigitos(cnpj);
    if (d.length != 14) return cnpj;
    return '${d.substring(0, 2)}.${d.substring(2, 5)}.${d.substring(5, 8)}/${d.substring(8, 12)}-${d.substring(12, 14)}';
  }

  static String formatarCpf(String cpf) {
    final d = apenasDigitos(cpf);
    if (d.length != 11) return cpf;
    return '${d.substring(0, 3)}.${d.substring(3, 6)}.${d.substring(6, 9)}-${d.substring(9, 11)}';
  }

  static String formatarDocumento(String doc) {
    final d = apenasDigitos(doc);
    if (d.length == 14) return formatarCnpj(d);
    if (d.length == 11) return formatarCpf(d);
    return doc;
  }

  static double parseMoeda(String raw) {
    var limpo = raw.trim().replaceAll(RegExp(r'[R$\s]'), '');
    if (limpo.isEmpty) return 0;
    if (limpo.contains(',')) {
      limpo = limpo.replaceAll('.', '').replaceAll(',', '.');
    }
    return double.tryParse(limpo) ?? 0;
  }

  static ResultadoValidacaoAnexo validarAnexoPermitido(
    String nomeArquivo, {
    int tamanhoKb = 1250,
    int maxMb = 20,
  }) {
    final limpo = nomeArquivo.trim();
    if (limpo.isEmpty) {
      return const ResultadoValidacaoAnexo(
        valido: false,
        erro: 'Informe o nome do arquivo para anexar.',
      );
    }
    if (tamanhoKb > maxMb * 1024) {
      return ResultadoValidacaoAnexo(
        valido: false,
        erro: 'Arquivo excede o limite de ${maxMb}MB.',
      );
    }

    final idx = limpo.lastIndexOf('.');
    final ext = idx == -1 ? 'pdf' : limpo.substring(idx + 1).toLowerCase();
    final mime = extensoesPermitidas[ext];
    if (mime == null) {
      return ResultadoValidacaoAnexo(
        valido: false,
        erro:
            'Formato ".$ext" não permitido. Aceitos: PDF, DOC, DOCX, imagens (JPG/PNG/WEBP/GIF/TIFF) e vídeos (MP4/WEBM/MOV/AVI/MKV).',
      );
    }

    return ResultadoValidacaoAnexo(
      valido: true,
      mimeType: mime,
      extensao: ext,
    );
  }

  static bool validarCartaoLuhn(String numero) {
    final d = apenasDigitos(numero);
    if (d.length < 13 || d.length > 19) return false;
    var soma = 0;
    var dobrar = false;
    for (var i = d.length - 1; i >= 0; i--) {
      var n = int.parse(d[i]);
      if (dobrar) {
        n *= 2;
        if (n > 9) n -= 9;
      }
      soma += n;
      dobrar = !dobrar;
    }
    return soma % 10 == 0;
  }

  static bool validarValidadeCartao(String mmAa) {
    final clean = mmAa.trim();
    final m = RegExp(r'^(\d{2})/(\d{2,4})$').firstMatch(clean);
    if (m == null) return false;
    final mes = int.tryParse(m.group(1)!) ?? 0;
    var ano = int.tryParse(m.group(2)!) ?? 0;
    if (mes < 1 || mes > 12) return false;
    if (ano < 100) ano += 2000;
    final now = DateTime.now();
    if (ano < now.year) return false;
    if (ano == now.year && mes < now.month) return false;
    return true;
  }

  static bool validarCvvCartao(String cvv) {
    final d = apenasDigitos(cvv);
    return d.length >= 3 && d.length <= 4;
  }
}
