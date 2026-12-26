
class WorkoutExercise {
  final String name;
  final String description;
  final int sets;
  final int reps;
  final int durationSeconds;
  final int restSeconds;
  final String muscleGroup;

  // Exercise education
  final String whyItMatters;
  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;
  final List<String> instructions;
  final String breathing;
  final List<String> commonMistakes;
  final String beginnerModification;
  final String advancedVariation;

  // Optional 3D demonstration
  final String? modelAsset;
  final String? animationName;

  const WorkoutExercise({
    required this.name,
    required this.description,
    required this.sets,
    required this.reps,
    required this.durationSeconds,
    required this.restSeconds,
    required this.muscleGroup,
    this.whyItMatters = '',
    this.primaryMuscles = const [],
    this.secondaryMuscles = const [],
    this.instructions = const [],
    this.breathing = '',
    this.commonMistakes = const [],
    this.beginnerModification = '',
    this.advancedVariation = '',
    this.modelAsset,
    this.animationName,
  });
}

class WorkoutModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final String difficulty;
  final int durationMinutes;
  final int calories;
  final List<WorkoutExercise> exercises;

  const WorkoutModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.difficulty,
    required this.durationMinutes,
    required this.calories,
    required this.exercises,
  });

  int get totalExercises => exercises.length;

  int get totalSets =>
      exercises.fold(0, (total, exercise) => total + exercise.sets);
}
