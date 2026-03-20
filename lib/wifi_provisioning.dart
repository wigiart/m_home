import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class WifiProvisioningScreen extends StatefulWidget {
  const WifiProvisioningScreen({super.key});

  @override
  State<WifiProvisioningScreen> createState() => _WifiProvisioningScreenState();
}

class _WifiProvisioningScreenState extends State<WifiProvisioningScreen> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('WiFi Provisioning'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Instructions Card
                Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.wifi,
                              color: Theme.of(context).primaryColor,
                              size: 32,
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                'WiFi Configuration',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Follow these steps to configure your device WiFi:',
                          style: TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 16),
                        _buildInstructionStep(
                          1,
                          'Turn ON WiFi config mode by long pressing push button of device.',
                          Icons.power_settings_new,
                        ),
                        const SizedBox(height: 8),
                        _buildInstructionStep(
                          2,
                          'Connect your phone with available WiFi Access Point',
                          Icons.wifi_find,
                        ),
                        const SizedBox(height: 8),
                        _buildInstructionStep(
                          3,
                          'Click the button below to open device configuration page',
                          Icons.settings,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Open Configuration Button
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _openDeviceConfiguration,
                  icon:
                      _isLoading
                          ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : const Icon(Icons.open_in_browser),
                  label: Text(
                    _isLoading ? 'Opening...' : 'Open Device Configuration',
                    style: const TextStyle(fontSize: 16),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                  ),
                ),

                const SizedBox(height: 16),

                const SizedBox(height: 16),

                // Additional Help
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Troubleshooting',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildTroubleshootItem(
                          'Device not responding?',
                          'Try power cycling the device and long-press the button again.',
                        ),
                        const SizedBox(height: 8),
                        _buildTroubleshootItem(
                          'WiFi network not visible?',
                          'Ensure the device is powered on and in configuration mode.',
                        ),
                        const SizedBox(height: 8),
                        _buildTroubleshootItem(
                          'Page loads but configuration fails?',
                          'Check if your WiFi credentials are correct and network is stable.',
                        ),
                        const SizedBox(height: 8),
                        _buildTroubleshootItem(
                          'Browser shows "Connection Refused" or "Page Not Found"?',
                          'This app is configured to allow HTTP traffic. Try using Chrome or Firefox browser.',
                        ),
                      ],
                    ),
                  ),
                ),

                // Add bottom padding to prevent overflow
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInstructionStep(int step, String text, IconData icon) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              step.toString(),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
      ],
    );
  }

  Widget _buildTroubleshootItem(String title, String description) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 4),
        Text(
          description,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Future<void> _openDeviceConfiguration() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final Uri url = Uri.parse('http://192.168.4.1/');
      // Prefer opening in an external browser/app
      final canOpen = await canLaunchUrl(url);
      if (canOpen) {
        final openedExternally = await launchUrl(
          url,
          mode: LaunchMode.externalApplication,
        );
        if (!openedExternally) {
          // Fallback to platform default if external application fails
          await launchUrl(url, mode: LaunchMode.platformDefault);
        }
      } else {
        // As a last resort, try platform default without canLaunch (older devices)
        await launchUrl(url, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      // Optional: log e
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
}
