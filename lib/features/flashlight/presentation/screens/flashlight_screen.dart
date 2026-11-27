import 'package:flutter/material.dart';

import '../../data/datasources/flashlight_platform_datasource.dart';
import '../../data/repositories/flashlight_repository_impl.dart';
import '../../domain/usecases/toggle_flashlight_usecase.dart';
import '../controllers/flashlight_controller.dart';

class FlashlightScreen extends StatefulWidget {
  final FlashlightController? controller;

  const FlashlightScreen({super.key, this.controller});

  @override
  State<FlashlightScreen> createState() => _FlashlightScreenState();
}

class _FlashlightScreenState extends State<FlashlightScreen> {
  static const Color _primaryGreen = Color(0xFF06B067);

  late final FlashlightController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _controller = widget.controller!;
      _ownsController = false;
    } else {
      const ds = FlashlightPlatformDataSource();
      final repo = FlashlightRepositoryImpl(ds);
      _controller = FlashlightController(ToggleFlashlightUseCase(repo));
      _ownsController = true;
    }
    _controller.init();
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
                  'Flashlight',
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
                    final state = _controller.state;
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GestureDetector(
                              onTap: state.isAvailable && !_controller.isBusy
                                  ? _controller.toggle
                                  : null,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 240),
                                width: 150,
                                height: 150,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: state.isOn
                                      ? _primaryGreen
                                      : Colors.white,
                                  boxShadow: [
                                    BoxShadow(
                                      color: state.isOn
                                          ? _primaryGreen.withValues(alpha: 0.4)
                                          : const Color(0x14000000),
                                      blurRadius: 24,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  state.isOn
                                      ? Icons.flashlight_on_rounded
                                      : Icons.flashlight_off_rounded,
                                  size: 64,
                                  color: state.isOn
                                      ? Colors.white
                                      : const Color(0xFF5F6368),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              state.isAvailable
                                  ? (state.isOn
                                        ? 'Flashlight is ON'
                                        : 'Flashlight is OFF')
                                  : 'Flashlight Unavailable',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF111418),
                              ),
                            ),
                            if (_controller.errorMessage != null) ...[
                              const SizedBox(height: 12),
                              Text(
                                _controller.errorMessage!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFFD93025),
                                  fontSize: 13.5,
                                ),
                              ),
                            ],
                          ],
                        ),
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
}
