
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme/palette.dart';
import '../utils/validators.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  final AuthService _auth = AuthService();

  bool _loading = false;
  bool _emailSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendResetEmail() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      await _auth.sendPasswordReset(_emailController.text.trim());

      if (!mounted) return;

      setState(() {
        _emailSent = true;
      });
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AuthService.messageFor(e)),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Something went wrong. Please try again.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  InputDecoration _emailDecoration() {
    return InputDecoration(
      hintText: 'Enter your email address',
      hintStyle: Fonts.body(
        14,
        color: Palette.muted,
        weight: FontWeight.w500,
      ),
      prefixIcon: const Icon(
        Icons.mail_outline_rounded,
        color: Palette.muted,
      ),
      filled: true,
      fillColor: Palette.surface,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 18,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Palette.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Palette.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Palette.lime,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Palette.coral),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Palette.coral,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: Palette.lime.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Icon(
            Icons.lock_reset_rounded,
            color: Palette.lime,
            size: 28,
          ),
        ),
        const SizedBox(height: 28),
        Text(
          _emailSent ? 'Check your\ninbox.' : 'Forgot your\npassword?',
          style: Fonts.display(
            42,
            color: Colors.white,
          ).copyWith(height: 1.05),
        ),
        const SizedBox(height: 12),
        Text(
          _emailSent
              ? 'If an account matches this email, you will receive a password reset link shortly.'
              : 'No worries. Enter your registered email and we will send you a link to reset your password.',
          style: Fonts.body(
            14,
            color: Palette.muted,
            weight: FontWeight.w500,
          ).copyWith(height: 1.6),
        ),
      ],
    );
  }

  Widget _buildEmailForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'EMAIL ADDRESS',
            style: Fonts.body(
              11,
              color: Palette.muted,
              weight: FontWeight.w800,
            ).copyWith(letterSpacing: 1.2),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            style: Fonts.body(
              14,
              color: Colors.white,
              weight: FontWeight.w500,
            ),
            cursorColor: Palette.lime,
            decoration: _emailDecoration(),
            validator: (value) =>
                Validators.email((value ?? '').trim()),
            onFieldSubmitted: (_) => _sendResetEmail(),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 56,
            child: ElevatedButton(
              onPressed: _loading ? null : _sendResetEmail,
              style: ElevatedButton.styleFrom(
                backgroundColor: Palette.lime,
                foregroundColor: Palette.background,
                disabledBackgroundColor:
                Palette.lime.withValues(alpha: 0.6),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: _loading
                  ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Palette.background,
                ),
              )
                  : Text(
                'Send reset link',
                style: Fonts.body(
                  15,
                  color: Palette.background,
                  weight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccess() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Palette.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Palette.border),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.mark_email_read_outlined,
                color: Palette.lime,
                size: 26,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  _emailController.text.trim(),
                  style: Fonts.body(
                    14,
                    color: Colors.white,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'What to do next',
          style: Fonts.body(
            15,
            color: Colors.white,
            weight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 14),
        _instruction(
          '01',
          'Open your email inbox.',
        ),
        _instruction(
          '02',
          'Find the password reset email from Firebase/Strivora.',
        ),
        _instruction(
          '03',
          'Tap the link and follow the instructions to create a new password.',
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 54,
          child: OutlinedButton(
            onPressed: _loading ? null : _sendResetEmail,
            style: OutlinedButton.styleFrom(
              foregroundColor: Palette.lime,
              side: const BorderSide(color: Palette.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text(
              'Resend reset email',
              style: Fonts.body(
                14,
                color: Palette.lime,
                weight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _instruction(String number, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            number,
            style: Fonts.body(
              12,
              color: Palette.lime,
              weight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              description,
              style: Fonts.body(
                13,
                color: Palette.muted,
                weight: FontWeight.w500,
              ).copyWith(height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Palette.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white,
                  ),
                  tooltip: 'Back to login',
                ),
              ),
              const SizedBox(height: 28),
              _buildHeader(),
              const SizedBox(height: 40),
              _emailSent ? _buildSuccess() : _buildEmailForm(),
              const SizedBox(height: 32),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Back to login',
                  style: Fonts.body(
                    13,
                    color: Palette.lime,
                    weight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
