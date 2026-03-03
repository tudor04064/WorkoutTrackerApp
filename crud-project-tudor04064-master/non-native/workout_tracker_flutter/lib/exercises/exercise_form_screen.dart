import 'package:flutter/material.dart';

import '../domain.dart';
import '../repositories.dart';

class ExerciseFormScreen extends StatefulWidget {
  final ExerciseRepository repository;
  final Exercise? existing;

  const ExerciseFormScreen({
    super.key,
    required this.repository,
    this.existing,
  });

  @override
  State<ExerciseFormScreen> createState() => _ExerciseFormScreenState();
}

class _ExerciseFormScreenState extends State<ExerciseFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _notesCtrl;

  String? _muscleGroup;
  String? _equipment;
  String? _unit;
  bool _isFavorite = false;
  bool _saving = false;

  final _muscleGroups = const [
    'Chest',
    'Back',
    'Legs',
    'Shoulders',
    'Arms',
    'Core',
    'Full body',
  ];

  final _equipmentOptions = const [
    'Barbell',
    'Dumbbell',
    'Machine',
    'Cable',
    'Bodyweight',
    'Kettlebell',
  ];

  final _unitOptions = const ['kg', 'lb', 'reps', 'secs'];

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;

    _nameCtrl = TextEditingController(text: existing?.name ?? '');
    _notesCtrl = TextEditingController(text: existing?.notes ?? '');
    _muscleGroup = existing?.muscleGroup;
    _equipment = existing?.equipment;
    _unit = existing?.measurementUnit;
    _isFavorite = existing?.isFavorite ?? false;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final exercise = Exercise(
      id: widget.existing?.id ?? 0, // DB generates id on insert
      name: _nameCtrl.text.trim(),
      muscleGroup: _muscleGroup!,
      equipment: _equipment!,
      measurementUnit: _unit!,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      isFavorite: _isFavorite,
    );

    if (widget.existing == null) {
      await widget.repository.add(exercise);
    } else {
      await widget.repository.update(exercise);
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
        title: Text(isEdit ? 'Edit Exercise' : 'New Exercise'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Exercise Name *',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Name is required';
                }
                if (v.trim().length < 3) {
                  return 'Name must be at least 3 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _muscleGroup,
              decoration: const InputDecoration(
                labelText: 'Muscle Group *',
                border: OutlineInputBorder(),
              ),
              items: _muscleGroups
                  .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                  .toList(),
              onChanged: (value) => setState(() => _muscleGroup = value),
              validator: (v) =>
              v == null ? 'Please select a muscle group' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _equipment,
              decoration: const InputDecoration(
                labelText: 'Equipment *',
                border: OutlineInputBorder(),
              ),
              items: _equipmentOptions
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (value) => setState(() => _equipment = value),
              validator: (v) => v == null ? 'Please select the equipment' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _unit,
              decoration: const InputDecoration(
                labelText: 'Measurement Unit *',
                border: OutlineInputBorder(),
              ),
              items: _unitOptions
                  .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                  .toList(),
              onChanged: (value) => setState(() => _unit = value),
              validator: (v) =>
              v == null ? 'Please select a measurement unit' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesCtrl,
              decoration: const InputDecoration(
                labelText: 'Notes / cues',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Mark as favorite'),
              value: _isFavorite,
              onChanged: (value) => setState(() => _isFavorite = value),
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
