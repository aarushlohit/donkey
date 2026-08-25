import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:donkey/firebase_options.dart';

import 'package:donkey/core/theme/app_theme.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/core/services/notification_service.dart';

import 'package:donkey/features/auth/data/auth_repository.dart';
import 'package:donkey/features/tasks/data/task_repository.dart';
import 'package:donkey/features/pairing/data/pairing_repository.dart';
import 'package:donkey/features/controller/domain/services/controller_service.dart';

import 'package:donkey/features/splash/presentation/screens/splash_screen.dart';
import 'package:donkey/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:donkey/features/dashboard/presentation/screens/companion_home_screen.dart';
import 'package:donkey/features/tasks/presentation/screens/create_task_sheet.dart';
import 'package:donkey/features/schedule/presentation/screens/schedule_screen.dart';
import 'package:donkey/features/pairing/presentation/screens/circle_screen.dart';
import 'package:donkey/features/settings/presentation/screens/settings_screen.dart';
import 'package:donkey/shared/widgets/donkey_bottom_nav.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint("Firebase init note: $e");
  }

  await NotificationService().initialize();

  runApp(const DonkeyApp());
}

class DonkeyApp extends StatelessWidget {
  const DonkeyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthRepository()),
        ChangeNotifierProvider(create: (_) => TaskRepository()),
        ChangeNotifierProvider(create: (_) => PairingRepository()),
        Provider(create: (ctx) => ControllerService(
          pairingRepo: Provider.of<PairingRepository>(ctx, listen: false),
        )),
      ],
      child: MaterialApp(
        title: 'DONKEY',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: const AppFlowRoot(),
      ),
    );
  }
}

class AppFlowRoot extends StatefulWidget {
  const AppFlowRoot({super.key});

  @override
  State<AppFlowRoot> createState() => _AppFlowRootState();
}

enum AppStage { splash, onboarding, mainShell }

class _AppFlowRootState extends State<AppFlowRoot> {
  AppStage _stage = AppStage.splash;

  @override
  Widget build(BuildContext context) {
    switch (_stage) {
      case AppStage.splash:
        return SplashScreen(
          onFinish: () {
            setState(() {
              _stage = AppStage.onboarding;
            });
          },
        );
      case AppStage.onboarding:
        return OnboardingScreen(
          onComplete: () {
            setState(() {
              _stage = AppStage.mainShell;
            });
          },
        );
      case AppStage.mainShell:
        return const MainNavigationShell();
    }
  }
}

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _currentIndex = 0;

  void _openCreateTaskSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const CreateTaskSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      CompanionHomeScreen(
        onOpenCreateTask: _openCreateTaskSheet,
        onOpenSchedule: () => setState(() => _currentIndex = 2),
      ),
      const SizedBox.shrink(),
      ScheduleScreen(
        onOpenCreateTask: _openCreateTaskSheet,
      ),
      const CircleScreen(),
      const SettingsScreen(),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 900;

        if (isDesktop) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _currentIndex == 1 ? 0 : _currentIndex,
                  onDestinationSelected: (index) {
                    if (index == 1) {
                      _openCreateTaskSheet();
                    } else {
                      setState(() => _currentIndex = index);
                    }
                  },
                  labelType: NavigationRailLabelType.all,
                  backgroundColor: AppColors.ivorySurface,
                  selectedIconTheme: const IconThemeData(color: AppColors.donkeyBlue),
                  selectedLabelTextStyle: const TextStyle(color: AppColors.donkeyBlue, fontWeight: FontWeight.bold),
                  unselectedIconTheme: const IconThemeData(color: AppColors.warmBrownLight),
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                    child: CircleAvatar(
                      backgroundColor: AppColors.donkeyBlueLight,
                      child: Image.asset("assets/icons/app_icon.png"),
                    ),
                  ),
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home_rounded),
                      label: Text("Home"),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.add_circle_outline_rounded),
                      selectedIcon: Icon(Icons.add_circle_rounded),
                      label: Text("Add"),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.calendar_month_outlined),
                      selectedIcon: Icon(Icons.calendar_month_rounded),
                      label: Text("Schedule"),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.pets_outlined),
                      selectedIcon: Icon(Icons.pets_rounded),
                      label: Text("Circle"),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.settings_outlined),
                      selectedIcon: Icon(Icons.settings_rounded),
                      label: Text("Settings"),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1, color: AppColors.borderSoft),
                Expanded(child: screens[_currentIndex == 1 ? 0 : _currentIndex]),
              ],
            ),
          );
        }

        return Scaffold(
          body: screens[_currentIndex == 1 ? 0 : _currentIndex],
          bottomNavigationBar: DonkeyBottomNav(
            currentIndex: _currentIndex == 1 ? 0 : _currentIndex,
            onTap: (index) {
              if (index == 1) {
                _openCreateTaskSheet();
              } else {
                setState(() => _currentIndex = index);
              }
            },
          ),
        );
      },
    );
  }
}
