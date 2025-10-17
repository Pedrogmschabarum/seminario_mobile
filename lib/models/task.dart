import 'package:hive/hive.dart';

part 'task.g.dart';

@HiveType(typeId: 0)
class Task extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  String category;

  @HiveField(2)
  String priority;

  @HiveField(3)
  bool completed;

  Task({
    required this.title,
    required this.category,
    required this.priority,
    this.completed = false,
  });
}

@HiveType(typeId: 1)
enum Priority {
  @HiveField(0)
  High,
  @HiveField(1)
  Medium,
  @HiveField(2)
  Low,
}
