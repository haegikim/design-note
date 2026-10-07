import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/providers.dart';
import 'features/auth/presentation/sign_in_screen.dart';
import 'features/daily_drop/presentation/daily_drop_screen.dart';
import 'features/journal/presentation/journal_form_screen.dart';
import 'features/explore/presentation/explore_screen.dart';
import 'features/reminder/reminder_service.dart';
import 'features/reminder/reminder_settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Isar safely
  final isar = await initIsar();
  final prefs = await SharedPreferences.getInstance();

  final ReminderScheduler scheduler = (kIsWeb || (defaultTargetPlatform != TargetPlatform.android && defaultTargetPlatform != TargetPlatform.iOS))
      ? NoopReminderScheduler()
      : LocalReminderScheduler(FlutterLocalNotificationsPlugin());

  final reminderService = ReminderService(
    prefs: prefs,
    scheduler: scheduler,
  );
  
  if (!kIsWeb) {
    try {
      await reminderService.scheduleFromSavedTime();
    } catch (_) {}
  }

  runApp(
    ProviderScope(
      overrides: [
        if (isar != null) isarProvider.overrideWithValue(isar),
      ],
      child: DesignNoteApp(reminderService: reminderService),
    ),
  );
}


class DesignNoteApp extends ConsumerWidget {
  final ReminderService reminderService;

  const DesignNoteApp({super.key, required this.reminderService});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final token = ref.watch(authTokenProvider);
    return MaterialApp(
      title: 'Design Note',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E293B),
          primary: const Color(0xFF1E293B),
          secondary: const Color(0xFF4F46E5),
        ),
        useMaterial3: true,
      ),
      home: token == null
          ? SignInScreen(
              onSignedIn: () {},
            )
          : MainNavigation(reminderService: reminderService),
    );
  }
}

class MainNavigation extends StatefulWidget {
  final ReminderService reminderService;

  const MainNavigation({super.key, required this.reminderService});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  late final List<Widget> _screens = [
    const DailyDropScreen(),
    const JournalFormScreen(),
    const ExploreScreen(),
    ReminderSettingsScreen(reminderService: widget.reminderService),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF1E293B),
        unselectedItemColor: const Color(0xFF94A3B8),
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.auto_awesome),
            label: "Today's Look",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.edit_note),
            label: 'Journal',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.explore),
            label: 'Explore',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_active_outlined),
            label: 'Reminder',
          ),
        ],
      ),
    );
  }
}

