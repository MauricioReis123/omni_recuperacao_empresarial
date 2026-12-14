import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/omni_theme.dart';
import '../tools/formularios_service.dart';
import '../tools/i18n.dart';
import '../tools/recuperacao_empresarial_api_service.dart';
import '../widgets/backend_domain_config_card.dart';

/// Tela completa de Login, Registro Corporativo, Google OAuth, Multi-Conta,
/// Configuração de Domínio PHP e Acesso em Modo Offline Independente.
class LoginScreenOmni extends StatefulWidget {
  const LoginScreenOmni({super.key});

  @override
  State<LoginScreenOmni> createState() => _LoginScreenOmniState();
}

class _LoginScreenOmniState extends State<LoginScreenOmni> {
  bool _modoCadastro = false;
  bool _ocultarSenha = true;

  // Campos de Login
  final _identifierCtrl = TextEditingController();
  final _cpfLoginCtrl = TextEditingController();
  final _senhaLoginCtrl = TextEditingController();

  // Campos de Cadastro Padrão
  String _regPaisCodigo = 'BR';
  final _regNomeCtrl = TextEditingController();
  final _regEmailCtrl = TextEditingController();
  final _regCpfCtrl = TextEditingController();
  final _regCnpjCtrl = TextEditingController();
  final _regFoneCtrl = TextEditingController();
  final _regEnderecoCtrl = TextEditingController();
  final _regCepCtrl = TextEditingController();
  final _regCidadeCtrl = TextEditingController();
  final _regUfCtrl = TextEditingController();
  final _regSenhaCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _regPaisCodigo = OmniI18nService.instance.confirmedCountryCode;
  }

  @override
  void dispose() {
    _identifierCtrl.dispose();
    _cpfLoginCtrl.dispose();
    _senhaLoginCtrl.dispose();
    _regNomeCtrl.dispose();
    _regEmailCtrl.dispose();
    _regCpfCtrl.dispose();
    _regCnpjCtrl.dispose();
    _regFoneCtrl.dispose();
    _regEnderecoCtrl.dispose();
    _regCepCtrl.dispose();
    _regCidadeCtrl.dispose();
    _regUfCtrl.dispose();
    _regSenhaCtrl.dispose();
    super.dispose();
  }

  Future<void> _abrirPainelAdminWeb(
    RecuperacaoEmpresarialApiService api,
  ) async {
    final urlStr = api.obterUrlPainelWebAdminComHandoff();
    final uri = Uri.tryParse(urlStr);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _submitLogin(RecuperacaoEmpresarialApiService api) async {
    FocusScope.of(context).unfocus();
    if (_identifierCtrl.text.trim().isEmpty || _senhaLoginCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Informe seu usuário/e-mail e senha para entrar.'),
          backgroundColor: OmniTheme.roseBg,
        ),
      );
      return;
    }
    await api.loginCredenciais(
      identifier: _identifierCtrl.text,
      cpf: _cpfLoginCtrl.text,
      password: _senhaLoginCtrl.text,
    );
  }

  Future<void> _submitCadastro(RecuperacaoEmpresarialApiService api) async {
    FocusScope.of(context).unfocus();
    if (_regNomeCtrl.text.trim().length < 3 ||
        _regEmailCtrl.text.trim().isEmpty ||
        _regSenhaCtrl.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Preencha nome completo, e-mail válido e senha (mínimo 6 caracteres).',
          ),
          backgroundColor: OmniTheme.roseBg,
        ),
      );
      return;
    }
    await api.registrarContaPadrao(
      nomeCompleto: _regNomeCtrl.text,
      email: _regEmailCtrl.text,
      password: _regSenhaCtrl.text,
      cpf: _regCpfCtrl.text,
      cnpj: _regCnpjCtrl.text,
      telefone: _regFoneCtrl.text,
      cidade: _regCidadeCtrl.text,
      estado: _regUfCtrl.text,
      paisCodigo: _regPaisCodigo,
      endereco: _regEnderecoCtrl.text,
      cep: _regCepCtrl.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final api = context.watch<RecuperacaoEmpresarialApiService>();

    return Scaffold(
      backgroundColor: OmniTheme.darkBg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Logo & Título
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: OmniTheme.neonPrimary.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: OmniTheme.neonPrimary.withOpacity(0.5),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: OmniTheme.neonPrimary.withOpacity(0.2),
                              blurRadius: 16,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.shield_outlined,
                          color: OmniTheme.neonPrimary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RichText(
                              text: TextSpan(
                                style: OmniTheme.heading(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                                children: const [
                                  TextSpan(text: 'OMNI '),
                                  TextSpan(
                                    text: 'RECUPERAÇÃO',
                                    style: TextStyle(color: OmniTheme.neonPrimary),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              'Acesso Seguro · Backend PHP & Banco SQL Privativos',
                              style: OmniTheme.body(
                                fontSize: 11.5,
                                color: OmniTheme.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Banner de Servidor Ativo & Acesso ao Configurador HTTP/HTTPS
                  InkWell(
                    onTap: () => showBackendDomainDialog(context),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: OmniTheme.cardBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: OmniTheme.slateBorder),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.dns_outlined,
                            size: 16,
                            color: OmniTheme.neonPrimary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Servidor: ${api.backendScheme.toUpperCase()} · ${api.backendDomain}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: OmniTheme.mono(
                                fontSize: 11,
                                color: OmniTheme.textSecondary,
                              ),
                            ),
                          ),
                          Text(
                            'Alterar',
                            style: OmniTheme.body(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: OmniTheme.neonPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Alerta de Empresa Bloqueada (se aplicável)
                  if (api.contaBloqueada) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: OmniTheme.roseBg.withOpacity(0.55),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: OmniTheme.rose),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.block_rounded,
                            color: OmniTheme.rose,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Acesso Empresarial Restrito',
                                  style: OmniTheme.heading(
                                    fontSize: 13,
                                    color: OmniTheme.rose,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  api.motivoBloqueio.isNotEmpty
                                      ? api.motivoBloqueio
                                      : 'Empresa bloqueada pelo Painel Web Administrativo.',
                                  style: OmniTheme.body(
                                    fontSize: 11.5,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // Seletor Rápido Multi-Conta (contas salvas no dispositivo)
                  if (api.contasSalvas.isNotEmpty) ...[
                    FormulariosService.sectionCard(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CONTAS CONECTADAS NESTE DISPOSITIVO',
                            style: OmniTheme.heading(
                              fontSize: 10.5,
                              color: OmniTheme.neonPrimary,
                              letterSpacing: 0.7,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: api.contasSalvas.map((c) {
                              final label =
                                  '${c['nome'] ?? 'Conta'} (${c['email'] ?? ''})';
                              final isOwn = c['is_owner'] == true;
                              return InkWell(
                                onTap: api.autenticando
                                    ? null
                                    : () => api.trocarContaSalva(c),
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: OmniTheme.inputBg,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isOwn
                                          ? OmniTheme.amber
                                          : OmniTheme.slateBorder,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        c['provider'] == 'google'
                                            ? Icons.g_mobiledata_rounded
                                            : (isOwn
                                                ? Icons.admin_panel_settings_outlined
                                                : Icons.business_outlined),
                                        size: 16,
                                        color: isOwn
                                            ? OmniTheme.amber
                                            : OmniTheme.neonPrimary,
                                      ),
                                      const SizedBox(width: 6),
                                      ConstrainedBox(
                                        constraints:
                                            const BoxConstraints(maxWidth: 230),
                                        child: Text(
                                          label,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: OmniTheme.body(
                                            fontSize: 11.5,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      InkWell(
                                        onTap: () => api.removerContaSalva(
                                          (c['email'] ?? c['usuario_id'] ?? '')
                                              .toString(),
                                        ),
                                        child: const Icon(
                                          Icons.close_rounded,
                                          size: 14,
                                          color: OmniTheme.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // Cartão Principal de Login / Cadastro
                  FormulariosService.sectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _tabSwitchBtn(
                                label: 'Entrar',
                                ativo: !_modoCadastro,
                                onTap: () => setState(() => _modoCadastro = false),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _tabSwitchBtn(
                                label: 'Criar Conta Padrão',
                                ativo: _modoCadastro,
                                onTap: () => setState(() => _modoCadastro = true),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        if (!_modoCadastro) ...[
                          TextField(
                            controller: _identifierCtrl,
                            keyboardType: TextInputType.emailAddress,
                            style: OmniTheme.body(
                              fontSize: 13,
                              color: Colors.white,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Usuário, E-mail ou WP Admin *',
                              hintText: 'Ex: admin ou diretoria@empresa.com.br',
                              prefixIcon: Icon(
                                Icons.person_outline_rounded,
                                size: 18,
                                color: OmniTheme.neonPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _cpfLoginCtrl,
                            keyboardType: TextInputType.number,
                            style: OmniTheme.mono(
                              fontSize: 12.5,
                              color: Colors.white,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'CPF do Responsável (Opcional)',
                              hintText: '000.000.000-00',
                              prefixIcon: Icon(
                                Icons.badge_outlined,
                                size: 18,
                                color: OmniTheme.textMuted,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _senhaLoginCtrl,
                            obscureText: _ocultarSenha,
                            style: OmniTheme.body(
                              fontSize: 13,
                              color: Colors.white,
                            ),
                            onSubmitted: (_) => _submitLogin(api),
                            decoration: InputDecoration(
                              labelText: 'Senha *',
                              prefixIcon: const Icon(
                                Icons.lock_outline_rounded,
                                size: 18,
                                color: OmniTheme.neonPrimary,
                              ),
                              suffixIcon: IconButton(
                                onPressed: () => setState(
                                  () => _ocultarSenha = !_ocultarSenha,
                                ),
                                icon: Icon(
                                  _ocultarSenha
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 18,
                                  color: OmniTheme.textMuted,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Credenciais WP-Admin (manage_options) liberam automaticamente o modo Proprietário e acesso direto ao painelRecuperacaoEmpresarial.php.',
                            style: OmniTheme.body(
                              fontSize: 11,
                              color: OmniTheme.textMuted,
                            ),
                          ),
                          if (api.authError != null &&
                              api.authError!.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(
                              api.authError!,
                              style: OmniTheme.body(
                                fontSize: 12,
                                color: OmniTheme.rose,
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          FormulariosService.botaoNeonPrimario(
                            texto: api.autenticando
                                ? 'VALIDANDO NO SERVIDOR...'
                                : 'ENTRAR COM SEGURANÇA',
                            icone: Icons.login_rounded,
                            expandido: true,
                            carregando: api.autenticando,
                            onPressed: () => _submitLogin(api),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              const Expanded(
                                child: Divider(color: OmniTheme.slateBorder),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                child: Text(
                                  'OU ACESSO GOOGLE',
                                  style: OmniTheme.mono(
                                    fontSize: 10,
                                    color: OmniTheme.textMuted,
                                  ),
                                ),
                              ),
                              const Expanded(
                                child: Divider(color: OmniTheme.slateBorder),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: api.autenticando
                                ? null
                                : () => api.loginComGoogle(
                                      selecionarOutraConta: false,
                                    ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              side: BorderSide(
                                color: OmniTheme.neonPrimary.withOpacity(0.5),
                              ),
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(
                              Icons.account_circle_outlined,
                              color: OmniTheme.neonPrimary,
                            ),
                            label: const Text('Entrar com Google'),
                          ),
                          const SizedBox(height: 8),
                          TextButton.icon(
                            onPressed: api.autenticando
                                ? null
                                : () => api.loginComGoogle(
                                      selecionarOutraConta: true,
                                    ),
                            icon: const Icon(
                              Icons.person_add_alt_1_outlined,
                              size: 16,
                              color: OmniTheme.textSecondary,
                            ),
                            label: Text(
                              'Adicionar / Escolher outra conta Google',
                              style: OmniTheme.body(
                                fontSize: 12,
                                color: OmniTheme.textSecondary,
                              ),
                            ),
                          ),
                        ] else ...[
                          Builder(
                            builder: (_) {
                              final prof =
                                  OmniI18nService.profileFor(_regPaisCodigo);
                              final isBr = prof.code == 'BR';
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  OmniCountryFlagDropdown(
                                    value: _regPaisCodigo,
                                    label: 'País da Empresa / Operação',
                                    onChanged: (val) =>
                                        setState(() => _regPaisCodigo = val),
                                  ),
                                  const SizedBox(height: 10),
                                  TextField(
                                    controller: _regNomeCtrl,
                                    style: OmniTheme.body(
                                      fontSize: 12.5,
                                      color: Colors.white,
                                    ),
                                    decoration: const InputDecoration(
                                      labelText: 'Nome Completo / Responsável *',
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  TextField(
                                    controller: _regEmailCtrl,
                                    keyboardType: TextInputType.emailAddress,
                                    style: OmniTheme.body(
                                      fontSize: 12.5,
                                      color: Colors.white,
                                    ),
                                    decoration: const InputDecoration(
                                      labelText: 'E-mail Corporativo *',
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: _regCpfCtrl,
                                          keyboardType: isBr
                                              ? TextInputType.number
                                              : TextInputType.text,
                                          style: OmniTheme.mono(
                                            fontSize: 12,
                                            color: Colors.white,
                                          ),
                                          decoration: InputDecoration(
                                            labelText: isBr
                                                ? 'CPF (Opcional)'
                                                : 'ID Pessoal (Opcional)',
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: TextField(
                                          controller: _regCnpjCtrl,
                                          keyboardType: isBr
                                              ? TextInputType.number
                                              : TextInputType.text,
                                          style: OmniTheme.mono(
                                            fontSize: 12,
                                            color: Colors.white,
                                          ),
                                          decoration: InputDecoration(
                                            labelText: isBr
                                                ? 'CNPJ (Opcional)'
                                                : '${prof.taxIdLabel} (Opcional)',
                                            hintText: isBr
                                                ? '00.000.000/0001-00'
                                                : prof.taxIdHint,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        flex: 2,
                                        child: TextField(
                                          controller: _regEnderecoCtrl,
                                          style: OmniTheme.body(
                                            fontSize: 12,
                                            color: Colors.white,
                                          ),
                                          decoration: const InputDecoration(
                                            labelText: 'Endereço / Logradouro',
                                            hintText: 'Rua, Avenida, Nº',
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: TextField(
                                          controller: _regCepCtrl,
                                          style: OmniTheme.mono(
                                            fontSize: 12,
                                            color: Colors.white,
                                          ),
                                          decoration: InputDecoration(
                                            labelText: prof.postalLabel,
                                            hintText: prof.postalPlaceholder,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        flex: 2,
                                        child: TextField(
                                          controller: _regCidadeCtrl,
                                          style: OmniTheme.body(
                                            fontSize: 12,
                                            color: Colors.white,
                                          ),
                                          decoration: const InputDecoration(
                                            labelText: 'Cidade',
                                            hintText: 'Ex: Curitiba',
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: TextField(
                                          controller: _regUfCtrl,
                                          maxLength: isBr ? 2 : 16,
                                          style: OmniTheme.mono(
                                            fontSize: 12,
                                            color: Colors.white,
                                          ),
                                          decoration: InputDecoration(
                                            labelText: prof.regionLabel,
                                            hintText: prof.regionLabel,
                                            counterText: '',
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _regSenhaCtrl,
                            obscureText: _ocultarSenha,
                            style: OmniTheme.body(
                              fontSize: 12.5,
                              color: Colors.white,
                            ),
                            decoration: InputDecoration(
                              labelText: 'Senha (mín. 6 caracteres) *',
                              suffixIcon: IconButton(
                                onPressed: () => setState(
                                  () => _ocultarSenha = !_ocultarSenha,
                                ),
                                icon: Icon(
                                  _ocultarSenha
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 18,
                                  color: OmniTheme.textMuted,
                                ),
                              ),
                            ),
                          ),
                          if (api.authError != null &&
                              api.authError!.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(
                              api.authError!,
                              style: OmniTheme.body(
                                fontSize: 12,
                                color: OmniTheme.rose,
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          FormulariosService.botaoNeonPrimario(
                            texto: api.autenticando
                                ? 'CRIANDO CONTA...'
                                : 'CRIAR CONTA CORPORATIVA',
                            icone: Icons.check_circle_outline_rounded,
                            expandido: true,
                            carregando: api.autenticando,
                            onPressed: () => _submitCadastro(api),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Ferramentas de Acesso: Painel Web Admin, Domínio & Modo Offline Independente
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => showBackendDomainDialog(context),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: OmniTheme.slateBorder),
                          foregroundColor: OmniTheme.neonPrimary,
                        ),
                        icon: const Icon(Icons.settings_ethernet_rounded, size: 16),
                        label: const Text(
                          'Configurar Servidor / Domínio',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _abrirPainelAdminWeb(api),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: OmniTheme.amber.withOpacity(0.55),
                          ),
                          foregroundColor: OmniTheme.amber,
                        ),
                        icon: const Icon(
                          Icons.admin_panel_settings_outlined,
                          size: 16,
                        ),
                        label: const Text(
                          'Painel Web Admin (PHP)',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  InkWell(
                    onTap: () => api.entrarModoOffline(),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: OmniTheme.inputBg.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: OmniTheme.slateBorder),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.offline_bolt_outlined,
                            color: OmniTheme.emerald,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Entrar em Modo Offline Independente',
                                  style: OmniTheme.heading(
                                    fontSize: 12.5,
                                    color: OmniTheme.emerald,
                                  ),
                                ),
                                Text(
                                  'Opera localmente no dispositivo sem exigir conexão com o servidor PHP (sincronização automática quando reconectar).',
                                  style: OmniTheme.body(
                                    fontSize: 10.5,
                                    color: OmniTheme.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 14,
                            color: OmniTheme.textMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabSwitchBtn({
    required String label,
    required bool ativo,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: ativo
              ? OmniTheme.neonPrimary.withOpacity(0.15)
              : OmniTheme.inputBg,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: ativo ? OmniTheme.neonPrimary : OmniTheme.slateBorder,
          ),
        ),
        child: Text(
          label,
          style: OmniTheme.heading(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: ativo ? OmniTheme.neonPrimary : OmniTheme.textMuted,
          ),
        ),
      ),
    );
  }
}
