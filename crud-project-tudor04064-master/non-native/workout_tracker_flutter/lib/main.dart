import 'package:flutter/material.dart';

import 'app_database.dart';
import 'repositories.dart';
import 'api_client.dart';
import 'remote_repositories.dart';
import 'fallback_repositories.dart';
import 'home/home_screen.dart';

void main() {
  final db = AppDatabase();

  // local (Drift)
  final localExercise = DriftExerciseRepository(db);
  final localWorkout = DriftWorkoutSessionRepository(db);

  // remote (Node server)
  final api = ApiClient(baseUrl: 'http://10.0.2.2:3000'); // Android emulator
  final remoteExercise = RemoteExerciseRepository(api);
  final remoteWorkout = RemoteWorkoutSessionRepository(api);

  // server-first with local fallback
  final exerciseRepo =
  FallbackExerciseRepository(remote: remoteExercise, local: localExercise);
  final workoutRepo =
  FallbackWorkoutSessionRepository(remote: remoteWorkout, local: localWorkout);

  runApp(WorkoutTrackerApp(
    exerciseRepository: exerciseRepo,
    workoutRepository: workoutRepo,
  ));
}

class WorkoutTrackerApp extends StatelessWidget {
  final ExerciseRepository exerciseRepository;
  final WorkoutSessionRepository workoutRepository;

  const WorkoutTrackerApp({
    super.key,
    required this.exerciseRepository,
    required this.workoutRepository,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Workout Tracker',
      theme: ThemeData(useMaterial3: true),
      home: HomeScreen(
        exerciseRepository: exerciseRepository,
        workoutRepository: workoutRepository,
      ),
    );
  }
}
