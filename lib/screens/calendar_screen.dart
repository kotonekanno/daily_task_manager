import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../providers/task_provider.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({Key? key}) : super(key: key);
  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focused = DateTime.now();
  DateTime? _selected;

  @override
  Widget build(BuildContext context) {
    final tp = Provider.of<TaskProvider>(context);
    return Scaffold(
      appBar: AppBar(title: Text('Calendar')),
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2000, 1, 1),
            lastDay: DateTime.utc(2100, 12, 31),
            focusedDay: _focused,
            selectedDayPredicate: (d) => isSameDay(d, _selected),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selected = selectedDay;
                _focused = focusedDay;
              });
              // navigate to home with selected date
              Navigator.pop(context);
              // caller HomeScreen will update displayedDate if desired; for now, we set provider.selectedDate (if implemented)
            },
            calendarBuilders: CalendarBuilders(
              markerBuilder: (context, date, events) {
                final key = _format(date);
                if (tp.calendarAssignments.containsKey(key)) {
                  return Positioned(
                    right: 1,
                    bottom: 1,
                    child: Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.blue)),
                  );
                }
                return SizedBox.shrink();
              },
            ),
            onPageChanged: (focusedDay) => _focused = focusedDay,
          ),
          Divider(),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              _selected == null ? 'Select a date to assign task set' : DateFormat.yMMMMd().format(_selected!),
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                for (var set in tp.taskSets)
                  ListTile(
                    title: Text(set.name),
                    subtitle: Text('${set.taskTitles.length} tasks'),
                    trailing: ElevatedButton(
                      child: Text('Assign'),
                      onPressed: _selected == null
                          ? null
                          : () {
                              final dateKey = _format(_selected!);
                              tp.assignTaskSetToDate(dateKey, set.id);
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Assigned ${set.name} to $dateKey')));
                            },
                    ),
                  )
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _format(DateTime d) => '${d.year.toString().padLeft(4,'0')}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';
}
