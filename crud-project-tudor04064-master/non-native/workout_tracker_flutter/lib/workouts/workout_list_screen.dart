import 'package:flutter/material.dart';

import '../domain.dart';
import '../repositories.dart';
import 'workout_form_screen.dart';

class WorkoutListScreen extends StatefulWidget {
  final WorkoutSessionRepository repository;

  const WorkoutListScreen({super.key, required this.repository});

  @override
  State<WorkoutListScreen> createState() => _WorkoutListScreenState();
}

class _WorkoutListScreenState extends State<WorkoutListScreen> {
  late Future<List<WorkoutSession>> _future;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _future = widget.repository.getAll();
  }

  Future<void> _openForm({WorkoutSession? existing}) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => WorkoutFormScreen(
          repository: widget.repository,
          existing: existing,
        ),
      ),
    );

    if (changed == true) {
      setState(_reload);
    }
  }

  Future<void> _delete(WorkoutSession session) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete workout'),
        content: Text('Delete workout "${session.title}"?'),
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
      await widget.repository.delete(session.id);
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
                    hintText: 'Search workouts…',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) =>
                      setState(() => _search = value.toLowerCase()),
                ),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: () => _openForm(),
                child: const Text('New Workout'),
              ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<WorkoutSession>>(
            future: _future,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final items = snapshot.data!
                  .where((w) => w.title.toLowerCase().contains(_search))
                  .toList();

              if (items.isEmpty) {
                return const Center(
                  child: Text('No workout sessions found. Start logging!'),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemBuilder: (context, index) {
                  final session = items[index];
                  return ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: Text(session.title),
                    subtitle: Text(
                      '${session.location} • '
                          '${session.date.toLocal().toString().split(' ').first}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () => _openForm(existing: session),
                          icon: const Icon(Icons.edit),
                        ),
                        IconButton(
                          onPressed: () => _delete(session),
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
