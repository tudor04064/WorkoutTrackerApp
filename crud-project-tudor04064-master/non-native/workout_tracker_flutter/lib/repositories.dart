import 'package:drift/drift.dart';
import 'domain.dart';
import 'app_database.dart';

/// Shared interfaces used by Local (Drift), Remote (HTTP), and Fallback.
abstract class ExerciseRepository {
  Future<List<Exercise>> getAll();
  Future<void> add(Exercise exercise);
  Future<void> update(Exercise exercise);
  Future<void> delete(int id);
}

abstract class WorkoutSessionRepository {
  Future<List<WorkoutSession>> getAll();
  Future<void> add(WorkoutSession session);
  Future<void> update(WorkoutSession session);
  Future<void> delete(int id);
}

/// Local DB implementation (Drift)
class DriftExerciseRepository implements ExerciseRepository {
  final AppDatabase db;
  DriftExerciseRepository(this.db);

  @override
  Future<List<Exercise>> getAll() async {
    final rows = await db.select(db.exerciseTable).get();
    return rows
        .map((e) => Exercise(
      id: e.id,
      name: e.name,
      muscleGroup: e.muscleGroup,
      equipment: e.equipment,
      measurementUnit: e.measurementUnit,
      notes: e.notes,
      isFavorite: e.isFavorite,
    ))
        .toList();
  }

  @override
  Future<void> add(Exercise e) async {
    await db.into(db.exerciseTable).insert(
      ExerciseTableCompanion.insert(
        name: e.name,
        muscleGroup: e.muscleGroup,
        equipment: e.equipment,
        measurementUnit: e.measurementUnit,
        notes: Value(e.notes),
        isFavorite: Value(e.isFavorite),
      ),
    );
  }

  @override
  Future<void> update(Exercise e) async {
    await db.update(db.exerciseTable).replace(
      ExerciseTableData(
        id: e.id,
        name: e.name,
        muscleGroup: e.muscleGroup,
        equipment: e.equipment,
        measurementUnit: e.measurementUnit,
        notes: e.notes,
        isFavorite: e.isFavorite,
      ),
    );
  }

  @override
  Future<void> delete(int id) async {
    await (db.delete(db.exerciseTable)..where((t) => t.id.equals(id))).go();
  }
}

class DriftWorkoutSessionRepository implements WorkoutSessionRepository {
  final AppDatabase db;
  DriftWorkoutSessionRepository(this.db);

  @override
  Future<List<WorkoutSession>> getAll() async {
    final rows = await db.select(db.workoutTable).get();
    return rows
        .map((w) => WorkoutSession(
      id: w.id,
      title: w.title,
      date: w.date,
      location: w.location,
      exertion: w.exertion,
      status: w.status,
      notes: w.notes,
    ))
        .toList();
  }

  @override
  Future<void> add(WorkoutSession w) async {
    await db.into(db.workoutTable).insert(
      WorkoutTableCompanion.insert(
        title: w.title,
        date: w.date,
        location: w.location,
        exertion: w.exertion,
        status: w.status,
        notes: Value(w.notes),
      ),
    );
  }

  @override
  Future<void> update(WorkoutSession w) async {
    await db.update(db.workoutTable).replace(
      WorkoutTableData(
        id: w.id,
        title: w.title,
        date: w.date,
        location: w.location,
        exertion: w.exertion,
        status: w.status,
        notes: w.notes,
      ),
    );
  }

  @override
  Future<void> delete(int id) async {
    await (db.delete(db.workoutTable)..where((t) => t.id.equals(id))).go();
  }
}
