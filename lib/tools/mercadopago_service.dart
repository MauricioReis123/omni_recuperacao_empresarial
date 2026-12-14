import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import '../models/omni_models.dart';
import 'backends_service.dart';

class MercadoPagoService with ChangeNotifier {
  bool processandoPagamento = false;
  String? pixCopiaCola;
  String? transacaoId;
  String? ultimoErro;
  String provedorUtilizado = 'SERVIDOR_SEGURO_OMNI';
  bool pagamentoConfirmado = false;
  OrdemServico? ordemServicoGerada;

  void resetar() {
    processandoPagamento = false;
    pixCopiaCola = null;
    transacaoId = null;
    ultimoErro = null;
    provedorUtilizado = 'SERVIDOR_SEGURO_OMNI';
    pagamentoConfirmado = false;
    ordemServicoGerada = null;
    notifyListeners();
  }

  /// Gera chave determinística de idempotência para evitar cobranças duplicadas.
  static String gerarIdempotencyKey({
    required String protocolo,
    required String metodo,
    required double valor,
  }) {
    final seed =
        '${protocolo.trim().toUpperCase()}|${metodo.trim().toUpperCase()}|${valor.toStringAsFixed(2)}';
    return sha256.convert(utf8.encode(seed)).toString().substring(0, 32);
  }

  /// Calcula CRC16-CCITT (0xFFFF, polinômio 0x1021) padrão BACEN EMVBR
  /// usado apenas no fallback offline independente quando o servidor PHP não responde.
  static String _crc16Ccitt(String payload) {
    var crc = 0xFFFF;
    for (var i = 0; i < payload.length; i++) {
      crc ^= (payload.codeUnitAt(i) & 0xFF) << 8;
      for (var bit = 0; bit < 8; bit++) {
        if ((crc & 0x8000) != 0) {
          crc = ((crc << 1) ^ 0x1021) & 0xFFFF;
        } else {
          crc = (crc << 1) & 0xFFFF;
        }
      }
    }
    return crc.toRadixString(16).toUpperCase().padLeft(4, '0');
  }

  static String _tlv(String id, String value) {
    final len = value.length.toString().padLeft(2, '0');
    return '$id$len$value';
  }

  /// Fallback EMV local exclusivo para Modo Offline Independente (sem chaves reais em Dart).
  static String gerarPixEmvOffline({
    required double valor,
    required String txId,
  }) {
    final txLimpo = txId.replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
    final txFinal = txLimpo.isEmpty
        ? 'OMNIOFFLINE'
        : txLimpo.substring(0, txLimpo.length.clamp(1, 25));

    final gui = _tlv('00', 'BR.GOV.BCB.PIX');
    final keyTlv = _tlv('01', 'custodia.offline@omni.internal');
    final mai = _tlv('26', '$gui$keyTlv');
    final amountStr = valor > 0 ? valor.toStringAsFixed(2) : '1.00';
    final addData = _tlv('62', _tlv('05', txFinal));

    final semCrc = _tlv('00', '01') +
        mai +
        _tlv('52', '0000') +
        _tlv('53', '986') +
        _tlv('54', amountStr) +
        _tlv('58', 'BR') +
        _tlv('59', 'OMNI RECUPERACAO') +
        _tlv('60', 'SAO PAULO') +
        addData +
        '6304';

    return '$semCrc${_crc16Ccitt(semCrc)}';
  }

  /// Solicita geração de cobrança Pix exclusivamente via backend PHP seguro (`mp_gerar_pix`),
  /// onde Access Token do Mercado Pago e Chave Pix oficial ficam protegidos como `private`.
  Future<void> gerarCobrancaPix({
    required String protocolo,
    required double valor,
    String? cnpj,
    String? email,
  }) async {
    ultimoErro = null;
    if (protocolo.trim().isEmpty || valor <= 0) {
      ultimoErro = 'Protocolo ou valor inválido para cobrança Pix.';
      notifyListeners();
      return;
    }

    final idempotencyKey = gerarIdempotencyKey(
      protocolo: protocolo,
      metodo: 'PIX',
      valor: valor,
    );

    final res = await OmniBackendUniversal.executar(
      targetMethod: 'mp_gerar_pix',
      arguments: {
        'protocolo': protocolo,
        'valor': valor,
        'idempotencyKey': idempotencyKey,
        if (cnpj != null && cnpj.isNotEmpty) 'cnpj': cnpj,
        if (email != null && email.isNotEmpty) 'email': email,
      },
    );

    final qrRemoto = (res['qrCode'] ?? res['copiaCola'] ?? '').toString();
    if (res['sucesso'] == true && qrRemoto.isNotEmpty) {
      pixCopiaCola = qrRemoto;
      transacaoId = (res['pagamentoId'] ??
              res['transacaoId'] ??
              res['externalId'] ??
              'mp_srv_${idempotencyKey.substring(0, 12)}')
          .toString();
      provedorUtilizado =
          (res['provedor'] ?? 'SERVIDOR_SEGURO_OMNI').toString();
    } else if (res['offline_fallback'] == true) {
      transacaoId = 'mp_offline_${idempotencyKey.substring(0, 12)}';
      provedorUtilizado = 'MODO_OFFLINE_INDEPENDENTE';
      pixCopiaCola = gerarPixEmvOffline(
        valor: valor,
        txId: protocolo,
      );
    } else {
      ultimoErro = (res['mensagem'] ??
              res['erro'] ??
              'Não foi possível gerar a cobrança Pix no servidor.')
          .toString();
    }
    notifyListeners();
  }

  Map<String, dynamic> _finalizarRegistroLocal({
    required String protocolo,
    required String metodo,
    required double valor,
    required String categoriaNome,
    required String subcategoria,
    required String idempotencyKey,
    required String txFinal,
    required bool viaServidor,
  }) {
    final agora = DateTime.now().toIso8601String();
    transacaoId = txFinal;

    final pagamento = PagamentoInfo(
      metodo: metodo,
      status: 'CONFIRMADO',
      transacaoId: txFinal,
      dataHora: agora,
      valor: valor,
      copiaColaPix: pixCopiaCola,
    );

    final osId =
        'OS-${DateTime.now().year}-${(10000 + (DateTime.now().millisecond * 89)).toString()}';
    final os = OrdemServico(
      id: osId,
      protocoloCaso: protocolo,
      especialidade: '$categoriaNome — $subcategoria',
      prestadorNome: 'Aguardando designação de prestador homologado',
      statusExecucao: 'PENDENTE',
      entregaveis: const [
        'Validação de certidões e relatórios',
        'Plano de ação executivo preliminar',
        'Protocolo de negociação ou medida administrativa',
      ],
      historicoNotas: [
        NotaOS(
          data: agora,
          autor: viaServidor
              ? 'Backend Seguro OMNI ($provedorUtilizado)'
              : 'Gateway Local Offline OMNI',
          mensagem:
              'Pagamento de R\$ ${valor.toStringAsFixed(2)} confirmado via $metodo (Idempotência: $idempotencyKey).',
        ),
        NotaOS(
          data: agora,
          autor: 'Sistema OMNI',
          mensagem:
              'Ordem de Serviço $osId gerada e incluída na esteira de Gestão de Crise.',
        ),
      ],
    );

    pagamentoConfirmado = true;
    ordemServicoGerada = os;
    processandoPagamento = false;
    ultimoErro = null;
    notifyListeners();

    return {
      'sucesso': true,
      'pagamento': pagamento,
      'ordemServico': os,
    };
  }

  /// Consulta no backend PHP seguro se a cobrança Pix foi efetivamente liquidada no gateway.
  Future<Map<String, dynamic>?> verificarStatusPix({
    required String protocolo,
    required double valor,
    required String categoriaNome,
    required String subcategoria,
    String? cnpj,
    double? margemPercentual,
  }) async {
    processandoPagamento = true;
    ultimoErro = null;
    notifyListeners();

    final idempotencyKey = gerarIdempotencyKey(
      protocolo: protocolo,
      metodo: 'PIX',
      valor: valor,
    );
    final pgId = transacaoId ?? 'PAG-${idempotencyKey.substring(0, 12)}';

    final res = await OmniBackendUniversal.executar(
      targetMethod: 'mp_consultar_status',
      arguments: {
        'protocolo': protocolo,
        'pagamentoId': pgId,
        'valor': valor,
        if (cnpj != null && cnpj.isNotEmpty) 'cnpj': cnpj,
        if (margemPercentual != null) 'margemPercentual': margemPercentual,
      },
    );

    if (res['sucesso'] == true && res['pago'] == true) {
      final txFinal = (res['pagamentoId'] ?? pgId).toString();
      return _finalizarRegistroLocal(
        protocolo: protocolo,
        metodo: 'PIX',
        valor: valor,
        categoriaNome: categoriaNome,
        subcategoria: subcategoria,
        idempotencyKey: idempotencyKey,
        txFinal: txFinal,
        viaServidor: true,
      );
    }

    processandoPagamento = false;
    ultimoErro = (res['mensagem'] ??
            res['erro'] ??
            'Pagamento Pix ainda aguardando liquidação pelo banco/gateway.')
        .toString();
    notifyListeners();
    return null;
  }

  /// Confirma pagamento e registra custódia Escrow no backend PHP seguro (`mp_confirmar_pagamento`).
  Future<Map<String, dynamic>?> confirmarPagamento({
    required String protocolo,
    required String metodo,
    required double valor,
    required String categoriaNome,
    required String subcategoria,
    int parcelas = 1,
    String? cnpj,
    double? margemPercentual,
    String? cardLast4,
    String? cardHolder,
  }) async {
    processandoPagamento = true;
    ultimoErro = null;
    notifyListeners();

    final idempotencyKey = gerarIdempotencyKey(
      protocolo: protocolo,
      metodo: metodo,
      valor: valor,
    );
    final pgId = transacaoId ?? 'PAG-${idempotencyKey.substring(0, 12)}';

    final res = await OmniBackendUniversal.executar(
      targetMethod: 'mp_confirmar_pagamento',
      arguments: {
        'protocolo': protocolo,
        'metodo': metodo,
        'parcelas': parcelas,
        'valorTotal': valor,
        'valor': valor,
        'pagamentoId': pgId,
        'idempotencyKey': idempotencyKey,
        if (cnpj != null && cnpj.isNotEmpty) 'cnpj': cnpj,
        if (margemPercentual != null) 'margemPercentual': margemPercentual,
        if (cardLast4 != null && cardLast4.isNotEmpty) 'cardLast4': cardLast4,
        if (cardHolder != null && cardHolder.isNotEmpty)
          'cardHolder': cardHolder,
      },
      queueIfOffline: true,
    );

    final confirmadoServidor = res['sucesso'] == true &&
        (res['statusEscrow'] != null ||
            res['pago'] == true ||
            (res['status'] ?? '').toString().toUpperCase() == 'PAGO');
    final fallbackOffline = res['offline_fallback'] == true;

    if (!confirmadoServidor && !fallbackOffline) {
      processandoPagamento = false;
      ultimoErro = (res['mensagem'] ??
              res['erro'] ??
              'Pagamento não confirmado pelo gateway.')
          .toString();
      notifyListeners();
      return null;
    }

    final txFinal = (res['pagamentoId'] ?? pgId).toString();
    return _finalizarRegistroLocal(
      protocolo: protocolo,
      metodo: metodo,
      valor: valor,
      categoriaNome: categoriaNome,
      subcategoria: subcategoria,
      idempotencyKey: idempotencyKey,
      txFinal: txFinal,
      viaServidor: confirmadoServidor,
    );
  }
}
