class ExerciseModel {
  final String id;
  final String name;
  final String muscleGroup;
  final String? description;
  final String? instructions;
  final String? imageUrl;
  final List<String>? equipment;

  ExerciseModel({
    required this.id,
    required this.name,
    required this.muscleGroup,
    this.description,
    this.instructions,
    this.imageUrl,
    this.equipment,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'muscleGroup': muscleGroup,
      'description': description,
      'instructions': instructions,
      'imageUrl': imageUrl,
      'equipment': equipment,
    };
  }

  factory ExerciseModel.fromMap(Map<String, dynamic> map) {
    return ExerciseModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      muscleGroup: map['muscleGroup'] ?? '',
      description: map['description'],
      instructions: map['instructions'],
      imageUrl: map['imageUrl'],
      equipment: map['equipment'] != null ? List<String>.from(map['equipment']) : null,
    );
  }
}

class ExerciseSet {
  final int setNumber;
  final int reps;
  final double weight;
  final bool completed;

  ExerciseSet({
    required this.setNumber,
    required this.reps,
    required this.weight,
    this.completed = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'setNumber': setNumber,
      'reps': reps,
      'weight': weight,
      'completed': completed,
    };
  }

  factory ExerciseSet.fromMap(Map<String, dynamic> map) {
    return ExerciseSet(
      setNumber: map['setNumber'] ?? 0,
      reps: map['reps'] ?? 0,
      weight: map['weight']?.toDouble() ?? 0.0,
      completed: map['completed'] ?? false,
    );
  }

  ExerciseSet copyWith({
    int? setNumber,
    int? reps,
    double? weight,
    bool? completed,
  }) {
    return ExerciseSet(
      setNumber: setNumber ?? this.setNumber,
      reps: reps ?? this.reps,
      weight: weight ?? this.weight,
      completed: completed ?? this.completed,
    );
  }
}
