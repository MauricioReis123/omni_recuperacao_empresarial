import 'package:flutter/material.dart';
import '../theme/omni_theme.dart';

class StepperHeaderOmni extends StatelessWidget {
  final int etapaAtual;
  final int etapaMaximaAlcancada;
  final ValueChanged<int> aoSelecionarEtapa;

  const StepperHeaderOmni({
    super.key,
    required this.etapaAtual,
    required this.etapaMaximaAlcancada,
    required this.aoSelecionarEtapa,
  });

  static const _etapas = [
    _EtapaInfo(
      id: 0,
      rotulo: 'PROBLEMA',
      sub: 'Cadastro & Demanda',
      icone: Icons.error_outline_rounded,
    ),
    _EtapaInfo(
      id: 1,
      rotulo: 'ANÁLISE',
      sub: 'Diagnóstico & IA',
      icone: Icons.memory_rounded,
    ),
    _EtapaInfo(
      id: 2,
      rotulo: 'PROPOSTA',
      sub: 'Protocolo & Aceite',
      icone: Icons.description_outlined,
    ),
    _EtapaInfo(
      id: 3,
      rotulo: 'CHECKOUT',
      sub: 'Pix & Pagamento',
      icone: Icons.credit_card_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: const BoxDecoration(
        color: OmniTheme.stepperBg,
        border: Border(
          bottom: BorderSide(color: OmniTheme.slateBorder, width: 1),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 880),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final showSubtitles = constraints.maxWidth >= 560;
              final progressRatio = etapaAtual / (_etapas.length - 1);

              return Stack(
                alignment: Alignment.topCenter,
                children: [
                  // Linha de progresso conectando os círculos
                  Positioned(
                    top: 21,
                    left: constraints.maxWidth * 0.125,
                    right: constraints.maxWidth * 0.125,
                    child: Stack(
                      children: [
                        Container(
                          height: 2,
                          color: OmniTheme.slateBorder,
                        ),
                        AnimatedFractionallySizedBox(
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOutCubic,
                          widthFactor: progressRatio.clamp(0.0, 1.0),
                          child: Container(
                            height: 2,
                            color: OmniTheme.neonPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Botões dos 4 estágios distribuídos com Expanded (zero overflow)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _etapas.map((etapa) {
                      final isAtivo = etapaAtual == etapa.id;
                      final isConcluido = etapaAtual > etapa.id;
                      final isPermitido = etapa.id <= etapaMaximaAlcancada;

                      return Expanded(
                        child: Opacity(
                          opacity: isPermitido ? 1.0 : 0.4,
                          child: InkWell(
                            onTap: isPermitido
                                ? () => aoSelecionarEtapa(etapa.id)
                                : null,
                            borderRadius: BorderRadius.circular(10),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 250),
                                  width: isAtivo ? 44 : 42,
                                  height: isAtivo ? 44 : 42,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isAtivo
                                        ? OmniTheme.neonPrimary
                                        : (isConcluido
                                            ? OmniTheme.neonSecondary
                                            : OmniTheme.subtleSurface),
                                    border: Border.all(
                                      color: isAtivo
                                          ? OmniTheme.neonPrimary
                                              .withOpacity(0.35)
                                          : (isConcluido
                                              ? OmniTheme.neonSecondary
                                              : OmniTheme.inputBorder),
                                      width: isAtivo ? 3 : 1,
                                    ),
                                    boxShadow: isAtivo
                                        ? [
                                            BoxShadow(
                                              color: OmniTheme.neonPrimary
                                                  .withOpacity(0.4),
                                              blurRadius: 16,
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: Icon(
                                    isConcluido
                                        ? Icons.check_rounded
                                        : etapa.icone,
                                    size: 20,
                                    color: (isAtivo || isConcluido)
                                        ? OmniTheme.darkBg
                                        : OmniTheme.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  etapa.rotulo,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: OmniTheme.heading(
                                    fontSize: showSubtitles ? 11 : 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.6,
                                    color: isAtivo
                                        ? OmniTheme.neonPrimary
                                        : (isConcluido
                                            ? OmniTheme.textPrimary
                                            : OmniTheme.textDim),
                                  ),
                                ),
                                if (showSubtitles) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    etapa.sub,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: OmniTheme.body(
                                      fontSize: 10,
                                      color: OmniTheme.textMuted,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _EtapaInfo {
  final int id;
  final String rotulo;
  final String sub;
  final IconData icone;

  const _EtapaInfo({
    required this.id,
    required this.rotulo,
    required this.sub,
    required this.icone,
  });
}
