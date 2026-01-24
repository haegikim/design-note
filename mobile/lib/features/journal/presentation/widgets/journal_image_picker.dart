import 'package:flutter/material.dart';

class JournalImagePicker extends StatelessWidget {
  const JournalImagePicker({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      color: Colors.grey[300],
      child: const Center(
        child: Icon(Icons.camera_alt, size: 48, color: Colors.grey),
      ),
    );
  }
}
