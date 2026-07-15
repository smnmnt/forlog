import 'package:flutter/material.dart';

import '../../models/flower.dart';

class FlowerFormPage extends StatefulWidget {
  const FlowerFormPage({super.key, this.flower});

  final Flower? flower;

  @override
  State<FlowerFormPage> createState() => _FlowerFormPageState();
}

class _FlowerFormPageState extends State<FlowerFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _sizeController;
  late final TextEditingController _notesController;
  DateTime? _dateOfBirth;
  bool _archived = false;

  @override
  void initState() {
    super.initState();
    final flower = widget.flower;
    _nameController = TextEditingController(text: flower?.name);
    _sizeController = TextEditingController(text: flower?.size);
    _notesController = TextEditingController(text: flower?.notes);
    _dateOfBirth = flower?.dateOfBirth;
    _archived = flower?.archived ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _sizeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.flower != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Изменить растение' : 'Новое растение'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: !editing,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Название *',
                border: OutlineInputBorder(),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Введите название'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _sizeController,
              decoration: const InputDecoration(
                labelText: 'Размер',
                hintText: 'Например, 9 см',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
                side: const BorderSide(color: Colors.white38),
              ),
              leading: const Icon(Icons.calendar_today_outlined),
              title: const Text('Дата появления'),
              subtitle: Text(_formatDate(_dateOfBirth) ?? 'Не указана'),
              trailing: _dateOfBirth == null
                  ? const Icon(Icons.chevron_right)
                  : IconButton(
                      tooltip: 'Очистить дату',
                      onPressed: () => setState(() => _dateOfBirth = null),
                      icon: const Icon(Icons.close),
                    ),
              onTap: _selectDate,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              minLines: 4,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Заметки',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            if (editing) ...[
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('В архиве'),
                value: _archived,
                onChanged: (value) => setState(() => _archived = value),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate() async {
    final result = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime.now(),
      firstDate: DateTime(1980),
      lastDate: DateTime.now(),
    );
    if (result != null) setState(() => _dateOfBirth = result);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      Flower(
        id: widget.flower?.id,
        name: _nameController.text.trim(),
        dateOfBirth: _dateOfBirth,
        size: _sizeController.text,
        notes: _notesController.text,
        archived: _archived,
        imageName: widget.flower?.imageName,
      ),
    );
  }

  String? _formatDate(DateTime? date) {
    if (date == null) return null;
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.${date.year}';
  }
}
