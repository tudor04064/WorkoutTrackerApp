import 'package:flutter/material.dart';

import '../domain.dart';
import '../repositories.dart';

class WorkoutFormScreen extends StatefulWidget {
  final WorkoutSessionRepository repository;
  final WorkoutSession? existing;

  const WorkoutFormScreen({
    super.key,
    required this.repository,
    this.existing,
  });

  @override
  State<WorkoutFormScreen> createState() => _WorkoutFormScreenState();
}

class _WorkoutFormScreenState extends State<WorkoutFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _notesCtrl;

  DateTime _date = DateTime.now();
  int _exertion = 5;
  String _status = 'Draft';
  bool _saving = false;

  final _statusOptions = const ['Draft', 'Completed', 'Skipped'];

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;

    _titleCtrl = TextEditingController(text: existing?.title ?? '');
    _locationCtrl = TextEditingController(text: existing?.location ?? '');
    _notesCtrl = TextEditingController(text: existing?.notes ?? '');
    _date = existing?.date ?? DateTime.now();
    _exertion = existing?.exertion ?? 5;
    _status = existing?.status ?? 'Draft';
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _locationCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final result = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (result != null) {
      setState(() => _date = result);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final session = WorkoutSession(
      id: widget.existing?.id ?? 0, // DB generates id on insert
      title: _titleCtrl.text.trim(),
      date: _date,
      location: _locationCtrl.text.trim(),
      exertion: _exertion,
      status: _status,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
    );

    if (widget.existing == null) {
      await widget.repository.add(session);
    } else {
      await widget.repository.update(session);
    }

    if (mounted) {
      setState(() => _saving = false);
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Workout' : 'New Workout'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Workout Title *',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Title is required';
                }
                if (v.trim().length < 3) {
                  return 'Title must be at least 3 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Date *',
                  border: OutlineInputBorder(),
                ),
                child: Text(_date.toLocal().toString().split(' ').first),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _locationCtrl,
              decoration: const InputDecoration(
                labelText: 'Location *',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Location is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Exertion Rating (1-10) *'),
                Row(
                  children: [
                    Expanded(
                      child: Slider(
                        value: _exertion.toDouble(),
                        min: 1,
                        max: 10,
                        divisions: 9,
                        label: _exertion.toString(),
                        onChanged: (value) =>
                            setState(() => _exertion = value.round()),
                      ),
                    ),
                    Text(_exertion.toString()),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _status,
              decoration: const InputDecoration(
                labelText: 'Status *',
                border: OutlineInputBorder(),
              ),
              items: _statusOptions
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (value) => setState(() => _status = value ?? 'Draft'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesCtrl,
              decoration: const InputDecoration(
                labelText: 'Notes',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _saving ? null : () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(_saving ? 'Saving…' : 'Save'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
