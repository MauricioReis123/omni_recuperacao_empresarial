import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/omni_theme.dart';
import '../tools/backends_service.dart';
import '../tools/formularios_service.dart';

class RepositorioFontesScreen extends StatefulWidget {
  const RepositorioFontesScreen({super.key});

  @override
  State<RepositorioFontesScreen> createState() =>
      _RepositorioFontesScreenState();
}

class _RepositorioFontesScreenState extends State<RepositorioFontesScreen> {
  int _indiceAtivo = 0;

  static const _modulosArquitetura = [
    _ModuloDoc(
      caminho: 'lib/main.dart & lib/screens/*',
      linguagem: 'DART / FLUTTER',
      finalidade:
          'Aplicativo nativo completo com Splash Screen Neon, TopBar fixa, Stepper 4 estágios (Problema, Análise, Proposta, Checkout), Hub de Gestão de Crise e Painel de Margens.',
      dependencias: ['provider', 'http', 'crypto', 'qr_flutter', 'google_fonts'],
      resumoCodigo: '''// Arquitetura Modular OMNI Flutter (lib/)
lib/
 ├── main.dart                              // Splash + Shell + MultiProvider
 ├── theme/omni_theme.dart                  // Tokens Dark Neon (#00ffcc)
 ├── models/omni_models.dart                // Empresa, CasoRecuperacao, 16 StatusCaso
 ├── data/catalogo_problemas_data.dart      // 16 Categorias & Questionários
 ├── tools/
 │    ├── backends_service.dart             // OmniBackendUniversal (REST + PHP AJAX)
 │    ├── recuperacao_empresarial_api_service.dart
 │    ├── mercadopago_service.dart          // Pix EMV + Parcelamento Cartão
 │    ├── contratos_aceites_service.dart    // Assinatura SHA-256 Auditável
 │    └── formularios_service.dart          // Controles Responsivos Anti-Overflow
 ├── widgets/
 │    ├── top_bar_omni.dart                 // Barra Fixa + Scroll Horizontal Touch
 │    └── stepper_header_omni.dart          // Stepper 4 Etapas Iluminado
 └── screens/
      ├── etapa1_problema_screen.dart
      ├── etapa2_analise_screen.dart
      ├── etapa3_proposta_screen.dart
      ├── etapa4_checkout_screen.dart
      ├── gestao_crise_hub_screen.dart
      ├── painel_admin_screen.dart
      └── repositorio_fontes_screen.dart''',
    ),
    _ModuloDoc(
      caminho: 'omni-universal-backend-pro.php',
      linguagem: 'PHP 8+ AJAX',
      finalidade:
          'Roteador AJAX WordPress/Standalone responsável por autenticação, criação de protocolos OMNI-2026-XXXXXX, diagnósticos, aceites e webhooks Mercado Pago.',
      dependencias: ['PHP >= 8.0', 'ext-pdo', 'ext-json', 'ext-curl'],
      resumoCodigo: '''<?php
class OmniUniversalBackendPro {
  // Rotas registradas no WordPress AJAX Router:
  // - omni_recuperacao_salvar_empresa
  // - omni_recuperacao_criar_caso
  // - omni_recuperacao_diagnostico
  // - omni_recuperacao_registrar_aceite
  // - omni_mercadopago_criar_pix
  // - omni_mercadopago_consultar_status
  // - omni_mercadopago_webhook
  // - omni_recuperacao_listar_casos
}''',
    ),
    _ModuloDoc(
      caminho: 'database/data.sql',
      linguagem: 'MYSQL 8.0',
      finalidade:
          'Estrutura relacional completa para empresas, sócios, casos, documentos, diagnósticos, precificação, aceites SHA-256, pagamentos e ordens de serviço.',
      dependencias: ['MySQL 8.0+ / MariaDB 10.5+'],
      resumoCodigo: '''-- Tabelas Principais OMNI:
1. empresas (CNPJ único, faturamento, endividamento, representante)
2. empresa_socios (QSA com participação percentual)
3. casos_recuperacao (Protocolo único, 16 status ENUM, JSON respostas)
4. documentos_anexos (Armazenamento privado vinculado ao protocolo)
5. diagnosticos_propostas (5 complexidades e composição de custos)
6. aceites_eletronicos (IP, timestamp, versão contratual, hash SHA-256)
7. transacoes_pagamento (Pix QR/Copia e Cola, webhook payload)
8. ordens_servico (ID universal para futuro app de prestadores)''',
    ),
  ];

  void _copiar(String txt) {
    Clipboard.setData(ClipboardData(text: txt));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Especificação copiada para a área de transferência.'),
        backgroundColor: OmniTheme.darkSurface,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ativo = _modulosArquitetura[_indiceAtivo];

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1020),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FormulariosService.sectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.code_rounded,
                          size: 20,
                          color: OmniTheme.neonPrimary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Arquitetura & Integração do Ecossistema OMNI',
                            style: OmniTheme.heading(
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Endpoint configurado: ${OmniBackendUniversal.urlRestBase}',
                      style: OmniTheme.mono(
                        fontSize: 11,
                        color: OmniTheme.neonPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Seletor horizontal de módulos
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: List.generate(_modulosArquitetura.length, (idx) {
                    final mod = _modulosArquitetura[idx];
                    final sel = idx == _indiceAtivo;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InkWell(
                        onTap: () => setState(() => _indiceAtivo = idx),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: sel
                                ? OmniTheme.neonPrimary.withOpacity(0.12)
                                : OmniTheme.cardBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: sel
                                  ? OmniTheme.neonPrimary
                                  : OmniTheme.slateBorder,
                            ),
                          ),
                          child: Text(
                            mod.caminho,
                            style: OmniTheme.mono(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: sel
                                  ? OmniTheme.neonPrimary
                                  : OmniTheme.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 14),

              // Painel do Módulo Selecionado
              FormulariosService.sectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ativo.caminho,
                                style: OmniTheme.mono(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                ativo.finalidade,
                                style: OmniTheme.body(
                                  fontSize: 11.5,
                                  color: OmniTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton.icon(
                          onPressed: () => _copiar(ativo.resumoCodigo),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: OmniTheme.neonPrimary,
                            side: BorderSide(
                              color:
                                  OmniTheme.neonPrimary.withOpacity(0.35),
                            ),
                          ),
                          icon: const Icon(Icons.copy_rounded, size: 14),
                          label: const Text('Copiar'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: ativo.dependencias
                          .map(
                            (d) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: OmniTheme.deepestBg,
                                borderRadius: BorderRadius.circular(5),
                                border:
                                    Border.all(color: OmniTheme.slateBorder),
                              ),
                              child: Text(
                                d,
                                style: OmniTheme.mono(
                                  fontSize: 10.5,
                                  color: OmniTheme.textSecondary,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: OmniTheme.deepestBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: OmniTheme.slateBorder),
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        child: Text(
                          ativo.resumoCodigo,
                          style: OmniTheme.mono(
                            fontSize: 11.5,
                            color: OmniTheme.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModuloDoc {
  final String caminho;
  final String linguagem;
  final String finalidade;
  final List<String> dependencias;
  final String resumoCodigo;

  const _ModuloDoc({
    required this.caminho,
    required this.linguagem,
    required this.finalidade,
    required this.dependencias,
    required this.resumoCodigo,
  });
}
