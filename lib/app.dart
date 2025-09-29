import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/task_provider.dart';
import 'screens/home_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/settings_screen.dart';
import 'widgets/footer.dart';

class DailyTaskManager extends StatelessWidget {
  const DailyTaskManager({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) =>TaskProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Daily Task Manager',
        theme: ThemeData(
          primarySwatch: Colors.red,
        ),
        home: const MyStatefulWidget(),
      ),
    );
  }
}

class MyStatefulWidget extends StatefulWidget {
  const MyStatefulWidget({super.key});

  @override
  State<MyStatefulWidget> createState() => _MyStatefulWidgetState();
}

class _MyStatefulWidgetState extends State<MyStatefulWidget> {
  final List<Widget> _screens = const [
    HomeScreen(),
    CalendarScreen(),
    SettingsScreen(),
  ];

  int _selectionIndex = 0;
  
  @override
  void initState() {
    super.initState();
    _loadDefaultWords();
  }

  void _loadDefaultWords() {
    context.read<TaskProvider>();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectionIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectionIndex],
      bottomNavigationBar: Footer(
        currentIndex: _selectionIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}
