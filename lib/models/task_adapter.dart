import 'package:hive/hive.dart';
import 'task.dart';

class PriorityAdapter extends TypeAdapter<Priority> {
  @override
  final int typeId = 1;

  @override
  Priority read(BinaryReader reader) {
    final v = reader.readByte();
    switch (v) {
      case 0:
        return Priority.high;
      case 1:
        return Priority.medium;
      default:
        return Priority.low;
    }
  }

  @override
  void write(BinaryWriter writer, Priority obj) {
    switch (obj) {
      case Priority.high:
        writer.writeByte(0);
        break;
      case Priority.medium:
        writer.writeByte(1);
        break;
      case Priority.low:
        writer.writeByte(2);
        break;
    }
  }
}

class TaskAdapter extends TypeAdapter<Task> {
  @override
  final int typeId = 0;

  @override
  Task read(BinaryReader reader) {
    final id = reader.readString();
    final title = reader.readString();
    final description = reader.readString();
    final category = reader.readString();
    final priority = Priority.values[reader.readInt()];
    final completed = reader.readBool();
    final createdAt = DateTime.fromMillisecondsSinceEpoch(reader.readInt());
    return Task(
      id: id,
      title: title,
      description: description,
      category: category,
      priority: priority,
      completed: completed,
      createdAt: createdAt,
    );
  }

  @override
  void write(BinaryWriter writer, Task obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.title);
    writer.writeString(obj.description);
    writer.writeString(obj.category);
    writer.writeInt(obj.priority.index);
    writer.writeBool(obj.completed);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
  }
}
