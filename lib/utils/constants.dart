import 'package:flutter/material.dart';

class AppConstants {
  // App Info
  static const String appName = 'FitTrack';
  static const String appVersion = '1.0.0';
  
  // Collections
  static const String usersCollection = 'users';
  static const String workoutsCollection = 'workouts';
  static const String exercisesCollection = 'exercises';
  
  // Muscle Groups
  static const List<String> muscleGroups = [
    'Chest',
    'Back',
    'Shoulders',
    'Biceps',
    'Triceps',
    'Legs',
    'Core',
    'Cardio',
  ];
  
  // Exercise Categories
  static const Map<String, List<String>> exercisesByMuscle = {
    'Chest': [
      'Bench Press',
      'Incline Bench Press',
      'Dumbbell Flyes',
      'Push-ups',
      'Cable Crossover',
    ],
    'Back': [
      'Deadlift',
      'Pull-ups',
      'Barbell Row',
      'Lat Pulldown',
      'Seated Cable Row',
    ],
    'Shoulders': [
      'Overhead Press',
      'Lateral Raises',
      'Front Raises',
      'Rear Delt Flyes',
      'Arnold Press',
    ],
    'Biceps': [
      'Barbell Curl',
      'Dumbbell Curl',
      'Hammer Curl',
      'Preacher Curl',
      'Cable Curl',
    ],
    'Triceps': [
      'Tricep Dips',
      'Close-Grip Bench Press',
      'Tricep Pushdown',
      'Overhead Extension',
      'Skull Crushers',
    ],
    'Legs': [
      'Squat',
      'Leg Press',
      'Lunges',
      'Leg Curl',
      'Leg Extension',
      'Calf Raises',
    ],
    'Core': [
      'Plank',
      'Crunches',
      'Russian Twists',
      'Leg Raises',
      'Mountain Climbers',
    ],
    'Cardio': [
      'Running',
      'Cycling',
      'Rowing',
      'Jump Rope',
      'Elliptical',
    ],
  };
  
  // Validation
  static const int minPasswordLength = 6;
  static const int maxNameLength = 50;
  
  // Pagination
  static const int workoutsPerPage = 20;
}
