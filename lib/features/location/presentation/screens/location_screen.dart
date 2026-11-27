import 'package:flutter/material.dart';

import '../../data/datasources/location_platform_datasource.dart';
import '../../data/repositories/location_repository_impl.dart';
import '../../domain/usecases/get_location_usecase.dart';
import '../controllers/location_controller.dart';

class LocationScreen extends StatefulWidget {
  final LocationController? controller;

  const LocationScreen({super.key, this.controller});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  static const Color _primaryGreen = Color(0xFF06B067);

  late final LocationController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _controller = widget.controller!;
      _ownsController = false;
    } else {
      const ds = LocationPlatformDataSource();
      final repo = LocationRepositoryImpl(ds);
      _controller = LocationController(GetLocationUseCase(repo));
      _ownsController = true;
    }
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
                  'Location',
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
                    final loc = _controller.location;
                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x12000000),
                                  blurRadius: 16,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _infoRow(
                                  'Latitude',
                                  loc != null
                                      ? loc.latitude.toStringAsFixed(6)
                                      : '--',
                                ),
                                const Divider(height: 20),
                                _infoRow(
                                  'Longitude',
                                  loc != null
                                      ? loc.longitude.toStringAsFixed(6)
                                      : '--',
                                ),
                                const Divider(height: 20),
                                _infoRow(
                                  'Accuracy',
                                  loc != null
                                      ? '${loc.accuracy.toStringAsFixed(1)} m'
                                      : '--',
                                ),
                                const Divider(height: 20),
                                _infoRow('Provider', loc?.provider ?? '--'),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: _controller.isLoading
                                      ? null
                                      : _controller.fetchCurrentLocation,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _primaryGreen,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  icon: const Icon(Icons.my_location_rounded),
                                  label: const Text('Get Current'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _controller.toggleTracking,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: _primaryGreen,
                                    side: const BorderSide(
                                      color: _primaryGreen,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  icon: Icon(
                                    _controller.isTracking
                                        ? Icons.stop_rounded
                                        : Icons.play_arrow_rounded,
                                  ),
                                  label: Text(
                                    _controller.isTracking
                                        ? 'Stop Live'
                                        : 'Live Stream',
                                  ),
                                ),
                              ),
                            ],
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

  Widget _infoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFF5F6368), fontSize: 14),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF111418),
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
