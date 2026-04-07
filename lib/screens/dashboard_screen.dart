import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../utils/constants.dart';
import '../widgets/dashboard_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      tooltip: 'Change Color Theme',
                      icon: const Icon(Icons.palette),
                      onPressed: () {
                        final provider = Provider.of<ThemeProvider>(context, listen: false);
                        int next = (provider.colorIndex + 1) % appPaletteSeeds.length;
                        provider.setColorIndex(next);
                      },
                    ),
                    IconButton(
                      tooltip: 'Toggle Dark Mode',
                      icon: Icon(
                        Provider.of<ThemeProvider>(context).isDarkMode 
                          ? Icons.light_mode 
                          : Icons.dark_mode
                      ),
                      onPressed: () {
                        Provider.of<ThemeProvider>(context, listen: false).toggleTheme();
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // SECTION A: App Header
              Text(
                'Give Blood Give Hope',
                textAlign: TextAlign.center,
                style: AppTextStyles.appTitle.copyWith(color: Theme.of(context).colorScheme.primary),
              ),
              const Text(
                'by Himadry CSE REC',
                textAlign: TextAlign.center,
                style: AppTextStyles.developerName,
              ),
              const SizedBox(height: 24),
              
              // SECTION B: Dashboard Cards
              DashboardCard(
                title: '🩸 Request for Blood',
                subtitle: 'Find a donor near you',
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                titleColor: Theme.of(context).colorScheme.onPrimaryContainer,
                onTap: () {
                  Navigator.pushNamed(context, '/request');
                },
              ),
              DashboardCard(
                title: '💉 Register as Donor',
                subtitle: 'Help save lives today',
                backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
                titleColor: Theme.of(context).colorScheme.onSecondaryContainer,
                onTap: () {
                  Navigator.pushNamed(context, '/register');
                },
              ),
              DashboardCard(
                title: '🔐 Login as Donor',
                subtitle: 'Manage requests & calendar',
                backgroundColor: Theme.of(context).colorScheme.tertiaryContainer,
                titleColor: Theme.of(context).colorScheme.onTertiaryContainer,
                onTap: () {
                  Navigator.pushNamed(context, '/login');
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
