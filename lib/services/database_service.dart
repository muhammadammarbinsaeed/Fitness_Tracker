import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/workout_model.dart';
import '../models/exercise_model.dart';
import '../utils/constants.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ============ USER OPERATIONS ============

  // Create user document
  Future<void> createUser(UserModel user) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .set(user.toMap());
    } catch (e) {
      print('Error creating user in Firestore: $e');
      throw 'Failed to create user profile: ${e.toString()}';
    }
  }

  // Get user by ID
  Future<UserModel?> getUser(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .get();

      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw 'Failed to fetch user data.';
    }
  }

  // Update user
  Future<void> updateUser(UserModel user) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .update(user.copyWith(updatedAt: DateTime.now()).toMap());
    } catch (e) {
      throw 'Failed to update user profile.';
    }
  }

  // Delete user
  Future<void> deleteUser(String uid) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .delete();
    } catch (e) {
      throw 'Failed to delete user.';
    }
  }

  // ============ WORKOUT OPERATIONS ============

  // Create workout
  Future<void> createWorkout(WorkoutModel workout) async {
    try {
      await _firestore
          .collection(AppConstants.workoutsCollection)
          .doc(workout.id)
          .set(workout.toMap());
    } catch (e) {
      throw 'Failed to save workout.';
    }
  }

  // Get workouts for user
  Stream<List<WorkoutModel>> getUserWorkouts(String userId) {
    return _firestore
        .collection(AppConstants.workoutsCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => WorkoutModel.fromMap(doc.data()))
          .toList();
    });
  }

  // Get workout by ID
  Future<WorkoutModel?> getWorkout(String workoutId) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection(AppConstants.workoutsCollection)
          .doc(workoutId)
          .get();

      if (doc.exists) {
        return WorkoutModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw 'Failed to fetch workout.';
    }
  }

  // Update workout
  Future<void> updateWorkout(WorkoutModel workout) async {
    try {
      await _firestore
          .collection(AppConstants.workoutsCollection)
          .doc(workout.id)
          .update(workout.toMap());
    } catch (e) {
      throw 'Failed to update workout.';
    }
  }

  // Delete workout
  Future<void> deleteWorkout(String workoutId) async {
    try {
      await _firestore
          .collection(AppConstants.workoutsCollection)
          .doc(workoutId)
          .delete();
    } catch (e) {
      throw 'Failed to delete workout.';
    }
  }

  // Get workouts for date range
  Future<List<WorkoutModel>> getWorkoutsInRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(AppConstants.workoutsCollection)
          .where('userId', isEqualTo: userId)
          .where('date', isGreaterThanOrEqualTo: startDate.toIso8601String())
          .where('date', isLessThanOrEqualTo: endDate.toIso8601String())
          .orderBy('date', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => WorkoutModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw 'Failed to fetch workouts.';
    }
  }

  // ============ EXERCISE OPERATIONS ============

  // Create exercise
  Future<void> createExercise(ExerciseModel exercise) async {
    try {
      await _firestore
          .collection(AppConstants.exercisesCollection)
          .doc(exercise.id)
          .set(exercise.toMap());
    } catch (e) {
      throw 'Failed to create exercise.';
    }
  }

  // Get all exercises
  Stream<List<ExerciseModel>> getAllExercises() {
    return _firestore
        .collection(AppConstants.exercisesCollection)
        .orderBy('name')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ExerciseModel.fromMap(doc.data()))
          .toList();
    });
  }

  // Get exercises by muscle group
  Stream<List<ExerciseModel>> getExercisesByMuscleGroup(String muscleGroup) {
    return _firestore
        .collection(AppConstants.exercisesCollection)
        .where('muscleGroup', isEqualTo: muscleGroup)
        .orderBy('name')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ExerciseModel.fromMap(doc.data()))
          .toList();
    });
  }

  // Get exercise by ID
  Future<ExerciseModel?> getExercise(String exerciseId) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection(AppConstants.exercisesCollection)
          .doc(exerciseId)
          .get();

      if (doc.exists) {
        return ExerciseModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw 'Failed to fetch exercise.';
    }
  }

  // Initialize default exercises (call once)
  Future<void> initializeDefaultExercises() async {
    try {
      for (var entry in AppConstants.exercisesByMuscle.entries) {
        String muscleGroup = entry.key;
        List<String> exercises = entry.value;

        for (var exerciseName in exercises) {
          String id = exerciseName.toLowerCase().replaceAll(' ', '_');
          ExerciseModel exercise = ExerciseModel(
            id: id,
            name: exerciseName,
            muscleGroup: muscleGroup,
            description: 'A $muscleGroup exercise',
          );

          await _firestore
              .collection(AppConstants.exercisesCollection)
              .doc(id)
              .set(exercise.toMap(), SetOptions(merge: true));
        }
      }
    } catch (e) {
      throw 'Failed to initialize exercises.';
    }
  }
}
