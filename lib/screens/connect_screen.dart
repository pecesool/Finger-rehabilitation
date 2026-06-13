import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/bluetooth_service.dart';
import 'hand_screen.dart';

class ConnectScreen extends StatefulWidget {
  const ConnectScreen({super.key});

  @override
  State<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends State<ConnectScreen> {
  final _bluetooth = BluetoothService();
  List<BluetoothDevice> _devices = [];
  bool _isLoading = false;
  bool _bluetoothEnabled = false;

  @override
  void initState() {
    super.initState();
    _initBluetooth();
  }

  Future<void> _initBluetooth() async {
    await Permission.bluetooth.request();
    await Permission.bluetoothConnect.request();
    await Permission.bluetoothScan.request();
    await Permission.location.request();

    final enabled = await FlutterBluetoothSerial.instance.isEnabled ?? false;
    setState(() => _bluetoothEnabled = enabled);

    if (enabled) {
      await _loadDevices();
    }
  }

  Future<void> _loadDevices() async {
    setState(() => _isLoading = true);
    try {
      final devices = await _bluetooth.getBondedDevices();
      setState(() {
        _devices = devices.where((d) => d.name != null && d.name!.isNotEmpty).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('Error loading devices: \$e');
    }
  }

  Future<void> _enableBluetooth() async {
    await _bluetooth.requestEnable();
    await _loadDevices();
    setState(() => _bluetoothEnabled = true);
  }

  Future<void> _connectToDevice(BluetoothDevice device) async {
    setState(() => _isLoading = true);

    final connected = await _bluetooth.connect(device.address);
    setState(() => _isLoading = false);

    if (connected && mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const HandScreen()),
      );
    } else {
      _showError('Failed to connect to \${device.name}');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Connect to Device'),
        backgroundColor: Colors.teal,
        centerTitle: true,
      ),
      body: _isLoading
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: [
              if (!_bluetoothEnabled)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ElevatedButton.icon(
                    onPressed: _enableBluetooth,
                    icon: const Icon(Icons.bluetooth),
                    label: const Text('Enable Bluetooth'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                    ),
                  ),
                ),

              Padding(
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _loadDevices,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Refresh List'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
              ),

              Expanded(
                child: _devices.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.bluetooth_disabled, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            'No paired devices\nPair HC-05 in Android Settings first',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey, fontSize: 16),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: _devices.length,
                      itemBuilder: (context, index) {
                        final device = _devices[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          elevation: 2,
                          child: ListTile(
                            leading: const Icon(Icons.bluetooth, color: Colors.teal, size: 32),
                            title: Text(
                              device.name ?? 'Unknown Device',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(device.address),
                            trailing: ElevatedButton(
                              onPressed: () => _connectToDevice(device),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.teal,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Connect'),
                            ),
                          ),
                        );
                      },
                    ),
              ),
            ],
          ),
    );
  }
}
