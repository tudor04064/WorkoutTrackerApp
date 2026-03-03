import 'domain.dart';
import 'repositories.dart'; // <-- IMPORTANT: interfaces are here in YOUR project

class FallbackExerciseRepository implements ExerciseRepository {
  final ExerciseRepository remote;
  final ExerciseRepository local;

  FallbackExerciseRepository({required this.remote, required this.local});

  @override
  Future<List<Exercise>> getAll() async {
    try {
      final items = await remote.getAll();

      // best-effort refresh local cache
      for (final e in items) {
        try {
          await local.update(e);
        } catch (_) {
          await local.add(e);
        }
      }

      return items;
    } catch (_) {
      return local.getAll();
    }
  }

  @override
  Future<void> add(Exercise exercise) async {
    try {
      await remote.add(exercise);
      await local.add(exercise); // keep local in sync when online
    } catch (_) {
      await local.add(exercise); // offline: still succeed locally
    }
  }

  @override
  Future<void> update(Exercise exercise) async {
    try {
      await remote.update(exercise);
      await local.update(exercise);
    } catch (_) {
      await local.update(exercise);
    }
  }

  @override
  Future<void> delete(int id) async {
    try {
      await remote.delete(id);
      await local.delete(id);
    } catch (_) {
      await local.delete(id);
    }
  }
}

class FallbackWorkoutSessionRepository implements WorkoutSessionRepository {
  final WorkoutSessionRepository remote;
  final WorkoutSessionRepository local;

  FallbackWorkoutSessionRepository({required this.remote, required this.local});

  @override
  Future<List<WorkoutSession>> getAll() async {
    try {
      final items = await remote.getAll();

      for (final w in items) {
        try {
          await local.update(w);
        } catch (_) {
          await local.add(w);
        }
      }

      return items;
    } catch (_) {
      return local.getAll();
    }
  }

  @override
  Future<void> add(WorkoutSession session) async {
    try {
      await remote.add(session);
      await local.add(session);
    } catch (_) {
      await local.add(session);
    }
  }

  @override
  Future<void> update(WorkoutSession session) async {
    try {
      await remote.update(session);
      await local.update(session);
    } catch (_) {
      await local.update(session);
    }
  }

  @override
  Future<void> delete(int id) async {
    try {
      await remote.delete(id);
      await local.delete(id);
    } catch (_) {
      await local.delete(id);
    }
  }
}
