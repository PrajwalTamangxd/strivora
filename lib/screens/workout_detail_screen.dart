
import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';

import '../view/model/workout_model.dart';
import 'workout_player_screen.dart';

class WorkoutDetailScreen extends StatelessWidget {
  final WorkoutModel workout;

  const WorkoutDetailScreen({
    super.key,
    required this.workout,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final surface = Theme.of(context).colorScheme.surface;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Details'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
        children: [
          // WORKOUT OVERVIEW
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.fitness_center_rounded,
                  size: 42,
                  color: primary,
                ),
                const SizedBox(height: 18),
                Text(
                  workout.title,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  workout.description,
                  style: TextStyle(
                    color: Colors.grey.shade400,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 18,
                  runSpacing: 12,
                  children: [
                    _stat(
                      Icons.timer_outlined,
                      '${workout.durationMinutes} min',
                    ),
                    _stat(
                      Icons.local_fire_department_outlined,
                      '${workout.calories} kcal',
                    ),
                    _stat(
                      Icons.fitness_center,
                      workout.difficulty,
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          // WORKOUT SUMMARY
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _summaryItem(
                  workout.totalExercises.toString(),
                  'Exercises',
                  Icons.list_alt_rounded,
                  primary,
                ),
                _summaryItem(
                  workout.totalSets.toString(),
                  'Total sets',
                  Icons.repeat_rounded,
                  primary,
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'Exercise Learning Center',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            'Learn proper technique, understand your muscles '
                'and improve your workout form.',
            style: TextStyle(
              color: Colors.grey.shade400,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 16),

          // EXERCISE CARDS
          ...workout.exercises.asMap().entries.map((entry) {
            final index = entry.key;
            final exercise = entry.value;

            return _buildExerciseCard(
              context,
              index,
              exercise,
              primary,
              surface,
            );
          }),
        ],
      ),

      // START WORKOUT BUTTON
      bottomSheet: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(16),
          color: Theme.of(context).scaffoldBackgroundColor,
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () => _startWorkout(context),
            child: const Text(
              'Start Workout',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // =====================================================
  // EXERCISE CARD
  // =====================================================

  Widget _buildExerciseCard(
      BuildContext context,
      int index,
      WorkoutExercise exercise,
      Color primary,
      Color surface,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
        ),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          childrenPadding: const EdgeInsets.fromLTRB(
            16,
            0,
            16,
            18,
          ),
          leading: CircleAvatar(
            backgroundColor: primary.withValues(alpha: 0.15),
            foregroundColor: primary,
            child: Text('${index + 1}'),
          ),
          title: Text(
            exercise.name,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Text(
              '${exercise.sets} sets × ${exercise.reps} reps  •  '
                  '${exercise.durationSeconds}s work',
              style: TextStyle(
                color: primary,
                fontSize: 12,
              ),
            ),
          ),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                exercise.description,
                style: TextStyle(
                  color: Colors.grey.shade400,
                  height: 1.5,
                ),
              ),
            ),

            const SizedBox(height: 18),

            // 3D DEMONSTRATION
            _sectionTitle(
              '3D Exercise Demonstration',
              Icons.view_in_ar_rounded,
              primary,
            ),

            const SizedBox(height: 10),

            _build3DViewer(exercise, primary),

            const SizedBox(height: 20),

            // MUSCLE GROUPS
            _sectionTitle(
              'Muscles Worked',
              Icons.accessibility_new_rounded,
              primary,
            ),

            const SizedBox(height: 10),

            _muscleGroup(
              'Primary Muscles',
              exercise.primaryMuscles,
              primary,
            ),

            const SizedBox(height: 10),

            _muscleGroup(
              'Secondary Muscles',
              exercise.secondaryMuscles,
              Colors.purpleAccent,
            ),

            const SizedBox(height: 18),

            // WHY THIS EXERCISE
            _sectionTitle(
              'Why This Exercise?',
              Icons.lightbulb_outline_rounded,
              primary,
            ),

            const SizedBox(height: 8),

            _descriptionText(
              exercise.whyItMatters,
            ),

            const SizedBox(height: 18),

            // INSTRUCTIONS
            _sectionTitle(
              'How To Perform',
              Icons.format_list_numbered_rounded,
              primary,
            ),

            const SizedBox(height: 10),

            ...exercise.instructions.asMap().entries.map((entry) {
              return _instructionItem(
                entry.key + 1,
                entry.value,
                primary,
              );
            }),

            const SizedBox(height: 18),

            // BREATHING
            _sectionTitle(
              'Breathing Technique',
              Icons.air_rounded,
              primary,
            ),

            const SizedBox(height: 8),

            _descriptionText(exercise.breathing),

            const SizedBox(height: 18),

            // COMMON MISTAKES
            _sectionTitle(
              'Common Mistakes',
              Icons.warning_amber_rounded,
              Colors.orangeAccent,
            ),

            const SizedBox(height: 10),

            ...exercise.commonMistakes.map((mistake) {
              return _bulletItem(
                mistake,
                Colors.orangeAccent,
              );
            }),

            const SizedBox(height: 18),

            // BEGINNER MODIFICATION
            _variationCard(
              title: 'Beginner Modification',
              description: exercise.beginnerModification,
              icon: Icons.trending_down_rounded,
              color: Colors.lightBlueAccent,
            ),

            const SizedBox(height: 10),

            // ADVANCED VARIATION
            _variationCard(
              title: 'Advanced Variation',
              description: exercise.advancedVariation,
              icon: Icons.trending_up_rounded,
              color: Colors.purpleAccent,
            ),

            const SizedBox(height: 12),

            Text(
              'Training tip: Use a comfortable range of motion, '
                  'maintain control and stop if you experience pain.',
              style: TextStyle(
                color: Colors.grey.shade500,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // 3D VIEWER
  // =====================================================

  Widget _build3DViewer(
      WorkoutExercise exercise,
      Color primary,
      ) {
    if (exercise.modelAsset == null ||
        exercise.modelAsset!.trim().isEmpty) {
      return Container(
        height: 230,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.black26,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: primary.withValues(alpha: 0.25),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.view_in_ar_rounded,
              size: 55,
              color: primary,
            ),
            const SizedBox(height: 12),
            const Text(
              '3D Demonstration Coming Soon',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 7),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'A 3D exercise model will appear here '
                    'once its model asset is added.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: SizedBox(
        height: 280,
        child: ModelViewer(
          src: exercise.modelAsset!,
          alt: '${exercise.name} 3D demonstration',
          cameraControls: true,
          autoRotate: true,
          disableZoom: false,
          backgroundColor: Colors.transparent,
          animationName: exercise.animationName,
          autoPlay: true,
        ),
      ),
    );
  }

  // =====================================================
  // MUSCLE GROUP CHIPS
  // =====================================================

  Widget _muscleGroup(
      String title,
      List<String> muscles,
      Color color,
      ) {
    if (muscles.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.grey.shade400,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: muscles.map((muscle) {
            return Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: color.withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                muscle,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // =====================================================
  // SECTION TITLE
  // =====================================================

  Widget _sectionTitle(
      String title,
      IconData icon,
      Color color,
      ) {
    return Row(
      children: [
        Icon(
          icon,
          size: 19,
          color: color,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  // =====================================================
  // DESCRIPTION
  // =====================================================

  Widget _descriptionText(String description) {
    if (description.trim().isEmpty) {
      return Text(
        'Information will be added soon.',
        style: TextStyle(
          color: Colors.grey.shade500,
          fontSize: 13,
        ),
      );
    }

    return Text(
      description,
      style: TextStyle(
        color: Colors.grey.shade300,
        height: 1.6,
        fontSize: 13,
      ),
    );
  }

  // =====================================================
  // INSTRUCTION ITEM
  // =====================================================

  Widget _instructionItem(
      int number,
      String instruction,
      Color primary,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 13,
            backgroundColor: primary.withValues(alpha: 0.15),
            foregroundColor: primary,
            child: Text(
              '$number',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              instruction,
              style: TextStyle(
                color: Colors.grey.shade300,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // BULLET ITEM
  // =====================================================

  Widget _bulletItem(
      String text,
      Color color,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.circle,
            size: 7,
            color: color,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: Colors.grey.shade300,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // VARIATION CARD
  // =====================================================

  Widget _variationCard({
    required String title,
    required String description,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: color,
            size: 21,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description.isEmpty
                      ? 'Coming soon.'
                      : description,
                  style: TextStyle(
                    color: Colors.grey.shade300,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // WORKOUT STAT
  // =====================================================

  Widget _stat(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17),
        const SizedBox(width: 6),
        Text(text),
      ],
    );
  }

  Widget _summaryItem(
      String value,
      String label,
      IconData icon,
      Color color,
      ) {
    return Column(
      children: [
        Icon(
          icon,
          color: color,
          size: 23,
        ),
        const SizedBox(height: 7),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey.shade400,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  // =====================================================
  // START WORKOUT
  // =====================================================

  Future<void> _startWorkout(BuildContext context) async {
    final completed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => WorkoutPlayerScreen(
          workout: workout,
        ),
      ),
    );

    if (completed == true && context.mounted) {
      Navigator.pop(context, true);
    }
  }
}
