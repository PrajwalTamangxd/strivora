import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/auth_service.dart';
import '../theme/palette.dart';
import '../utils/validators.dart';
import 'main_shell.dart';
import 'signup_screen.dart';
import 'forgot_password_screen.dart';

const String _appName = 'Strivora'; // change here if you rename the app

/// Login screen – design "C · Lime hero", wired to your real
/// AuthService, MainShell and SignupScreen.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _passFocus = FocusNode();

  // Created only when needed, so the screen can be built without Firebase.
  late final AuthService _auth = AuthService();

  bool _loading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _passFocus.dispose();
    super.dispose();
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // ---------------------------------------------------------- validation
  String? _validateEmail(String? v) => Validators.email((v ?? '').trim());

  String? _validatePassword(String? v) =>
      (v == null || v.isEmpty) ? 'Enter your password.' : null;

  // --------------------------------------------------------------- login
  Future<void> _login() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final email = _emailCtrl.text.trim();
    final password = _passCtrl.text;

    setState(() => _loading = true);
    try {
      await _auth.signInWithEmail(email: email, password: password);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainShell()),
            (_) => false,
      );
    } on FirebaseAuthException catch (e) {
      if (mounted) _toast(AuthService.messageFor(e));
    } catch (_) {
      if (mounted) _toast('Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ----------------------------------------------------- forgot password
  void _forgotPassword() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const ForgotPasswordScreen(),
      ),
    );
  }

  void _openSignup() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SignupScreen()),
    );
  }

  // --------------------------------------------------------------- build
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark
          .copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: Palette.lime,
        body: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              keyboardDismissBehavior:
              ScrollViewKeyboardDismissBehavior.onDrag,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      _buildHero(),
                      Expanded(child: _buildSheet(context)),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// Lime top part: logo + big headline.
  Widget _buildHero() {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    'assets/images/logo_icon.png',
                    width: 44,
                    height: 44,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  _appName.toUpperCase(),
                  style: Fonts.display(22, color: Palette.background)
                      .copyWith(letterSpacing: 1),
                ),
              ],
            ),
            const SizedBox(height: 40),
            Text(
              'Welcome\nback.',
              style: Fonts.display(60, color: Palette.background)
                  .copyWith(height: 0.95),
            ),
          ],
        ),
      ),
    );
  }

  /// Dark rounded sheet with the form.
  Widget _buildSheet(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(24, 32, 24, 24 + bottomInset),
      decoration: const BoxDecoration(
        color: Palette.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Form(
            key: _formKey,
            child: Column(
              children: [
                _LoginField(
                  hintText: 'Email',
                  icon: Icons.mail_outline_rounded,
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  validator: _validateEmail,
                  onFieldSubmitted: (_) => _passFocus.requestFocus(),
                ),
                const SizedBox(height: 14),
                _LoginField(
                  hintText: 'Password',
                  icon: Icons.lock_outline_rounded,
                  isPassword: true,
                  controller: _passCtrl,
                  focusNode: _passFocus,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  validator: _validatePassword,
                  onFieldSubmitted: (_) => _login(),
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _forgotPassword,
              style: TextButton.styleFrom(foregroundColor: Palette.lime),
              child: Text(
                'Forgot password?',
                style: Fonts.body(13,
                    color: Palette.lime, weight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 56,
            child: ElevatedButton(
              onPressed: _loading ? null : _login,
              style: ElevatedButton.styleFrom(
                backgroundColor: Palette.lime,
                foregroundColor: Palette.background,
                disabledBackgroundColor: Palette.lime.withValues(alpha: 0.7),
                disabledForegroundColor: Palette.background,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: _loading
                  ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Palette.background,
                ),
              )
                  : Text('Log in',
                  style: Fonts.body(16,
                      color: Palette.background,
                      weight: FontWeight.w800)),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 56,
            child: OutlinedButton.icon(
              onPressed: () => _toast('Google sign-in coming soon'),
              icon: const Icon(Icons.g_mobiledata_rounded,
                  size: 32, color: Colors.white),
              label: Text('Continue with Google',
                  style: Fonts.body(15, weight: FontWeight.w700)),
              style: OutlinedButton.styleFrom(
                backgroundColor: Palette.surface,
                side: const BorderSide(color: Palette.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('New to $_appName?',
                  style: Fonts.body(13,
                      color: Palette.muted, weight: FontWeight.w500)),
              TextButton(
                onPressed: _openSignup,
                style: TextButton.styleFrom(foregroundColor: Palette.lime),
                child: Text('Create account',
                    style: Fonts.body(13,
                        color: Palette.lime, weight: FontWeight.w800)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Text field in the Strivora dark + lime style (private to this screen).
/// Set [isPassword] to get a built-in show/hide toggle.
class _LoginField extends StatefulWidget {
  const _LoginField({
    required this.hintText,
    this.controller,
    this.focusNode,
    this.icon,
    this.isPassword = false,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.onFieldSubmitted,
    this.autofillHints,
  });

  final String hintText;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final IconData? icon;
  final bool isPassword;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? Function(String?)? validator;
  final void Function(String)? onFieldSubmitted;
  final Iterable<String>? autofillHints;

  @override
  State<_LoginField> createState() => _LoginFieldState();
}

class _LoginFieldState extends State<_LoginField> {
  bool _obscure = true;

  OutlineInputBorder _border(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      obscureText: widget.isPassword && _obscure,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      validator: widget.validator,
      onFieldSubmitted: widget.onFieldSubmitted,
      autofillHints: widget.autofillHints,
      style: Fonts.body(14, weight: FontWeight.w500),
      cursorColor: Palette.lime,
      decoration: InputDecoration(
        hintText: widget.hintText,
        hintStyle:
        Fonts.body(14, color: Palette.muted, weight: FontWeight.w500),
        filled: true,
        fillColor: Palette.surface,
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        prefixIcon: widget.icon == null
            ? null
            : Icon(widget.icon, color: Palette.muted),
        suffixIcon: widget.isPassword
            ? IconButton(
          tooltip: _obscure ? 'Show password' : 'Hide password',
          icon: Icon(
            _obscure
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: Palette.muted,
          ),
          onPressed: () => setState(() => _obscure = !_obscure),
        )
            : null,
        errorStyle:
        Fonts.body(12, color: Palette.coral, weight: FontWeight.w600),
        border: _border(Palette.border),
        enabledBorder: _border(Palette.border),
        focusedBorder: _border(Palette.lime, 1.5),
        errorBorder: _border(Palette.coral),
        focusedErrorBorder: _border(Palette.coral, 1.5),
      ),
    );
  }
}