import 'package:flashcard_ds/external.dart';
import 'package:flutter/material.dart';

class InputLoginWidget extends StatelessWidget {
  final String label;
  final String placeholder;
  final IconData icon;
  final String? initialValue;
  final void Function(String?) onChanged;
  final String? Function(String?) validator;

  const InputLoginWidget({
    super.key,
    required this.label,
    required this.placeholder,
    required this.icon,
    required this.initialValue,
    required this.onChanged,
    required this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        DSInputText(
          placeholder: placeholder,
          initialValue: initialValue,
          onChanged: onChanged,
          keyboardType: TextInputType.emailAddress,
          validator: validator,
        ),
      ],
    );
  }
}
