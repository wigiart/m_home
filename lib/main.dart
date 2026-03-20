import 'package:flutter/material.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'wifi_provisioning.dart';
import 'dart:async';
import 'dart:io';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'M HOME',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const MotorDashboard(title: 'M HOME'),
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
      appBar: AppBar(
        title: const Text('Connection Configuration'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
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

class MotorDashboard extends StatefulWidget {
  const MotorDashboard({super.key, required this.title});

  final String title;

  @override
  State<MotorDashboard> createState() => _MotorDashboardState();
}

// Connection states for easy identification
enum MqttCurrentConnectionState {
  IDLE,
  CONNECTING,
  CONNECTED,
  DISCONNECTED,
  ERROR_WHEN_CONNECTING,
}

class _MotorDashboardState extends State<MotorDashboard> {
  // MQTT Client
  MqttServerClient? client;
  MqttCurrentConnectionState connectionState = MqttCurrentConnectionState.IDLE;

  // Motor state
  bool isMotorRunning = false;
  bool isConnected = false;
  bool isDeviceConnected = false; // Remote device connection state
  double voltage = 0.0;
  String warningMessage = ""; // Warning message from device
  bool hasWarning = false; // Whether there's an active warning
  bool isConfigured = false; // Whether connection is configured

  // Appliance states
  bool isBulbOn = false;
  bool isFanOn = false;
  bool isTvOn = false;
  bool isAcOn = false;
  bool isSocketOn = false;
  bool isSwitch1On = false;
  bool isSwitch2On = false;
  bool isSwitch3On = false;

  // Configurable MQTT settings
  String brokerAddress = '';
  int brokerPort = 8883;
  String mqttUsername = '';
  String mqttPassword = '';
  String deviceId = '';

  final String clientId =
      'flutter_motor_control_${DateTime.now().millisecondsSinceEpoch}';

  // Topics - will be set dynamically based on deviceId
  String motorCommandTopic = '';
  String motorStatusTopic = '';
  String voltageTopic = '';
  String deviceConnectionTopic = '';
  String warningTopic = '';

  // Appliance topics
  String bulbTopic = '';
  String fanTopic = '';
  String tvTopic = '';
  String acTopic = '';
  String socketTopic = '';
  String switch1Topic = '';
  String switch2Topic = '';
  String switch3Topic = '';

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
        motorCommandTopic = '$deviceId/motor/command';
        motorStatusTopic = '$deviceId/motor/status';
        voltageTopic = '$deviceId/motor/voltage';
        deviceConnectionTopic = '$deviceId/motor/dev_connection';
        warningTopic = '$deviceId/motor/warning';

        // Set up appliance topics
        bulbTopic = '$deviceId/bulb';
        fanTopic = '$deviceId/fan';
        tvTopic = '$deviceId/tv';
        acTopic = '$deviceId/ac';
        socketTopic = '$deviceId/socket';
        switch1Topic = '$deviceId/switch_1';
        switch2Topic = '$deviceId/switch_2';
        switch3Topic = '$deviceId/switch_3';
      }
    });

    if (isConfigured) {
      _prepareMqttClient();
    }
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

      // Test connection with a ping message
      _publishCommand('ping');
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
    client!.subscribe(motorStatusTopic, MqttQos.atLeastOnce);
    client!.subscribe(voltageTopic, MqttQos.atLeastOnce);
    client!.subscribe(deviceConnectionTopic, MqttQos.atLeastOnce);
    client!.subscribe(warningTopic, MqttQos.atLeastOnce);

    // Subscribe to appliance topics
    client!.subscribe(bulbTopic, MqttQos.atLeastOnce);
    client!.subscribe(fanTopic, MqttQos.atLeastOnce);
    client!.subscribe(tvTopic, MqttQos.atLeastOnce);
    client!.subscribe(acTopic, MqttQos.atLeastOnce);
    client!.subscribe(socketTopic, MqttQos.atLeastOnce);
    client!.subscribe(switch1Topic, MqttQos.atLeastOnce);
    client!.subscribe(switch2Topic, MqttQos.atLeastOnce);
    client!.subscribe(switch3Topic, MqttQos.atLeastOnce);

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

      if (c[0].topic == motorStatusTopic) {
        setState(() {
          isMotorRunning = payload.toLowerCase() == 'running';
        });
      } else if (c[0].topic == voltageTopic) {
        setState(() {
          voltage = double.tryParse(payload) ?? 0.0;
        });
      } else if (c[0].topic == deviceConnectionTopic) {
        setState(() {
          isDeviceConnected = payload.toLowerCase() == 'connected';
        });
      } else if (c[0].topic == bulbTopic) {
        setState(() {
          isBulbOn = payload.toUpperCase() == 'ON';
        });
      } else if (c[0].topic == fanTopic) {
        setState(() {
          isFanOn = payload.toUpperCase() == 'ON';
        });
      } else if (c[0].topic == tvTopic) {
        setState(() {
          isTvOn = payload.toUpperCase() == 'ON';
        });
      } else if (c[0].topic == acTopic) {
        setState(() {
          isAcOn = payload.toUpperCase() == 'ON';
        });
      } else if (c[0].topic == socketTopic) {
        setState(() {
          isSocketOn = payload.toUpperCase() == 'ON';
        });
      } else if (c[0].topic == switch1Topic) {
        setState(() {
          isSwitch1On = payload.toUpperCase() == 'ON';
        });
      } else if (c[0].topic == switch2Topic) {
        setState(() {
          isSwitch2On = payload.toUpperCase() == 'ON';
        });
      } else if (c[0].topic == switch3Topic) {
        setState(() {
          isSwitch3On = payload.toUpperCase() == 'ON';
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
      }
    });
  }

  void _publishCommand(String command) {
    if (client?.connectionStatus?.state == MqttConnectionState.connected) {
      final builder = MqttClientPayloadBuilder();

      // Format the message exactly as "running" or "stopped" for the motor commands
      if (command == 'start') {
        builder.addString('running');
      } else if (command == 'stop') {
        builder.addString('stopped');
      } else {
        builder.addString(command);
      }

      print(
        'Publishing message "${builder.payload}" to topic $motorCommandTopic',
      );
      try {
        client!.publishMessage(
          motorCommandTopic,
          MqttQos.atLeastOnce, // Use QoS 1 for better compatibility
          builder.payload!,
        );

        // No local UI update - wait for the device to send status update
        // Motor status will only be updated when a message is received on motorStatusTopic

        print('Message published successfully');
      } catch (e) {
        print('Failed to publish message: $e');
      }
    } else {
      print(
        'Cannot publish - client not connected. Connection state: ${client?.connectionStatus?.state}',
      );
      // Try to reconnect
      if (client != null) {
        _disconnect();
        _prepareMqttClient();
      }
    }
  }

  void _publishApplianceCommand(String topic, bool turnOn) {
    if (client?.connectionStatus?.state == MqttConnectionState.connected) {
      final builder = MqttClientPayloadBuilder();
      builder.addString(turnOn ? 'ON' : 'OFF');

      print('Publishing message "${turnOn ? 'ON' : 'OFF'}" to topic $topic');
      try {
        client!.publishMessage(topic, MqttQos.atLeastOnce, builder.payload!);
      } catch (e) {
        print('Failed to publish message: $e');
      }
    } else {
      print('Cannot publish - client not connected');
    }
  }

  Widget _buildApplianceItem(
    String label,
    IconData icon,
    bool isOn,
    String topic,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 40,
              color: isOn ? Colors.orange : Colors.grey.shade400,
            ),
            const SizedBox(width: 12),
            Transform.scale(
              scale: 0.8,
              child: Switch(
                value: isOn,
                onChanged: (value) {
                  _publishApplianceCommand(topic, value);
                },
                activeColor: Colors.green,
                activeTrackColor: Colors.green.withOpacity(0.5),
              ),
            ),
            Text(
              isOn ? 'ON' : 'OFF',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isOn ? Colors.green : Colors.grey,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  void _startMotor() {
    print('Start motor button pressed');
    _publishCommand('start');
  }

  void _stopMotor() {
    print('Stop motor button pressed');
    _publishCommand('stop');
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
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {
            _showMenu(context);
          },
        ),
        title: Row(
          children: [
            Text(widget.title),
            const SizedBox(width: 8),
            const Text(
              'M²N IoT',
              style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
            ),
          ],
        ),
        actions: [
          // Debug button to show connection status
          IconButton(
            icon: const Icon(Icons.bug_report),
            onPressed: () {
              _showDebugInfo(context);
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // Show configuration prompt if not configured
                if (!isConfigured)
                  Card(
                    elevation: 4,
                    color: Colors.orange.shade100,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.settings,
                            color: Colors.orange,
                            size: 48,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Device Connection Not Configured',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Please configure your MQTT connection settings to connect to your motor device.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 14),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () {
                              _navigateToConfiguration();
                            },
                            icon: const Icon(Icons.add),
                            label: const Text('Add Device Connection'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  // Main dashboard content when configured
                  Column(
                    children: [
                      // Connection Status Row - Phone and Device connection in horizontal layout
                      Row(
                        children: [
                          // Phone Connection Status
                          Expanded(
                            child: Card(
                              elevation: 4,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12.0,
                                  horizontal: 10.0,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      isConnected
                                          ? Icons.phone_android
                                          : Icons.phone_disabled,
                                      color: isConnected
                                          ? Colors.green
                                          : Colors.red,
                                      size: 24,
                                    ),
                                    const SizedBox(width: 8),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Text(
                                          'Phone',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          isConnected
                                              ? 'Connected'
                                              : 'Disconnected',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: isConnected
                                                ? Colors.green
                                                : Colors.red,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 8),

                          // Motor Connection Status (renamed from Device)
                          Expanded(
                            child: Card(
                              elevation: 4,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12.0,
                                  horizontal: 10.0,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      isDeviceConnected
                                          ? Icons.cloud_done
                                          : Icons.cloud_off,
                                      color: isDeviceConnected
                                          ? Colors.green
                                          : Colors.red,
                                      size: 24,
                                    ),
                                    const SizedBox(width: 8),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Text(
                                          'Motor',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          isDeviceConnected
                                              ? 'Connected'
                                              : 'Disconnected',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: isDeviceConnected
                                                ? Colors.green
                                                : Colors.red,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Warning Messages
                      if (hasWarning)
                        Card(
                          elevation: 4,
                          color: Colors.amber.shade100,
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.warning_amber_rounded,
                                  color: Colors.orange,
                                  size: 30,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Warning',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        warningMessage,
                                        style: const TextStyle(fontSize: 16),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                      if (hasWarning) const SizedBox(height: 16),

                      // HOME APPLIANCES Section
                      const Padding(
                        padding: EdgeInsets.only(left: 4.0, bottom: 8.0),
                        child: Text(
                          'HOME APPLIANCES',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildApplianceItem(
                                      'Bulb',
                                      Icons.lightbulb,
                                      isBulbOn,
                                      bulbTopic,
                                    ),
                                  ),
                                  Expanded(
                                    child: _buildApplianceItem(
                                      'Fan',
                                      Icons.cyclone,
                                      isFanOn,
                                      fanTopic,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildApplianceItem(
                                      'TV',
                                      Icons.tv,
                                      isTvOn,
                                      tvTopic,
                                    ),
                                  ),
                                  Expanded(
                                    child: _buildApplianceItem(
                                      'AC',
                                      Icons.ac_unit,
                                      isAcOn,
                                      acTopic,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildApplianceItem(
                                      'Socket',
                                      Icons.power,
                                      isSocketOn,
                                      socketTopic,
                                    ),
                                  ),
                                  Expanded(
                                    child: _buildApplianceItem(
                                      'Switch 1',
                                      Icons.settings_input_component,
                                      isSwitch1On,
                                      switch1Topic,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildApplianceItem(
                                      'Switch 2',
                                      Icons.settings_input_component,
                                      isSwitch2On,
                                      switch2Topic,
                                    ),
                                  ),
                                  Expanded(
                                    child: _buildApplianceItem(
                                      'Switch 3',
                                      Icons.settings_input_component,
                                      isSwitch3On,
                                      switch3Topic,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Motor Status
                      Card(
                        elevation: 4,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Motor Status',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isMotorRunning
                                          ? Colors.green
                                          : Colors.red,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Text(
                                    isMotorRunning ? 'Running' : 'Stopped',
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Voltage Gauge - Improved layout
                      Card(
                        elevation: 4,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Voltage Level',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Center(
                                child: SizedBox(
                                  height: 120,
                                  width: 180,
                                  child: SfRadialGauge(
                                    axes: <RadialAxis>[
                                      RadialAxis(
                                        minimum: 0,
                                        maximum: 500,
                                        labelOffset: 5,
                                        tickOffset: 5,
                                        minorTicksPerInterval: 5,
                                        interval: 100,
                                        radiusFactor: 0.9,
                                        showFirstLabel: false,
                                        axisLabelStyle: const GaugeTextStyle(
                                          fontSize: 10,
                                        ),
                                        majorTickStyle: const MajorTickStyle(
                                          length: 6,
                                          thickness: 1.5,
                                        ),
                                        minorTickStyle: const MinorTickStyle(
                                          length: 3,
                                          thickness: 1,
                                        ),
                                        ranges: <GaugeRange>[
                                          GaugeRange(
                                            startValue: 0,
                                            endValue: 200,
                                            color: Colors.green,
                                            startWidth: 10,
                                            endWidth: 10,
                                          ),
                                          GaugeRange(
                                            startValue: 200,
                                            endValue: 400,
                                            color: Colors.orange,
                                            startWidth: 10,
                                            endWidth: 10,
                                          ),
                                          GaugeRange(
                                            startValue: 400,
                                            endValue: 500,
                                            color: Colors.red,
                                            startWidth: 10,
                                            endWidth: 10,
                                          ),
                                        ],
                                        pointers: <GaugePointer>[
                                          NeedlePointer(
                                            value: voltage,
                                            enableAnimation: true,
                                            needleLength: 0.7,
                                            needleStartWidth: 1,
                                            needleEndWidth: 5,
                                            knobStyle: const KnobStyle(
                                              knobRadius: 8,
                                              sizeUnit:
                                                  GaugeSizeUnit.logicalPixel,
                                            ),
                                          ),
                                        ],
                                        annotations: <GaugeAnnotation>[
                                          GaugeAnnotation(
                                            widget: Text(
                                              '${voltage.toStringAsFixed(1)} V',
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            angle: 90,
                                            positionFactor: 0.7,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Control Buttons
                      Padding(
                        padding: const EdgeInsets.only(bottom: 20.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            // Start Button
                            ElevatedButton(
                              onPressed: isConnected ? _startMotor : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 40,
                                  vertical: 16,
                                ),
                              ),
                              child: const Text(
                                'START',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.white,
                                ),
                              ),
                            ),

                            // Stop Button
                            ElevatedButton(
                              onPressed: isConnected ? _stopMotor : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.grey,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 40,
                                  vertical: 16,
                                ),
                              ),
                              child: const Text(
                                'STOP',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.settings),
                title: const Text('Connection Configuration'),
                onTap: () {
                  Navigator.of(context).pop();
                  _navigateToConfiguration();
                },
              ),
              ListTile(
                leading: const Icon(Icons.wifi),
                title: const Text('WiFi Provisioning'),
                onTap: () {
                  Navigator.of(context).pop();
                  _navigateToWifiProvisioning();
                },
              ),
              ListTile(
                leading: const Icon(Icons.refresh),
                title: const Text('Refresh Connection'),
                onTap: () {
                  Navigator.of(context).pop();
                  _refreshConfiguration();
                },
              ),
              ListTile(
                leading: const Icon(Icons.info),
                title: const Text('About'),
                onTap: () {
                  Navigator.of(context).pop();
                  _showAboutDialog(context);
                },
              ),
            ],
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
                'A Flutter application for controlling motors via MQTT protocol.',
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
              Text('Motor Status: ${isMotorRunning ? "Running" : "Stopped"}'),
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
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _publishCommand('ping');
                },
                child: const Text('Send Test Message'),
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
