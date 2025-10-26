import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/workout_provider.dart';
import '../../models/workout_model.dart';
import '../../utils/theme.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  String _selectedPeriod = 'Week';
  final List<String> _periods = ['Week', 'Month', '3 Months', 'Year'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Period Selector
            SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _periods.length,
                itemBuilder: (context, index) {
                  final period = _periods[index];
                  final isSelected = period == _selectedPeriod;

                  return Padding(
                    padding: const EdgeInsets.only(right: AppTheme.spacingS),
                    child: FilterChip(
                      label: Text(period),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          _selectedPeriod = period;
                        });
                      },
                      backgroundColor: AppTheme.surfaceColor,
                      selectedColor: AppTheme.primaryColor,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : AppTheme.textSecondary,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: AppTheme.spacingXL),

            // Statistics Summary
            _buildStatsSummary(),

            const SizedBox(height: AppTheme.spacingXL),

            // Workout Frequency Chart
            Text(
              'Workout Frequency',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: AppTheme.spacingM),
            _buildWorkoutChart(),

            const SizedBox(height: AppTheme.spacingXL),

            // Volume Chart
            Text(
              'Total Volume',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: AppTheme.spacingM),
            _buildVolumeChart(),

            const SizedBox(height: AppTheme.spacingXL),

            // Recent Achievements
            Text(
              'Recent Achievements',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: AppTheme.spacingM),
            _buildAchievements(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsSummary() {
    return Consumer2<AuthProvider, WorkoutProvider>(
      builder: (context, authProvider, workoutProvider, child) {
        final workouts = _getWorkoutsForPeriod(workoutProvider.workouts);
        final stats = workoutProvider.calculateStats(workouts);

        return Container(
          padding: const EdgeInsets.all(AppTheme.spacingL),
          decoration: BoxDecoration(
            gradient: AppTheme.cardGradient,
            borderRadius: BorderRadius.circular(AppTheme.radiusL),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildStatItem(
                      'Workouts',
                      '${stats['totalWorkouts']}',
                      Icons.fitness_center,
                    ),
                  ),
                  Expanded(
                    child: _buildStatItem(
                      'Total Sets',
                      '${stats['totalSets']}',
                      Icons.format_list_numbered,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spacingL),
              Row(
                children: [
                  Expanded(
                    child: _buildStatItem(
                      'Total Time',
                      '${stats['totalDuration']} min',
                      Icons.timer,
                    ),
                  ),
                  Expanded(
                    child: _buildStatItem(
                      'Avg Duration',
                      '${stats['averageDuration'].toStringAsFixed(0)} min',
                      Icons.trending_up,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.primaryColor, size: 32),
        const SizedBox(height: AppTheme.spacingS),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildWorkoutChart() {
    return Consumer<WorkoutProvider>(
      builder: (context, workoutProvider, child) {
        final workouts = _getWorkoutsForPeriod(workoutProvider.workouts);
        
        if (workouts.isEmpty) {
          return _buildEmptyChart('No workout data available');
        }

        final chartData = _prepareWorkoutChartData(workouts);

        return Container(
          height: 200,
          padding: const EdgeInsets.all(AppTheme.spacingM),
          decoration: BoxDecoration(
            color: AppTheme.cardColor,
            borderRadius: BorderRadius.circular(AppTheme.radiusL),
          ),
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: chartData.values.reduce((a, b) => a > b ? a : b) + 1,
              barTouchData: BarTouchData(enabled: false),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      final keys = chartData.keys.toList();
                      if (value.toInt() >= 0 && value.toInt() < keys.length) {
                        return Text(
                          keys[value.toInt()],
                          style: Theme.of(context).textTheme.bodySmall,
                        );
                      }
                      return const Text('');
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              gridData: FlGridData(show: false),
              borderData: FlBorderData(show: false),
              barGroups: chartData.entries.map((entry) {
                final index = chartData.keys.toList().indexOf(entry.key);
                return BarChartGroupData(
                  x: index,
                  barRods: [
                    BarChartRodData(
                      toY: entry.value.toDouble(),
                      color: AppTheme.primaryColor,
                      width: 20,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(4),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildVolumeChart() {
    return Consumer<WorkoutProvider>(
      builder: (context, workoutProvider, child) {
        final workouts = _getWorkoutsForPeriod(workoutProvider.workouts);
        
        if (workouts.isEmpty) {
          return _buildEmptyChart('No volume data available');
        }

        final chartData = _prepareVolumeChartData(workouts);

        return Container(
          height: 200,
          padding: const EdgeInsets.all(AppTheme.spacingM),
          decoration: BoxDecoration(
            color: AppTheme.cardColor,
            borderRadius: BorderRadius.circular(AppTheme.radiusL),
          ),
          child: LineChart(
            LineChartData(
              gridData: FlGridData(show: false),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      final keys = chartData.keys.toList();
                      if (value.toInt() >= 0 && value.toInt() < keys.length) {
                        return Text(
                          keys[value.toInt()],
                          style: Theme.of(context).textTheme.bodySmall,
                        );
                      }
                      return const Text('');
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              borderData: FlBorderData(show: false),
              lineBarsData: [
                LineChartBarData(
                  spots: chartData.entries.map((entry) {
                    final index = chartData.keys.toList().indexOf(entry.key);
                    return FlSpot(index.toDouble(), entry.value / 1000);
                  }).toList(),
                  isCurved: true,
                  color: AppTheme.secondaryColor,
                  barWidth: 3,
                  dotData: FlDotData(show: true),
                  belowBarData: BarAreaData(
                    show: true,
                    color: AppTheme.secondaryColor.withOpacity(0.2),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyChart(String message) {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(AppTheme.spacingL),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
      ),
      child: Center(
        child: Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    );
  }

  Widget _buildAchievements() {
    return Consumer<WorkoutProvider>(
      builder: (context, workoutProvider, child) {
        final workouts = workoutProvider.workouts;
        
        if (workouts.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(AppTheme.spacingL),
            decoration: BoxDecoration(
              color: AppTheme.cardColor,
              borderRadius: BorderRadius.circular(AppTheme.radiusL),
            ),
            child: Center(
              child: Text(
                'Complete workouts to unlock achievements',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          );
        }

        return Column(
          children: [
            _buildAchievementCard(
              '🔥 Workout Streak',
              '${_calculateStreak(workouts)} days',
              'Keep it up!',
            ),
            const SizedBox(height: AppTheme.spacingS),
            _buildAchievementCard(
              '💪 Total Workouts',
              '${workouts.length}',
              'You\'re doing great!',
            ),
            const SizedBox(height: AppTheme.spacingS),
            _buildAchievementCard(
              '⏱️ Longest Workout',
              '${_getLongestWorkout(workouts)} min',
              'That\'s dedication!',
            ),
          ],
        );
      },
    );
  }

  Widget _buildAchievementCard(String title, String value, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: AppTheme.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  List<WorkoutModel> _getWorkoutsForPeriod(List<WorkoutModel> allWorkouts) {
    final now = DateTime.now();
    DateTime startDate;

    switch (_selectedPeriod) {
      case 'Week':
        startDate = now.subtract(const Duration(days: 7));
        break;
      case 'Month':
        startDate = now.subtract(const Duration(days: 30));
        break;
      case '3 Months':
        startDate = now.subtract(const Duration(days: 90));
        break;
      case 'Year':
        startDate = now.subtract(const Duration(days: 365));
        break;
      default:
        startDate = now.subtract(const Duration(days: 7));
    }

    return allWorkouts.where((workout) => workout.date.isAfter(startDate)).toList();
  }

  Map<String, int> _prepareWorkoutChartData(List<WorkoutModel> workouts) {
    Map<String, int> data = {};
    
    for (var workout in workouts) {
      final day = DateFormat('E').format(workout.date);
      data[day] = (data[day] ?? 0) + 1;
    }

    return data;
  }

  Map<String, double> _prepareVolumeChartData(List<WorkoutModel> workouts) {
    Map<String, double> data = {};
    
    for (var workout in workouts) {
      final day = DateFormat('E').format(workout.date);
      data[day] = (data[day] ?? 0) + workout.totalVolume;
    }

    return data;
  }

  int _calculateStreak(List<WorkoutModel> workouts) {
    if (workouts.isEmpty) return 0;

    workouts.sort((a, b) => b.date.compareTo(a.date));
    int streak = 0;
    DateTime currentDate = DateTime.now();

    for (var workout in workouts) {
      final difference = currentDate.difference(workout.date).inDays;
      if (difference <= 1) {
        streak++;
        currentDate = workout.date;
      } else {
        break;
      }
    }

    return streak;
  }

  int _getLongestWorkout(List<WorkoutModel> workouts) {
    if (workouts.isEmpty) return 0;
    return workouts.map((w) => w.duration).reduce((a, b) => a > b ? a : b);
  }
}
