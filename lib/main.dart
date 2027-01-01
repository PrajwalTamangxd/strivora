import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'theme/palette.dart';

import 'package:provider/provider.dart';
import 'repo/user_repo_impl.dart';
import 'viewmodel/user_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  const debugToken = String.fromEnvironment('APP_CHECK_DEBUG_TOKEN');

  await FirebaseAppCheck.instance.activate(
    providerAndroid: kDebugMode
        ? AndroidDebugProvider(
      debugToken: debugToken.isEmpty ? null : debugToken,
    )
        : const AndroidPlayIntegrityProvider(),
  );
  // Always require login when the app starts.
  // await FirebaseAuth.instance.signOut(); changed by prajwal

  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  runApp(
    ChangeNotifierProvider(
      create: (_) => UserViewModel(userRepo: UserRepoImpl()),
      child: const StrivoraApp(),
    ),
  );
}

class StrivoraApp extends StatelessWidget {
  const StrivoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Strivora',
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: Palette.background,
        colorScheme: const ColorScheme.dark(
          primary: Palette.lime,
          surface: Palette.surface,
        ),
        snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Palette.surfaceHigh,
          contentTextStyle: TextStyle(color: Colors.white),
        ),
      ),
      home: const LoginScreen(),
    );
  }
}