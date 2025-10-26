import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/workout_model.dart';
import '../models/exercise_model.dart';
import '../services/database_service.dart';

class WorkoutProvider with ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  final Uuid _uuid = const Uuid();

  List<WorkoutModel> _workouts = [];
  List<ExerciseModel> _exercises = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<WorkoutModel> get workouts => _workouts;
  List<ExerciseModel> get exercises => _exercises;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Load user workouts
  void loadUserWorkouts(String userId) {
    _databaseService.getUserWorkouts(userId).listen((workouts) {
      _workouts = workouts;
      notifyListeners();
    });
  }

  // Load all exercises
  void loadExercises() {
    _databaseService.getAllExercises().listen((exercises) {
      _exercises = exercises;
      notifyListeners();
    });
  }

  // Create workout
  Future<bool> createWorkout({
    required String userId,
    required String name,
    required DateTime date,
    required int duration,
    required List<WorkoutExercise> exercises,
    String? notes,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      WorkoutModel workout = WorkoutModel(
        id: _uuid.v4(),
        userId: userId,
        name: name,
        date: date,
        duration: duration,
        exercises: exercises,
        notes: notes,
        createdAt: DateTime.now(),
      );

      await _databaseService.createWorkout(workout);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Update workout
  Future<bool> updateWorkout(WorkoutModel workout) async {
    _setLoading(true);
    _clearError();

    try {
      await _databaseService.updateWorkout(workout);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Delete workout
  Future<bool> deleteWorkout(String workoutId) async {
    _setLoading(true);
    _clearError();

    try {
      await _databaseService.deleteWorkout(workoutId);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Get workouts for date range
  Future<List<WorkoutModel>> getWorkoutsInRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      return await _databaseService.getWorkoutsInRange(
        userId,
        startDate,
        endDate,
      );
    } catch (e) {
      _setError(e.toString());
      return [];
    }
  }

  // Get exercises by muscle group
  List<ExerciseModel> getExercisesByMuscleGroup(String muscleGroup) {
    return _exercises
        .where((exercise) => exercise.muscleGroup == muscleGroup)
        .toList();
  }

  // Calculate statistics
  Map<String, dynamic> calculateStats(List<WorkoutModel> workouts) {
    if (workouts.isEmpty) {
      return {
        'totalWorkouts': 0,
        'totalVolume': 0.0,
        'totalDuration': 0,
        'averageDuration': 0.0,
        'totalSets': 0,
      };
    }

    int totalWorkouts = workouts.length;
    double totalVolume = 0;
    int totalDuration = 0;
    int totalSets = 0;

    for (var workout in workouts) {
      totalVolume += workout.totalVolume;
      totalDuration += workout.duration;
      totalSets += workout.totalSets;
    }

    return {
      'totalWorkouts': totalWorkouts,
      'totalVolume': totalVolume,
      'totalDuration': totalDuration,
      'averageDuration': totalDuration / totalWorkouts,
      'totalSets': totalSets,
    };
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  void clearError() {
    _clearError();
    notifyListeners();
  }
}
