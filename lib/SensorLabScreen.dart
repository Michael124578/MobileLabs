import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:lab_work/calibration_store.dart';

class SensorLabScreen extends StatefulWidget {
  const SensorLabScreen({super.key});

  @override
  State<SensorLabScreen> createState() => _SensorLabScreenState();
}

class _SensorLabScreenState extends State<SensorLabScreen> {
  List<double> offsets = [0.0, 0.0, 0.0];
  late final Stream<AccelerometerEvent> _accelStream;
  late final Stream<GyroscopeEvent> _gyroStream;
  bool _isCalibrating = false;

  @override
  void initState() {
    super.initState();
    _accelStream = accelerometerEventStream();
    _gyroStream = gyroscopeEventStream();
    _loadCalibration();
  }

  Future<void> _loadCalibration() async {
    final loadedOffsets = await CalibrationStore.load();
    if (!mounted) return;
    setState(() {
      offsets = loadedOffsets;
    });
  }

  Future<void> _calibrateSensors() async {
    if (_isCalibrating) return;

    setState(() {
      _isCalibrating = true;
    });

    try {
      final samples = await accelerometerEventStream()
          .take(50)
          .toList()
          .timeout(const Duration(seconds: 5));

      double sumX = 0;
      double sumY = 0;
      double sumZ = 0;

      for (final s in samples) {
        sumX += s.x;
        sumY += s.y;
        sumZ += s.z;
      }

      final avgX = sumX / samples.length;
      final avgY = sumY / samples.length;
      final avgZ = sumZ / samples.length;

      final newOffsets = [
        avgX - 0.0,
        avgY - 0.0,
        avgZ - 9.81,
      ];

      await CalibrationStore.save(newOffsets);

      if (!mounted) return;
      setState(() {
        offsets = newOffsets;
      });
    } on TimeoutException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Calibration timed out: no accelerometer data arrived.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Calibration failed: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isCalibrating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sensor Lab'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Accelerometer (Calibrated)',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            StreamBuilder<AccelerometerEvent>(
              stream: _accelStream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Text('Waiting for accelerometer data...');
                }

                final event = snapshot.data!;
                final calX = event.x - offsets[0];
                final calY = event.y - offsets[1];
                final calZ = event.z - offsets[2];

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('X: ${calX.toStringAsFixed(2)}'),
                    Text('Y: ${calY.toStringAsFixed(2)}'),
                    Text('Z: ${calZ.toStringAsFixed(2)}'),
                  ],
                );
              },
            ),
            const SizedBox(height: 8),
            Text(
              'Offsets — X: ${offsets[0].toStringAsFixed(2)}, '
                  'Y: ${offsets[1].toStringAsFixed(2)}, '
                  'Z: ${offsets[2].toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isCalibrating ? null : _calibrateSensors,
              child: Text(
                _isCalibrating ? 'Calibrating...' : 'Calibrate Sensors',
              ),
            ),
            const Divider(height: 32),
            const Text(
              'Gyroscope',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            StreamBuilder<GyroscopeEvent>(
              stream: _gyroStream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Text('Waiting for gyroscope data...');
                }

                final event = snapshot.data!;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('X: ${event.x.toStringAsFixed(2)}'),
                    Text('Y: ${event.y.toStringAsFixed(2)}'),
                    Text('Z: ${event.z.toStringAsFixed(2)}'),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}