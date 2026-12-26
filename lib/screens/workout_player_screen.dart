import 'dart:async';

import 'package:flutter/material.dart';

import '../view/model/workout_model.dart';

class WorkoutPlayerScreen extends StatefulWidget {
  final WorkoutModel workout;

  const WorkoutPlayerScreen({
    super.key,
    required this.workout,
  });

  @override
  State<WorkoutPlayerScreen> createState() =>
      _WorkoutPlayerScreenState();
}

class _WorkoutPlayerScreenState extends State<WorkoutPlayerScreen> {
  Timer? _timer;

  int _exerciseIndex = 0;
  int _currentSet = 1;
  int _remainingSeconds = 0;

  bool _isRunning = false;
  bool _isResting = false;
  bool _hasStarted = false;
  bool _completed = false;

  WorkoutExercise get _exercise =>
      widget.workout.exercises[_exerciseIndex];

  @override
  void initState() {
    super.initState();
    _remainingSeconds = _exercise.durationSeconds;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    if (_completed || _isRunning) return;

    setState(() {
      _isRunning = true;
      _hasStarted = true;
    });

    _timer = Timer.periodic(
      const Duration(seconds: 1),
          (_) => _tick(),
    );
  }

  void _pauseTimer() {
    _timer?.cancel();

    setState(() {
      _isRunning = false;
    });
  }

  void _tick() {
    if (!mounted || _completed) return;

    if (_remainingSeconds > 1) {
      setState(() {
        _remainingSeconds--;
      });
      return;
    }

    _timer?.cancel();

    if (!_isResting && _currentSet < _exercise.sets) {
      setState(() {
        _isResting = true;
        _remainingSeconds = _exercise.restSeconds;
        _isRunning = false;
      });
    } else if (_isResting) {
      setState(() {
        _isResting = false;
        _currentSet++;
        _remainingSeconds = _exercise.durationSeconds;
        _isRunning = false;
      });
    } else {
      _goToNextExercise();
    }
  }

  void _goToNextExercise() {
    _timer?.cancel();

    if (_exerciseIndex < widget.workout.exercises.length - 1) {
      setState(() {
        _exerciseIndex++;
        _currentSet = 1;
        _isResting = false;
        _remainingSeconds = _exercise.durationSeconds;
        _isRunning = false;
      });
    } else {
      _finishWorkout();
    }
  }

  void _goToPreviousExercise() {
    if (_exerciseIndex == 0) return;

    _timer?.cancel();

    setState(() {
      _exerciseIndex--;
      _currentSet = 1;
      _isResting = false;
      _remainingSeconds = _exercise.durationSeconds;
      _isRunning = false;
    });
  }

  Future<void> _confirmExit() async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Leave workout?'),
        content: const Text(
          'Your current workout session will not be marked as completed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Continue workout'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );

    if (shouldExit == true && mounted) {
      _timer?.cancel();
      Navigator.pop(context, false);
    }
  }

  void _finishWorkout() {
    if (_completed) return;

    _timer?.cancel();

    setState(() {
      _completed = true;
      _isRunning = false;
    });

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          Icons.emoji_events_rounded,
          size: 55,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: const Text('Workout Completed!'),
        content: Text(
          'Amazing work! You finished ${widget.workout.title}.',
          textAlign: TextAlign.center,
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pop(context, true);
              },
              child: const Text('Finish'),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remaining = seconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${remaining.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final totalExercises = widget.workout.exercises.length;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _confirmExit();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Workout Player'),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: _confirmExit,
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'EXERCISE ${_exerciseIndex + 1} OF $totalExercises',
                      style: TextStyle(
                        color: primary,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    Text(
                      'Set $_currentSet / ${_exercise.sets}',
                      style: TextStyle(color: Colors.grey.shade400),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                LinearProgressIndicator(
                  value: (_exerciseIndex + 1) / totalExercises,
                  minHeight: 6,
                  backgroundColor: Colors.grey.shade800,
                  valueColor: AlwaysStoppedAnimation(primary),
                  borderRadius: BorderRadius.circular(10),
                ),

                const Spacer(),

                Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: primary, width: 5),
                    color: primary.withValues(alpha: 0.07),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _isResting ? 'REST' : 'WORK',
                        style: TextStyle(
                          color: primary,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 3,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _formatTime(_remainingSeconds),
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          fontFeatures: [
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _isRunning ? 'In progress' : 'Paused',
                        style: TextStyle(color: Colors.grey.shade400),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                Text(
                  _exercise.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  _exercise.description,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey.shade400,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  '${_exercise.reps} reps  •  '
                      '${_exercise.sets} sets  •  '
                      '${_exercise.muscleGroup}',
                  style: TextStyle(
                    color: primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 25),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _exerciseIndex > 0
                            ? _goToPreviousExercise
                            : null,
                        icon: const Icon(Icons.skip_previous),
                        label: const Text('Previous'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                        ),
                        onPressed: _isRunning
                            ? _pauseTimer
                            : _startTimer,
                        icon: Icon(
                          _isRunning
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                        ),
                        label: Text(
                          _isRunning
                              ? 'Pause'
                              : _hasStarted
                              ? 'Resume'
                              : 'Start',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _goToNextExercise,
                        icon: const Icon(Icons.skip_next),
                        label: const Text('Next'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}