import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/datasources/battery_platform_datasource.dart';
import '../../data/repositories/battery_repository_impl.dart';
import '../../domain/entities/battery_info.dart';
import '../../domain/usecases/get_battery_info_usecase.dart';
import '../controllers/battery_controller.dart';

class BatteryScreen extends StatefulWidget {
  final BatteryController? controller;

  const BatteryScreen({super.key, this.controller});

  @override
  State<BatteryScreen> createState() => _BatteryScreenState();
}

class _BatteryScreenState extends State<BatteryScreen>
    with SingleTickerProviderStateMixin {
  static const Color _primaryGreen = Color(0xFF06B067);
  static const Color _cardShadowColor = Color(0x12000000);
  static const Color _labelGrey = Color(0xFF5F6368);
  static const Color _valueBlack = Color(0xFF111418);

  late final BatteryController _controller;
  late final bool _ownsController;
  late final AnimationController _waveController;

  double _smoothedTilt = 0.0;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _controller = widget.controller!;
      _ownsController = false;
    } else {
      const dataSource = BatteryPlatformDataSource();
      final repository = BatteryRepositoryImpl(dataSource);
      final useCase = GetBatteryInfoUseCase(repository);
      _controller = BatteryController(useCase);
      _ownsController = true;
    }

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();

    _controller.start();
  }

  @override
  void dispose() {
    _waveController.dispose();
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: _primaryGreen),
      child: Scaffold(
        backgroundColor: _primaryGreen,
        body: SafeArea(
          bottom: false,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final info = _controller.batteryInfo;
              return Column(
                children: [
                  _buildHeader(),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF9FAFA),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(28),
                        ),
                      ),
                      child: SafeArea(
                        top: false,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
                          child: Column(
                            children: [
                              _buildHealthCard(info),
                              const SizedBox(height: 14),
                              _buildMiddleGrid(info),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildMetricCard(
                                      label: 'Battery capacity',
                                      value: info.batteryCapacity,
                                      icon: const _CubeIcon(
                                        color: Color(0xFFD81B60),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: _buildMetricCard(
                                      label: 'Temperature',
                                      value: info.temperature,
                                      icon: const Icon(
                                        Icons.thermostat_outlined,
                                        color: Color(0xFFD93025),
                                        size: 28,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildMetricCard(
                                      label: 'Battery voltage',
                                      value: info.voltage,
                                      icon: const _VoltageWaveIcon(
                                        color: Color(0xFF1A73E8),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: _buildMetricCard(
                                      label: 'Battery cycles',
                                      value: info.cycles,
                                      icon: const Icon(
                                        Icons.sync_rounded,
                                        color: Color(0xFF8E44AD),
                                        size: 28,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 10, 16),
      child: Row(
        children: [
          const Text(
            'General',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: _controller.refresh,
            icon: const Icon(Icons.refresh, color: Colors.white, size: 25),
            tooltip: 'Refresh',
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_vert, color: Colors.white, size: 26),
            tooltip: 'More options',
          ),
        ],
      ),
    );
  }

  Widget _buildHealthCard(BatteryInfo info) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Battery health',
                      style: TextStyle(
                        color: _labelGrey,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      info.health,
                      style: const TextStyle(
                        color: _valueBlack,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.favorite_border_rounded,
                color: Color(0xFFE94B8A),
                size: 28,
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(
              height: 1,
              thickness: 0.8,
              color: Color(0xFFEEEEEE),
            ),
          ),
          Row(
            children: [
              const Text(
                'Real capacity',
                style: TextStyle(
                  color: _labelGrey,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A73E8),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'BETA',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            info.realCapacity,
            style: const TextStyle(
              color: _valueBlack,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiddleGrid(BatteryInfo info) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Column(
              children: [
                _buildMetricCard(
                  label: 'Status',
                  value: info.status,
                  icon: const _SmallBatteryIcon(color: Color(0xFF06B067)),
                ),
                const SizedBox(height: 14),
                _buildMetricCard(
                  label: 'Charging type',
                  value: info.chargingType,
                  icon: const _BoltOutlineIcon(color: Color(0xFF1A73E8)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(child: _buildBatteryLevelCard(info)),
        ],
      ),
    );
  }

  Widget _buildBatteryLevelCard(BatteryInfo info) {
    return Container(
      decoration: _cardDecoration(),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: (info.level / 100).clamp(0.0, 1.0)),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeInOutCubic,
              builder: (context, animatedLevel, _) {
                return AnimatedBuilder(
                  animation: _waveController,
                  builder: (context, _) {
                    final targetTilt = _controller.targetTilt;
                    _smoothedTilt += (targetTilt - _smoothedTilt) * 0.14;
                    final double slosh = (targetTilt - _smoothedTilt).abs();
                    return CustomPaint(
                      painter: _BatteryWavePainter(
                        levelFraction: animatedLevel,
                        wavePhase: _waveController.value * 2 * math.pi,
                        isCharging: info.isCharging,
                        tilt: _smoothedTilt,
                        slosh: slosh,
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Battery level',
                    style: TextStyle(
                      color: Color(0xFF0A6E3B),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${info.level}%',
                  style: const TextStyle(
                    color: _valueBlack,
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    height: 1.05,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 16),
                _SegmentedBatteryGraphic(level: info.level),
                const SizedBox(height: 18),
                Text(
                  info.timeLabel,
                  style: const TextStyle(
                    color: Color(0xFF0A6E3B),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  info.timeEstimate,
                  style: const TextStyle(
                    color: _valueBlack,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard({
    required String label,
    required String value,
    required Widget icon,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: _labelGrey,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              color: _valueBlack,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          icon,
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: const [
        BoxShadow(
          color: _cardShadowColor,
          blurRadius: 16,
          offset: Offset(0, 4),
        ),
      ],
    );
  }
}

class _BatteryWavePainter extends CustomPainter {
  final double levelFraction;
  final double wavePhase;
  final bool isCharging;
  final double tilt;
  final double slosh;

  const _BatteryWavePainter({
    required this.levelFraction,
    required this.wavePhase,
    required this.isCharging,
    required this.tilt,
    required this.slosh,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double clampedLevel = levelFraction.clamp(0.0, 1.0);
    final double waterTop = size.height * (1.0 - (0.08 + 0.84 * clampedLevel));
    final double amplitude =
        (isCharging ? 9.0 : 6.5) + (slosh * 24.0).clamp(0.0, 12.0);
    final double maxTiltPixels = size.width * 0.65;

    final backPath = Path()..moveTo(0, size.height);
    for (double x = 0; x <= size.width; x += 2) {
      final double normalizedX = x / size.width;
      final double tiltOffset = (normalizedX - 0.5) * tilt * maxTiltPixels;
      final double y =
          waterTop +
          tiltOffset +
          math.sin((normalizedX * 2 * math.pi) - wavePhase + 1.4) *
              (amplitude * 0.85) -
          3;
      backPath.lineTo(x, y);
    }
    backPath
      ..lineTo(size.width, size.height)
      ..close();

    final backPaint = Paint()
      ..color = const Color(0xFF7BE8A8).withValues(alpha: 0.45);
    canvas.drawPath(backPath, backPaint);

    final frontPath = Path()..moveTo(0, size.height);
    for (double x = 0; x <= size.width; x += 2) {
      final double normalizedX = x / size.width;
      final double tiltOffset = (normalizedX - 0.5) * tilt * maxTiltPixels;
      final double y =
          waterTop +
          tiltOffset +
          math.sin((normalizedX * 2 * math.pi) + wavePhase) * amplitude;
      frontPath.lineTo(x, y);
    }
    frontPath
      ..lineTo(size.width, size.height)
      ..close();

    final frontPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFA6F2C5), Color(0xFF6CE29D)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(frontPath, frontPaint);

    if (isCharging && clampedLevel > 0.1) {
      final bubblePaint = Paint()..color = Colors.white.withValues(alpha: 0.35);
      final double progress = wavePhase / (2 * math.pi);
      const List<List<double>> bubbleSpecs = [
        [0.20, 0.0, 4.0],
        [0.52, 0.35, 3.0],
        [0.78, 0.70, 4.5],
        [0.36, 0.55, 2.5],
      ];

      for (final spec in bubbleSpecs) {
        final double normalizedX = spec[0];
        final double x = size.width * normalizedX;
        final double localWaterTop =
            waterTop + (normalizedX - 0.5) * tilt * maxTiltPixels;
        final double t = (progress + spec[1]) % 1.0;
        final double y =
            size.height -
            t * (size.height - localWaterTop - 8).clamp(0.0, size.height);
        if (y > localWaterTop + 6) {
          canvas.drawCircle(
            Offset(x + math.sin(wavePhase + spec[1] * 6) * 4, y),
            spec[2],
            bubblePaint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BatteryWavePainter oldDelegate) {
    return oldDelegate.levelFraction != levelFraction ||
        oldDelegate.wavePhase != wavePhase ||
        oldDelegate.isCharging != isCharging ||
        oldDelegate.tilt != tilt ||
        oldDelegate.slosh != slosh;
  }
}

class _SegmentedBatteryGraphic extends StatelessWidget {
  final int level;

  const _SegmentedBatteryGraphic({required this.level});

  @override
  Widget build(BuildContext context) {
    final int filledSegments = (level / 20).ceil().clamp(0, 5);

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 108,
          height: 48,
          padding: const EdgeInsets.all(4.5),
          decoration: BoxDecoration(
            color: const Color(0x33FFFFFF),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: Colors.white, width: 4),
          ),
          child: Row(
            children: List.generate(5, (index) {
              final bool isFilled = index < filledSegments;
              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: index < 4 ? 3 : 0),
                  decoration: BoxDecoration(
                    color: isFilled
                        ? const Color(0xFF00C814)
                        : Colors.white.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(3.5),
                  ),
                ),
              );
            }),
          ),
        ),
        Container(
          width: 6,
          height: 18,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.horizontal(right: Radius.circular(3)),
          ),
        ),
      ],
    );
  }
}

class _SmallBatteryIcon extends StatelessWidget {
  final Color color;

  const _SmallBatteryIcon({required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28,
          height: 16,
          decoration: BoxDecoration(
            border: Border.all(color: color, width: 2.2),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        Container(
          width: 3,
          height: 7,
          margin: const EdgeInsets.only(left: 1),
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(1.5),
            ),
          ),
        ),
      ],
    );
  }
}

class _BoltOutlineIcon extends StatelessWidget {
  final Color color;

  const _BoltOutlineIcon({required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 26,
      height: 26,
      child: CustomPaint(painter: _BoltPainter(color: color)),
    );
  }
}

class _BoltPainter extends CustomPainter {
  final Color color;

  const _BoltPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.1
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(size.width * 0.56, size.height * 0.08)
      ..lineTo(size.width * 0.22, size.height * 0.54)
      ..lineTo(size.width * 0.48, size.height * 0.54)
      ..lineTo(size.width * 0.42, size.height * 0.92)
      ..lineTo(size.width * 0.78, size.height * 0.44)
      ..lineTo(size.width * 0.52, size.height * 0.44)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BoltPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _CubeIcon extends StatelessWidget {
  final Color color;

  const _CubeIcon({required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 26,
      height: 26,
      child: CustomPaint(painter: _CubePainter(color: color)),
    );
  }
}

class _CubePainter extends CustomPainter {
  final Color color;

  const _CubePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.1
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.42;

    Offset pointAt(double deg) {
      final rad = deg * math.pi / 180;
      return Offset(cx + r * math.cos(rad), cy + r * math.sin(rad));
    }

    final top = pointAt(-90);
    final topRight = pointAt(-30);
    final bottomRight = pointAt(30);
    final bottom = pointAt(90);
    final bottomLeft = pointAt(150);
    final topLeft = pointAt(210);
    final center = Offset(cx, cy);

    final hex = Path()
      ..moveTo(top.dx, top.dy)
      ..lineTo(topRight.dx, topRight.dy)
      ..lineTo(bottomRight.dx, bottomRight.dy)
      ..lineTo(bottom.dx, bottom.dy)
      ..lineTo(bottomLeft.dx, bottomLeft.dy)
      ..lineTo(topLeft.dx, topLeft.dy)
      ..close();

    canvas.drawPath(hex, paint);
    canvas.drawLine(topLeft, center, paint);
    canvas.drawLine(topRight, center, paint);
    canvas.drawLine(center, bottom, paint);
  }

  @override
  bool shouldRepaint(covariant _CubePainter oldDelegate) =>
      oldDelegate.color != color;
}

class _VoltageWaveIcon extends StatelessWidget {
  final Color color;

  const _VoltageWaveIcon({required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 30,
      height: 24,
      child: CustomPaint(painter: _VoltageWavePainter(color: color)),
    );
  }
}

class _VoltageWavePainter extends CustomPainter {
  final Color color;

  const _VoltageWavePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.1
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final midY = size.height * 0.55;
    final path = Path()
      ..moveTo(0, midY)
      ..lineTo(size.width * 0.24, midY)
      ..lineTo(size.width * 0.36, size.height * 0.14)
      ..lineTo(size.width * 0.54, size.height * 0.90)
      ..lineTo(size.width * 0.68, size.height * 0.34)
      ..lineTo(size.width * 0.78, midY)
      ..lineTo(size.width, midY);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _VoltageWavePainter oldDelegate) =>
      oldDelegate.color != color;
}
