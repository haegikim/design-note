import 'package:flutter/material.dart';

class JournalImagePicker extends StatelessWidget {
  const JournalImagePicker({super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        // TODO: Implement image picking
      },
      child: Container(
        height: 200,
        color: Theme.of(context).colorScheme.surfaceVariant,
        child: Center(
          child: Icon(
            Icons.camera_alt, 
            size: 48, 
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            semanticLabel: 'Take Photo',
          ),
        ),
      ),
    );
  }
}
