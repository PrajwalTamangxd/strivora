import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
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

  bool _ready = false;
  bool _failed = false;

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
    setState(() => _failed = false);
    await vm.getUserById(uid);
    if (!mounted) return;
    final user = vm.user;
    if (user == null) {
      setState(() => _failed = true);
      return;
    }
    _name.text = user.name;
    _height.text = user.heightCm?.toString() ?? '';
    _weight.text = user.weightKg?.toString() ?? '';
    _calories.text = '${user.calorieGoal}';
    _weekly.text = '${user.weeklyGoal}';
    setState(() => _ready = true);
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final vm = context.read<UserViewModel>();
    final old = vm.user!;
    final ok = await vm.editProfile(
      old.id,
      UserModel(
        id: old.id,
        name: _name.text.trim(),
        email: old.email,
        xp: old.xp,
        level: old.level,
        streak: old.streak,
        heightCm: double.tryParse(_height.text.trim()),
        weightKg: double.tryParse(_weight.text.trim()),
        calorieGoal: int.parse(_calories.text.trim()),
        weeklyGoal: int.parse(_weekly.text.trim()),
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? 'Profile saved' : vm.error ?? 'Could not save'),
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
    final saving = context.watch<UserViewModel>().loading;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Profile', style: Fonts.display(34)),
              Text(FirebaseAuth.instance.currentUser?.email ?? '',
                  style: Fonts.body(13, color: Palette.muted)),
              const SizedBox(height: 24),
              if (_ready) ...[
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
                FilledButton(
                  onPressed: saving ? null : _save,
                  child: Text(saving ? 'Saving...' : 'Save changes'),
                ),
              ] else if (_failed) ...[
                Text("Couldn't load your profile.", style: Fonts.body(14)),
                TextButton(onPressed: _load, child: const Text('Try again')),
              ] else
                const Center(child: CircularProgressIndicator()),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: _logout, child: const Text('Log out')),
            ],
          ),
        ),
      ),
    );
  }
}