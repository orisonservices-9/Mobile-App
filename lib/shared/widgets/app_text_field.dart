import 'package:flutter/material.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.labelText,
    this.prefixIcon,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.maxLength,
    this.autofillHints,
  });

  final TextEditingController controller;
  final String labelText;
  final Widget? prefixIcon;
  final TextInputType keyboardType;
  final bool obscureText;
  final int? maxLength;
  final Iterable<String>? autofillHints;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      maxLength: maxLength,
      autofillHints: autofillHints,
      decoration: InputDecoration(
        labelText: labelText,
        prefixIcon: prefixIcon,
        counterText: '',
      ),
    );
  }
}
