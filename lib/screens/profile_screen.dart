import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../theme/palette.dart';
import '../view/model/user_model.dart';
import '../viewmodel/user_view_model.dart';
import '../widgets/app_text_field.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  final _calories = TextEditingController();
  final _weekly = TextEditingController();

  bool _directTracking = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    for (final c in [_name, _height, _weight, _calories, _weekly]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final vm = context.read<UserViewModel>();
    await vm.getUserById(uid);
    if (!mounted) return;
    final user = vm.user;
    if (user != null) {
      _populateControllers(user);
    }
  }

  void _populateControllers(UserModel user) {
    _name.text = user.name;
    _height.text = user.heightCm?.toString() ?? '';
    _weight.text = user.weightKg?.toString() ?? '';
    _calories.text = '${user.calorieGoal}';
    _weekly.text = '${user.weeklyGoal}';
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
        final uid = FirebaseAuth.instance.currentUser?.uid;
        if (uid != null && mounted) {
          final vm = context.read<UserViewModel>();
          final current = vm.user;
          final updatedUser = UserModel(
            id: current?.id ?? uid,
            name: _name.text.trim().isNotEmpty ? _name.text.trim() : (current?.name ?? 'Athlete'),
            email: current?.email ?? (FirebaseAuth.instance.currentUser?.email ?? ''),
            photoUrl: pickedFile.path,
            xp: current?.xp ?? 0,
            level: current?.level ?? 1,
            streak: current?.streak ?? 0,
            heightCm: double.tryParse(_height.text.trim()) ?? current?.heightCm,
            weightKg: double.tryParse(_weight.text.trim()) ?? current?.weightKg,
            calorieGoal: int.tryParse(_calories.text.trim()) ?? current?.calorieGoal ?? 2200,
            weeklyGoal: int.tryParse(_weekly.text.trim()) ?? current?.weeklyGoal ?? 5,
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
        final currentPhoto = vm.user?.photoUrl;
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

  void _showEditProfileModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 24,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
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
                  Text('Edit Profile & Goals', style: Fonts.display(24)),
                  Text('Update your personal details below',
                      style: Fonts.body(12, color: Palette.muted)),
                  const SizedBox(height: 20),
                  _field(
                    'Name',
                    _name,
                    (v) => (v ?? '').trim().length < 2 ? 'Enter your name' : null,
                    type: TextInputType.name,
                  ),
                  _field('Height (cm)', _height,
                      (v) => _range(v, 50, 250, optional: true)),
                  _field('Weight (kg)', _weight,
                      (v) => _range(v, 20, 300, optional: true)),
                  _field('Daily calorie goal (kcal)', _calories,
                      (v) => _range(v, 1200, 6000, whole: true)),
                  _field('Workouts per week', _weekly,
                      (v) => _range(v, 1, 7, whole: true)),
                  const SizedBox(height: 10),
                  FilledButton(
                    onPressed: () async {
                      await _save();
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: Palette.lime,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text('Save Changes',
                        style: Fonts.body(14, weight: FontWeight.w800)),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final vm = context.read<UserViewModel>();
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final old = vm.user;
    final ok = await vm.editProfile(
      uid,
      UserModel(
        id: uid,
        name: _name.text.trim(),
        email: old?.email ?? FirebaseAuth.instance.currentUser?.email ?? '',
        photoUrl: old?.photoUrl,
        xp: old?.xp ?? 0,
        level: old?.level ?? 1,
        streak: old?.streak ?? 0,
        heightCm: double.tryParse(_height.text.trim()),
        weightKg: double.tryParse(_weight.text.trim()),
        calorieGoal: int.tryParse(_calories.text.trim()) ?? 2200,
        weeklyGoal: int.tryParse(_weekly.text.trim()) ?? 5,
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? 'Profile saved successfully' : vm.error ?? 'Could not save'),
    ));
  }

  Future<void> _logout() async {
    final ok = await context.read<UserViewModel>().logOut();
    if (!ok || !mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (_) => false,
    );
  }

  String? _range(String? v, num min, num max,
      {bool whole = false, bool optional = false}) {
    final text = (v ?? '').trim();
    if (text.isEmpty && optional) return null;
    final num? n = whole ? int.tryParse(text) : double.tryParse(text);
    if (n == null || n < min || n > max) return 'Enter $min to $max';
    return null;
  }

  Widget _field(String label, TextEditingController c,
      String? Function(String?) validator,
      {TextInputType type = TextInputType.number}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Fonts.body(12, color: Palette.muted)),
          const SizedBox(height: 6),
          AppTextField(
            hintText: label,
            controller: c,
            validator: validator,
            keyboardType: type,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<UserViewModel>();
    final user = vm.user;
    final photoUrl = user?.photoUrl ?? FirebaseAuth.instance.currentUser?.photoURL;

    ImageProvider imageProvider = const AssetImage('assets/images/default_pfp.png');
    if (photoUrl != null && photoUrl.isNotEmpty) {
      if (photoUrl.startsWith('http')) {
        imageProvider = NetworkImage(photoUrl);
      } else {
        imageProvider = FileImage(File(photoUrl));
      }
    }

    final displayName = (user?.name.isNotEmpty == true)
        ? user!.name
        : (FirebaseAuth.instance.currentUser?.displayName ??
        FirebaseAuth.instance.currentUser?.email?.split('@').first ??
        'Athlete');

    return Scaffold(
      backgroundColor: Palette.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ---- Top Bar ----
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(width: 40),
                  Text('Profile', style: Fonts.display(24)),
                  IconButton(
                    onPressed: _logout,
                    icon: const Icon(Icons.logout_rounded, color: Palette.coral, size: 22),
                    tooltip: 'Log out',
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // ---- Hero Card (Structured like Sample Layout) ----
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Palette.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Palette.border),
                ),
                child: Column(
                  children: [
                    // Top row: Left Badge | Center Avatar | Right Level
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Palette.limeTint,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0x66C6F432)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('ATHLETE',
                                  style: Fonts.body(9, color: Palette.lime, weight: FontWeight.w800, letterSpacing: 1.1)),
                              Text('Member', style: Fonts.body(11, color: Palette.muted)),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _showImagePickerModal(context),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 76,
                                height: 76,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Palette.surfaceHigh,
                                  border: Border.all(color: Palette.lime, width: 2.5),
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
                                  width: 24,
                                  height: 24,
                                  decoration: const BoxDecoration(
                                    color: Palette.lime,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt_rounded,
                                    size: 13,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Palette.purpleTint,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0x44A78BFA)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('${user?.level ?? 14} Lvl+',
                                  style: Fonts.body(12, color: Palette.purple, weight: FontWeight.w800)),
                              Text('${user?.streak ?? 12}d Streak',
                                  style: Fonts.body(11, color: Palette.muted)),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    Text(displayName, style: Fonts.display(32)),
                    const SizedBox(height: 2),
                    Text(
                      user?.email ?? FirebaseAuth.instance.currentUser?.email ?? '',
                      style: Fonts.body(12, color: Palette.muted),
                    ),

                    const SizedBox(height: 16),
                    const Divider(color: Palette.border, height: 1),
                    const SizedBox(height: 12),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Direct Tracking', style: Fonts.body(13, color: Palette.muted)),
                        Row(
                          children: [
                            const Icon(Icons.info_outline_rounded, size: 16, color: Palette.dim),
                            const SizedBox(width: 8),
                            Switch(
                              value: _directTracking,
                              activeThumbColor: Palette.lime,
                              activeTrackColor: Palette.limeTint,
                              onChanged: (val) {
                                setState(() => _directTracking = val);
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ---- "Add New / Update Stats" Card ----
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                decoration: BoxDecoration(
                  color: Palette.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Palette.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Update Goals', style: Fonts.display(20)),
                          const SizedBox(height: 2),
                          Text(
                            'Edit your height, weight & workout goals',
                            style: Fonts.body(11, color: Palette.muted),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _showEditProfileModal(context),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: Palette.lime,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.add_rounded, color: Colors.black, size: 28),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // ---- Lower Section Cards: Height, Weight, Calories, Workouts per week ----
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.height_rounded,
                      iconColor: Palette.lime,
                      tint: Palette.limeTint,
                      value: user?.heightCm != null ? '${user!.heightCm!.toStringAsFixed(0)} cm' : '--',
                      label: 'Height',
                      onTap: () => _showEditProfileModal(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.scale_rounded,
                      iconColor: Palette.purple,
                      tint: Palette.purpleTint,
                      value: user?.weightKg != null ? '${user!.weightKg!.toStringAsFixed(1)} kg' : '--',
                      label: 'Weight',
                      onTap: () => _showEditProfileModal(context),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.local_fire_department_rounded,
                      iconColor: Palette.coral,
                      tint: Palette.coralTint,
                      value: '${user?.calorieGoal ?? 2200} kcal',
                      label: 'Daily Calories',
                      onTap: () => _showEditProfileModal(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.fitness_center_rounded,
                      iconColor: Palette.lime,
                      tint: Palette.limeTint,
                      value: '${user?.weeklyGoal ?? 5} / week',
                      label: 'Workouts / Wk',
                      onTap: () => _showEditProfileModal(context),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.tint,
    required this.value,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color tint;
  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Palette.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Palette.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: tint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(height: 14),
            Text(value, style: Fonts.display(24)),
            const SizedBox(height: 2),
            Text(
              label,
              style: Fonts.body(11, color: Palette.muted, weight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}