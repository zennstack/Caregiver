import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'providers/app_provider.dart';
import 'services/auth_service.dart';
import 'services/device_service.dart';
import 'services/notification_service.dart';
import 'theme/app_theme.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/pair_device_screen.dart';
import 'package:flutter/foundation.dart';
import 'firebase_options.dart';


void main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    
    // On Web, Firebase needs options unless they are in index.html
    // If they are missing, this might throw. We catch it to allow the app to show an error or at least boot.
    await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);

    
    // Notification service might have platform-specific issues
    await NotificationService.instance.initialize();
    
    runApp(const SmartStickApp());
  } catch (e, stack) {
    debugPrint('FATAL ERROR DURING STARTUP: $e');
    debugPrint(stack.toString());
    
    // Attempt to run the app anyway so the user sees something (or at least the error is logged)
    runApp(MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 48),
                const SizedBox(height: 16),
                const Text('Failed to initialize app', 
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(e.toString(), textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 24),
                const Text('Check your Firebase configuration and platform-specific setup.',
                  textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    ));
  }
}

class SmartStickApp extends StatelessWidget {
  const SmartStickApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppProvider(
        authService: AuthService(),
        deviceService: DeviceService(),
      ),
      child: MaterialApp(
        title: 'SmartStick Caregiver Companion',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.dark,
        home: const _AppRouter(),
      ),
    );
  }
}

class _AppRouter extends StatelessWidget {
  const _AppRouter();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    if (!provider.isSignedIn) {
      return const LoginScreen();
    }

    // BYPASS PAIRING: Commented out to allow testing app features without a paired device
    // if (!(provider.caregiver?.hasPairedDevice ?? false)) {
    //   return const PairDeviceScreen();
    // }

    return const HomeScreen();
  }
}
