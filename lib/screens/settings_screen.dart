import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../providers/task_provider.dart';
import '../models/task_set.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _nameCtrl = TextEditingController();
  final _taskCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final tp = Provider.of<TaskProvider>(context);
    return Scaffold(
      appBar: AppBar(title: Text('Settings')),
      body: Column(
        children: [
          ListTile(title: Text('Task Sets'), subtitle: Text('Create sets like "Work day" or "Holiday"')),
          Expanded(
            child: ListView(
              children: [
                for (var set in tp.taskSets)
                  Card(
                    child: ListTile(
                      title: Text(set.name),
                      subtitle: Text(set.taskTitles.join(', ')),
                      trailing: IconButton(
                        icon: Icon(Icons.delete),
                        onPressed: () {
                          // simple: remove set
                          tp.taskSets.removeWhere((s) => s.id == set.id);
                          tp.notifyListeners();
                        },
                      ),
                    ),
                  )
              ],
            ),
          ),
          Divider(),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text('Create new Task Set'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: TextField(controller: _nameCtrl, decoration: InputDecoration(labelText: 'Set name')),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: TextField(controller: _taskCtrl, decoration: InputDecoration(labelText: 'Comma separated tasks')),
          ),
          ElevatedButton(
            child: Text('Create Set'),
            onPressed: () {
              final name = _nameCtrl.text.trim();
              final tasksCsv = _taskCtrl.text.trim();
              if (name.isEmpty || tasksCsv.isEmpty) return;
              final titles = tasksCsv.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
              final set = TaskSet(id: Uuid().v4(), name: name, taskTitles: titles);
              tp.addTaskSet(set);
              _nameCtrl.clear();
              _taskCtrl.clear();
            },
          ),
          SizedBox(height: 12),
        ],
      ),
    );
  }
}
