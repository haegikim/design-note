import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers.dart';
import '../../../core/strings.dart';
import 'widgets/journal_image_picker.dart';
import 'widgets/journal_input_field.dart';
import 'widgets/streak_status_card.dart';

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
    const streak = StreakStatus(
      weeklyCount: 2,
      consecutiveMisses: 1,
      isCompliant: true,
    );

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.newEntryTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const StreakStatusCard(streak: streak),
            const SizedBox(height: 16),
            const JournalImagePicker(),
            const SizedBox(height: 16),
            
            JournalInputField(
              fieldKey: const Key('field_good'),
              label: AppStrings.labelGood,
              hint: AppStrings.hintGood,
              onChanged: notifier.setGood,
              maxLines: 3,
            ),
            const SizedBox(height: 16),

            JournalInputField(
              fieldKey: const Key('field_bad'),
              label: AppStrings.labelBad,
              hint: AppStrings.hintBad,
              onChanged: notifier.setBad,
              maxLines: 3,
            ),
            const SizedBox(height: 16),

            JournalInputField(
              fieldKey: const Key('field_change'),
              label: AppStrings.labelChange,
              hint: AppStrings.hintChange,
              onChanged: notifier.setChange,
              maxLines: 3,
            ),
            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: (formState.isValid && !formState.isSaving)
                  ? () => _submitEntry(context, ref, formState, notifier)
                  : null, 
              child: formState.isSaving 
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) 
                : const Text(AppStrings.saveEntry),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitEntry(
      BuildContext context, 
      WidgetRef ref, 
      JournalFormState formState, 
      JournalFormNotifier notifier) async {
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
          const SnackBar(content: Text(AppStrings.entrySaved)),
        );
        Navigator.pop(context);
      }
    } catch (e) {
       if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppStrings.errorSaving)),
        );
      }
      notifier.setSaving(false);
    }
  }
}
