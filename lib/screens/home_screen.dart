import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/task_provider.dart';
import '../widgets/task_item.dart';
import '../models/recurrence.dart';
import 'calendar_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late DateTime displayedDate;

  @override
  void initState() {
    super.initState();
    displayedDate = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TaskProvider>(context, listen: false);
    provider.ensureDefaultSets();

    return Scaffold(
      appBar: AppBar(
        title: Text('Daily Task Manager'),
        actions: [
          IconButton(
            icon: Icon(Icons.calendar_today),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => CalendarScreen()));
            },
          ),
          IconButton(
            icon: Icon(Icons.settings),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => SettingsScreen()));
            },
          ),
        ],
      ),
      body: Consumer<TaskProvider>(
        builder: (context, tp, _) {
          final tasks = tp.tasksForDate(displayedDate);
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.chevron_left),
                      onPressed: () {
                        setState(() {
                          displayedDate = displayedDate.subtract(Duration(days: 1));
                        });
                      },
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          DateFormat.yMMMMEEEEd().format(displayedDate),
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.chevron_right),
                      onPressed: () {
                        setState(() {
                          displayedDate = displayedDate.add(Duration(days: 1));
                        });
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: tasks.length,
                  itemBuilder: (context, i) {
                    final t = tasks[i];
                    return TaskItem(
                      task: t,
                      onToggle: () {
                        // If the task is a cloned instance (id contains ::date), we don't persist toggle globally.
                        if (t.id.contains('::')) {
                          // For simplicity, we won't persist toggles for generated tasks.
                          // But UI will update if we mark done locally by making a transient state — here we just show a dialog.
                          showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: Text('Notice'),
                              content: Text('This is a generated task (recurrence or set). Marking done will not persist.'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(context), child: Text('OK')),
                              ],
                            ),
                          );
                        } else {
                          tp.toggleDone(t.id, displayedDate);
                        }
                      },
                      onDelete: () {
                        if (t.id.contains('::')) {
                          // generated -> cannot delete (user should delete template)
                          showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: Text('Notice'),
                              content: Text('This task is generated from recurrence or task set. Delete the template from Settings if you want it removed.'),
                              actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('OK'))],
                            ),
                          );
                        } else {
                          tp.deleteTask(t.id);
                        }
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () => _showAddDialog(context),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    bool recurrenceWeekly = false;
    List<bool> weekdaySelected = List.filled(7, false);
    bool isRecurring = false;

    showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(builder: (context, setStateSB) {
          return AlertDialog(
            title: Text('Add Task'),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(controller: titleCtrl, decoration: InputDecoration(labelText: 'Title')),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Checkbox(
                          value: isRecurring,
                          onChanged: (v) => setStateSB(() => isRecurring = v ?? false)),
                      Text('Recurring'),
                    ],
                  ),
                  if (isRecurring) ...[
                    Text('Weekly weekdays'),
                    Wrap(
                      spacing: 4,
                      children: List.generate(7, (i) {
                        final label = DateTime(2020, 1, 6 + i); // Mon..Sun
                        return FilterChip(
                          label: Text(['Mon','Tue','Wed','Thu','Fri','Sat','Sun'][i]),
                          selected: weekdaySelected[i],
                          onSelected: (s) => setStateSB(() => weekdaySelected[i] = s),
                        );
                      }),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
              TextButton(
                onPressed: () {
                  final title = titleCtrl.text.trim();
                  if (title.isEmpty) return;
                  final provider = Provider.of<TaskProvider>(context, listen: false);
                  if (isRecurring) {
                    final selectedWeekdays = <int>[];
                    for (int i = 0; i < 7; i++) {
                      if (weekdaySelected[i]) selectedWeekdays.add(i + 1); // 1..7
                    }
                    if (selectedWeekdays.isNotEmpty) {
                      provider.addRecurringTask(title, Recurrence.weekly(selectedWeekdays));
                    } else {
                      // fallback: add as daily for today
                      provider.addDailyTask(title, provider.selectedDate ?? DateTime.now());
                    }
                  } else {
                    provider.addDailyTask(title, provider.selectedDate ?? DateTime.now());
                  }
                  Navigator.pop(context);
                },
                child: Text('Add'),
              ),
            ],
          );
        });
      },
    );
  }
}
