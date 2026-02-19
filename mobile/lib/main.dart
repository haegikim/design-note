import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/providers.dart';
import 'features/auth/presentation/sign_in_screen.dart';
import 'features/journal/presentation/journal_form_screen.dart';
import 'features/explore/presentation/explore_screen.dart';
import 'features/reminder/reminder_service.dart';
import 'features/reminder/reminder_settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Isar
  final isar = await initIsar();
  final prefs = await SharedPreferences.getInstance();
  final reminderService = ReminderService(
    prefs: prefs,
    scheduler: LocalReminderScheduler(FlutterLocalNotificationsPlugin()),
  );
  await reminderService.scheduleFromSavedTime();

  runApp(
    ProviderScope(
      overrides: [
        isarProvider.overrideWithValue(isar),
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
        primarySwatch: Colors.blue,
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
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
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
