import 'package:flutter/material.dart';
import 'package:flutter_native_learning/features/api/presentation/screens/api_screen.dart';
import 'package:flutter_native_learning/features/battery/presentation/screens/battery_screen.dart';
import 'package:flutter_native_learning/features/flashlight/presentation/screens/flashlight_screen.dart';
import 'package:flutter_native_learning/features/location/presentation/screens/location_screen.dart';
import 'package:flutter_native_learning/features/sensors/presentation/screens/sensor_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF06B067)),
        useMaterial3: true,
      ),
      home: const NativeHomeShell(),
    );
  }
}

class NativeHomeShell extends StatefulWidget {
  const NativeHomeShell({super.key});

  @override
  State<NativeHomeShell> createState() => _NativeHomeShellState();
}

class _NativeHomeShellState extends State<NativeHomeShell> {
  int _selectedIndex = 0;

  static const List<Widget> _screens = [
    BatteryScreen(),
    FlashlightScreen(),
    LocationScreen(),
    SensorScreen(),
    ApiScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.battery_std_rounded),
            label: 'Battery',
          ),
          NavigationDestination(
            icon: Icon(Icons.flashlight_on_rounded),
            label: 'Flash',
          ),
          NavigationDestination(
            icon: Icon(Icons.location_on_rounded),
            label: 'Location',
          ),
          NavigationDestination(
            icon: Icon(Icons.sensors_rounded),
            label: 'Sensors',
          ),
          NavigationDestination(
            icon: Icon(Icons.cloud_outlined),
            label: 'API',
          ),
        ],
      ),
    );
  }
}
