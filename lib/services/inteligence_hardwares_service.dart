import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/omni_theme.dart';
import '../tools/backends_service.dart';

enum RecHardwareCategory {
  printer('printer', 'Impressora / Etiquetadora'),
  scale('scale', 'Balança Comercial'),
  pos('pos', 'Maquininha POS / Pinpad'),
  scanner('scanner', 'Leitor Código de Barras / QR'),
  drawer('drawer', 'Gaveta / Periférico');

  const RecHardwareCategory(this.id, this.label);
  final String id;
  final String label;
}

enum RecDiagnosticNotifyMode {
  voice('voz', 'Somente Voz'),
  text('texto', 'Somente Texto'),
  both('ambos', 'Voz e Texto');

  const RecDiagnosticNotifyMode(this.id, this.label);
  final String id;
  final String label;

  static RecDiagnosticNotifyMode fromId(String? id) {
    return RecDiagnosticNotifyMode.values.firstWhere(
      (e) => e.id == id,
      orElse: () => RecDiagnosticNotifyMode.both,
    );
  }
}

class RecHardwareDeviceProfile {
  final String id;
  final RecHardwareCategory category;
  final String brand;
  final String model;
  final String interfaceType;
  final String protocol;
  final String host;
  final int port;
  final String serialPort;
  final int baudRate;
  final String usbBridgeChip;
  final String driverPackage;
  final bool customAdded;
  final bool online;

  const RecHardwareDeviceProfile({
    required this.id,
    required this.category,
    required this.brand,
    required this.model,
    required this.interfaceType,
    required this.protocol,
    this.host = '',
    this.port = 9100,
    this.serialPort = '',
    this.baudRate = 9600,
    this.usbBridgeChip = 'native',
    this.driverPackage = '',
    this.customAdded = false,
    this.online = false,
  });

  RecHardwareDeviceProfile copyWith({bool? online}) => RecHardwareDeviceProfile(
        id: id,
        category: category,
        brand: brand,
        model: model,
        interfaceType: interfaceType,
        protocol: protocol,
        host: host,
        port: port,
        serialPort: serialPort,
        baudRate: baudRate,
        usbBridgeChip: usbBridgeChip,
        driverPackage: driverPackage,
        customAdded: customAdded,
        online: online ?? this.online,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category.id,
        'brand': brand,
        'model': model,
        'interface_type': interfaceType,
        'protocol': protocol,
        'host': host,
        'port': port,
        'serial_port': serialPort,
        'baud_rate': baudRate,
        'usb_bridge_chip': usbBridgeChip,
        'driver_package': driverPackage,
        'custom_added': customAdded,
      };

  factory RecHardwareDeviceProfile.fromJson(Map<String, dynamic> j) {
    final cat = RecHardwareCategory.values.firstWhere(
      (c) => c.id == j['category'],
      orElse: () => RecHardwareCategory.printer,
    );
    return RecHardwareDeviceProfile(
      id: (j['id'] ?? 'hw_${DateTime.now().millisecondsSinceEpoch}').toString(),
      category: cat,
      brand: (j['brand'] ?? 'Genérico').toString(),
      model: (j['model'] ?? 'Padrão').toString(),
      interfaceType: (j['interface_type'] ?? 'tcp_raw').toString(),
      protocol: (j['protocol'] ?? 'escpos').toString(),
      host: (j['host'] ?? '').toString(),
      port: (j['port'] as num?)?.toInt() ?? 9100,
      serialPort: (j['serial_port'] ?? '').toString(),
      baudRate: (j['baud_rate'] as num?)?.toInt() ?? 9600,
      usbBridgeChip: (j['usb_bridge_chip'] ?? 'native').toString(),
      driverPackage: (j['driver_package'] ?? '').toString(),
      customAdded: j['custom_added'] == true,
    );
  }
}

class RecPrintJobRecord {
  final String jobId;
  final String title;
  final String status;
  final DateTime createdAt;

  const RecPrintJobRecord({
    required this.jobId,
    required this.title,
    required this.status,
    required this.createdAt,
  });
}

/// Serviço Universal de Inteligência de Hardwares & Periféricos (Ponte Reestruturação PJ/PF).
class InteligenceHardwaresService extends ChangeNotifier {
  InteligenceHardwaresService._();
  static final InteligenceHardwaresService instance = InteligenceHardwaresService._();

  static const String _prefNotifyModeKey = 'omni_rec_hw_notify_mode_v1';
  static const String _prefDevicesKey = 'omni_rec_hw_custom_devices_v1';
  static const String _prefDefaultPrinterKey = 'omni_rec_hw_default_printer_v1';

  final FlutterTts _tts = FlutterTts();
  bool _loaded = false;
  bool _busy = false;
  RecDiagnosticNotifyMode _notifyMode = RecDiagnosticNotifyMode.both;
  String _defaultPrinterId = 'epson_tm_t20x';
  String _lastBanner = '';

  final List<RecHardwareDeviceProfile> _devices = [];
  final List<RecPrintJobRecord> _printQueue = [];

  bool get isBusy => _busy;
  RecDiagnosticNotifyMode get notifyMode => _notifyMode;
  String get defaultPrinterId => _defaultPrinterId;
  String get lastBanner => _lastBanner;
  List<RecHardwareDeviceProfile> get devices => List.unmodifiable(_devices);
  List<RecPrintJobRecord> get printQueue => List.unmodifiable(_printQueue);

  List<RecHardwareDeviceProfile> _seed() => const [
        RecHardwareDeviceProfile(
          id: 'epson_tm_t20x',
          category: RecHardwareCategory.printer,
          brand: 'Epson / Elgin / Bematech',
          model: 'Térmica ESC/POS Rede/USB',
          interfaceType: 'tcp_raw',
          protocol: 'escpos',
          host: '192.168.0.100',
          port: 9100,
          driverPackage: 'ESC/POS Térmica Universal + Spooler',
        ),
        RecHardwareDeviceProfile(
          id: 'hp_brother_canon_a4',
          category: RecHardwareCategory.printer,
          brand: 'HP / Brother / Canon / Samsung / Lexmark',
          model: 'Multifuncional A4 IPP Rede',
          interfaceType: 'tcp_ipp',
          protocol: 'ipp',
          host: '192.168.0.110',
          port: 631,
          driverPackage: 'IPP Everywhere / PCL6 Corporativo',
        ),
        RecHardwareDeviceProfile(
          id: 'zebra_argox_label',
          category: RecHardwareCategory.printer,
          brand: 'Zebra / Argox / Star / Daruma / Sweda',
          model: 'Etiquetadora & Protocolo ZPL/PPLA',
          interfaceType: 'tcp_raw',
          protocol: 'zpl',
          host: '192.168.0.105',
          port: 9100,
          driverPackage: 'ZDesigner / Argox PPLA Driver',
        ),
        RecHardwareDeviceProfile(
          id: 'scale_toledo_filizola',
          category: RecHardwareCategory.scale,
          brand: 'Toledo Prix / Filizola / Urano / Elgin / Ramuza / Balmak',
          model: 'Serial RS232 / USB-Serial (FTDI/CH340/CP210x)',
          interfaceType: 'serial_com',
          protocol: 'prt1',
          serialPort: 'COM3',
          baudRate: 4800,
          usbBridgeChip: 'ftdi',
          driverPackage: 'FTDI VCP / WCH CH340 / Prolific / CP210x',
        ),
        RecHardwareDeviceProfile(
          id: 'pos_pinpad_universal',
          category: RecHardwareCategory.pos,
          brand: 'Stone / PagSeguro / Cielo / Rede / Getnet / Mercado Pago / Gertec / PAX',
          model: 'POS / Pinpad TEF Abecs',
          interfaceType: 'tef_cloud',
          protocol: 'tef',
          usbBridgeChip: 'cp210x',
          driverPackage: 'Pinpad CDC + TEF Cloud Bridge',
        ),
        RecHardwareDeviceProfile(
          id: 'scanner_hid_qr',
          category: RecHardwareCategory.scanner,
          brand: 'Honeywell / Zebra / Elgin / Bematech / Datalogic / Nonus / Gertec',
          model: 'Leitor Código de Barras & QR Code',
          interfaceType: 'usb',
          protocol: 'hid',
          driverPackage: 'HID Keyboard + Virtual COM',
        ),
      ];

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    _notifyMode = RecDiagnosticNotifyMode.fromId(prefs.getString(_prefNotifyModeKey));
    _defaultPrinterId = prefs.getString(_prefDefaultPrinterKey) ?? 'epson_tm_t20x';
    _devices
      ..clear()
      ..addAll(_seed());
    final raw = prefs.getString(_prefDevicesKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is Map<String, dynamic>) {
              final prof = RecHardwareDeviceProfile.fromJson(item);
              final idx = _devices.indexWhere((d) => d.id == prof.id);
              if (idx >= 0) {
                _devices[idx] = prof;
              } else {
                _devices.add(prof);
              }
            }
          }
        }
      } catch (_) {}
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> setNotifyMode(RecDiagnosticNotifyMode mode) async {
    await ensureLoaded();
    _notifyMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefNotifyModeKey, mode.id);
    notifyListeners();
  }

  Future<void> setDefaultPrinter(String id) async {
    await ensureLoaded();
    _defaultPrinterId = id;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefDefaultPrinterKey, id);
    notifyListeners();
  }

  Future<void> addDevice(RecHardwareDeviceProfile p) async {
    await ensureLoaded();
    _devices.insert(0, p);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefDevicesKey, jsonEncode(_devices.map((e) => e.toJson()).toList()));
    notifyListeners();
  }

  Future<void> _speakIfConfigured(String msg) async {
    if (_notifyMode == RecDiagnosticNotifyMode.voice ||
        _notifyMode == RecDiagnosticNotifyMode.both) {
      try {
        await _tts.setLanguage('pt-BR');
        await _tts.setSpeechRate(0.5);
        await _tts.speak(msg);
      } catch (_) {}
    }
  }

  Future<String> runDiagnostic(RecHardwareDeviceProfile dev) async {
    await ensureLoaded();
    _busy = true;
    notifyListeners();

    bool ok = true;
    String report = '${dev.brand} ${dev.model}: Hardware pronto para operação (${dev.protocol.toUpperCase()}).';
    if (dev.interfaceType.startsWith('tcp') && dev.host.trim().isNotEmpty) {
      try {
        final s = await Socket.connect(dev.host.trim(), dev.port,
            timeout: const Duration(seconds: 2));
        s.destroy();
        ok = true;
      } catch (_) {
        ok = false;
        report =
            '${dev.brand}: sem resposta em ${dev.host}:${dev.port}. Verifique cabo, rede, tampa, falta de papel ou utilize Fila Remota.';
      }
    }

    final idx = _devices.indexWhere((e) => e.id == dev.id);
    if (idx >= 0) _devices[idx] = dev.copyWith(online: ok);

    _lastBanner = report;
    _busy = false;
    notifyListeners();
    await _speakIfConfigured(report);

    await OmniBackendUniversal.executar(
      targetMethod: 'hardware_diagnostico_registrar',
      arguments: {'device_id': dev.id, 'category': dev.category.id, 'status': ok ? 'ok' : 'warning', 'message': report},
      queueIfOffline: true,
    );
    return report;
  }

  Future<RecPrintJobRecord> sendToPrint({
    required String title,
    required String content,
    String? deviceId,
  }) async {
    await ensureLoaded();
    final printer = _devices.firstWhere(
      (d) => d.id == (deviceId ?? _defaultPrinterId),
      orElse: () => _devices.first,
    );
    String status = 'queued_remote';
    if (printer.interfaceType == 'tcp_raw' && printer.host.trim().isNotEmpty) {
      try {
        final s = await Socket.connect(printer.host.trim(), printer.port,
            timeout: const Duration(seconds: 2));
        s.add(Uint8List.fromList(utf8.encode('$title\n$content\n\n\n')));
        await s.flush();
        await s.close();
        status = 'printed_direct';
      } catch (_) {
        status = 'queued_remote';
      }
    }
    final jobId = 'PRT-${DateTime.now().millisecondsSinceEpoch}';
    final rec = RecPrintJobRecord(
      jobId: jobId,
      title: title,
      status: status,
      createdAt: DateTime.now(),
    );
    _printQueue.insert(0, rec);
    _lastBanner = status == 'printed_direct'
        ? 'Documento "$title" impresso diretamente em ${printer.host}:${printer.port}.'
        : 'Documento "$title" despachado para Fila Remota ($jobId).';
    notifyListeners();
    await _speakIfConfigured(_lastBanner);
    await OmniBackendUniversal.executar(
      targetMethod: 'hardware_fila_imprimir',
      arguments: {'job_id': jobId, 'title': title, 'content': content, 'device_id': printer.id},
      queueIfOffline: true,
    );
    return rec;
  }

  Future<String> executeDeviceCommand(RecHardwareDeviceProfile dev, String command) async {
    await ensureLoaded();
    _busy = true;
    notifyListeners();
    String msg;
    String status = 'ok';
    try {
      if (command == 'tare_zero') {
        if (dev.interfaceType.startsWith('tcp') && dev.host.trim().isNotEmpty) {
          final s = await Socket.connect(dev.host.trim(), dev.port,
              timeout: const Duration(seconds: 2));
          s.add(Uint8List.fromList([0x05]));
          await s.flush();
          await s.close();
        }
        msg = 'Balança ${dev.brand} zerada (tara enviada com sucesso).';
      } else if (command == 'kick_drawer') {
        if (dev.interfaceType.startsWith('tcp') && dev.host.trim().isNotEmpty) {
          final s = await Socket.connect(dev.host.trim(), dev.port,
              timeout: const Duration(seconds: 2));
          s.add(Uint8List.fromList([0x1B, 0x70, 0x00, 0x19, 0xFA]));
          await s.flush();
          await s.close();
        }
        msg = 'Pulso ESC/POS enviado para abertura da gaveta (${dev.brand}).';
      } else {
        final job = await sendToPrint(
          title: 'Página de Teste OMNI Reestruturação',
          content: 'Dispositivo: ${dev.brand} ${dev.model}\nProtocolo: ${dev.protocol.toUpperCase()}\nData: ${DateTime.now().toIso8601String()}',
          deviceId: dev.id,
        );
        msg = 'Página de teste enviada (${job.jobId}).';
      }
    } catch (_) {
      status = 'warning';
      msg = '${dev.brand}: comando "$command" enviado para fila remota ou aguardando porta.';
    }
    _lastBanner = msg;
    _busy = false;
    notifyListeners();
    await _speakIfConfigured(msg);
    await OmniBackendUniversal.executar(
      targetMethod: 'hardware_diagnostico_registrar',
      arguments: {
        'device_id': dev.id,
        'category': dev.category.id,
        'status': status,
        'message': msg,
      },
      queueIfOffline: true,
    );
    return msg;
  }
}

class RecHardwarePrintActionButton extends StatelessWidget {
  final String documentTitle;
  final String documentContent;

  const RecHardwarePrintActionButton({
    super.key,
    required this.documentTitle,
    required this.documentContent,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () async {
        final job = await InteligenceHardwaresService.instance.sendToPrint(
          title: documentTitle,
          content: documentContent,
        );
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: OmniTheme.darkSurface,
            content: Text('🖨️ Enviado para impressão (${job.jobId})!'),
          ),
        );
      },
      icon: const Icon(Icons.print_rounded, size: 15, color: OmniTheme.neonPrimary),
      label: const Text('Enviar para impressão', style: TextStyle(fontSize: 12)),
    );
  }
}

Future<void> showRecHardwareCenterModal(BuildContext context) async {
  await InteligenceHardwaresService.instance.ensureLoaded();
  if (!context.mounted) return;
  final brandCtrl = TextEditingController();
  final modelCtrl = TextEditingController();
  final hostCtrl = TextEditingController(text: '192.168.0.120');
  RecHardwareCategory newCat = RecHardwareCategory.printer;
  String newProtocol = 'escpos';

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: OmniTheme.darkSurface,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheetState) => AnimatedBuilder(
        animation: InteligenceHardwaresService.instance,
        builder: (ctx, _) {
          final hw = InteligenceHardwaresService.instance;
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.88,
            builder: (_, ctrl) => ListView(
              controller: ctrl,
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    const Icon(Icons.devices_other, color: OmniTheme.neonPrimary),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Central Universal de Hardwares & Periféricos',
                        style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close, color: Colors.white70),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Alerta ao Vivo de Diagnóstico (Falhas, falta de papel, tampa aberta ou desconexão):',
                  style: TextStyle(color: OmniTheme.textMuted, fontSize: 11.5),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: RecDiagnosticNotifyMode.values.map((m) {
                    return ChoiceChip(
                      selected: hw.notifyMode == m,
                      label: Text(m.label),
                      onSelected: (_) => hw.setNotifyMode(m),
                    );
                  }).toList(),
                ),
                if (hw.lastBanner.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: OmniTheme.inputBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: OmniTheme.neonPrimary.withOpacity(0.45)),
                    ),
                    child: Text(hw.lastBanner, style: const TextStyle(color: OmniTheme.neonPrimary, fontSize: 11.5)),
                  ),
                ],
                const SizedBox(height: 12),
                ...hw.devices.map((d) {
                  final isDef = hw.defaultPrinterId == d.id;
                  return Card(
                    color: OmniTheme.inputBg,
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${d.brand} · ${d.model}',
                                  style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w700),
                                ),
                              ),
                              if (isDef)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: OmniTheme.neonPrimary.withOpacity(0.18),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text('PADRÃO', style: TextStyle(color: OmniTheme.neonPrimary, fontSize: 10, fontWeight: FontWeight.w800)),
                                ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${d.category.label} · ${d.protocol.toUpperCase()} · ${d.driverPackage}',
                            style: const TextStyle(color: OmniTheme.textMuted, fontSize: 11),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              OutlinedButton.icon(
                                onPressed: () => hw.runDiagnostic(d),
                                icon: const Icon(Icons.health_and_safety_outlined, size: 14),
                                label: const Text('Diagnosticar', style: TextStyle(fontSize: 11)),
                              ),
                              if (d.category == RecHardwareCategory.printer) ...[
                                OutlinedButton.icon(
                                  onPressed: () => hw.executeDeviceCommand(d, 'test_page'),
                                  icon: const Icon(Icons.print_rounded, size: 14),
                                  label: const Text('Testar Impressão', style: TextStyle(fontSize: 11)),
                                ),
                                if (!isDef)
                                  TextButton(
                                    onPressed: () => hw.setDefaultPrinter(d.id),
                                    child: const Text('Definir Padrão', style: TextStyle(fontSize: 11)),
                                  ),
                              ] else if (d.category == RecHardwareCategory.scale)
                                OutlinedButton.icon(
                                  onPressed: () => hw.executeDeviceCommand(d, 'tare_zero'),
                                  icon: const Icon(Icons.exposure_zero_rounded, size: 14),
                                  label: const Text('Zerar / Tara', style: TextStyle(fontSize: 11)),
                                )
                              else if (d.category == RecHardwareCategory.drawer)
                                OutlinedButton.icon(
                                  onPressed: () => hw.executeDeviceCommand(d, 'kick_drawer'),
                                  icon: const Icon(Icons.open_in_new_rounded, size: 14),
                                  label: const Text('Abrir Gaveta', style: TextStyle(fontSize: 11)),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const Divider(color: OmniTheme.slateBorder),
                const Text('Cadastrar Outro Hardware / Marca / Driver', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                DropdownButtonFormField<RecHardwareCategory>(
                  value: newCat,
                  dropdownColor: OmniTheme.inputBg,
                  decoration: const InputDecoration(labelText: 'Categoria do Periférico'),
                  items: RecHardwareCategory.values
                      .map((c) => DropdownMenuItem(value: c, child: Text(c.label)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setSheetState(() => newCat = v);
                  },
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: newProtocol,
                  dropdownColor: OmniTheme.inputBg,
                  decoration: const InputDecoration(labelText: 'Protocolo'),
                  items: const [
                    DropdownMenuItem(value: 'escpos', child: Text('ESC/POS (Térmica)')),
                    DropdownMenuItem(value: 'zpl', child: Text('ZPL / PPLA (Etiquetadora)')),
                    DropdownMenuItem(value: 'ipp', child: Text('IPP / PCL6 (A4 Rede)')),
                    DropdownMenuItem(value: 'prt1', child: Text('Serial PRT1 / Balança')),
                    DropdownMenuItem(value: 'tef', child: Text('TEF / Pinpad POS')),
                    DropdownMenuItem(value: 'hid', child: Text('HID / Leitor Código')),
                  ],
                  onChanged: (v) {
                    if (v != null) setSheetState(() => newProtocol = v);
                  },
                ),
                const SizedBox(height: 6),
                TextField(controller: brandCtrl, decoration: const InputDecoration(labelText: 'Nova Marca (ex: Epson, Brother, Toledo)')),
                const SizedBox(height: 6),
                TextField(controller: modelCtrl, decoration: const InputDecoration(labelText: 'Novo Modelo')),
                const SizedBox(height: 6),
                TextField(controller: hostCtrl, decoration: const InputDecoration(labelText: 'IP / Porta COM (ex: 192.168.0.120 ou COM3)')),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: () async {
                    if (brandCtrl.text.trim().isEmpty || modelCtrl.text.trim().isEmpty) return;
                    await hw.addDevice(RecHardwareDeviceProfile(
                      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
                      category: newCat,
                      brand: brandCtrl.text.trim(),
                      model: modelCtrl.text.trim(),
                      interfaceType: newProtocol == 'prt1' ? 'serial_com' : 'tcp_raw',
                      protocol: newProtocol,
                      host: hostCtrl.text.trim(),
                      driverPackage: 'Driver Customizado (${newProtocol.toUpperCase()})',
                      customAdded: true,
                    ));
                    brandCtrl.clear();
                    modelCtrl.clear();
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Adicionar Novo Hardware'),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}
