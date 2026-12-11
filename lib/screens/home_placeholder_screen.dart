import 'package:flutter/material.dart';

import 'main_shell.dart';

/// Old screen name kept so existing references still work.
/// It now simply shows the dashboard.
class HomePlaceholderScreen extends StatelessWidget {
  const HomePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) => const MainShell();
}