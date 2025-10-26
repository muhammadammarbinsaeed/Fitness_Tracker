import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../providers/auth_provider.dart';
import '../../providers/workout_provider.dart';
import '../../models/workout_model.dart';
import '../../models/exercise_model.dart';
import '../../utils/theme.dart';
import '../../utils/constants.dart';
import 'add_exercise_screen.dart';

class StartWorkoutScreen extends StatefulWidget {
  const StartWorkoutScreen({super.key});

  @override
  State<StartWorkoutScreen> createState() => _StartWorkoutScreenState();
}

class _StartWorkoutScreenState extends State<StartWorkoutScreen> {
  final _nameController = TextEditingController();
  final _notesController = TextEditingController();
  final List<WorkoutExercise> _exercises = [];
  final DateTime _startTime = DateTime.now();
  
  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _addExercise() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddExerciseScreen(),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        _exercises.add(WorkoutExercise(
          exerciseId: result['exerciseId'],
          exerciseName: result['exerciseName'],
          muscleGroup: result['muscleGroup'],
          sets: [],
        ));
      });
    }
  }

  void _addSet(int exerciseIndex) {
    setState(() {
      final exercise = _exercises[exerciseIndex];
      exercise.sets.add(ExerciseSet(
        setNumber: exercise.sets.length + 1,
        reps: 0,
        weight: 0,
      ));
    });
  }

  void _updateSet(int exerciseIndex, int setIndex, int reps, double weight) {
    setState(() {
      _exercises[exerciseIndex].sets[setIndex] = ExerciseSet(
        setNumber: setIndex + 1,
        reps: reps,
        weight: weight,
        completed: true,
      );
    });
  }

  void _removeExercise(int index) {
    setState(() {
      _exercises.removeAt(index);
    });
  }

  void _removeSet(int exerciseIndex, int setIndex) {
    setState(() {
      _exercises[exerciseIndex].sets.removeAt(setIndex);
      // Renumber remaining sets
      for (int i = 0; i < _exercises[exerciseIndex].sets.length; i++) {
        _exercises[exerciseIndex].sets[i] = _exercises[exerciseIndex].sets[i].copyWith(
          setNumber: i + 1,
        );
      }
    });
  }

  Future<void> _saveWorkout() async {
    if (_exercises.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one exercise'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final workoutProvider = Provider.of<WorkoutProvider>(context, listen: false);

    final duration = DateTime.now().difference(_startTime).inMinutes;
    final workoutName = _nameController.text.trim().isEmpty
        ? 'Workout ${DateTime.now().day}/${DateTime.now().month}'
        : _nameController.text.trim();

    final success = await workoutProvider.createWorkout(
      userId: authProvider.user!.uid,
      name: workoutName,
      date: DateTime.now(),
      duration: duration,
      exercises: _exercises,
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
    );

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Workout saved successfully!'),
            backgroundColor: AppTheme.successColor,
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(workoutProvider.errorMessage ?? 'Failed to save workout'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Workout'),
        actions: [
          TextButton(
            onPressed: _saveWorkout,
            child: const Text(
              'Finish',
              style: TextStyle(
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Workout Name
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Workout Name (Optional)',
                hintText: 'e.g., Chest Day',
                prefixIcon: Icon(Icons.edit_outlined),
              ),
            ),

            const SizedBox(height: AppTheme.spacingL),

            // Exercises List
            if (_exercises.isEmpty)
              Container(
                padding: const EdgeInsets.all(AppTheme.spacingXL),
                decoration: BoxDecoration(
                  color: AppTheme.cardColor,
                  borderRadius: BorderRadius.circular(AppTheme.radiusL),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.fitness_center_outlined,
                      size: 64,
                      color: AppTheme.textTertiary,
                    ),
                    const SizedBox(height: AppTheme.spacingM),
                    Text(
                      'No exercises added',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppTheme.spacingS),
                    Text(
                      'Tap the button below to add exercises',
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              ..._exercises.asMap().entries.map((entry) {
                final index = entry.key;
                final exercise = entry.value;
                return _buildExerciseCard(index, exercise);
              }).toList(),

            const SizedBox(height: AppTheme.spacingL),

            // Add Exercise Button
            OutlinedButton.icon(
              onPressed: _addExercise,
              icon: const Icon(Icons.add),
              label: const Text('Add Exercise'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: const BorderSide(color: AppTheme.primaryColor),
                foregroundColor: AppTheme.primaryColor,
              ),
            ),

            const SizedBox(height: AppTheme.spacingL),

            // Notes
            TextField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notes (Optional)',
                hintText: 'Add any notes about this workout',
                prefixIcon: Icon(Icons.note_outlined),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExerciseCard(int exerciseIndex, WorkoutExercise exercise) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Exercise Header
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercise.exerciseName,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        exercise.muscleGroup,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  color: AppTheme.errorColor,
                  onPressed: () => _removeExercise(exerciseIndex),
                ),
              ],
            ),

            const SizedBox(height: AppTheme.spacingM),

            // Sets Header
            if (exercise.sets.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: AppTheme.spacingS),
                child: Row(
                  children: [
                    const SizedBox(width: 40),
                    Expanded(
                      child: Text(
                        'Reps',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Weight (kg)',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    const SizedBox(width: 40),
                  ],
                ),
              ),

            // Sets List
            ...exercise.sets.asMap().entries.map((entry) {
              final setIndex = entry.key;
              final set = entry.value;
              return _buildSetRow(exerciseIndex, setIndex, set);
            }).toList(),

            const SizedBox(height: AppTheme.spacingS),

            // Add Set Button
            TextButton.icon(
              onPressed: () => _addSet(exerciseIndex),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Set'),
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSetRow(int exerciseIndex, int setIndex, ExerciseSet set) {
    final repsController = TextEditingController(text: set.reps > 0 ? set.reps.toString() : '');
    final weightController = TextEditingController(text: set.weight > 0 ? set.weight.toString() : '');

    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spacingS),
      child: Row(
        children: [
          // Set Number
          SizedBox(
            width: 40,
            child: Text(
              '${set.setNumber}',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
          ),

          // Reps Input
          Expanded(
            child: TextField(
              controller: repsController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                hintText: '0',
                contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              ),
              onChanged: (value) {
                final reps = int.tryParse(value) ?? 0;
                final weight = double.tryParse(weightController.text) ?? 0;
                _updateSet(exerciseIndex, setIndex, reps, weight);
              },
            ),
          ),

          const SizedBox(width: AppTheme.spacingS),

          // Weight Input
          Expanded(
            child: TextField(
              controller: weightController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                hintText: '0',
                contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              ),
              onChanged: (value) {
                final reps = int.tryParse(repsController.text) ?? 0;
                final weight = double.tryParse(value) ?? 0;
                _updateSet(exerciseIndex, setIndex, reps, weight);
              },
            ),
          ),

          // Delete Set
          SizedBox(
            width: 40,
            child: IconButton(
              icon: const Icon(Icons.close, size: 20),
              color: AppTheme.textTertiary,
              onPressed: () => _removeSet(exerciseIndex, setIndex),
            ),
          ),
        ],
      ),
    );
  }
}
