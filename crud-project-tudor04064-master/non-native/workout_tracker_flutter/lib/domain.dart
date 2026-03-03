class Exercise {
  final int id;
  final String name;
  final String muscleGroup;
  final String equipment;
  final String measurementUnit;
  final String? notes;
  final bool isFavorite;

  const Exercise({
    required this.id,
    required this.name,
    required this.muscleGroup,
    required this.equipment,
    required this.measurementUnit,
    this.notes,
    this.isFavorite = false,
  });
}

class WorkoutSession {
  final int id;
  final String title;
  final DateTime date;
  final String location;
  final int exertion;
  final String status;
  final String? notes;

  const WorkoutSession({
    required this.id,
    required this.title,
    required this.date,
    required this.location,
    required this.exertion,
    required this.status,
    this.notes,
  });
}
