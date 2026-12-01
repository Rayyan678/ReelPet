import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/focus/focus_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/pet/pet_home_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/statistics/statistics_screen.dart';
import 'services/pet_engine_service.dart';
import 'services/reelpet_bridge_service.dart';
import 'services/resistance_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ReelPetApp());
}

class ReelPetApp extends StatefulWidget {
  const ReelPetApp({super.key});

  @override
  State<ReelPetApp> createState() => _ReelPetAppState();
}

class _ReelPetAppState extends State<ReelPetApp> {
  bool _isLoading = true;
  bool _hasCompletedOnboarding = false;

  @override
  void initState() {
    super.initState();
    _checkOnboarding();
  }

  Future<void> _checkOnboarding() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final completed = prefs.getBool('has_completed_onboarding') ?? false;
      if (mounted) {
        setState(() {
          _hasCompletedOnboarding = completed;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _onFinishOnboarding() {
    setState(() {
      _hasCompletedOnboarding = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ReelPetBridgeService>(
          create: (_) => ReelPetBridgeService(),
        ),
        ChangeNotifierProxyProvider<ReelPetBridgeService, PetEngineService>(
          create: (context) => PetEngineService(
            bridgeService: Provider.of<ReelPetBridgeService>(context, listen: false),
          ),
          update: (_, bridge, petEngine) =>
              petEngine ?? PetEngineService(bridgeService: bridge),
        ),
        ChangeNotifierProxyProvider2<ReelPetBridgeService, PetEngineService, ResistanceService>(
          create: (context) => ResistanceService(
            bridgeService: Provider.of<ReelPetBridgeService>(context, listen: false),
            petEngine: Provider.of<PetEngineService>(context, listen: false),
          ),
          update: (_, bridge, petEngine, resistance) =>
              resistance ??
              ResistanceService(
                bridgeService: bridge,
                petEngine: petEngine,
              ),
        ),
      ],
      child: MaterialApp(
        title: 'ReelPet',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: _isLoading
            ? const Scaffold(
                backgroundColor: AppColors.backgroundDark,
                body: Center(
                  child: CircularProgressIndicator(color: AppColors.primaryLight),
                ),
              )
            : (!_hasCompletedOnboarding
                ? OnboardingScreen(onFinish: _onFinishOnboarding)
                : const MainPetNavigation()),
      ),
    );
  }
}

class MainPetNavigation extends StatefulWidget {
  const MainPetNavigation({super.key});

  @override
  State<MainPetNavigation> createState() => _MainPetNavigationState();
}

class _MainPetNavigationState extends State<MainPetNavigation> {
  int _currentIndex = 0;

  void _navigateToTab(int index) {
    if (index >= 0 && index < 5) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(
        onNavigateToFocus: () => _navigateToTab(3),
        onNavigateToStats: () => _navigateToTab(1),
      ),
      const StatisticsScreen(),
      const PetHomeScreen(),
      const FocusScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          for (var i = 0; i < screens.length; i++)
            TickerMode(enabled: i == _currentIndex, child: screens[i]),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.borderDark, width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _navigateToTab,
          selectedItemColor: AppColors.primaryLight,
          unselectedItemColor: AppColors.textMutedDark,
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.surfaceDark,
          selectedFontSize: 11,
          unselectedFontSize: 11,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart_outlined),
              activeIcon: Icon(Icons.bar_chart_rounded),
              label: 'Stats',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.pets_outlined),
              activeIcon: Icon(Icons.pets_rounded),
              label: 'Pet',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.hourglass_empty_outlined),
              activeIcon: Icon(Icons.hourglass_full_rounded),
              label: 'Focus',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.tune_outlined),
              activeIcon: Icon(Icons.tune_rounded),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
