import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../theme/omni_theme.dart';
import '../tools/backends_service.dart';
import 'inteligence_hardwares_service.dart';

enum RecPdfTemplateType {
  proposta('proposta', 'Proposta Comercial / Reestruturação'),
  contrato('contrato', 'Termo / Aceite Eletrônico'),
  recibo('recibo', 'Comprovante / Pix Custódia'),
  relatorio('relatorio', 'Relatório Diagnóstico Executivo');

  const RecPdfTemplateType(this.id, this.label);
  final String id;
  final String label;
}

class RecGeneratedPdfDocument {
  final String documentId;
  final String fileName;
  final String title;
  final Uint8List pdfBytes;
  final String plainTextPreview;
  final int pageCount;

  const RecGeneratedPdfDocument({
    required this.documentId,
    required this.fileName,
    required this.title,
    required this.pdfBytes,
    required this.plainTextPreview,
    required this.pageCount,
  });
}

/// Serviço Completo de Geração (%PDF-1.4), Leitura, OCR e Visualização PDF (Ponte Reestruturação PJ/PF).
class PdfService {
  PdfService._();
  static final PdfService instance = PdfService._();

  RecGeneratedPdfDocument buildDocument({
    required RecPdfTemplateType type,
    required String title,
    required String protocol,
    required Map<String, String> fields,
    String body = '',
  }) {
    final docId = 'PDF-REC-${DateTime.now().millisecondsSinceEpoch}';
    final lines = <String>[
      'OMNI REESTRUTURACAO E REGULARIZACAO (PJ E PF) · ${type.label.toUpperCase()}',
      'TITULO: $title',
      'PROTOCOLO: $protocol · DATA: ${DateTime.now().toIso8601String().substring(0, 19)}',
      '--------------------------------------------------------------------------',
    ];
    fields.forEach((k, v) => lines.add('$k: $v'));
    if (body.trim().isNotEmpty) {
      lines.add('--------------------------------------------------------------------------');
      lines.addAll(body.split('\n'));
    }
    lines.add('--------------------------------------------------------------------------');
    lines.add('VALIDACAO JURIDICA OMNI · CUSTODIA PROTEGIDA');

    final pdfStr = _buildMinimalPdf14(lines, docId);
    final bytes = Uint8List.fromList(utf8.encode(pdfStr));
    return RecGeneratedPdfDocument(
      documentId: docId,
      fileName: '${type.id}_${protocol.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_')}.pdf',
      title: title,
      pdfBytes: bytes,
      plainTextPreview: lines.join('\n'),
      pageCount: (lines.length / 40).ceil().clamp(1, 50),
    );
  }

  String _esc(String t) {
    const f = 'áàâãäéèêëíìîïóòôõöúùûüçÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇ';
    const r = 'aaaaaeeeeiiiiooooouuuucAAAAAEEEEIIIIOOOOOUUUUC';
    var s = t;
    for (var i = 0; i < f.length; i++) s = s.replaceAll(f[i], r[i]);
    return s.replaceAll(r'\', r'\\').replaceAll('(', r'\(').replaceAll(')', r'\)');
  }

  String _buildMinimalPdf14(List<String> lines, String docId) {
    final cs = StringBuffer();
    cs.writeln('0.05 0.09 0.14 rg 36 780 523 36 re f');
    cs.writeln('0 1 0.8 rg BT /F2 11 Tf 46 794 Td (OMNI REESTRUTURACAO DOCUMENT VAULT) Tj ET');
    cs.writeln('0.1 0.12 0.16 rg');
    var y = 755;
    for (final l in lines.take(44)) {
      cs.writeln('BT /F1 9.5 Tf 42 $y Td (${_esc(l)}) Tj ET');
      y -= 15;
    }
    cs.writeln('0.4 0.45 0.5 rg BT /F1 8 Tf 42 32 Td (${_esc('Doc $docId · OMNI Compliance')}) Tj ET');
    final s = cs.toString();
    final o1 = '1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n';
    final o2 = '2 0 obj\n<< /Type /Pages /Kids [5 0 R] /Count 1 >>\nendobj\n';
    final o3 = '3 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>\nendobj\n';
    final o4 = '4 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold >>\nendobj\n';
    final o5 = '5 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources << /Font << /F1 3 0 R /F2 4 0 R >> >> /Contents 6 0 R >>\nendobj\n';
    final o6 = '6 0 obj\n<< /Length ${utf8.encode(s).length} >>\nstream\n$s\nendstream\nendobj\n';
    const header = '%PDF-1.4\n';
    return '$header$o1$o2$o3$o4$o5$o6';
  }

  Map<String, dynamic> extractFieldsFromPdfBytes(Uint8List bytes) {
    final raw = utf8.decode(bytes, allowMalformed: true);
    final cnpjs = RegExp(r'\b\d{2}\.?\d{3}\.?\d{3}/?\d{4}-?\d{2}\b')
        .allMatches(raw)
        .map((m) => m.group(0)!)
        .toSet()
        .toList();
    final cpfs = RegExp(r'\b\d{3}\.?\d{3}\.?\d{3}-?\d{2}\b')
        .allMatches(raw)
        .map((m) => m.group(0)!)
        .toSet()
        .toList();
    return {'cpfs': cpfs, 'cnpjs': cnpjs, 'tamanho_bytes': bytes.length};
  }

  Future<Map<String, dynamic>> sendPdfForOcrAndSave({
    required String title,
    required Uint8List pdfBytes,
  }) {
    return OmniBackendUniversal.executar(
      targetMethod: 'pdf_ocr_extrair',
      arguments: {'titulo': title, 'pdf_base64': base64Encode(pdfBytes)},
      queueIfOffline: true,
    );
  }

  Future<void> showPdfPreview(BuildContext context, RecGeneratedPdfDocument doc) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: OmniTheme.darkSurface,
        title: Text(doc.title, style: const TextStyle(color: Colors.white, fontSize: 14)),
        content: SizedBox(
          width: 460,
          child: SingleChildScrollView(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
              child: SelectableText(
                doc.plainTextPreview,
                style: const TextStyle(color: Color(0xFF0F172A), fontFamily: 'monospace', fontSize: 10.5),
              ),
            ),
          ),
        ),
        actions: [
          RecHardwarePrintActionButton(
            documentTitle: doc.title,
            documentContent: doc.plainTextPreview,
          ),
          ElevatedButton.icon(
            onPressed: () async {
              await sendPdfForOcrAndSave(title: doc.title, pdfBytes: doc.pdfBytes);
              if (!ctx.mounted) return;
              ScaffoldMessenger.of(ctx).showSnackBar(
                const SnackBar(content: Text('PDF enviado ao cofre do servidor PHP!')),
              );
            },
            icon: const Icon(Icons.cloud_upload, size: 15),
            label: const Text('Enviar ao Servidor', style: TextStyle(fontSize: 11.5)),
          ),
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Fechar')),
        ],
      ),
    );
  }
}
