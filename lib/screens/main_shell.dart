import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../theme/palette.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const _items = [
    _NavData('Home', Icons.home_rounded),
    _NavData('Workouts', Icons.fitness_center_rounded),
    _NavData('AI', Icons.auto_awesome_rounded),
    _NavData('Ranking', Icons.emoji_events_rounded),
    _NavData('Profile', Icons.person_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Palette.background,
      body: IndexedStack(
        index: _index,
        children: const [
          HomeScreen(),
          _ComingSoon(title: 'Workouts', icon: Icons.fitness_center_rounded),
          _ComingSoon(title: 'AI coach', icon: Icons.auto_awesome_rounded),
          _ComingSoon(title: 'Ranking', icon: Icons.emoji_events_rounded),
          _ProfileTab(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Palette.surface,
          border: Border(top: BorderSide(color: Palette.border)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
            child: Row(
              children: List.generate(_items.length, (i) {
                return Expanded(
                  child: _NavItem(
                    data: _items[i],
                    selected: i == _index,
                    onTap: () => setState(() => _index = i),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavData {
  const _NavData(this.label, this.icon);
  final String label;
  final IconData icon;
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.data,
    required this.selected,
    required this.onTap,
  });

  final _NavData data;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Palette.lime : Palette.dim;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            width: 54,
            height: 34,
            decoration: BoxDecoration(
              color: selected ? Palette.limeTint : Colors.transparent,
              borderRadius: BorderRadius.circular(17),
            ),
            child: Icon(data.icon, color: color, size: 22),
          ),
          const SizedBox(height: 3),
          Text(
            data.label,
            style: Fonts.body(10, color: color, weight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _ComingSoon extends StatelessWidget {
  const _ComingSoon({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Palette.lime),
            const SizedBox(height: 14),
            Text(title, style: Fonts.display(32)),
            const SizedBox(height: 4),
            Text('Coming soon',
                style: Fonts.body(13,
                    color: Palette.muted, weight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab();

  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final email = FirebaseAuth.instance.currentUser?.email ?? '';

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Profile', style: Fonts.display(34)),
            const SizedBox(height: 6),
            Text(email,
                style: Fonts.body(13,
                    color: Palette.muted, weight: FontWeight.w500)),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton(
                onPressed: () => _logout(context),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Palette.surface,
                  side: const BorderSide(color: Palette.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text('Log out',
                    style: Fonts.body(14, weight: FontWeight.w800)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}