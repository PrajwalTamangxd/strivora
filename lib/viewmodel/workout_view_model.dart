import 'package:flutter/material.dart';

import '../repo/workout_repo.dart';
import '../view/model/workout_model.dart';

class WorkoutViewModel extends ChangeNotifier {
  final WorkoutRepo workoutRepo;

  WorkoutViewModel({required this.workoutRepo});

  List<WorkoutModel> _workouts = [];
  List<WorkoutModel> get workouts => _filteredWorkouts;

  List<WorkoutModel> _filteredWorkouts = [];
  bool _loading = false;
  String? _error;

  String _selectedCategory = 'All';
  String _selectedDifficulty = 'All';

  int _completedWorkouts = 0;

  bool get loading => _loading;
  String? get error => _error;
  String get selectedCategory => _selectedCategory;
  String get selectedDifficulty => _selectedDifficulty;
  int get completedWorkouts => _completedWorkouts;

  static const List<String> categories = [
    'All',
    'Upper Body',
    'Legs',
    'Abs',
    'Full Body',
  ];

  static const List<String> difficulties = [
    'All',
    'Beginner',
    'Intermediate',
    'Advanced',
  ];

  Future<void> loadWorkouts() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _workouts = await workoutRepo.getWorkouts();
      _applyFilters();
    } catch (e) {
      _error = 'Unable to load workouts. Please try again.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void setCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
    notifyListeners();
  }

  void setDifficulty(String difficulty) {
    _selectedDifficulty = difficulty;
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    _filteredWorkouts = _workouts.where((workout) {
      final categoryMatches = _selectedCategory == 'All' ||
          workout.category == _selectedCategory;

      final difficultyMatches = _selectedDifficulty == 'All' ||
          workout.difficulty == _selectedDifficulty;

      return categoryMatches && difficultyMatches;
    }).toList();
  }

  void recordCompletion() {
    _completedWorkouts++;
    notifyListeners();
  }
}