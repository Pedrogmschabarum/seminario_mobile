import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/task.dart';

class EditTaskPage extends StatefulWidget {
  final Task? task; // se null => criar

  const EditTaskPage({Key? key, this.task}) : super(key: key);

  @override
  State<EditTaskPage> createState() => _EditTaskPageState();
}

class _EditTaskPageState extends State<EditTaskPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _categoryCtrl;
  Priority _priority = Priority.medium;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    _titleCtrl = TextEditingController(text: t?.title ?? '');
    _descCtrl = TextEditingController(text: t?.description ?? '');
    _categoryCtrl = TextEditingController(text: t?.category ?? 'Geral');
    _priority = t?.priority ?? Priority.medium;
    _completed = t?.completed ?? false;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _categoryCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final id = widget.task?.id ?? const Uuid().v4();
    final newTask = Task(
      id: id,
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      category: _categoryCtrl.text.trim().isEmpty ? 'Geral' : _categoryCtrl.text.trim(),
      priority: _priority,
      completed: _completed,
      createdAt: widget.task?.createdAt,
    );

    Navigator.of(context).pop(newTask);
  }

  Widget _priorityRadio(Priority p, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Radio<Priority>(
          value: p,
          groupValue: _priority,
          onChanged: (v) => setState(() => _priority = v!),
        ),
        Text(label),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.task != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar tarefa' : 'Nova tarefa'),
        actions: [
          IconButton(
            onPressed: _save,
            icon: const Icon(Icons.save),
            tooltip: 'Salvar',
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(labelText: 'Título'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Título obrigatório' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descCtrl,
                decoration: const InputDecoration(labelText: 'Descrição'),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _categoryCtrl,
                decoration: const InputDecoration(labelText: 'Categoria'),
              ),
              const SizedBox(height: 12),
              const Text('Prioridade'),
              Row(
                children: [
                  _priorityRadio(Priority.high, 'Alta'),
                  _priorityRadio(Priority.medium, 'Média'),
                  _priorityRadio(Priority.low, 'Baixa'),
                ],
              ),
              const SizedBox(height: 12),
              CheckboxListTile(
                value: _completed,
                onChanged: (v) => setState(() => _completed = v ?? false),
                title: const Text('Concluída'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
