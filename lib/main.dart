import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'services/forza_udp_service.dart';
import 'screens/connection_screen.dart';
import 'screens/speedometer_screen.dart';
import 'screens/telemetry_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Force landscape on phones; tablets will auto-rotate
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Immersive mode — hide status + nav bars while driving
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  runApp(
    ChangeNotifierProvider(
      create: (_) => ForzaUdpService(),
      child: const ForzaApp(),
    ),
  );
}

class ForzaApp extends StatelessWidget {
  const ForzaApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Forza Dashboard — AMG ONE',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness:    Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF050508),
          colorScheme: const ColorScheme.dark(
            primary:    Color(0xFFE84020),
            secondary:  Color(0xFF00C87A),
            surface:    Color(0xFF0D0D15),
          ),
          fontFamily: 'monospace',
          useMaterial3: true,
        ),
        home: const _RootNav(),
      );
}

class _RootNav extends StatefulWidget {
  const _RootNav();

  @override
  State<_RootNav> createState() => _RootNavState();
}

class _RootNavState extends State<_RootNav> {
  int _tab = 1; // default: velocímetro

  static const _tabs = [
    ConnectionScreen(),
    SpeedometerScreen(),
    TelemetryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final svc = context.watch<ForzaUdpService>();

    return Scaffold(
      backgroundColor: const Color(0xFF050508),
      body: IndexedStack(index: _tab, children: _tabs),
      bottomNavigationBar: NavigationBar(
        backgroundColor:  const Color(0xFF07070C),
        indicatorColor:   const Color(0xFFE84020).withOpacity(0.18),
        selectedIndex:    _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.wifi_off,
                color: svc.connected
                    ? const Color(0xFF00C87A)
                    : const Color(0xFF505065)),
            selectedIcon: Icon(Icons.wifi,
                color: svc.connected
                    ? const Color(0xFF00C87A)
                    : const Color(0xFFE84020)),
            label: 'Conexión',
          ),
          const NavigationDestination(
            icon: Icon(Icons.speed_outlined,
                color: Color(0xFF505065)),
            selectedIcon: Icon(Icons.speed,
                color: Color(0xFFE84020)),
            label: 'Velocímetro',
          ),
          const NavigationDestination(
            icon: Icon(Icons.analytics_outlined,
                color: Color(0xFF505065)),
            selectedIcon: Icon(Icons.analytics,
                color: Color(0xFFE84020)),
            label: 'Telemetría',
          ),
        ],
      ),
    );
  }
}
