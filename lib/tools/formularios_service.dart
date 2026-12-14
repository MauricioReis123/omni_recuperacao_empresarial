import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/omni_theme.dart';
import 'i18n.dart';

class FormulariosService {
  static final NumberFormat _brlFormatter = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: 'R\$',
    decimalDigits: 2,
  );

  static String formatarMoeda(double valor) {
    if (OmniI18nService.instance.isForeignActive) {
      return OmniI18nService.instance.formatMoneyFromBrl(valor);
    }
    return _brlFormatter.format(valor);
  }

  static String formatarDataHora(String iso) {
    if (OmniI18nService.instance.isForeignActive) {
      return OmniI18nService.instance.formatDateTime(iso);
    }
    try {
      final dt = DateTime.parse(iso).toLocal();
      return DateFormat('dd/MM/yyyy HH:mm').format(dt);
    } catch (_) {
      return iso;
    }
  }

  static String formatarData(String iso) {
    if (OmniI18nService.instance.isForeignActive) {
      return OmniI18nService.instance.formatDate(iso);
    }
    try {
      final dt = DateTime.parse(iso).toLocal();
      return DateFormat('dd/MM/yyyy').format(dt);
    } catch (_) {
      return iso;
    }
  }

  /// Campo de texto estilizado idêntico ao input Dark Neon do TSX
  static Widget campoTexto({
    required String label,
    String? placeholder,
    required String value,
    required ValueChanged<String> onChanged,
    TextInputType keyboardType = TextInputType.text,
    bool mono = false,
    bool highlightAmber = false,
    int? maxLength,
    bool readOnly = false,
    int revision = 0,
  }) {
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
        TextFormField(
          initialValue: value,
          key: ValueKey('$label-$readOnly-$revision-${readOnly ? value : ''}'),
          onChanged: onChanged,
          readOnly: readOnly,
          keyboardType: keyboardType,
          maxLength: maxLength,
          style: mono
              ? OmniTheme.mono(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: highlightAmber
                      ? const Color(0xFFFDE68A)
                      : Colors.white,
                )
              : OmniTheme.body(
                  fontSize: 12,
                  color: highlightAmber
                      ? const Color(0xFFFDE68A)
                      : Colors.white,
                ),
          decoration: InputDecoration(
            hintText: placeholder,
            counterText: '',
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: highlightAmber
                    ? OmniTheme.amberBorder.withOpacity(0.8)
                    : OmniTheme.inputBorder,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Dropdown estilizado Dark Neon sem estouro de texto
  static Widget campoDropdown<T>({
    required String label,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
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
        DropdownButtonFormField<T>(
          value: value,
          items: items,
          onChanged: onChanged,
          isExpanded: true,
          dropdownColor: OmniTheme.inputBg,
          iconEnabledColor: OmniTheme.textMuted,
          style: OmniTheme.body(fontSize: 12, color: Colors.white),
          decoration: const InputDecoration(),
        ),
      ],
    );
  }

  /// Card de seção executiva sem aninhamentos exagerados
  static Widget sectionCard({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(18),
    bool neonBorder = false,
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: OmniTheme.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: neonBorder
              ? OmniTheme.neonPrimary.withOpacity(0.35)
              : OmniTheme.slateBorder,
        ),
      ),
      child: child,
    );
  }

  /// Botão primário Neon (#00ffcc) com feedback de toque e zero overflow
  static Widget botaoNeonPrimario({
    required String texto,
    required VoidCallback? onPressed,
    IconData? icone,
    bool expandido = false,
    bool carregando = false,
  }) {
    final child = ElevatedButton(
      onPressed: carregando ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: OmniTheme.neonPrimary,
        foregroundColor: OmniTheme.darkBg,
        disabledBackgroundColor: OmniTheme.neonPrimary.withOpacity(0.35),
        disabledForegroundColor: OmniTheme.darkBg.withOpacity(0.7),
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Row(
        mainAxisSize: expandido ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (carregando) ...[
            const SizedBox(
              width: 15,
              height: 15,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: OmniTheme.darkBg,
              ),
            ),
            const SizedBox(width: 8),
          ] else if (icone != null) ...[
            Icon(icone, size: 16),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              texto,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: OmniTheme.heading(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: OmniTheme.darkBg,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ],
      ),
    );

    return expandido ? SizedBox(width: double.infinity, child: child) : child;
  }

  /// Modal bottom sheet seguro com altura controlada por MediaQuery
  static Future<void> abrirModalControlado({
    required BuildContext context,
    required String titulo,
    required Widget conteudo,
  }) {
    final maxH = MediaQuery.of(context).size.height * 0.88;
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: OmniTheme.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        side: BorderSide(color: OmniTheme.slateBorder),
      ),
      builder: (ctx) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxH),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          titulo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: OmniTheme.heading(
                            fontSize: 15,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: OmniTheme.textMuted,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: OmniTheme.slateBorder),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: conteudo,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
