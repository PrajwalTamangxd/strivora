import '../view/model/workout_model.dart';

abstract class WorkoutRepo {
  Future<List<WorkoutModel>> getWorkouts();
}