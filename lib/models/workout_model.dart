import 'exercise_model.dart';

class WorkoutModel {
  final String id;
  final String userId;
  final String name;
  final DateTime date;
  final int duration; // in minutes
  final List<WorkoutExercise> exercises;
  final String? notes;
  final DateTime createdAt;

  WorkoutModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.date,
    required this.duration,
    required this.exercises,
    this.notes,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'date': date.toIso8601String(),
      'duration': duration,
      'exercises': exercises.map((e) => e.toMap()).toList(),
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory WorkoutModel.fromMap(Map<String, dynamic> map) {
    return WorkoutModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      name: map['name'] ?? '',
      date: DateTime.parse(map['date']),
      duration: map['duration'] ?? 0,
      exercises: (map['exercises'] as List<dynamic>?)
              ?.map((e) => WorkoutExercise.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      notes: map['notes'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  // Calculate total volume (sets * reps * weight)
  double get totalVolume {
    double volume = 0;
    for (var exercise in exercises) {
      for (var set in exercise.sets) {
        volume += set.reps * set.weight;
      }
    }
    return volume;
  }

  // Calculate total sets
  int get totalSets {
    int sets = 0;
    for (var exercise in exercises) {
      sets += exercise.sets.length;
    }
    return sets;
  }
}

class WorkoutExercise {
  final String exerciseId;
  final String exerciseName;
  final String muscleGroup;
  final List<ExerciseSet> sets;

  WorkoutExercise({
    required this.exerciseId,
    required this.exerciseName,
    required this.muscleGroup,
    required this.sets,
  });

  Map<String, dynamic> toMap() {
    return {
      'exerciseId': exerciseId,
      'exerciseName': exerciseName,
      'muscleGroup': muscleGroup,
      'sets': sets.map((s) => s.toMap()).toList(),
    };
  }

  factory WorkoutExercise.fromMap(Map<String, dynamic> map) {
    return WorkoutExercise(
      exerciseId: map['exerciseId'] ?? '',
      exerciseName: map['exerciseName'] ?? '',
      muscleGroup: map['muscleGroup'] ?? '',
      sets: (map['sets'] as List<dynamic>?)
              ?.map((s) => ExerciseSet.fromMap(s as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
