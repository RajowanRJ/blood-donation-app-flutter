import 'package:flutter/material.dart';

class CustomInputField extends StatelessWidget {
  final String label;
  final TextEditingController? controller;
  final Widget? trailingIcon;
  final bool obscureText;
  final TextInputType keyboardType;
  final int? maxLength;
  final String? Function(String?)? validator;
  final bool readOnly;
  final Function(String)? onChanged;

  const CustomInputField({
    super.key,
    required this.label,
    this.controller,
    this.trailingIcon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.maxLength,
    this.validator,
    this.readOnly = false,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            maxLength: maxLength,
            validator: validator,
            readOnly: readOnly,
            onChanged: onChanged,
            decoration: InputDecoration(
              suffixIcon: trailingIcon,
              counterText: '', // Hide default counter below field
            ),
          ),
        ],
      ),
    );
  }
}
