import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/task.dart';
import '../models/task_set.dart';

class StorageService {
  static const String fileName = 'chore_data.json';

  Future<File> _localFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$fileName');
  }

  Future<Map<String, dynamic>> loadAll() async {
    try {
      final file = await _localFile();
      if (!await file.exists()) {
        return {'tasks': [], 'taskSets': [], 'calendarAssignments': {}};
      }
      final content = await file.readAsString();
      final jsonData = jsonDecode(content) as Map<String, dynamic>;
      return jsonData;
    } catch (e) {
      return {'tasks': [], 'taskSets': [], 'calendarAssignments': {}};
    }
  }

  Future<void> saveAll({
    required List<Task> tasks,
    required List<TaskSet> taskSets,
    required Map<String, String> calendarAssignments, // yyyy-MM-dd -> taskSetId
  }) async {
    final file = await _localFile();
    final Map<String, dynamic> data = {
      'tasks': tasks.map((t) => t.toJson()).toList(),
      'taskSets': taskSets.map((s) => s.toJson()).toList(),
      'calendarAssignments': calendarAssignments,
    };
    await file.writeAsString(jsonEncode(data));
  }
}
