import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'wifi_provisioning.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'appliance_models.dart';
import 'switch_management_widgets.dart';

void main() {
  runApp(const MyApp());
}

/// Central design tokens so the whole dashboard keeps one visual language.
class _AppPalette {
  const _AppPalette._();

  static const Color primary = Color(0xFF0B46C4);
  static const Color primaryDark = Color(0xFF062E86);
  static const Color primaryLight = Color(0xFF3B82F6);
  static const Color ink = Color(0xFF0F2A5C);
  static const Color inkSoft = Color(0xFF5B7396);
  static const Color background = Color(0xFFF2F7FF);
  static const Color cardBorder = Color(0xFFE3ECFB);
  static const Color green = Color(0xFF16A34A);
  static const Color red = Color(0xFFEF4444);
  static const Color orange = Color(0xFFF59E0B);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'M HOME',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _AppPalette.primary,
          primary: _AppPalette.primary,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: _AppPalette.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: _AppPalette.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: _AppPalette.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _AppPalette.cardBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _AppPalette.cardBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: _AppPalette.primary,
              width: 1.6,
            ),
          ),
        ),
        dialogTheme: DialogThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: _AppPalette.ink,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      home: const HomeDashboard(title: 'M HOME'),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ConnectionConfigurationScreen extends StatefulWidget {
  const ConnectionConfigurationScreen({super.key});

  @override
  State<ConnectionConfigurationScreen> createState() =>
      _ConnectionConfigurationScreenState();
}

class _ConnectionConfigurationScreenState
    extends State<ConnectionConfigurationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _brokerAddressController = TextEditingController();
  final _brokerPortController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _deviceIdController = TextEditingController();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSavedConfiguration();
  }

  @override
  void dispose() {
    _brokerAddressController.dispose();
    _brokerPortController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _deviceIdController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedConfiguration() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _brokerAddressController.text =
          prefs.getString('brokerAddress') ??
          '49ee974350f64e3183aa01fa80af86ec.s1.eu.hivemq.cloud';
      _brokerPortController.text = prefs.getString('brokerPort') ?? '8883';
      _usernameController.text =
          prefs.getString('mqttUsername') ?? 'mqttm2mproject';
      _passwordController.text =
          prefs.getString('mqttPassword') ?? 'Mqttm2mproject123!@#';
      _deviceIdController.text = prefs.getString('deviceId') ?? 'demoid1';
    });
  }

  Future<void> _saveConfiguration() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('brokerAddress', _brokerAddressController.text);
      await prefs.setString('brokerPort', _brokerPortController.text);
      await prefs.setString('mqttUsername', _usernameController.text);
      await prefs.setString('mqttPassword', _passwordController.text);
      await prefs.setString('deviceId', _deviceIdController.text);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Configuration saved successfully!')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving configuration: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Connection Configuration')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'MQTT Broker Settings',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _brokerAddressController,
                          decoration: const InputDecoration(
                            labelText: 'Broker Address',
                            border: OutlineInputBorder(),
                            hintText: 'e.g., your-broker.s1.eu.hivemq.cloud',
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter broker address';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _brokerPortController,
                          decoration: const InputDecoration(
                            labelText: 'Broker Port',
                            border: OutlineInputBorder(),
                            hintText: '8883',
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter broker port';
                            }
                            if (int.tryParse(value) == null) {
                              return 'Please enter a valid port number';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Authentication',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _usernameController,
                          decoration: const InputDecoration(
                            labelText: 'Username',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter username';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _passwordController,
                          decoration: const InputDecoration(
                            labelText: 'Password',
                            border: OutlineInputBorder(),
                          ),
                          obscureText: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter password';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Device Settings',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _deviceIdController,
                          decoration: const InputDecoration(
                            labelText: 'Device ID',
                            border: OutlineInputBorder(),
                            hintText: 'e.g., demoid1',
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter device ID';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _isLoading ? null : _saveConfiguration,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : const Text(
                          'Save Configuration',
                          style: TextStyle(fontSize: 16),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HomeDashboard extends StatefulWidget {
  const HomeDashboard({super.key, required this.title});

  final String title;

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

// Connection states for easy identification
enum MqttCurrentConnectionState {
  IDLE,
  CONNECTING,
  CONNECTED,
  DISCONNECTED,
  ERROR_WHEN_CONNECTING,
}

class _HomeDashboardState extends State<HomeDashboard> {
  // MQTT Client
  MqttServerClient? client;
  MqttCurrentConnectionState connectionState = MqttCurrentConnectionState.IDLE;

  // Connection state
  bool isConnected = false;
  bool isDeviceConnected = false; // Remote device connection state
  double voltage = 0.0;
  String warningMessage = ""; // Warning message from device
  bool hasWarning = false; // Whether there's an active warning
  bool isConfigured = false; // Whether connection is configured

  // Appliance switches and states
  static const String _kSwitchesPrefKey = 'user_appliances_v1';
  List<ApplianceSwitch> switches = [];
  final Map<String, bool> switchStates = {};
  String selectedRoom = 'All';
  final Set<String> pendingSwitchIds = {};

  // Configurable MQTT settings
  String brokerAddress = '';
  int brokerPort = 8883;
  String mqttUsername = '';
  String mqttPassword = '';
  String deviceId = '';

  final String clientId =
      'flutter_home_control_${DateTime.now().millisecondsSinceEpoch}';

  // Topics - will be set dynamically based on deviceId
  String voltageTopic = '';
  String deviceConnectionTopic = '';
  String warningTopic = '';

  // Listener for subscription updates
  StreamSubscription? subscription;

  @override
  void initState() {
    super.initState();
    _loadConfiguration();
  }

  @override
  void dispose() {
    subscription?.cancel();
    _disconnect();
    super.dispose();
  }

  Future<void> _loadConfiguration() async {
    final prefs = await SharedPreferences.getInstance();
    await _loadSwitches(prefs);
    setState(() {
      brokerAddress = prefs.getString('brokerAddress') ?? '';
      brokerPort =
          int.tryParse(prefs.getString('brokerPort') ?? '8883') ?? 8883;
      mqttUsername = prefs.getString('mqttUsername') ?? '';
      mqttPassword = prefs.getString('mqttPassword') ?? '';
      deviceId = prefs.getString('deviceId') ?? '';

      // Check if configuration is complete
      isConfigured =
          brokerAddress.isNotEmpty &&
          mqttUsername.isNotEmpty &&
          mqttPassword.isNotEmpty &&
          deviceId.isNotEmpty;

      // Set up topics based on deviceId
      if (deviceId.isNotEmpty) {
        voltageTopic = '$deviceId/home/voltage';
        deviceConnectionTopic = '$deviceId/home/dev_connection';
        warningTopic = '$deviceId/home/warning';
      }
    });

    if (isConfigured) {
      _prepareMqttClient();
    }
  }

  Future<void> _loadSwitches([SharedPreferences? existingPrefs]) async {
    final prefs = existingPrefs ?? await SharedPreferences.getInstance();
    final raw = prefs.getString(_kSwitchesPrefKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final list = jsonDecode(raw) as List;
        final loaded = list
            .map((e) => ApplianceSwitch.fromJson(e as Map<String, dynamic>))
            .toList();
        if (loaded.isNotEmpty) {
          setState(() {
            switches = loaded;
          });
          return;
        }
      } catch (_) {
        // Fallback to presets on decode error
      }
    }
    // Default to the 15 standard appliance presets
    final defaults = getDefaultSwitches();
    setState(() {
      switches = defaults;
    });
    await _saveSwitches();
  }

  Future<void> _saveSwitches() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(switches.map((s) => s.toJson()).toList());
    await prefs.setString(_kSwitchesPrefKey, raw);
  }

  Future<void> _refreshConfiguration() async {
    await _loadConfiguration();
  }

  // Using async tasks, so the connection won't hinder the code flow
  void _prepareMqttClient() async {
    _setupMqttClient();
    await _connectClient();

    if (connectionState == MqttCurrentConnectionState.CONNECTED) {
      // Subscribe to topics
      _setupSubscriptions();
    }
  }

  void _setupMqttClient() {
    client = MqttServerClient.withPort(brokerAddress, clientId, brokerPort);

    // Configure for secure TCP-SSL connection
    client!.secure = true;
    client!.securityContext = SecurityContext.defaultContext;
    client!.keepAlivePeriod = 20;
    client!.onDisconnected = _onDisconnected;
    client!.onConnected = _onConnected;
    client!.onSubscribed = _onSubscribed;

    // Add logging
    client!.logging(on: true);
    client!.autoReconnect = true;

    // Configure connection message
    final connMess = MqttConnectMessage()
        .withClientIdentifier(clientId)
        .startClean() // non persistent session
        .withWillTopic('willtopic') // in case of unexpected disconnect
        .withWillMessage('disconnected unexpectedly')
        .withWillQos(MqttQos.atLeastOnce);

    client!.connectionMessage = connMess;

    print('MQTT client setup completed');
  }

  // Waiting for the connection, if an error occurs, print it and disconnect
  Future<void> _connectClient() async {
    try {
      print('Client connecting....');
      setState(() {
        connectionState = MqttCurrentConnectionState.CONNECTING;
      });

      // Connect with username and password
      print('Connecting with username: $mqttUsername');
      await client!.connect(mqttUsername, mqttPassword);

      print('Connection attempt completed - checking status');
    } on NoConnectionException catch (e) {
      print('Client exception - no connection: $e');
      setState(() {
        connectionState = MqttCurrentConnectionState.ERROR_WHEN_CONNECTING;
      });
      _disconnect();
      return;
    } on SocketException catch (e) {
      print('Socket exception: $e');
      setState(() {
        connectionState = MqttCurrentConnectionState.ERROR_WHEN_CONNECTING;
      });
      _disconnect();
      return;
    } on Exception catch (e) {
      print('Client general exception: $e');
      setState(() {
        connectionState = MqttCurrentConnectionState.ERROR_WHEN_CONNECTING;
      });
      _disconnect();
      return;
    }

    // When connected, print a confirmation, else print an error
    if (client!.connectionStatus!.state == MqttConnectionState.connected) {
      setState(() {
        connectionState = MqttCurrentConnectionState.CONNECTED;
        isConnected = true;
      });
      print('Client connected');
    } else {
      print(
        'ERROR client connection failed - disconnecting, status is ${client!.connectionStatus}',
      );
      setState(() {
        connectionState = MqttCurrentConnectionState.ERROR_WHEN_CONNECTING;
        isConnected = false;
      });
      client!.disconnect();
    }
  }

  void _setupSubscriptions() {
    print('Setting up subscriptions');

    // Subscribe to topics
    client!.subscribe(voltageTopic, MqttQos.atLeastOnce);
    client!.subscribe(deviceConnectionTopic, MqttQos.atLeastOnce);
    if (warningTopic.isNotEmpty)
      client!.subscribe(warningTopic, MqttQos.atLeastOnce);

    // Subscribe to dynamic switch topics
    for (final s in switches) {
      final topic = s.fullTopic(deviceId);
      if (topic.isNotEmpty) {
        client!.subscribe(topic, MqttQos.atLeastOnce);
      }
    }

    // Create a single listener for all updates
    subscription = client!.updates!.listen((
      List<MqttReceivedMessage<MqttMessage>> c,
    ) {
      if (c.isEmpty) return;

      final MqttPublishMessage message = c[0].payload as MqttPublishMessage;
      final payload = MqttPublishPayload.bytesToStringAsString(
        message.payload.message,
      );

      print('Received message on topic ${c[0].topic}: $payload');

      if (c[0].topic == voltageTopic) {
        setState(() {
          voltage = double.tryParse(payload) ?? 0.0;
        });
      } else if (c[0].topic == deviceConnectionTopic) {
        setState(() {
          isDeviceConnected = payload.toLowerCase() == 'connected';
        });
      } else if (c[0].topic == warningTopic) {
        setState(() {
          // If payload is empty or "none", clear the warning
          if (payload.isEmpty || payload.toLowerCase() == 'none') {
            hasWarning = false;
            warningMessage = "";
          } else {
            hasWarning = true;
            warningMessage = payload;
          }
        });
      } else {
        // Match message against configured switches
        final bool isOn = payload.toUpperCase() == 'ON';
        for (final s in switches) {
          if (s.fullTopic(deviceId) == c[0].topic) {
            setState(() {
              switchStates[s.id] = isOn;
              pendingSwitchIds.remove(s.id);
            });
          }
        }
      }
    });
  }

  void _publishApplianceCommand(String topic, bool turnOn) {
    if (client?.connectionStatus?.state == MqttConnectionState.connected) {
      final builder = MqttClientPayloadBuilder();
      builder.addString(turnOn ? 'ON' : 'OFF');

      print('Publishing message "${turnOn ? 'ON' : 'OFF'}" to topic $topic');
      try {
        client!.publishMessage(
          topic,
          MqttQos.atLeastOnce,
          builder.payload!,
          retain: true,
        );
      } catch (e) {
        print('Failed to publish message: $e');
      }
    } else {
      print('Cannot publish - client not connected');
    }
  }

  /// Builds the appliance list for the dashboard grid with room filtering & favorites pinning.
  List<_Appliance> _buildAppliances() {
    var list = switches;
    if (selectedRoom == 'Favorites') {
      list = list.where((s) => s.isFavorite).toList();
    } else if (selectedRoom != 'All') {
      list = list.where((s) => s.room == selectedRoom).toList();
    }

    // Pin favorites to top when on All or Room view
    if (selectedRoom != 'Favorites') {
      final favs = list.where((s) => s.isFavorite).toList();
      final nonFavs = list.where((s) => !s.isFavorite).toList();
      list = [...favs, ...nonFavs];
    }

    return list.map((s) {
      final isOn = switchStates[s.id] ?? false;
      return _Appliance(
        id: s.id,
        label: s.name,
        subtitle: s.subtitle,
        room: s.room,
        icon: s.icon,
        isOn: isOn,
        isFavorite: s.isFavorite,
        isPending: pendingSwitchIds.contains(s.id),
        onChanged: (value) => _toggleSwitch(s, value),
        onEdit: () => _showEditSwitchDialog(s),
        onToggleFavorite: () => _toggleFavorite(s),
      );
    }).toList();
  }

  void _toggleFavorite(ApplianceSwitch item) {
    setState(() {
      final idx = switches.indexWhere((s) => s.id == item.id);
      if (idx != -1) {
        switches[idx] = item.copyWith(isFavorite: !item.isFavorite);
      }
    });
    _saveSwitches();
    HapticFeedback.selectionClick();
  }

  /// Updates the card immediately (optimistic UI) and publishes the command with offline check.
  void _toggleSwitch(ApplianceSwitch item, bool value) {
    if (client?.connectionStatus?.state != MqttConnectionState.connected) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Not connected to the broker. Check your settings.'),
          ),
        );
      return;
    }

    if (!isDeviceConnected) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Warning: Remote home device is offline. Command queued.',
            ),
            duration: Duration(seconds: 2),
          ),
        );
    }

    setState(() {
      switchStates[item.id] = value;
      pendingSwitchIds.add(item.id);
    });

    _publishApplianceCommand(item.fullTopic(deviceId), value);
    HapticFeedback.selectionClick();

    // Auto-clear pending state after brief feedback window if broker doesn't echo
    Future.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) {
        setState(() => pendingSwitchIds.remove(item.id));
      }
    });
  }

  // Quick Actions: All Off, Night Mode, Away Mode, All On
  void _runSceneAllOff() {
    if (client?.connectionStatus?.state != MqttConnectionState.connected) {
      _showNotConnectedSnackBar();
      return;
    }
    setState(() {
      for (final s in switches) {
        switchStates[s.id] = false;
        pendingSwitchIds.add(s.id);
      }
    });
    for (final s in switches) {
      _publishApplianceCommand(s.fullTopic(deviceId), false);
    }
    _clearPendingAfterDelay();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('All Off applied')));
  }

  void _runSceneAllOn() {
    if (client?.connectionStatus?.state != MqttConnectionState.connected) {
      _showNotConnectedSnackBar();
      return;
    }
    setState(() {
      for (final s in switches) {
        switchStates[s.id] = true;
        pendingSwitchIds.add(s.id);
      }
    });
    for (final s in switches) {
      _publishApplianceCommand(s.fullTopic(deviceId), true);
    }
    _clearPendingAfterDelay();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('All On applied')));
  }

  void _runSceneNightMode() {
    if (client?.connectionStatus?.state != MqttConnectionState.connected) {
      _showNotConnectedSnackBar();
      return;
    }
    setState(() {
      for (final s in switches) {
        final isNightLamp =
            s.iconKey == 'night_lamp' || s.name.toLowerCase().contains('night');
        switchStates[s.id] = isNightLamp;
        pendingSwitchIds.add(s.id);
      }
    });
    for (final s in switches) {
      final isNightLamp =
          s.iconKey == 'night_lamp' || s.name.toLowerCase().contains('night');
      _publishApplianceCommand(s.fullTopic(deviceId), isNightLamp);
    }
    _clearPendingAfterDelay();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Night Mode activated — Night Lamp ON')),
    );
  }

  void _runSceneAwayMode() {
    if (client?.connectionStatus?.state != MqttConnectionState.connected) {
      _showNotConnectedSnackBar();
      return;
    }
    setState(() {
      for (final s in switches) {
        final isEssential = s.iconKey == 'security' || s.iconKey == 'router';
        switchStates[s.id] = isEssential;
        pendingSwitchIds.add(s.id);
      }
    });
    for (final s in switches) {
      final isEssential = s.iconKey == 'security' || s.iconKey == 'router';
      _publishApplianceCommand(s.fullTopic(deviceId), isEssential);
    }
    _clearPendingAfterDelay();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Away Mode activated — non-essentials turned OFF'),
      ),
    );
  }

  Future<void> _showQuickActionsSheet() {
    return QuickActionsSheet.show(
      context,
      onAllOff: _runSceneAllOff,
      onNightMode: _runSceneNightMode,
      onAwayMode: _runSceneAwayMode,
      onAllOn: _runSceneAllOn,
    );
  }

  void _showNotConnectedSnackBar() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Not connected to the broker. Check your settings.'),
        ),
      );
  }

  void _clearPendingAfterDelay() {
    Future.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) {
        setState(() => pendingSwitchIds.clear());
      }
    });
  }

  void _showAddSwitchDialog() {
    AddEditSwitchSheet.show(
      context: context,
      deviceId: deviceId,
      onSave: (newSwitch) {
        setState(() {
          switches.add(newSwitch);
          switchStates[newSwitch.id] = false;
        });
        _saveSwitches();
        if (client?.connectionStatus?.state == MqttConnectionState.connected &&
            deviceId.isNotEmpty) {
          client!.subscribe(newSwitch.fullTopic(deviceId), MqttQos.atLeastOnce);
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Added switch "${newSwitch.name}"')),
        );
      },
    );
  }

  void _showEditSwitchDialog(ApplianceSwitch item) {
    final oldTopic = item.fullTopic(deviceId);
    AddEditSwitchSheet.show(
      context: context,
      initialSwitch: item,
      deviceId: deviceId,
      onSave: (updatedSwitch) {
        setState(() {
          final index = switches.indexWhere((s) => s.id == updatedSwitch.id);
          if (index != -1) {
            switches[index] = updatedSwitch;
          }
        });
        _saveSwitches();
        if (client?.connectionStatus?.state == MqttConnectionState.connected &&
            deviceId.isNotEmpty) {
          final newTopic = updatedSwitch.fullTopic(deviceId);
          if (oldTopic != newTopic) {
            client!.unsubscribe(oldTopic);
            client!.subscribe(newTopic, MqttQos.atLeastOnce);
          }
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Updated "${updatedSwitch.name}"')),
        );
      },
      onDelete: () {
        setState(() {
          switches.removeWhere((s) => s.id == item.id);
          switchStates.remove(item.id);
        });
        _saveSwitches();
        if (client?.connectionStatus?.state == MqttConnectionState.connected &&
            deviceId.isNotEmpty) {
          client!.unsubscribe(oldTopic);
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Deleted "${item.name}"')));
      },
    );
  }

  void _showManageSwitchesSheet() {
    ManageSwitchesSheet.show(
      context: context,
      switches: switches,
      deviceId: deviceId,
      onReorder: (newList) {
        setState(() => switches = newList);
        _saveSwitches();
      },
      onEdit: (item) {
        Navigator.of(context).pop();
        _showEditSwitchDialog(item);
      },
      onDelete: (item) {
        Navigator.of(context).pop();
        final topic = item.fullTopic(deviceId);
        setState(() {
          switches.removeWhere((s) => s.id == item.id);
          switchStates.remove(item.id);
        });
        _saveSwitches();
        if (client?.connectionStatus?.state == MqttConnectionState.connected &&
            deviceId.isNotEmpty) {
          client!.unsubscribe(topic);
        }
      },
      onToggleFavorite: (item) {
        _toggleFavorite(item);
      },
      onAdd: () {
        Navigator.of(context).pop();
        _showAddSwitchDialog();
      },
      onResetDefaults: () {
        Navigator.of(context).pop();
        setState(() {
          switches = getDefaultSwitches();
          switchStates.clear();
        });
        _saveSwitches();
        if (client?.connectionStatus?.state == MqttConnectionState.connected &&
            deviceId.isNotEmpty) {
          for (final s in switches) {
            client!.subscribe(s.fullTopic(deviceId), MqttQos.atLeastOnce);
          }
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reset to 15 standard appliance switches'),
          ),
        );
      },
    );
  }

  void _onConnected() {
    setState(() {
      connectionState = MqttCurrentConnectionState.CONNECTED;
      isConnected = true;
    });
    print('OnConnected client callback - Client connection was successful');
  }

  void _onDisconnected() {
    setState(() {
      connectionState = MqttCurrentConnectionState.DISCONNECTED;
      isConnected = false;
    });
    print('OnDisconnected client callback - Client disconnection');

    // Reconnect if disconnected unexpectedly
    if (connectionState != MqttCurrentConnectionState.ERROR_WHEN_CONNECTING) {
      _prepareMqttClient();
    }
  }

  void _onSubscribed(String topic) {
    print('Subscription confirmed for topic $topic');
  }

  void _disconnect() {
    if (client != null) {
      client!.disconnect();
      client = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: _AppPalette.background,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: Stack(
          children: [
            const Positioned.fill(child: _DashboardBackdrop()),
            Column(
              children: [
                _DashboardHeader(
                  onMenu: () => _showMenu(context),
                  onSettings: _navigateToConfiguration,
                ),
                Expanded(
                  child: SafeArea(
                    top: false,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 30),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 720),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              if (!isConfigured)
                                _SetupCard(
                                  onAddDevice: _navigateToConfiguration,
                                )
                              else ...[
                                _StatusRow(
                                  isConnected: isConnected,
                                  isDeviceConnected: isDeviceConnected,
                                  voltage: voltage,
                                  onTapVoltage: () => VoltageHealthDialog.show(
                                    context,
                                    voltage: voltage,
                                    isConnected: isConnected,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                _HeroBanner(
                                  isDeviceConnected: isDeviceConnected,
                                ),
                                const SizedBox(height: 16),
                                if (hasWarning) ...[
                                  _WarningBanner(message: warningMessage),
                                  const SizedBox(height: 16),
                                ],
                                _AppliancesSection(
                                  appliances: _buildAppliances(),
                                  selectedRoom: selectedRoom,
                                  onRoomChanged: (room) =>
                                      setState(() => selectedRoom = room),
                                  onAddSwitch: _showAddSwitchDialog,
                                  onManageSwitches: _showManageSwitchesSheet,
                                  onQuickActions: _showQuickActionsSheet,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.85,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(left: 6, bottom: 12),
                    child: Text(
                      'Menu',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _AppPalette.ink,
                      ),
                    ),
                  ),
                  _MenuTile(
                    icon: Icons.settings_rounded,
                    title: 'Connection Configuration',
                    subtitle: 'MQTT broker and device ID',
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      _navigateToConfiguration();
                    },
                  ),
                  _MenuTile(
                    icon: Icons.tune_rounded,
                    title: 'Manage Switches',
                    subtitle: 'Add, edit, reorder or reset switches',
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      _showManageSwitchesSheet();
                    },
                  ),
                  _MenuTile(
                    icon: Icons.wifi_rounded,
                    title: 'WiFi Provisioning',
                    subtitle: 'Set up the device network',
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      _navigateToWifiProvisioning();
                    },
                  ),
                  _MenuTile(
                    icon: Icons.refresh_rounded,
                    title: 'Refresh Connection',
                    subtitle: 'Reconnect and reload settings',
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      _refreshConfiguration();
                    },
                  ),
                  _MenuTile(
                    icon: Icons.bug_report_rounded,
                    title: 'MQTT Debug Info',
                    subtitle: 'Inspect the live connection state',
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      _showDebugInfo(context);
                    },
                  ),
                  _MenuTile(
                    icon: Icons.info_rounded,
                    title: 'About M HOME',
                    subtitle: 'Version and app information',
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      _showAboutDialog(context);
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _navigateToConfiguration() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const ConnectionConfigurationScreen(),
      ),
    );
    // Refresh configuration after returning from config screen
    await _refreshConfiguration();
  }

  void _navigateToWifiProvisioning() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const WifiProvisioningScreen()),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('About M HOME'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.info, size: 64, color: Colors.blue),
              const SizedBox(height: 16),
              const Text('M HOME M²N IoT'),
              SizedBox(height: 8),
              Text('Version: 1.0.0'),
              SizedBox(height: 8),
              Text(
                'A Flutter application for home appliance control via MQTT protocol.',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  // Show debug information
  void _showDebugInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('MQTT Debug Info'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Connection State: ${connectionState.toString()}'),
              Text(
                'Client Connected: ${client?.connectionStatus?.state == MqttConnectionState.connected}',
              ),
              Text('Remote Device Connected: $isDeviceConnected'),
              Text('Has Warning: $hasWarning'),
              if (hasWarning) Text('Warning Message: $warningMessage'),
              Text('Broker Address: $brokerAddress'),
              Text('Client ID: $clientId'),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _disconnect();
                  _prepareMqttClient();
                },
                child: const Text('Reconnect'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Dashboard UI
// ---------------------------------------------------------------------------

/// Blue header with the M HOME brand, menu and settings actions.
class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.onMenu, required this.onSettings});

  final VoidCallback onMenu;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _AppPalette.primaryDark,
              _AppPalette.primary,
              _AppPalette.primaryLight,
            ],
            stops: [0, 0.55, 1],
          ),
          boxShadow: [
            BoxShadow(
              color: Color(0x330B46C4),
              blurRadius: 24,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              top: -80,
              right: -60,
              child: Container(
                width: 230,
                height: 230,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.07),
                ),
              ),
            ),
            Positioned(
              top: 6,
              right: -30,
              child: Transform.rotate(
                angle: -0.28,
                child: Container(
                  width: 170,
                  height: 90,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(60),
                  ),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
                child: Row(
                  children: [
                    _HeaderIconButton(
                      icon: Icons.menu_rounded,
                      tooltip: 'Menu',
                      onPressed: onMenu,
                    ),
                    const Expanded(child: _HeaderBrand()),
                    _HeaderIconButton(
                      icon: Icons.settings_rounded,
                      tooltip: 'Connection settings',
                      onPressed: onSettings,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderBrand extends StatelessWidget {
  const _HeaderBrand();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 50,
          height: 46,
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(Icons.home_rounded, color: Colors.white, size: 46),
              Positioned(
                bottom: 9,
                child: Icon(
                  Icons.wifi_rounded,
                  color: _AppPalette.primary,
                  size: 16,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'M HOME',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.6,
                height: 1.1,
              ),
            ),
            Text(
              'M2N IoT',
              style: TextStyle(
                color: Color(0xE6FFFFFF),
                fontSize: 11,
                fontStyle: FontStyle.italic,
                letterSpacing: 0.6,
                height: 1.25,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 42, height: 42),
        icon: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}

/// Soft background with decorative waves at the bottom.
class _DashboardBackdrop extends StatelessWidget {
  const _DashboardBackdrop();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFF8FBFF), Color(0xFFEAF3FF)],
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            width: double.infinity,
            height: 170,
            child: CustomPaint(painter: _BottomWavesPainter()),
          ),
        ),
      ],
    );
  }
}

class _BottomWavesPainter extends CustomPainter {
  const _BottomWavesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final firstWave = Paint()
      ..color = const Color(0xFFD6E8FF).withValues(alpha: 0.85);
    final firstPath = Path()
      ..moveTo(0, size.height * 0.55)
      ..cubicTo(
        size.width * 0.25,
        size.height * 0.20,
        size.width * 0.55,
        size.height * 0.88,
        size.width,
        size.height * 0.42,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(firstPath, firstWave);

    final secondWave = Paint()
      ..color = const Color(0xFFBFDCFF).withValues(alpha: 0.55);
    final secondPath = Path()
      ..moveTo(0, size.height * 0.76)
      ..cubicTo(
        size.width * 0.35,
        size.height * 0.45,
        size.width * 0.65,
        size.height * 1.05,
        size.width,
        size.height * 0.64,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(secondPath, secondWave);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Phone / device / voltage summary cards.
class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.isConnected,
    required this.isDeviceConnected,
    required this.voltage,
    this.onTapVoltage,
  });

  final bool isConnected;
  final bool isDeviceConnected;
  final double voltage;
  final VoidCallback? onTapVoltage;

  Color _voltageColor(double v) {
    if (v == 0) return _AppPalette.inkSoft;
    if (v >= 215 && v <= 245) return _AppPalette.green;
    if ((v >= 200 && v < 215) || (v > 245 && v <= 255))
      return _AppPalette.orange;
    return _AppPalette.red;
  }

  @override
  Widget build(BuildContext context) {
    final vColor = _voltageColor(voltage);

    return Row(
      children: [
        Expanded(
          child: _StatusCard(
            icon: Icons.phone_android_rounded,
            label: 'Phone',
            value: isConnected ? 'Connected' : 'Offline',
            color: isConnected ? _AppPalette.green : _AppPalette.red,
            active: isConnected,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatusCard(
            icon: Icons.cloud_done_rounded,
            label: 'Device',
            value: isDeviceConnected ? 'Connected' : 'Offline',
            color: isDeviceConnected ? _AppPalette.green : _AppPalette.red,
            active: isDeviceConnected,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatusCard(
            icon: Icons.bolt_rounded,
            label: 'Voltage',
            value: voltage > 0 ? '${voltage.toStringAsFixed(1)} V' : '-- V',
            color: vColor,
            active: true,
            onTap: onTapVoltage,
          ),
        ),
      ],
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.active,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      height: 80,
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1B4F9C).withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [color, Color.lerp(color, Colors.white, 0.25)!],
                    ),
                    borderRadius: BorderRadius.circular(9),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.30),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          label,
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: _AppPalette.ink,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          value,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (onTap != null)
                  const Icon(
                    Icons.speed_rounded,
                    size: 14,
                    color: Color(0xFFB0C0D4),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 7),
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: 3.5,
            width: double.infinity,
            decoration: BoxDecoration(
              color: color.withValues(alpha: active ? 1 : 0.30),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );

    return Semantics(
      container: true,
      label: '$label: $value',
      button: onTap != null,
      child: onTap != null
          ? Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(16),
                child: content,
              ),
            )
          : content,
    );
  }
}

/// Hero banner with the smart-home message and house illustration.
class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.isDeviceConnected});

  static const String _heroAsset = 'assets/images/smart_home_hero.jpg';

  final bool isDeviceConnected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 188,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: const Color(0xFF0B2B5B),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1B4F9C).withValues(alpha: 0.22),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Full-bleed hero photo; falls back to a vector house if missing.
          Image.asset(
            _heroAsset,
            fit: BoxFit.cover,
            alignment: Alignment.centerRight,
            errorBuilder: (context, error, stackTrace) {
              return const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF0B2B5B), Color(0xFF2C6FC4)],
                  ),
                ),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: EdgeInsets.only(right: 24),
                    child: Icon(
                      Icons.house_rounded,
                      size: 104,
                      color: Colors.white24,
                    ),
                  ),
                ),
              );
            },
          ),
          // Blue scrim keeps the copy readable over the photo.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xF20A2A57),
                  Color(0xC40A2A57),
                  Color(0x000A2A57),
                ],
                stops: [0.0, 0.55, 0.95],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 14, 16),
            child: Row(
              children: [
                Expanded(
                  flex: 7,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Smart Home',
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: -0.6,
                            height: 1.05,
                          ),
                        ),
                      ),
                      const SizedBox(height: 7),
                      const FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Control  •  Monitor  •  Live Better',
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFD6E6FF),
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _OnlinePill(isOnline: isDeviceConnected),
                    ],
                  ),
                ),
                const Spacer(flex: 3),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OnlinePill extends StatelessWidget {
  const _OnlinePill({required this.isOnline});

  final bool isOnline;

  @override
  Widget build(BuildContext context) {
    final color = isOnline ? const Color(0xFF4ADE80) : const Color(0xFFFCA5A5);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            isOnline ? 'System online' : 'System offline',
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _WarningBanner extends StatelessWidget {
  const _WarningBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFF4E5), Color(0xFFFFE9CC)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF6C177)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: _AppPalette.orange,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.warning_amber_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Device warning',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF8A4B00),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF7C4A12),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Blue section header merged with the white appliance panel.
class _AppliancesSection extends StatelessWidget {
  const _AppliancesSection({
    required this.appliances,
    required this.onAddSwitch,
    required this.onManageSwitches,
    required this.onQuickActions,
    required this.selectedRoom,
    required this.onRoomChanged,
  });

  final List<_Appliance> appliances;
  final VoidCallback onAddSwitch;
  final VoidCallback onManageSwitches;
  final VoidCallback onQuickActions;
  final String selectedRoom;
  final ValueChanged<String> onRoomChanged;

  static const _rooms = [
    'All',
    'Favorites',
    'Living Room',
    'Bedroom',
    'Kitchen',
    'Bathroom',
    'Outdoor',
    'General',
  ];

  static const _roomIcons = <String, IconData>{
    'All': Icons.apps_rounded,
    'Favorites': Icons.star_rounded,
    'Living Room': Icons.weekend_rounded,
    'Bedroom': Icons.bed_rounded,
    'Kitchen': Icons.kitchen_rounded,
    'Bathroom': Icons.bathtub_rounded,
    'Outdoor': Icons.yard_rounded,
    'General': Icons.category_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white),
        boxShadow: [
          BoxShadow(
            color: _AppPalette.primary.withValues(alpha: 0.10),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Header banner ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [_AppPalette.primaryDark, _AppPalette.primaryLight],
              ),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final compact = width < 360;
                final tiny = width < 280;
                // Only drop the "Add Switch" label on very narrow / heavily
                // scaled layouts, where the header would otherwise not fit.
                final scaledLabel = MediaQuery.textScalerOf(
                  context,
                ).scale(10.5).clamp(10.5, 21.0);
                final iconOnlyAddButton = width < 150 + scaledLabel * 5.2;
                return Row(
                  children: [
                    const Icon(
                      Icons.home_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        tiny ? 'APPLIANCES' : 'HOME APPLIANCES',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: tiny ? 11.5 : 12.0,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: onQuickActions,
                      icon: Icon(
                        Icons.bolt_rounded,
                        color: Colors.white,
                        size: compact ? 19 : 20,
                      ),
                      tooltip: 'Quick actions',
                      constraints: BoxConstraints(
                        minWidth: compact ? 34 : 38,
                        minHeight: 48,
                      ),
                      padding: EdgeInsets.zero,
                    ),
                    IconButton(
                      onPressed: onManageSwitches,
                      icon: Icon(
                        Icons.tune_rounded,
                        color: Colors.white,
                        size: compact ? 18 : 20,
                      ),
                      tooltip: 'Manage switches',
                      constraints: BoxConstraints(
                        minWidth: compact ? 34 : 38,
                        minHeight: 48,
                      ),
                      padding: EdgeInsets.zero,
                    ),
                    SizedBox(width: compact ? 2 : 4),
                    if (iconOnlyAddButton)
                      Tooltip(
                        message: 'Add Switch',
                        child: SizedBox(
                          width: 42,
                          height: 42,
                          child: ElevatedButton(
                            onPressed: onAddSwitch,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: _AppPalette.primary,
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Icon(Icons.add_rounded, size: 20),
                          ),
                        ),
                      )
                    else
                      ElevatedButton.icon(
                        onPressed: onAddSwitch,
                        icon: Icon(Icons.add_rounded, size: compact ? 14 : 13),
                        label: const Text(
                          'Add Switch',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: _AppPalette.primary,
                          padding: EdgeInsets.symmetric(
                            horizontal: compact ? 6 : 5,
                            vertical: compact ? 4 : 6,
                          ),
                          minimumSize: Size(0, compact ? 42 : 48),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          // ── Room filter chips ──
          Container(
            width: double.infinity,
            color: const Color(0xFFF6F9FF),
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: _rooms.map((room) {
                  final isSelected = selectedRoom == room;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: FilterChip(
                      avatar: Icon(
                        _roomIcons[room] ?? Icons.category_rounded,
                        size: 16,
                        color: isSelected ? Colors.white : _AppPalette.primary,
                      ),
                      label: Text(room),
                      selected: isSelected,
                      onSelected: (_) => onRoomChanged(room),
                      selectedColor: _AppPalette.primary,
                      backgroundColor: Colors.white,
                      checkmarkColor: Colors.white,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? Colors.white : _AppPalette.ink,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(
                          color: isSelected
                              ? _AppPalette.primary
                              : _AppPalette.cardBorder,
                        ),
                      ),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          // ── Grid ──
          Container(
            width: double.infinity,
            color: Colors.white,
            padding: const EdgeInsets.all(14),
            child: appliances.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        selectedRoom == 'Favorites'
                            ? 'No favorites yet — tap ★ on a card'
                            : 'No switches in $selectedRoom',
                        style: const TextStyle(
                          fontSize: 13,
                          color: _AppPalette.inkSoft,
                        ),
                      ),
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final crossAxisCount = constraints.maxWidth >= 860
                          ? 4
                          : constraints.maxWidth >= 560
                          ? 3
                          : 2;
                      // Keep the card tall enough for its icon, two text lines
                      // and the switch row at the device's font size.
                      final textScaler = MediaQuery.textScalerOf(context);
                      final labelSize = textScaler.scale(13);
                      final subtitleSize = textScaler.scale(10);
                      final actionSize = textScaler.scale(10.5);
                      final actionExtra = (actionSize * 1.3 + 8 - 30).clamp(
                        0.0,
                        80.0,
                      );
                      final cardExtent =
                          (112.0 +
                                  labelSize * 1.3 +
                                  subtitleSize * 1.3 +
                                  actionExtra)
                              .clamp(144.0, 520.0)
                              .toDouble();
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: appliances.length + 1,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          mainAxisExtent: cardExtent,
                        ),
                        itemBuilder: (context, index) {
                          if (index < appliances.length) {
                            return _ApplianceCard(appliance: appliances[index]);
                          }
                          return _AddApplianceCard(onTap: onAddSwitch);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _ApplianceCard extends StatelessWidget {
  const _ApplianceCard({required this.appliance});

  final _Appliance appliance;

  @override
  Widget build(BuildContext context) {
    final isOn = appliance.isOn;
    final isPending = appliance.isPending;
    final favoriteButton = appliance.onToggleFavorite == null
        ? null
        : SizedBox(
            width: 28,
            height: 28,
            child: IconButton(
              onPressed: appliance.onToggleFavorite,
              icon: Icon(
                appliance.isFavorite
                    ? Icons.star_rounded
                    : Icons.star_outline_rounded,
                size: 16,
              ),
              color: appliance.isFavorite
                  ? const Color(0xFFFFA726)
                  : _AppPalette.inkSoft,
              padding: EdgeInsets.zero,
              tooltip: appliance.isFavorite
                  ? 'Remove from favorites'
                  : 'Add to favorites',
            ),
          );

    return Semantics(
      button: true,
      toggled: isOn,
      label: '${appliance.label}, ${isOn ? 'on' : 'off'}',
      onTap: () => appliance.onChanged(!isOn),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: isOn
                  ? _AppPalette.primary.withValues(alpha: 0.14)
                  : const Color(0xFF1B4F9C).withValues(alpha: 0.06),
              blurRadius: isOn ? 14 : 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isOn
                    ? [const Color(0xFFF6FBFF), const Color(0xFFE8F3FF)]
                    : [Colors.white, const Color(0xFFF4F8FF)],
              ),
              border: Border.all(
                color: isOn
                    ? _AppPalette.primary.withValues(alpha: 0.30)
                    : _AppPalette.cardBorder,
                width: 1.2,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: InkWell(
              onTap: () => appliance.onChanged(!isOn),
              onLongPress: appliance.onEdit,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxWidth < 130;
                  final tileSize = compact ? 34.0 : 38.0;
                  final switchWidth = compact ? 34.0 : 40.0;
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Identity row: icon, name, favorite ──
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              width: tileSize,
                              height: tileSize,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: isOn
                                      ? [
                                          _AppPalette.primary,
                                          _AppPalette.primaryLight,
                                        ]
                                      : [
                                          const Color(0xFFEAF2FF),
                                          const Color(0xFFDCEBFF),
                                        ],
                                ),
                                boxShadow: isOn
                                    ? [
                                        BoxShadow(
                                          color: _AppPalette.primary.withValues(
                                            alpha: 0.30,
                                          ),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Icon(
                                appliance.icon,
                                size: compact ? 18 : 21,
                                color: isOn
                                    ? Colors.white
                                    : _AppPalette.primary,
                              ),
                            ),
                            const Spacer(),
                            ?favoriteButton,
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          appliance.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: _AppPalette.ink,
                          ),
                        ),
                        if (appliance.subtitle.isNotEmpty ||
                            appliance.room != 'General') ...[
                          const SizedBox(height: 2),
                          Text(
                            appliance.room != 'General'
                                ? '${appliance.room} · ${appliance.subtitle}'
                                : appliance.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10,
                              color: _AppPalette.inkSoft,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        // ── Action row: edit on the left, power on the right ──
                        Row(
                          children: [
                            if (appliance.onEdit != null)
                              compact
                                  ? SizedBox(
                                      width: 30,
                                      height: 30,
                                      child: IconButton(
                                        onPressed: appliance.onEdit,
                                        icon: const Icon(
                                          Icons.edit_outlined,
                                          size: 15,
                                        ),
                                        color: _AppPalette.inkSoft,
                                        padding: EdgeInsets.zero,
                                        tooltip: 'Edit switch',
                                      ),
                                    )
                                  : TextButton.icon(
                                      onPressed: appliance.onEdit,
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        size: 14,
                                      ),
                                      label: const Text(
                                        'Edit',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      style: TextButton.styleFrom(
                                        foregroundColor: _AppPalette.inkSoft,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 4,
                                        ),
                                        minimumSize: const Size(0, 30),
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                    ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (isPending) ...[
                                        const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                  _AppPalette.primary,
                                                ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        const Text(
                                          '...',
                                          maxLines: 1,
                                          style: TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w700,
                                            color: _AppPalette.inkSoft,
                                          ),
                                        ),
                                      ] else ...[
                                        SizedBox(
                                          width: switchWidth,
                                          height: 30,
                                          child: FittedBox(
                                            fit: BoxFit.contain,
                                            child: ExcludeSemantics(
                                              child: Switch(
                                                value: isOn,
                                                onChanged: appliance.onChanged,
                                                activeThumbColor: Colors.white,
                                                activeTrackColor:
                                                    _AppPalette.primary,
                                                inactiveThumbColor:
                                                    Colors.white,
                                                inactiveTrackColor: const Color(
                                                  0xFF9AA9BF,
                                                ),
                                                materialTapTargetSize:
                                                    MaterialTapTargetSize
                                                        .shrinkWrap,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        SizedBox(
                                          width: 22,
                                          child: Text(
                                            isOn ? 'ON' : 'OFF',
                                            maxLines: 1,
                                            style: TextStyle(
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w800,
                                              color: isOn
                                                  ? _AppPalette.primary
                                                  : const Color(0xFF7A8BA3),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A card shown in the grid allowing quick switch addition.
class _AddApplianceCard extends StatelessWidget {
  const _AddApplianceCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _AppPalette.primary.withValues(alpha: 0.35),
          style: BorderStyle.solid,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: _AppPalette.primary.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _AppPalette.primary.withValues(alpha: 0.10),
                ),
                child: const Icon(
                  Icons.add_rounded,
                  color: _AppPalette.primary,
                  size: 24,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Add Switch',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: _AppPalette.primary,
                ),
              ),
              const SizedBox(height: 1),
              const Text(
                'Preset or custom',
                style: TextStyle(fontSize: 10, color: _AppPalette.inkSoft),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Card shown when no MQTT configuration exists yet.
class _SetupCard extends StatelessWidget {
  const _SetupCard({required this.onAddDevice});

  final VoidCallback onAddDevice;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white),
        boxShadow: [
          BoxShadow(
            color: _AppPalette.primary.withValues(alpha: 0.10),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_AppPalette.primary, _AppPalette.primaryLight],
              ),
              boxShadow: [
                BoxShadow(
                  color: _AppPalette.primary.withValues(alpha: 0.30),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(
              Icons.add_home_work_rounded,
              color: Colors.white,
              size: 36,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Connect your home',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: _AppPalette.ink,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Add your MQTT broker and device ID to start monitoring and controlling your appliances.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: _AppPalette.inkSoft,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onAddDevice,
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text('Add Device Connection'),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _AppPalette.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: _AppPalette.primary, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _AppPalette.ink,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: _AppPalette.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFFB6C4D8)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Simple view model for one appliance card.
class _Appliance {
  const _Appliance({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.isOn,
    required this.onChanged,
    this.room = 'General',
    this.isFavorite = false,
    this.isPending = false,
    this.onEdit,
    this.onToggleFavorite,
  });

  final String id;
  final String label;
  final String subtitle;
  final String room;
  final IconData icon;
  final bool isOn;
  final bool isFavorite;
  final bool isPending;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onEdit;
  final VoidCallback? onToggleFavorite;
}
