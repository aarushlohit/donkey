import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:donkey/firebase_options.dart';

import 'package:donkey/core/theme/app_theme.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/core/services/notification_service.dart';
import 'package:donkey/core/services/native_alarm_service.dart';

import 'package:donkey/features/auth/data/auth_repository.dart';
import 'package:donkey/features/tasks/data/task_repository.dart';
import 'package:donkey/features/pairing/data/pairing_repository.dart';
import 'package:donkey/features/controller/domain/services/controller_service.dart';

import 'package:donkey/features/auth/presentation/screens/signup_screen.dart';
import 'package:donkey/features/auth/presentation/screens/login_screen.dart';
import 'package:donkey/features/splash/presentation/screens/splash_screen.dart';
import 'package:donkey/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:donkey/features/dashboard/presentation/screens/companion_home_screen.dart';
import 'package:donkey/features/tasks/presentation/screens/create_task_sheet.dart';
import 'package:donkey/features/schedule/presentation/screens/schedule_screen.dart';
import 'package:donkey/features/pairing/presentation/screens/circle_screen.dart';
import 'package:donkey/features/settings/presentation/screens/settings_screen.dart';
import 'package:donkey/features/alarms/presentation/screens/alarm_screen.dart';
import 'package:donkey/shared/widgets/donkey_bottom_nav.dart';

import 'package:donkey/features/notifications/data/notification_repository.dart';
import 'package:donkey/features/safety/services/advanced_sos_service.dart';
import 'package:donkey/features/safety/presentation/widgets/sos_overlay.dart';
import 'package:donkey/features/notifications/presentation/screens/incoming_message_screen.dart';
import 'package:donkey/core/services/notification_actions.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:donkey/features/safety/services/device_status_service.dart';
import 'package:donkey/features/safety/services/safety_location_service.dart';
import 'package:donkey/features/safety/services/voice_care_service.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint("Firebase init note: $e");
  }

  await NotificationService().initialize(
    onActionSelected: (taskId, action) {
      if (taskId.isNotEmpty) {
        appNavigatorKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => AlarmScreen(taskId: taskId),
          ),
        );

      }
    },
  );

  NotificationService().onShowPopup = (data) {
    appNavigatorKey.currentState?.push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => IncomingMessageScreen(data: data),
      ),
    );
  };

  runApp(const DonkeyApp());
}

class DonkeyApp extends StatelessWidget {
  const DonkeyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthRepository()),
        ChangeNotifierProxyProvider<AuthRepository, TaskRepository>(
          create: (_) => TaskRepository(),
          update: (_, auth, taskRepo) {
            final repo = taskRepo ?? TaskRepository();
            repo.updateUserId(auth.currentUser?.id ?? "demo_user");
            // Background notification buttons need to know who is signed in.
            SharedPreferences.getInstance().then((p) {
              final id = auth.currentUser?.id;
              if (id != null && id.isNotEmpty) {
                p.setString(kPrefUserId, id);
                p.setString(kPrefUserName, auth.currentUser?.displayName ?? '');
              } else {
                p.remove(kPrefUserId);
              }
            });
            return repo;
          },
        ),
        ChangeNotifierProxyProvider<AuthRepository, NotificationRepository>(
          create: (_) => NotificationRepository(),
          update: (_, auth, notifRepo) {
            final repo = notifRepo ?? NotificationRepository();
            repo.updateUserId(auth.currentUser?.id ?? "demo_user");
            return repo;
          },
        ),
        ChangeNotifierProxyProvider<AuthRepository, PairingRepository>(
          create: (_) => PairingRepository(),
          update: (_, auth, pairingRepo) {
            final repo = pairingRepo ?? PairingRepository();
            repo.updateUser(
              userId: auth.currentUser?.id ?? "demo_user",
              userName: auth.currentUser?.displayName ?? "Donkey User",
            );
            return repo;
          },
        ),
        ChangeNotifierProvider(create: (_) => AdvancedSosService()),
        ChangeNotifierProxyProvider<AuthRepository, DeviceStatusService>(
          lazy: false,
          create: (_) => DeviceStatusService(),
          update: (_, auth, deviceStatus) {
            final service = deviceStatus ?? DeviceStatusService();
            final id = auth.currentUser?.id;
            if (auth.isAuthenticated && id != null && id.isNotEmpty) {
              service.startSyncing(id);
              NativeAlarmService().startKeepAlive();
            } else {
              service.stopSyncing();
              NativeAlarmService().stopKeepAlive();
            }
            return service;
          },
        ),
        ChangeNotifierProxyProvider<AuthRepository, SafetyLocationService>(
          lazy: false,
          create: (_) => SafetyLocationService(),
          update: (_, auth, location) {
            final service = location ?? SafetyLocationService();
            final id = auth.currentUser?.id;
            if (auth.isAuthenticated && id != null) service.resumeIfActive(id);
            return service;
          },
        ),
        ChangeNotifierProvider(create: (_) => VoiceCareService()),
        ProxyProvider<PairingRepository, ControllerService>(
          update: (_, pairingRepo, _) => ControllerService(
            pairingRepo: pairingRepo,
          ),
        ),
      ],
      child: MaterialApp(
        navigatorKey: appNavigatorKey,
        title: 'DONKEY',
        debugShowCheckedModeBanner: false,
        builder: (context, child) => SosOverlay(child: child ?? const SizedBox.shrink()),
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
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

enum UnauthenticatedStage { splash, signup, login }

class _AppFlowRootState extends State<AppFlowRoot> {
  UnauthenticatedStage _unauthStage = UnauthenticatedStage.splash;
  StreamSubscription<String>? _alarmSubscription;

  @override
  void initState() {
    super.initState();
    _initAlarmListeners();
  }

  @override
  void dispose() {
    _alarmSubscription?.cancel();
    super.dispose();
  }

  void _initAlarmListeners() {
    _alarmSubscription = NativeAlarmService().onAlarmTriggered.listen((taskId) {
      if (taskId.isNotEmpty) {
        appNavigatorKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => AlarmScreen(taskId: taskId),
          ),
        );
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final launch = await NotificationService().launchResponse();
      final launchData = NotificationActionHandler.decode(launch?.payload);
      final launchKind = launchData?['kind'] as String?;
      if (launchData != null && launchKind != null && launchKind != NotificationKind.reminder) {
        NotificationService().onShowPopup?.call(launchData);
      }
      final initialTaskId = await NativeAlarmService().getInitialAlarmPayload();
      if (initialTaskId != null && initialTaskId.isNotEmpty) {
        appNavigatorKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => AlarmScreen(taskId: initialTaskId),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authRepo = context.watch<AuthRepository>();

    if (authRepo.isLoading) {
      return SplashScreen(
        onSignUp: () {},
        onLogin: () {},
      );
    }

    if (!authRepo.isAuthenticated) {
      return PopScope(
        canPop: _unauthStage == UnauthenticatedStage.splash,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          if (_unauthStage != UnauthenticatedStage.splash) {
            setState(() {
              _unauthStage = UnauthenticatedStage.splash;
            });
          }
        },
        child: Builder(
          builder: (context) {
            switch (_unauthStage) {
              case UnauthenticatedStage.splash:
                return SplashScreen(
                  onSignUp: () {
                    setState(() {
                      _unauthStage = UnauthenticatedStage.signup;
                    });
                  },
                  onLogin: () {
                    setState(() {
                      _unauthStage = UnauthenticatedStage.login;
                    });
                  },
                );
              case UnauthenticatedStage.signup:
                return SignupScreen(
                  onLoginTap: () {
                    setState(() {
                      _unauthStage = UnauthenticatedStage.login;
                    });
                  },
                  onSignupSuccess: () {
                    // State machine automatically switches to Onboarding once auth succeeds
                  },
                );
              case UnauthenticatedStage.login:
                return LoginScreen(
                  onSignUpTap: () {
                    setState(() {
                      _unauthStage = UnauthenticatedStage.signup;
                    });
                  },
                  onLoginSuccess: () {
                    // State machine automatically switches to Onboarding or Home based on profile
                  },
                );
            }
          },
        ),
      );
    }

    // User is Authenticated
    final currentUser = authRepo.currentUser!;
    if (!currentUser.hasCompletedOnboarding) {
      return OnboardingScreen(
        onComplete: () {
          // Completed onboarding; authRepo is updated and UI rebuilds to MainNavigationShell
        },
      );
    }

    return const MainNavigationShell();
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
        onOpenSchedule: () => setState(() => _currentIndex = 1),
        onNavigateTab: (idx) {
          final targetIdx = idx > 1 ? idx - 1 : idx;
          setState(() => _currentIndex = targetIdx.clamp(0, 3));
        },
      ),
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
                  selectedIndex: _currentIndex,
                  onDestinationSelected: (index) {
                    setState(() => _currentIndex = index);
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
                Expanded(child: screens[_currentIndex]),
              ],
            ),
          );
        }

        return Scaffold(
          extendBody: true,
          body: screens[_currentIndex],
          bottomNavigationBar: DonkeyBottomNav(
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() => _currentIndex = index);
            },
          ),
        );
      },
    );
  }
}
