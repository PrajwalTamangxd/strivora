import 'package:flutter/material.dart';

import '../repo/workout_repo_impl.dart';
import '../view/model/workout_model.dart';
import '../viewmodel/workout_view_model.dart';
import 'workout_detail_screen.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  late final WorkoutViewModel _viewModel;

  @override
  void initState() {
    super.initState();

    _viewModel = WorkoutViewModel(
      workoutRepo: WorkoutRepoImpl(),
    );

    _viewModel.loadWorkouts();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Color get _lime => Theme.of(context).colorScheme.primary;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Workouts',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
      ),
      body: AnimatedBuilder(
        animation: _viewModel,
        builder: (context, child) {
          if (_viewModel.loading) {
            return Center(
              child: CircularProgressIndicator(color: _lime),
            );
          }

          if (_viewModel.error != null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_viewModel.error!),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _viewModel.loadWorkouts,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _viewModel.loadWorkouts,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Train smarter.',
                  style: TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Choose a workout and start building your strength.',
                  style: TextStyle(color: Colors.grey.shade400),
                ),
                const SizedBox(height: 24),

                _sectionTitle('Muscle Groups'),
                const SizedBox(height: 12),

                SizedBox(
                  height: 42,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: WorkoutViewModel.categories.length,
                    separatorBuilder: (_, _) =>
                    const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final category =
                      WorkoutViewModel.categories[index];

                      final selected =
                          _viewModel.selectedCategory == category;

                      return ChoiceChip(
                        label: Text(category),
                        selected: selected,
                        onSelected: (_) =>
                            _viewModel.setCategory(category),
                        selectedColor: _lime,
                        labelStyle: TextStyle(
                          color: selected ? Colors.black : Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                        backgroundColor:
                        Theme.of(context).colorScheme.surface,
                        side: BorderSide.none,
                      );
                    },
                  ),
                ),

                const SizedBox(height: 22),
                _sectionTitle('Difficulty'),
                const SizedBox(height: 12),

                Wrap(
                  spacing: 8,
                  children: WorkoutViewModel.difficulties.map((level) {
                    final selected =
                        _viewModel.selectedDifficulty == level;

                    return ChoiceChip(
                      label: Text(level),
                      selected: selected,
                      onSelected: (_) =>
                          _viewModel.setDifficulty(level),
                      selectedColor: _lime,
                      labelStyle: TextStyle(
                        color: selected ? Colors.black : Colors.white,
                      ),
                      backgroundColor:
                      Theme.of(context).colorScheme.surface,
                      side: BorderSide.none,
                    );
                  }).toList(),
                ),

                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _sectionTitle('Available Workouts'),
                    Text(
                      '${_viewModel.workouts.length} workouts',
                      style: TextStyle(color: Colors.grey.shade400),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                if (_viewModel.workouts.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 50),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 45,
                            color: Colors.grey.shade500,
                          ),
                          const SizedBox(height: 12),
                          const Text('No workouts found'),
                          TextButton(
                            onPressed: () {
                              _viewModel.setCategory('All');
                              _viewModel.setDifficulty('All');
                            },
                            child: const Text('Clear filters'),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ..._viewModel.workouts.map(
                        (workout) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _WorkoutCard(
                        workout: workout,
                        onTap: () => _openWorkout(workout),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Future<void> _openWorkout(WorkoutModel workout) async {
    final completed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => WorkoutDetailScreen(workout: workout),
      ),
    );

    if (completed == true && mounted) {
      _viewModel.recordCompletion();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Workout completed! Great job!'),
        ),
      );
    }
  }
}

class _WorkoutCard extends StatelessWidget {
  final WorkoutModel workout;
  final VoidCallback onTap;

  const _WorkoutCard({
    required this.workout,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.fitness_center_rounded,
                      color: primary,
                      size: 26,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: Colors.grey.shade500,
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Text(
                workout.title,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                workout.description,
                style: TextStyle(
                  color: Colors.grey.shade400,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 15),
              Wrap(
                spacing: 14,
                runSpacing: 8,
                children: [
                  _info(Icons.timer_outlined,
                      '${workout.durationMinutes} min'),
                  _info(Icons.local_fire_department_outlined,
                      '${workout.calories} kcal'),
                  _info(Icons.fitness_center_outlined,
                      workout.difficulty),
                  _info(Icons.list_alt_rounded,
                      '${workout.totalExercises} exercises'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _info(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: Colors.grey.shade400),
        const SizedBox(width: 5),
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade400,
          ),
        ),
      ],
    );
  }
}