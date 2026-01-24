import 'package:flutter/material.dart';

class JournalInputField extends StatelessWidget {
  final Key? fieldKey;
  final String label;
  final String hint;
  final ValueChanged<String> onChanged;
  final int maxLines;

  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;

  const JournalInputField({
    super.key,
    this.fieldKey,
    required this.label,
    required this.hint,
    required this.onChanged,
    this.maxLines = 1,
    this.keyboardType,
    this.textInputAction,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: fieldKey,
      keyboardType: keyboardType ?? (maxLines > 1 ? TextInputType.multiline : TextInputType.text),
      textInputAction: textInputAction ?? (maxLines > 1 ? TextInputAction.newline : TextInputAction.next),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(), // Keeping for now as it's standard material, but ensure it matches theme
      ),
      onChanged: onChanged,
      maxLines: maxLines,
    );
  }
}
