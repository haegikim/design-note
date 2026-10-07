import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers.dart';
import '../../../core/strings.dart';
import '../../daily_drop/domain/daily_outfit.dart';
import '../../daily_drop/presentation/ai_remix_modal.dart';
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
  final int? outfitId;
  final String? remixImageUrl;

  bool get isValid => good.isNotEmpty && bad.isNotEmpty && change.isNotEmpty;

  JournalFormState({
    this.good = '', 
    this.bad = '', 
    this.change = '',
    this.isSaving = false,
    this.outfitId,
    this.remixImageUrl,
  });

  JournalFormState copyWith({
    String? good, 
    String? bad, 
    String? change, 
    bool? isSaving,
    int? outfitId,
    String? remixImageUrl,
  }) {
    return JournalFormState(
      good: good ?? this.good,
      bad: bad ?? this.bad,
      change: change ?? this.change,
      isSaving: isSaving ?? this.isSaving,
      outfitId: outfitId ?? this.outfitId,
      remixImageUrl: remixImageUrl ?? this.remixImageUrl,
    );
  }
}

class JournalFormNotifier extends StateNotifier<JournalFormState> {
  JournalFormNotifier() : super(JournalFormState());

  void initFromOutfit({required DailyOutfit outfit, String? remixUrl, String? change}) {
    state = state.copyWith(
      outfitId: outfit.id,
      remixImageUrl: remixUrl,
      change: change ?? '',
    );
  }

  void setGood(String value) => state = state.copyWith(good: value);
  void setBad(String value) => state = state.copyWith(bad: value);
  void setChange(String value) => state = state.copyWith(change: value);
  void setSaving(bool value) => state = state.copyWith(isSaving: value);
}

class JournalFormScreen extends ConsumerStatefulWidget {
  final DailyOutfit? initialOutfit;
  final String? initialRemixUrl;
  final String? initialProposedChange;

  const JournalFormScreen({
    super.key,
    this.initialOutfit,
    this.initialRemixUrl,
    this.initialProposedChange,
  });

  @override
  ConsumerState<JournalFormScreen> createState() => _JournalFormScreenState();
}

class _JournalFormScreenState extends ConsumerState<JournalFormScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.initialOutfit != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(journalFormProvider.notifier).initFromOutfit(
              outfit: widget.initialOutfit!,
              remixUrl: widget.initialRemixUrl,
              change: widget.initialProposedChange,
            );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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

            // Attached Outfit Banner
            if (widget.initialOutfit != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        widget.initialRemixUrl ?? widget.initialOutfit!.imageUrl,
                        width: 52,
                        height: 52,
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => Container(
                          width: 52,
                          height: 52,
                          color: const Color(0xFF1E293B),
                          child: const Icon(Icons.checkroom, color: Colors.white, size: 24),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.initialOutfit!.title,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.initialRemixUrl != null
                                ? '✨ AI Visual Remix Attached'
                                : widget.initialOutfit!.category,
                            style: TextStyle(
                              color: widget.initialRemixUrl != null
                                  ? const Color(0xFF4F46E5)
                                  : const Color(0xFF64748B),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ] else ...[
              const JournalImagePicker(),
              const SizedBox(height: 16),
            ],
            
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

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  AppStrings.labelChange,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                if (widget.initialOutfit != null)
                  TextButton.icon(
                    onPressed: () => AIRemixModal.show(context, widget.initialOutfit!),
                    icon: const Icon(Icons.auto_awesome, size: 14, color: Color(0xFF4F46E5)),
                    label: const Text('Visualize Tweak', style: TextStyle(fontSize: 11, color: Color(0xFF4F46E5), fontWeight: FontWeight.bold)),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      minimumSize: Size.zero,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),

            JournalInputField(
              fieldKey: const Key('field_change'),
              label: '',
              hint: AppStrings.hintChange,
              onChanged: notifier.setChange,
              maxLines: 3,
            ),
            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: (formState.isValid && !formState.isSaving)
                  ? () => _submitEntry(context, ref, formState, notifier)
                  : null, 
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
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

