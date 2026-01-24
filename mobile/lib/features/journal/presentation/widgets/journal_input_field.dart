import 'package:flutter/material.dart';

class JournalInputField extends StatelessWidget {
  final Key? fieldKey;
  final String label;
  final String hint;
  final ValueChanged<String> onChanged;
  final int maxLines;

  const JournalInputField({
    super.key,
    this.fieldKey,
    required this.label,
    required this.hint,
    required this.onChanged,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: fieldKey,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
      ),
      onChanged: onChanged,
      maxLines: maxLines,
    );
  }
}
