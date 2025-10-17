import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/task.dart';
import '../services/task_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final ValueListenable<Box<Task>> _listenable;
  String searchKeyword = '';

  @override
  void initState() {
    super.initState();
    _listenable = Hive.box<Task>(TaskService.boxName).listenable();
  }

  void _addTask() {
    showDialog(
      context: context,
      builder: (context) {
        final titleController = TextEditingController();
        String category = 'Pessoal';
        String priority = 'Média';
        return AlertDialog(
          title: const Text('Nova Tarefa'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Título'),
              ),
              DropdownButtonFormField<String>(
                value: category,
                items: ['Trabalho', 'Estudo', 'Pessoal']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => category = v!,
                decoration: const InputDecoration(labelText: 'Categoria'),
              ),
              DropdownButtonFormField<String>(
                value: priority,
                items: ['Alta', 'Média', 'Baixa']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => priority = v!,
                decoration: const InputDecoration(labelText: 'Prioridade'),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.isNotEmpty) {
                  TaskService.add(Task(
                    title: titleController.text,
                    category: category,
                    priority: priority,
                  ));
                  Navigator.pop(context);
                }
              },
              child: const Text('Adicionar'),
            )
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Minhas Tarefas'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Buscar tarefas...',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => searchKeyword = v),
            ),
          ),
        ),
      ),
      body: ValueListenableBuilder<Box<Task>>(
        valueListenable: _listenable,
        builder: (context, box, _) {
          List<Task> tasks = TaskService.getAll();
          if (searchKeyword.isNotEmpty) {
            tasks = TaskService.search(searchKeyword);
          }

          if (tasks.isEmpty) {
            return const Center(child: Text('Nenhuma tarefa'));
          }

          return ListView.builder(
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              final task = tasks[index];
              return ListTile(
                title: Text(task.title),
                subtitle: Text('${task.category} • ${task.priority}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Checkbox(
                        value: task.completed,
                        onChanged: (val) {
                          task.completed = val ?? false;
                          task.save();
                        }),
                    IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => TaskService.delete(task)),
                  ],
                ),
                onTap: () => _editTask(task),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: _addTask,
      ),
    );
  }

  void _editTask(Task task) {
    final titleController = TextEditingController(text: task.title);
    String category = task.category;
    String priority = task.priority;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar Tarefa'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Título')),
            DropdownButtonFormField<String>(
              value: category,
              items: ['Trabalho', 'Estudo', 'Pessoal'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => category = v!,
              decoration: const InputDecoration(labelText: 'Categoria'),
            ),
            DropdownButtonFormField<String>(
              value: priority,
              items: ['Alta', 'Média', 'Baixa'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => priority = v!,
              decoration: const InputDecoration(labelText: 'Prioridade'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              task.title = titleController.text;
              task.category = category;
              task.priority = priority;
              task.save();
              Navigator.pop(context);
            },
            child: const Text('Salvar'),
          )
        ],
      ),
    );
  }
}
