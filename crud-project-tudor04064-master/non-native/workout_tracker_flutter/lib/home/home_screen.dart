import 'package:flutter/material.dart';

import '../repositories.dart';
import '../workouts/workout_list_screen.dart';
import '../exercises/exercise_list_screen.dart';
import '../dashboard/dashboard_screen.dart';

class HomeScreen extends StatefulWidget {
  final ExerciseRepository exerciseRepository;
  final WorkoutSessionRepository workoutRepository;

  const HomeScreen({
    super.key,
    required this.exerciseRepository,
    required this.workoutRepository,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      WorkoutListScreen(repository: widget.workoutRepository),
      ExerciseListScreen(repository: widget.exerciseRepository),
      DashboardScreen(
        exerciseRepository: widget.exerciseRepository,
        workoutRepository: widget.workoutRepository,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Tracker'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Row(
              children: [
                Icon(Icons.wifi, size: 16, color: Colors.green),
                SizedBox(width: 4),
                Text('Online'),
              ],
            ),
          ),
        ],
      ),
      body: pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.fitness_center),
            label: 'Workouts',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: 'Exercises',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
        ],
      ),
    );
  }
}
