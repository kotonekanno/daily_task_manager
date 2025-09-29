import 'dart:collection';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/task.dart';
import '../models/recurrence.dart';
import '../models/task_set.dart';
import '../services/storage_service.dart';

class TaskProvider extends ChangeNotifier {
  final StorageService _storage = StorageService();
  List<Task> _tasks = [];
  List<TaskSet> _taskSets = [];
  Map<String, String> _calendarAssignments = {};

  DateTime selectedDate = DateTime.now();

  TaskProvider() {
    loadTasks();
  }

  UnmodifiableListView<Task> get tasks => UnmodifiableListView(_tasks);
  UnmodifiableListView<TaskSet> get taskSets => UnmodifiableListView(_taskSets);
  Map<String, String> get calendarAssignments => _calendarAssignments;

  // Load tasks
  Future<void> loadTasks() async {
    final data = await _storage.loadAll();
    _tasks = (data['tasks'] as List).map((e) => Task.fromJson(Map<String, dynamic>.from(e))).toList();
    _taskSets = (data['taskSets'] as List).map((e) => TaskSet.fromJson(Map<String, dynamic>.from(e))).toList();
    _calendarAssignments = Map<String, String>.from(data['calendarAssignments'] ?? {});
    notifyListeners();
  }

  // Save task
  Future<void> _save() async {
    await _storage.saveAll(tasks: _tasks, taskSets: _taskSets, calendarAssignments: _calendarAssignments);
  }

  // Add custom task for a specific date (not recurrence)
  Future<void> addDailyTask(String title, DateTime date) async {
    final id = Uuid().v4();
    var t = Task(id: id, title: title, done: false);
    // encode date into fromTaskSetId? No, store as separate task but we'll generate per-day view by cloning.
    // Simpler: store daily tasks with an ID format containing date? We'll instead store tasks with createdAt and track them:
    // To keep it simple, we add with a body and fromTaskSetId 'daily:yyyy-MM-dd'
    t = t.copyWith(fromTaskSetId: 'daily:${_formatDate(date)}');
    _tasks.add(t);
    await _save();
    notifyListeners();
  }

  // Add recurring task (recurrence provided)
  Future<void> addRecurringTask(String title, Recurrence recurrence) async {
    final id = Uuid().v4();
    final t = Task(id: id, title: title, recurrence: recurrence);
    _tasks.add(t);
    await _save();
    notifyListeners();
  }

  Future<void> addTaskSet(TaskSet set) async {
    _taskSets.add(set);
    await _save();
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    _tasks.removeWhere((t) => t.id == id);
    await _save();
    notifyListeners();
  }

  Future<void> toggleDone(String id, DateTime forDate) async {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx != -1) {
      _tasks[idx] = _tasks[idx].copyWith(done: !_tasks[idx].done);
    } else {
      // maybe it's a daily-cloned task with dynamic id; simply toggle in tasks list if found
    }
    // Move checked items to bottom in the view is handled in getter
    await _save();
    notifyListeners();
  }

  // Assign a TaskSet to a calendar date (yyyy-MM-dd)
  Future<void> assignTaskSetToDate(String dateKey, String taskSetId) async {
    _calendarAssignments[dateKey] = taskSetId;
    await _save();
    notifyListeners();
  }

  Future<void> removeAssignment(String dateKey) async {
    _calendarAssignments.remove(dateKey);
    await _save();
    notifyListeners();
  }

  String _formatDate(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  // For a given date, compute the list of tasks to show (include recurring + assigned taskset + daily custom)
  List<Task> tasksForDate(DateTime date) {
    final dateKey = _formatDate(date);
    List<Task> result = [];

    // 1) recurring tasks that apply
    for (var t in _tasks) {
      if (t.recurrence != null) {
        if (t.recurrence!.appliesTo(date)) {
          // clone task instance for this date (id derive)
          result.add(t.copyWith(id: '${t.id}::$dateKey', done: false));
        }
      }
    }

    // 2) tasks from assigned taskSet
    final assignedSetId = _calendarAssignments[dateKey];
    if (assignedSetId != null) {
      final set = _taskSets.firstWhere((s) => s.id == assignedSetId, orElse: () => TaskSet(id: '', name: '', taskTitles: []));
      for (var title in set.taskTitles) {
        result.add(Task(id: 'set:${set.id}:$title::$dateKey', title: title, done: false, fromTaskSetId: set.id));
      }
    }

    // 3) daily custom tasks (stored with fromTaskSetId prefix 'daily:yyyy-MM-dd')
    for (var t in _tasks) {
      if (t.fromTaskSetId != null && t.fromTaskSetId == 'daily:$dateKey') {
        result.add(t);
      }
    }

    // 4) sort: incomplete first (by createdAt), completed to bottom
    result.sort((a, b) {
      if (a.done == b.done) {
        return (a.createdAt ?? DateTime.now()).compareTo(b.createdAt ?? DateTime.now());
      }
      return a.done ? 1 : -1;
    });

    return result;
  }

  // Helpers to create sample default sets
  Future<void> ensureDefaultSets() async {
    if (_taskSets.isEmpty) {
      addTaskSet(TaskSet(id: Uuid().v4(), name: 'Work day', taskTitles: ['Take out trash', 'Prepare lunch box', 'Tidy desk']));
      addTaskSet(TaskSet(id: Uuid().v4(), name: 'Holiday', taskTitles: ['Laundry', 'Vacuum', 'Relax']));
    }
  }
}
