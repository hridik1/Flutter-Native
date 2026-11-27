import 'package:flutter/material.dart';

import '../../data/datasources/sensor_platform_datasource.dart';
import '../../data/repositories/sensor_repository_impl.dart';
import '../../domain/usecases/watch_accelerometer_usecase.dart';
import '../controllers/sensor_controller.dart';

class SensorScreen extends StatefulWidget {
  final SensorController? controller;

  const SensorScreen({super.key, this.controller});

  @override
  State<SensorScreen> createState() => _SensorScreenState();
}

class _SensorScreenState extends State<SensorScreen> {
  static const Color _primaryGreen = Color(0xFF06B067);

  late final SensorController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _controller = widget.controller!;
      _ownsController = false;
    } else {
      const ds = SensorPlatformDataSource();
      final repo = SensorRepositoryImpl(ds);
      _controller = SensorController(WatchAccelerometerUseCase(repo));
      _ownsController = true;
    }
    _controller.start();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _primaryGreen,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 18),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Sensors',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFFF9FAFA),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    final info = _controller.sensorInfo;
                    return Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _axisCard(
                            'X Axis',
                            info.x,
                            const Color(0xFFD93025),
                          ),
                          const SizedBox(height: 12),
                          _axisCard(
                            'Y Axis',
                            info.y,
                            const Color(0xFF06B067),
                          ),
                          const SizedBox(height: 12),
                          _axisCard(
                            'Z Axis',
                            info.z,
                            const Color(0xFF1A73E8),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            onPressed: _controller.isListening
                                ? _controller.stop
                                : _controller.start,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryGreen,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: Icon(
                              _controller.isListening
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                            ),
                            label: Text(
                              _controller.isListening
                                  ? 'Pause Accelerometer'
                                  : 'Resume Accelerometer',
                            ),
                          ),
                          if (_controller.errorMessage != null) ...[
                            const SizedBox(height: 14),
                            Text(
                              _controller.errorMessage!,
                              style: const TextStyle(
                                color: Color(0xFFD93025),
                                fontSize: 13.5,
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _axisCard(String label, double value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 10),
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF5F6368),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Text(
            '${value.toStringAsFixed(2)} m/s²',
            style: const TextStyle(
              color: Color(0xFF111418),
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
