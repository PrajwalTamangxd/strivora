import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../theme/palette.dart';
import '../view/model/user_model.dart';
import '../viewmodel/user_view_model.dart';
import 'scan_food_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _localPhotoPath;

  // ---- Demo data (replace with real data from Firebase later) ----
  static const int _streak = 12;
  static const String _xp = '2,480';
  static const int _level = 14;
  static const int _doneThisWeek = 4;
  static const int _weeklyGoal = 5;
  static const int _caloriesEaten = 1420;
  static const int _caloriesBurned = 380;
  static const int _calorieGoal = 2200;

  static const _weekdays = [
    'MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY',
    'FRIDAY', 'SATURDAY', 'SUNDAY',
  ];
  static const _months = [
    'JANUARY', 'FEBRUARY', 'MARCH', 'APRIL', 'MAY', 'JUNE',
    'JULY', 'AUGUST', 'SEPTEMBER', 'OCTOBER', 'NOVEMBER', 'DECEMBER',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        context.read<UserViewModel>().getUserById(uid);
      }
    });
  }

  String get _dateText {
    final n = DateTime.now();
    return '${_weekdays[n.weekday - 1]}, ${n.day} ${_months[n.month - 1]}';
  }

  String get _firstName {
    final vm = context.read<UserViewModel>();
    if (vm.user != null && vm.user!.name.trim().isNotEmpty) {
      final name = vm.user!.name.trim().split(' ').first;
      if (name.isNotEmpty) {
        return name[0].toUpperCase() + name.substring(1);
      }
    }
    final user = FirebaseAuth.instance.currentUser;
    var name = user?.displayName?.trim() ?? '';
    if (name.isEmpty) name = user?.email?.split('@').first ?? '';
    if (name.isEmpty) return 'Athlete';
    name = name.split(' ').first;
    return name[0].toUpperCase() + name.substring(1);
  }

  void _soon(BuildContext context, String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void _openScan(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ScanFoodScreen()),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        setState(() {
          _localPhotoPath = pickedFile.path;
        });

        final uid = FirebaseAuth.instance.currentUser?.uid;
        if (uid != null && mounted) {
          final vm = context.read<UserViewModel>();
          final current = vm.user;
          final updatedUser = UserModel(
            id: current?.id ?? uid,
            name: current?.name ?? (_firstName),
            email: current?.email ?? (FirebaseAuth.instance.currentUser?.email ?? ''),
            photoUrl: pickedFile.path,
            xp: current?.xp ?? 0,
            level: current?.level ?? 1,
            streak: current?.streak ?? 0,
            heightCm: current?.heightCm,
            weightKg: current?.weightKg,
            calorieGoal: current?.calorieGoal ?? 2200,
            weeklyGoal: current?.weeklyGoal ?? 5,
          );
          await vm.editProfile(uid, updatedUser);
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile picture updated successfully!')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick image: $e')),
        );
      }
    }
  }

  Future<void> _removeImage() async {
    setState(() {
      _localPhotoPath = null;
    });
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null && mounted) {
      final vm = context.read<UserViewModel>();
      if (vm.user != null) {
        final updatedUser = UserModel(
          id: vm.user!.id,
          name: vm.user!.name,
          email: vm.user!.email,
          photoUrl: null,
          xp: vm.user!.xp,
          level: vm.user!.level,
          streak: vm.user!.streak,
          heightCm: vm.user!.heightCm,
          weightKg: vm.user!.weightKg,
          calorieGoal: vm.user!.calorieGoal,
          weeklyGoal: vm.user!.weeklyGoal,
        );
        await vm.editProfile(uid, updatedUser);
      }
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile picture removed.')),
      );
    }
  }

  void _showImagePickerModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final vm = context.watch<UserViewModel>();
        final currentPhoto = _localPhotoPath ?? vm.user?.photoUrl;
        final hasPhoto = currentPhoto != null && currentPhoto.isNotEmpty;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Palette.muted.withAlpha(102),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text('Profile Picture', style: Fonts.display(22)),
                const SizedBox(height: 4),
                Text(
                  'Choose how you would like to set your photo',
                  style: Fonts.body(12, color: Palette.muted),
                ),
                const SizedBox(height: 20),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Palette.limeTint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.photo_camera_rounded, color: Palette.lime),
                  ),
                  title: Text('Camera', style: Fonts.body(15, weight: FontWeight.w700)),
                  subtitle: Text('Take a new photo with camera', style: Fonts.body(11, color: Palette.muted)),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _pickImage(ImageSource.camera);
                  },
                ),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Palette.purpleTint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.photo_library_rounded, color: Palette.purple),
                  ),
                  title: Text('Gallery', style: Fonts.body(15, weight: FontWeight.w700)),
                  subtitle: Text('Choose an existing photo from gallery', style: Fonts.body(11, color: Palette.muted)),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _pickImage(ImageSource.gallery);
                  },
                ),
                if (hasPhoto) ...[
                  const SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Palette.coralTint,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.delete_outline_rounded, color: Palette.coral),
                    ),
                    title: Text('Remove Photo', style: Fonts.body(15, color: Palette.coral, weight: FontWeight.w700)),
                    onTap: () {
                      Navigator.of(ctx).pop();
                      _removeImage();
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 22),
            _buildCoachCard(context),
            const SizedBox(height: 12),
            const Row(
              children: [
                Expanded(
                  child: _StatTile(
                    icon: Icons.local_fire_department_rounded,
                    iconColor: Palette.lime,
                    tint: Palette.limeTint,
                    value: '$_streak',
                    label: 'day streak',
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _StatTile(
                    icon: Icons.bolt_rounded,
                    iconColor: Palette.purple,
                    tint: Palette.purpleTint,
                    value: _xp,
                    label: 'XP · Level $_level',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildWeekCard(),
            const SizedBox(height: 12),
            _CaloriesCard(
              eaten: _caloriesEaten,
              burned: _caloriesBurned,
              goal: _calorieGoal,
              onScan: () => _openScan(context),
            ),
            const SizedBox(height: 26),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('Quick start', style: Fonts.display(24)),
                GestureDetector(
                  onTap: () => _soon(context, 'All actions coming soon'),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      'View all',
                      style: Fonts.body(12,
                          color: Palette.lime, weight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _QuickCard(
                    icon: Icons.play_arrow_rounded,
                    iconColor: Palette.lime,
                    tint: Palette.limeTint,
                    title: 'Start\nworkout',
                    onTap: () => _soon(context, 'Workouts coming soon'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickCard(
                    icon: Icons.photo_camera_rounded,
                    iconColor: Palette.lime,
                    tint: Palette.limeTint,
                    title: 'Scan\nfood',
                    onTap: () => _openScan(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _QuickCard(
                    icon: Icons.auto_awesome_rounded,
                    iconColor: Palette.purple,
                    tint: Palette.purpleTint,
                    title: 'Ask AI\ncoach',
                    onTap: () => _soon(context, 'AI coach coming soon'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickCard(
                    icon: Icons.person_rounded,
                    iconColor: Palette.coral,
                    tint: Palette.coralTint,
                    title: 'Find a\ntrainer',
                    onTap: () => _soon(context, 'Trainers coming soon'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final vm = context.watch<UserViewModel>();
    final photoUrl = _localPhotoPath ?? vm.user?.photoUrl ?? FirebaseAuth.instance.currentUser?.photoURL;

    ImageProvider imageProvider = const AssetImage('assets/images/default_pfp.png');
    if (photoUrl != null && photoUrl.isNotEmpty) {
      if (photoUrl.startsWith('http')) {
        imageProvider = NetworkImage(photoUrl);
      } else {
        imageProvider = FileImage(File(photoUrl));
      }
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _dateText,
                style: Fonts.body(11,
                    color: Palette.muted,
                    weight: FontWeight.w700,
                    letterSpacing: 1.4),
              ),
              const SizedBox(height: 10),
              Text.rich(
                TextSpan(
                  style: Fonts.display(46),
                  children: [
                    const TextSpan(text: 'Forge your best,\n'),
                    TextSpan(
                      text: '$_firstName.',
                      style: const TextStyle(color: Palette.lime),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: () => _showImagePickerModal(context),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Palette.surface,
                      border: Border.all(color: Palette.lime, width: 2),
                      image: DecorationImage(
                        image: imageProvider,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                        color: Palette.lime,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        size: 11,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: () => _soon(context, 'No new notifications'),
              child: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Palette.surface,
                  border: Border.all(color: Palette.border),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Icon(Icons.notifications_none_rounded,
                        color: Colors.white, size: 22),
                    Positioned(
                      top: 11,
                      right: 12,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Palette.coral,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCoachCard(BuildContext context) {
    return GestureDetector(
      onTap: () => _soon(context, 'Workout player coming soon'),
      child: Container(
        height: 200,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Palette.border),
          gradient: const LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Color(0xFF232A25), Color(0xFF0B0D0C)],
          ),
        ),
        child: Stack(
          children: [
            const Positioned(
              right: -10,
              top: 10,
              child: Icon(Icons.fitness_center_rounded,
                  size: 150, color: Color(0x0FFFFFFF)),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0x66C6F432)),
                      color: const Color(0x331C2309),
                    ),
                    child: Text(
                      'COACH PICK',
                      style: Fonts.body(9,
                          color: Palette.lime,
                          weight: FontWeight.w800,
                          letterSpacing: 1.1),
                    ),
                  ),
                  const Spacer(),
                  Text('Upper Body\nPower', style: Fonts.display(36)),
                  const SizedBox(height: 4),
                  Text(
                    '42 min · Intermediate',
                    style: Fonts.body(12,
                        color: Palette.muted, weight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 18,
              bottom: 18,
              child: Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: Palette.lime,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.play_arrow_rounded,
                    color: Colors.black, size: 30),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeekCard() {
    const letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final percent = ((_doneThisWeek / _weeklyGoal) * 100).round();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Palette.border),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'THIS WEEK',
                      style: Fonts.body(10,
                          color: Palette.muted,
                          weight: FontWeight.w700,
                          letterSpacing: 1.4),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$_doneThisWeek of $_weeklyGoal workouts',
                      style: Fonts.body(15, weight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              Text('$percent%', style: Fonts.display(34, color: Palette.lime)),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (i) {
              final date = monday.add(Duration(days: i)).day;
              final state = i < _doneThisWeek
                  ? _DayState.done
                  : i == _doneThisWeek
                  ? _DayState.today
                  : _DayState.upcoming;
              return _DayDot(letter: letters[i], date: date, state: state);
            }),
          ),
        ],
      ),
    );
  }
}

enum _DayState { done, today, upcoming }

class _DayDot extends StatelessWidget {
  const _DayDot({
    required this.letter,
    required this.date,
    required this.state,
  });

  final String letter;
  final int date;
  final _DayState state;

  @override
  Widget build(BuildContext context) {
    late final Color fill;
    Border? border;
    late final Widget child;

    switch (state) {
      case _DayState.done:
        fill = Palette.lime;
        child = const Icon(Icons.check_rounded, size: 18, color: Colors.black);
        break;
      case _DayState.today:
        fill = Palette.limeTint;
        border = Border.all(color: Palette.lime, width: 1.5);
        child = Text(letter,
            style: Fonts.body(12, color: Palette.lime, weight: FontWeight.w800));
        break;
      case _DayState.upcoming:
        fill = Palette.surfaceHigh;
        child = Text(letter,
            style: Fonts.body(12, color: Palette.muted, weight: FontWeight.w800));
        break;
    }

    return Column(
      children: [
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: fill,
            border: border,
          ),
          child: child,
        ),
        const SizedBox(height: 6),
        Text('$date',
            style: Fonts.body(10, color: Palette.dim, weight: FontWeight.w600)),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.iconColor,
    required this.tint,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final Color tint;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Palette.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: Fonts.display(24)),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Fonts.body(11,
                      color: Palette.muted, weight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickCard extends StatelessWidget {
  const _QuickCard({
    required this.icon,
    required this.iconColor,
    required this.tint,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color tint;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 128,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Palette.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Palette.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: tint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const Spacer(),
            Text(title, style: Fonts.display(20)),
          ],
        ),
      ),
    );
  }
}

class _CaloriesCard extends StatelessWidget {
  const _CaloriesCard({
    required this.eaten,
    required this.burned,
    required this.goal,
    required this.onScan,
  });

  final int eaten;
  final int burned;
  final int goal;
  final VoidCallback onScan;

  String _fmt(int n) => n.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (m) => ',',
  );

  @override
  Widget build(BuildContext context) {
    final left = goal - eaten + burned;
    final progress = (eaten / goal).clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "TODAY'S CALORIES",
                      style: Fonts.body(10,
                          color: Palette.muted,
                          weight: FontWeight.w700,
                          letterSpacing: 1.4),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${_fmt(eaten)} / ${_fmt(goal)} kcal',
                      style: Fonts.body(15, weight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onScan,
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Palette.limeTint,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0x66C6F432)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.photo_camera_rounded,
                          color: Palette.lime, size: 16),
                      const SizedBox(width: 6),
                      Text('Scan',
                          style: Fonts.body(12,
                              color: Palette.lime, weight: FontWeight.w800)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            height: 8,
            decoration: BoxDecoration(
              color: Palette.surfaceHigh,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: progress,
                child: Container(
                  decoration: BoxDecoration(
                    color: Palette.lime,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _MiniStat(label: 'Eaten', value: _fmt(eaten)),
              _MiniStat(label: 'Burned', value: _fmt(burned)),
              _MiniStat(label: 'Left', value: _fmt(left < 0 ? 0 : left)),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: Fonts.display(24)),
          Text(label,
              style: Fonts.body(11,
                  color: Palette.muted, weight: FontWeight.w500)),
        ],
      ),
    );
  }
}