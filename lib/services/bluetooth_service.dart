import 'dart:async';
import 'dart:convert';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import '../models/finger_data.dart';
import '../models/constants.dart';

class BluetoothService {
  static final BluetoothService _instance = BluetoothService._internal();
  factory BluetoothService() => _instance;
  BluetoothService._internal();

  BluetoothConnection? _connection;
  final _controller = StreamController<FingerData>.broadcast();
  final _buffer = StringBuffer();

  Stream<FingerData> get dataStream => _controller.stream;

  bool get isConnected => _connection != null && _connection!.isConnected;

  Future<List<BluetoothDevice>> getBondedDevices() async {
    return await FlutterBluetoothSerial.instance.getBondedDevices();
  }

  Future<bool?> requestEnable() => 
      FlutterBluetoothSerial.instance.requestEnable();

  Future<bool?> requestDisable() => 
      FlutterBluetoothSerial.instance.requestDisable();

  Future<bool> connect(String address) async {
    try {
      if (_connection != null) {
        await disconnect();
      }

      final connection = await BluetoothConnection.toAddress(address);
      if (!connection.isConnected) return false;

      _connection = connection;
      _buffer.clear();

      connection.input!.listen((data) {
        _buffer.write(utf8.decode(data, allowMalformed: true));
        _parseBuffer();
      }, onDone: () {
        print('Connection closed by remote');
      }, onError: (error) {
        print('Connection error: $error');
      });

      return true;
    } catch (e) {
      print('Connect error: $e');
      return false;
    }
  }

  void _parseBuffer() {
    final raw = _buffer.toString();
    final lines = raw.split('\n');

    _buffer.clear();
    if (lines.isNotEmpty && !raw.endsWith('\n')) {
      _buffer.write(lines.last);
    }

    final completeLines = raw.endsWith('\n')
        ? lines
        : lines.sublist(0, lines.length - 1);

    for (final line in completeLines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;

      final parts = trimmed.split(',');
      if (parts.length == 5) {
        final adcValues = parts.map((p) {
          final val = double.tryParse(p.trim());
          return val ?? 0.0;
        }).toList();

        // Convert ADC 0-1023 to Newtons
        final newtons = adcValues.map((adc) => AppConstants.adcToNewtons(adc)).toList();

        _controller.add(FingerData(
          pressures: newtons,
          timestamp: DateTime.now(),
        ));
      }
    }
  }

  Future<void> disconnect() async {
    await _connection?.close();
    _connection = null;
    _buffer.clear();
  }

  void dispose() {
    disconnect();
    _controller.close();
  }
}
