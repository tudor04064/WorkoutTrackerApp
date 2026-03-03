import 'package:flutter/material.dart';

import '../repositories.dart';

class DashboardScreen extends StatelessWidget {
  final ExerciseRepository exerciseRepository;
  final WorkoutSessionRepository workoutRepository;

  const DashboardScreen({
    super.key,
    required this.exerciseRepository,
    required this.workoutRepository,
  });

  Future<(int workouts, int exercises)> _loadCounts() async {
    final workouts = (await workoutRepository.getAll()).length;
    final exercises = (await exerciseRepository.getAll()).length;
    return (workouts, exercises);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<(int, int)>(
      future: _loadCounts(),
      builder: (context, snapshot) {
        final data = snapshot.data;

        final workouts = data?.$1 ?? 0;
        final exercises = data?.$2 ?? 0;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Dashboard',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Total Workouts',
                    value: workouts.toString(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    label: 'Exercises',
                    value: exercises.toString(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _StatCard(
              label: 'This Week',
              value: workouts.toString(), // simple example
            ),
            const SizedBox(height: 16),
            const _StatCard(
              label: 'Recent Activity',
              value: '—',
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;

  const _StatCard({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                )),
            const SizedBox(height: 8),
            Text(
              value,
              style:
              const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
