import 'package:flutter/material.dart';

import '../theme/palette.dart';

/// Reusable text field in the Strivora dark + lime style.
/// Uses only Palette and Fonts from theme/palette.dart.
/// Set [isPassword] to get a built-in show/hide toggle.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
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
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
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