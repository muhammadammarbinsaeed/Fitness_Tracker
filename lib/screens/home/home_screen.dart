import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/workout_provider.dart';
import '../../utils/theme.dart';
import '../../widgets/common/stat_card.dart';
import '../../widgets/common/recent_workout_card.dart';
import '../workout/start_workout_screen.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final workoutProvider = Provider.of<WorkoutProvider>(context, listen: false);
    
    if (authProvider.user != null) {
      workoutProvider.loadUserWorkouts(authProvider.user!.uid);
      workoutProvider.loadExercises();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            _loadData();
          },
          child: CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                floating: true,
                expandedHeight: 120,
                backgroundColor: AppTheme.backgroundColor,
                flexibleSpace: FlexibleSpaceBar(
                  background: Padding(
                    padding: const EdgeInsets.all(AppTheme.spacingL),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Consumer<AuthProvider>(
                          builder: (context, authProvider, child) {
                            return Text(
                              'Hello, ${authProvider.user?.name ?? "User"}!',
                              style: Theme.of(context).textTheme.displaySmall,
                            );
                          },
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormat('EEEE, MMMM d').format(DateTime.now()),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              
              // Content
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.spacingL),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Quick Action Button
                      _buildQuickActionButton(context),
                      
                      const SizedBox(height: AppTheme.spacingXL),
                      
                      // Stats Section
                      Text(
                        'This Week',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      
                      const SizedBox(height: AppTheme.spacingM),
                      
                      _buildWeeklyStats(),
                      
                      const SizedBox(height: AppTheme.spacingXL),
                      
                      // Recent Workouts
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Recent Workouts',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          TextButton(
                            onPressed: () {
                              // Navigate to all workouts
                            },
                            child: const Text('See All'),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: AppTheme.spacingM),
                      
                      _buildRecentWorkouts(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionButton(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const StartWorkoutScreen(),
              ),
            );
          },
          borderRadius: BorderRadius.circular(AppTheme.radiusL),
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.spacingL),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.add,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                const SizedBox(width: AppTheme.spacingM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Start Workout',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Begin tracking your exercises',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWeeklyStats() {
    return Consumer<WorkoutProvider>(
      builder: (context, workoutProvider, child) {
        final now = DateTime.now();
        final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
        final endOfWeek = startOfWeek.add(const Duration(days: 6));
        
        final weekWorkouts = workoutProvider.workouts.where((workout) {
          return workout.date.isAfter(startOfWeek.subtract(const Duration(days: 1))) &&
                 workout.date.isBefore(endOfWeek.add(const Duration(days: 1)));
        }).toList();
        
        final stats = workoutProvider.calculateStats(weekWorkouts);
        
        return Row(
          children: [
            Expanded(
              child: StatCard(
                icon: Icons.fitness_center,
                label: 'Workouts',
                value: '${stats['totalWorkouts']}',
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(width: AppTheme.spacingM),
            Expanded(
              child: StatCard(
                icon: Icons.timer_outlined,
                label: 'Minutes',
                value: '${stats['totalDuration']}',
                color: AppTheme.secondaryColor,
              ),
            ),
            const SizedBox(width: AppTheme.spacingM),
            Expanded(
              child: StatCard(
                icon: Icons.trending_up,
                label: 'Volume',
                value: '${(stats['totalVolume'] / 1000).toStringAsFixed(1)}k',
                color: AppTheme.accentColor,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRecentWorkouts() {
    return Consumer<WorkoutProvider>(
      builder: (context, workoutProvider, child) {
        if (workoutProvider.workouts.isEmpty) {
          return Container(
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
                  'No workouts yet',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppTheme.spacingS),
                Text(
                  'Start your first workout to see it here',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }
        
        final recentWorkouts = workoutProvider.workouts.take(5).toList();
        
        return Column(
          children: recentWorkouts.map((workout) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppTheme.spacingM),
              child: RecentWorkoutCard(workout: workout),
            );
          }).toList(),
        );
      },
    );
  }
}
