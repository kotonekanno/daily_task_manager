class TaskSet {
  String id;
  String name;
  List<String> taskTitles;

  TaskSet({
    required this.id,
    required this.name,
    required this.taskTitles,
  });

  factory TaskSet.fromJson(Map<String, dynamic> json) {
    return TaskSet(
      id: json['id'] as String,
      name: json['name'] as String,
      taskTitles: List<String>.from(json['taskTitles'] as List),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'taskTitles': taskTitles,
      };
}
