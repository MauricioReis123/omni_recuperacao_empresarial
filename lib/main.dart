import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';
import 'config/omni_router_config.dart';
import 'screens/etapa1_problema_screen.dart';
import 'screens/etapa2_analise_screen.dart';
import 'screens/etapa3_proposta_screen.dart';
import 'screens/etapa4_checkout_screen.dart';
import 'screens/gestao_crise_hub_screen.dart';
import 'screens/login_screen.dart';
import 'screens/painel_admin_screen.dart';
import 'screens/repositorio_fontes_screen.dart';
import 'theme/omni_theme.dart';
import 'tools/backends_service.dart';
import 'tools/contratos_aceites_service.dart';
import 'tools/mercadopago_service.dart';
import 'tools/recuperacao_empresarial_api_service.dart';
import 'tools/voz_andamento_service.dart';
import 'services/entitlements_and_billing_service.dart';
import 'services/updates_service.dart';
import 'widgets/assistente_ajuda_sheet.dart';
import 'widgets/stepper_header_omni.dart';
import 'widgets/top_bar_omni.dart';

final FlutterLocalNotificationsPlugin _localNotifications =
    FlutterLocalNotificationsPlugin();

@pragma('vm:entry-point')
Future<void> _omniFirebaseBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {}
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await OmniBackendUniversal.configurarAmbiente(
    urlProducao: OmniRouterConfig.defaultDomain,
    timeoutSegundos: 25,
  );
  await VozAndamentoService.instance.init();

  // Inicialização resiliente do Firebase Core + FCM (Android/iOS; Web/Desktop protegidos por try/catch)
  try {
    await Firebase.initializeApp();
    if (!kIsWeb) {
      FirebaseMessaging.onBackgroundMessage(_omniFirebaseBackgroundHandler);
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      await _localNotifications.initialize(
        const InitializationSettings(android: androidInit),
      );
      const channel = AndroidNotificationChannel(
        'omni_recuperacao_high_channel',
        'OMNI Intermediação Alertas',
        description:
            'Notificações críticas do Sistema de Intermediação para Reestruturação e Regularização (PJ e PF).',
        importance: Importance.max,
      );
      final androidPlugin =
          _localNotifications.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.createNotificationChannel(channel);
    }
  } catch (e) {
    debugPrint('[OMNI] Firebase/FCM aguardando configuração nativa: $e');
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => RecuperacaoEmpresarialApiService(),
        ),
        ChangeNotifierProvider(create: (_) => MercadoPagoService()),
        ChangeNotifierProvider(create: (_) => ContratosAceitesService()),
      ],
      child: const OmniRecuperacaoApp(),
    ),
  );
}

class OmniRecuperacaoApp extends StatelessWidget {
  const OmniRecuperacaoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sistema de Intermediação (PJ e PF) · OMNI',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: OmniTheme.buildTheme(),
      home: const SplashScreenOmni(),
    );
  }
}

class SplashScreenOmni extends StatefulWidget {
  const SplashScreenOmni({super.key});

  @override
  State<SplashScreenOmni> createState() => _SplashScreenOmniState();
}

class _SplashScreenOmniState extends State<SplashScreenOmni>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _scaleAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _controller.forward();

    Future.delayed(const Duration(milliseconds: 1700), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const _OmniAuthGate()),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OmniTheme.darkBg,
      body: SafeArea(
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: ScaleTransition(
              scale: _scaleAnim,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: OmniTheme.neonPrimary.withOpacity(0.08),
                        border: Border.all(
                          color: OmniTheme.neonPrimary,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: OmniTheme.neonPrimary.withOpacity(0.28),
                            blurRadius: 32,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.shield_outlined,
                        size: 56,
                        color: OmniTheme.neonPrimary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'OMNI INTERMEDIAÇÃO',
                      textAlign: TextAlign.center,
                      style: OmniTheme.heading(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: OmniTheme.neonPrimary,
                        letterSpacing: 1.6,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'REESTRUTURAÇÃO E REGULARIZAÇÃO (PJ E PF)',
                      textAlign: TextAlign.center,
                      style: OmniTheme.mono(
                        fontSize: 10.5,
                        color: OmniTheme.textMuted,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OmniAuthGate extends StatefulWidget {
  const _OmniAuthGate();

  @override
  State<_OmniAuthGate> createState() => _OmniAuthGateState();
}

class _OmniAuthGateState extends State<_OmniAuthGate> {
  bool _fcmListenersBound = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_fcmListenersBound) {
      _fcmListenersBound = true;
      unawaited(_configurarPushFcm());
      unawaited(OmniRecEntitlementsAndBillingService.instance.syncFromServer());
      unawaited(OmniRecUpdatesService.instance.checkForUpdates());
    }
  }

  Future<void> _configurarPushFcm() async {
    try {
      final api = context.read<RecuperacaoEmpresarialApiService>();
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      final token = await messaging.getToken();
      if (token != null && token.isNotEmpty) {
        await api.registrarTokenFcm(
          token,
          platform: kIsWeb ? 'web' : defaultTargetPlatform.name.toLowerCase(),
        );
      }
      messaging.onTokenRefresh.listen((newTok) {
        api.registrarTokenFcm(
          newTok,
          platform: kIsWeb ? 'web' : defaultTargetPlatform.name.toLowerCase(),
        );
      });
      if (!kIsWeb) {
        await messaging.subscribeToTopic('todos_empresarios');
        await messaging.subscribeToTopic('recuperacao_andamentos');
        for (final caso in api.casos) {
          final protoClean =
              caso.protocolo.replaceAll(RegExp(r'[^A-Za-z0-9_\-]'), '_');
          if (protoClean.isNotEmpty) {
            unawaited(messaging.subscribeToTopic('empresa_$protoClean'));
          }
        }
      }

      FirebaseMessaging.onMessage.listen((msg) async {
        final notif = msg.notification;
        final data = Map<String, dynamic>.from(msg.data);
        final title = notif?.title ??
            (data['titulo'] ?? 'OMNI Intermediação · Andamento em Tempo Real')
                .toString();
        final body = notif?.body ?? (data['mensagem'] ?? '').toString();
        if (title.isEmpty && body.isEmpty && data.isEmpty) return;

        if (data['tipo'] == 'andamento_solucao' ||
            (data['protocolo'] ?? '').toString().isNotEmpty) {
          await api.registrarAlertaPushTempoReal({
            ...data,
            if ((data['mensagem'] ?? '').toString().isEmpty) 'mensagem': body,
          });
        }

        if (!kIsWeb) {
          try {
            await _localNotifications.show(
              DateTime.now().millisecondsSinceEpoch ~/ 1000,
              title,
              body,
              const NotificationDetails(
                android: AndroidNotificationDetails(
                  'omni_recuperacao_high_channel',
                  'OMNI Intermediação Alertas',
                  importance: Importance.max,
                  priority: Priority.high,
                ),
              ),
            );
          } catch (_) {}
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: OmniTheme.darkSurface,
              duration: const Duration(seconds: 6),
              content: Text('$title — $body'),
              action: SnackBarAction(
                label: 'Ver Casos',
                textColor: OmniTheme.neonPrimary,
                onPressed: () => api.mudarAba(AbaPrincipalOmni.gestaoCrise),
              ),
            ),
          );
        }
      });

      FirebaseMessaging.onMessageOpenedApp.listen((msg) async {
        final data = Map<String, dynamic>.from(msg.data);
        if ((data['protocolo'] ?? '').toString().isNotEmpty) {
          await api.registrarAlertaPushTempoReal(data);
        }
        api.mudarAba(AbaPrincipalOmni.gestaoCrise);
      });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final api = context.watch<RecuperacaoEmpresarialApiService>();

    if (!api.sessaoInicializada) {
      return const Scaffold(
        backgroundColor: OmniTheme.darkBg,
        body: Center(
          child: CircularProgressIndicator(color: OmniTheme.neonPrimary),
        ),
      );
    }

    if (!api.autenticado) {
      return const LoginScreenOmni();
    }

    return const MainShellOmni();
  }
}

class MainShellOmni extends StatelessWidget {
  const MainShellOmni({super.key});

  @override
  Widget build(BuildContext context) {
    final api = context.watch<RecuperacaoEmpresarialApiService>();

    return Scaffold(
      backgroundColor: OmniTheme.darkBg,
      floatingActionButton: api.helpAssistantEnabled
          ? const PonteAssistenteTriggerButton()
          : null,
      body: Column(
        children: [
          // Topo Fixo com Logo, Navegação Horizontal Fluida, Novo Atendimento e Menu Conta
          TopBarOmni(
            abaAtiva: api.abaPrincipal,
            aoMudarAba: api.mudarAba,
            aoIniciarNovoCaso: api.iniciarNovoCaso,
            totalCasos: api.casos.length,
          ),

          // Banner em Tempo Real de Andamento / Aceite de Solução
          if (api.ultimoAlertaAndamento != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: OmniTheme.neonPrimary.withOpacity(0.14),
                border: Border(
                  bottom: BorderSide(
                    color: OmniTheme.neonPrimary.withOpacity(0.45),
                  ),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.notifications_active_rounded,
                    size: 18,
                    color: OmniTheme.neonPrimary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${api.ultimoAlertaAndamento!.protocolo} · ${api.ultimoAlertaAndamento!.indicadorStatus} (${api.ultimoAlertaAndamento!.especialistaCodigo})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: OmniTheme.mono(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: OmniTheme.neonPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          api.ultimoAlertaAndamento!.mensagem,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: OmniTheme.body(
                            fontSize: 11.5,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Ouvir em Viva Voz',
                    onPressed: () => api.reproduzirAndamentoEmVoz(
                      api.ultimoAlertaAndamento!,
                    ),
                    icon: const Icon(
                      Icons.volume_up_rounded,
                      size: 18,
                      color: OmniTheme.neonPrimary,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      api.mudarAba(AbaPrincipalOmni.gestaoCrise);
                      api.dismissAlertaAndamento();
                    },
                    child: const Text(
                      'Abrir',
                      style: TextStyle(fontSize: 11.5),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Dispensar',
                    onPressed: api.dismissAlertaAndamento,
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: OmniTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),

          // Banner compacto quando em Modo Offline Independente
          if (api.modoOfflineIndependente)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              color: OmniTheme.emeraldBg.withOpacity(0.5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.offline_bolt_outlined,
                    size: 14,
                    color: OmniTheme.emerald,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Modo Offline Independente ativo · Reconecte no menu de conta para sincronizar com o servidor PHP.',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: OmniTheme.body(
                        fontSize: 10.5,
                        color: OmniTheme.emerald,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Conteúdo Principal Responsivo
          Expanded(
            child: _construirCorpo(api),
          ),
        ],
      ),
    );
  }

  Widget _construirCorpo(RecuperacaoEmpresarialApiService api) {
    switch (api.abaPrincipal) {
      case AbaPrincipalOmni.stepper:
        return Column(
          children: [
            StepperHeaderOmni(
              etapaAtual: api.etapaAtual,
              etapaMaximaAlcancada: api.etapaMaximaAlcancada,
              aoSelecionarEtapa: api.selecionarEtapa,
            ),
            Expanded(
              child: _construirEtapaStepper(api.etapaAtual),
            ),
          ],
        );

      case AbaPrincipalOmni.gestaoCrise:
        return const GestaoCriseHubScreen();

      case AbaPrincipalOmni.admin:
        return const PainelAdminScreen();

      case AbaPrincipalOmni.fontes:
        return const RepositorioFontesScreen();
    }
  }

  Widget _construirEtapaStepper(int etapa) {
    switch (etapa) {
      case 0:
        return const Etapa1ProblemaScreen();
      case 1:
        return const Etapa2AnaliseScreen();
      case 2:
        return const Etapa3PropostaScreen();
      case 3:
        return const Etapa4CheckoutScreen();
      default:
        return const Etapa1ProblemaScreen();
    }
  }
}
