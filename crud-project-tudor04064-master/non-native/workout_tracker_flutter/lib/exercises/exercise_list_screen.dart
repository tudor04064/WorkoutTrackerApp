import 'package:flutter/material.dart';

import '../domain.dart';
import '../repositories.dart';
import 'exercise_form_screen.dart';

class ExerciseListScreen extends StatefulWidget {
  final ExerciseRepository repository;

  const ExerciseListScreen({super.key, required this.repository});

  @override
  State<ExerciseListScreen> createState() => _ExerciseListScreenState();
}

class _ExerciseListScreenState extends State<ExerciseListScreen> {
  late Future<List<Exercise>> _future;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _future = widget.repository.getAll();
  }

  Future<void> _openForm({Exercise? existing}) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ExerciseFormScreen(
          repository: widget.repository,
          existing: existing,
        ),
      ),
    );

    if (changed == true) {
      setState(_reload);
    }
  }

  Future<void> _delete(Exercise exercise) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete exercise'),
        content: Text('Are you sure you want to delete "${exercise.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await widget.repository.delete(exercise.id);
      setState(_reload);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search exercises…',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) =>
                      setState(() => _search = value.toLowerCase()),
                ),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: () => _openForm(),
                child: const Text('New Exercise'),
              ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Exercise>>(
            future: _future,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final items = snapshot.data!
                  .where((e) => e.name.toLowerCase().contains(_search))
                  .toList();

              if (items.isEmpty) {
                return const Center(
                  child: Text('No exercises found. Add your first one!'),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemBuilder: (context, index) {
                  final exercise = items[index];
                  return ListTile(
                    title: Text(exercise.name),
                    subtitle: Text(
                      '${exercise.muscleGroup} • ${exercise.equipment}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (exercise.isFavorite)
                          const Icon(Icons.star, color: Colors.amber),
                        IconButton(
                          onPressed: () => _openForm(existing: exercise),
                          icon: const Icon(Icons.edit),
                        ),
                        IconButton(
                          onPressed: () => _delete(exercise),
                          icon: const Icon(Icons.delete),
                        ),
                      ],
                    ),
                  );
                },
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemCount: items.length,
              );
            },
          ),
        ),
      ],
    );
  }
}
