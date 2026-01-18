import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers.dart';

// Simple state provider to track form values for this screen
final journalFormProvider = StateNotifierProvider.autoDispose<JournalFormNotifier, JournalFormState>((ref) {
  return JournalFormNotifier();
});

class JournalFormState {
  final String good;
  final String bad;
  final String change;
  final bool isSaving;

  bool get isValid => good.isNotEmpty && bad.isNotEmpty && change.isNotEmpty;

  JournalFormState({
    this.good = '', 
    this.bad = '', 
    this.change = '',
    this.isSaving = false,
  });

  JournalFormState copyWith({String? good, String? bad, String? change, bool? isSaving}) {
    return JournalFormState(
      good: good ?? this.good,
      bad: bad ?? this.bad,
      change: change ?? this.change,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}

class JournalFormNotifier extends StateNotifier<JournalFormState> {
  JournalFormNotifier() : super(JournalFormState());

  void setGood(String value) => state = state.copyWith(good: value);
  void setBad(String value) => state = state.copyWith(bad: value);
  void setChange(String value) => state = state.copyWith(change: value);
  void setSaving(bool value) => state = state.copyWith(isSaving: value);
}

class JournalFormScreen extends ConsumerWidget {
  const JournalFormScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formState = ref.watch(journalFormProvider);
    final notifier = ref.read(journalFormProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('New Journal Entry')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Placeholder for Image Capture (To be implemented later)
            Container(
              height: 200,
              color: Colors.grey[300],
              child: const Center(child: Icon(Icons.camera_alt, size: 48, color: Colors.grey)),
            ),
            const SizedBox(height: 16),
            
            TextFormField(
              key: const Key('field_good'),
              decoration: const InputDecoration(
                labelText: 'Good Points',
                hintText: 'What works well?',
                border: OutlineInputBorder(),
              ),
              onChanged: notifier.setGood,
              maxLines: 3,
            ),
            const SizedBox(height: 16),

            TextFormField(
              key: const Key('field_bad'),
              decoration: const InputDecoration(
                labelText: 'Bad Points',
                hintText: 'What needs improvement?',
                border: OutlineInputBorder(),
              ),
              onChanged: notifier.setBad,
              maxLines: 3,
            ),
            const SizedBox(height: 16),

            TextFormField(
              key: const Key('field_change'),
              decoration: const InputDecoration(
                labelText: 'Proposed Changes',
                hintText: 'How would you fix it?',
                border: OutlineInputBorder(),
              ),
              onChanged: notifier.setChange,
              maxLines: 3,
            ),
            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: (formState.isValid && !formState.isSaving)
                  ? () async {
                      notifier.setSaving(true);
                      try {
                        await ref.read(journalRepositoryProvider).saveEntry(
                          entryDate: DateTime.now(),
                          good: formState.good,
                          bad: formState.bad,
                          change: formState.change,
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Entry Saved!')),
                          );
                          Navigator.pop(context);
                        }
                      } catch (e) {
                         if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Error saving entry')),
                          );
                        }
                        notifier.setSaving(false);
                      }
                    } 
                  : null, // Disabled if invalid or saving
              child: formState.isSaving 
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) 
                : const Text('Save Entry'),
            ),
          ],
        ),
      ),
    );
  }
}
