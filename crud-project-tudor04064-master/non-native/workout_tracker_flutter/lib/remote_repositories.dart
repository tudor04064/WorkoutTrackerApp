import 'domain.dart';
import 'api_client.dart';
import 'repositories.dart';

class RemoteExerciseRepository implements ExerciseRepository {
  final ApiClient api;
  RemoteExerciseRepository(this.api);

  Exercise _fromJson(Map<String, dynamic> j) {
    final fav = j['isFavorite'];
    final isFavBool =
        fav == true || fav == 1 || fav == '1'; // handle bool/int/string

    return Exercise(
      id: (j['id'] as num).toInt(),
      name: (j['name'] ?? '') as String,
      muscleGroup: (j['muscleGroup'] ?? '') as String,
      equipment: (j['equipment'] ?? '') as String,
      measurementUnit: (j['measurementUnit'] ?? '') as String,
      notes: j['notes'] as String?,
      isFavorite: isFavBool,
    );
  }

  Map<String, dynamic> _toJson(Exercise e) => {
    "name": e.name,
    "muscleGroup": e.muscleGroup,
    "equipment": e.equipment,
    "measurementUnit": e.measurementUnit,
    "notes": e.notes,
    "isFavorite": e.isFavorite,
  };

  @override
  Future<List<Exercise>> getAll() async {
    final list = await api.getList('/exercises');
    return list.map((x) => _fromJson(x as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> add(Exercise exercise) async {
    await api.postJson('/exercises', _toJson(exercise));
  }

  @override
  Future<void> update(Exercise exercise) async {
    await api.putJson('/exercises/${exercise.id}', _toJson(exercise));
  }

  @override
  Future<void> delete(int id) async {
    await api.delete('/exercises/$id');
  }
}

class RemoteWorkoutSessionRepository implements WorkoutSessionRepository {
  final ApiClient api;
  RemoteWorkoutSessionRepository(this.api);

  WorkoutSession _fromJson(Map<String, dynamic> j) => WorkoutSession(
    id: (j['id'] as num).toInt(),
    title: (j['title'] ?? '') as String,
    date: DateTime.parse(j['date'] as String), // server stores ISO string
    location: (j['location'] ?? '') as String,
    exertion: (j['exertion'] as num).toInt(),
    status: (j['status'] ?? '') as String,
    notes: j['notes'] as String?,
  );

  Map<String, dynamic> _toJson(WorkoutSession w) => {
    "title": w.title,
    "date": w.date.toIso8601String(),
    "location": w.location,
    "exertion": w.exertion,
    "status": w.status,
    "notes": w.notes,
  };

  @override
  Future<List<WorkoutSession>> getAll() async {
    final list = await api.getList('/workouts');
    return list.map((x) => _fromJson(x as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> add(WorkoutSession session) async {
    await api.postJson('/workouts', _toJson(session));
  }

  @override
  Future<void> update(WorkoutSession session) async {
    await api.putJson('/workouts/${session.id}', _toJson(session));
  }

  @override
  Future<void> delete(int id) async {
    await api.delete('/workouts/$id');
  }
}
