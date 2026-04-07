import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'providers/theme_provider.dart';
import 'screens/dashboard_screen.dart';
import 'screens/request_blood_screen.dart';
import 'screens/donor_registration_screen.dart';
import 'screens/donor_calendar_screen.dart';
import 'screens/active_requests_screen.dart';
import 'screens/donor_login_screen.dart';
import 'screens/donor_dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase initialization failed or missing options: $e');
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const BloodDonationApp(),
    ),
  );
}

class BloodDonationApp extends StatelessWidget {
  const BloodDonationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'Give Blood Give Hope',
          theme: themeProvider.currentTheme,
          debugShowCheckedModeBanner: false,
          initialRoute: '/',
          onGenerateRoute: (settings) {
            if (settings.name == '/calendar') {
              final args = settings.arguments as Map<String, String>?;
              return MaterialPageRoute(
                builder: (context) => DonorCalendarScreen(
                  phone: args?['phone'] ?? '',
                  pinHash: args?['pinHash'] ?? '',
                ),
              );
            }
            if (settings.name == '/requests') {
              final donorId = settings.arguments as String?;
              return MaterialPageRoute(
                builder: (context) => ActiveRequestsScreen(
                  donorId: donorId ?? '',
                ),
              );
            }
            if (settings.name == '/donor_dashboard') {
              final donorId = settings.arguments as String?;
              return MaterialPageRoute(
                builder: (context) => DonorDashboardScreen(
                  donorId: donorId ?? '',
                ),
              );
            }
            return null;
          },
          routes: {
            '/': (context) => const DashboardScreen(),
            '/request': (context) => const RequestBloodScreen(),
            '/register': (context) => const DonorRegistrationScreen(),
            '/login': (context) => const DonorLoginScreen(),
          },
        );
      },
    );
  }
}
