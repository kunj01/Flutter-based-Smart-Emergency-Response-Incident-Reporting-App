// HOW TO RUN THIS APP IN VS CODE:
// --------------------------------
// Step 1: Install Flutter SDK from https://flutter.dev/docs/get-started/install
// Step 2: Add Flutter to your PATH environment variable
// Step 3: Open this project folder in VS Code
// Step 4: Install VS Code Extension: "Dart" and "Flutter" by Dart Code
// Step 5: Open terminal in VS Code and run:
//            flutter pub get
// Step 6: Then run:
//            flutter run -d chrome
//         OR press F5 and select "Flutter Web (Chrome)"
// Step 7: The app opens in your Chrome browser automatically

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/models/incident_model.dart';
import 'core/providers/incident_provider.dart';
import 'core/providers/connectivity_provider.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/main_navigation.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive for web (hive_flutter handles web storage automatically)
  await Hive.initFlutter();

  // Register Hive adapters
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(IncidentAdapter());
  }

  // Open Hive boxes
  await Hive.openBox<Incident>('incidents');

  runApp(const EmergencyApp());
}

class EmergencyApp extends StatelessWidget {
  const EmergencyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ConnectivityProvider()),
        ChangeNotifierProxyProvider<ConnectivityProvider, IncidentProvider>(
          create: (context) => IncidentProvider(
            connectivityProvider: context.read<ConnectivityProvider>(),
          ),
          update: (context, connectivity, previous) =>
              previous ?? IncidentProvider(connectivityProvider: connectivity),
        ),
      ],
      child: MaterialApp(
        title: 'Emergency & Incident Reporting',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const AppRoot(),
      ),
    );
  }
}

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    final provider = context.read<IncidentProvider>();
    await provider.loadIncidents();
    await _seedDataIfNeeded(provider);
    if (mounted) {
      setState(() => _initialized = true);
    }
  }

  Future<void> _seedDataIfNeeded(IncidentProvider provider) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final hasSeeded = prefs.getBool('has_seeded') ?? false;
      if (!hasSeeded) {
        await provider.seedSampleData();
        await prefs.setBool('has_seeded', true);
      }
    } catch (e) {
      debugPrint('Seed error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return Scaffold(
        backgroundColor: AppTheme.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.primaryAccent, Color(0xFF6366F1)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.shield_rounded, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 24),
              Text(
                'Emergency & Incident Reporting',
                style: AppTheme.headingStyle.copyWith(fontSize: 20),
              ),
              const SizedBox(height: 16),
              const CircularProgressIndicator(color: AppTheme.primaryAccent),
            ],
          ),
        ),
      );
    }

    // Wrap in a Center + ConstrainedBox to simulate a 430px mobile screen
    return Scaffold(
      backgroundColor: const Color(0xFF050810),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: const MainNavigation(),
        ),
      ),
    );
  }
}
