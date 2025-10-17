import 'package:hive_flutter/hive_flutter.dart';
import '../models/task.dart';

class TaskService {
  static const String boxName = 'tasks';

  static Box<Task> getBox() => Hive.box<Task>(boxName);

  static List<Task> getAll() => getBox().values.toList();

  static Future<void> add(Task task) async {
    await getBox().add(task);
  }

  static Future<void> delete(Task task) async {
    await task.delete();
  }

  static Future<void> update(Task task) async {
    await task.save();
  }

  static List<Task> filterByCategory(String category) {
    return getBox().values.where((t) => t.category == category).toList();
  }

  static List<Task> search(String keyword) {
    return getBox()
        .values
        .where((t) => t.title.toLowerCase().contains(keyword.toLowerCase()))
        .toList();
  }
}
