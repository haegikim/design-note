import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/daily_outfit.dart';
import '../data/daily_drop_repository.dart';
import '../../../core/providers.dart';
import '../../journal/presentation/journal_form_screen.dart';

class AIRemixModal extends ConsumerStatefulWidget {
  final DailyOutfit outfit;

  const AIRemixModal({super.key, required this.outfit});

  static void show(BuildContext context, DailyOutfit outfit) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AIRemixModal(outfit: outfit),
    );
  }

  @override
  ConsumerState<AIRemixModal> createState() => _AIRemixModalState();
}

class _AIRemixModalState extends ConsumerState<AIRemixModal> {
  late final TextEditingController _promptController;
  AIRemixResult? _remixResult;
  bool _isLoading = false;
  String? _selectedPreset;
  int _remainingQuota = 5;
  String? _errorMessage;

  final List<String> _presets = [
    '🧥 Ripstop Swap',
    '✂️ Cropped Cut',
    '🌧️ Weatherproof',
    '🎨 Dark Palette',
  ];

  @override
  void initState() {
    super.initState();
    _promptController = TextEditingController(
      text: 'Swap heavy wool for lightweight slate-grey waterproof ripstop nylon with asymmetric zip and raglan sleeves.',
    );
    _remixResult = null;
    _loadQuota();
  }

  Future<void> _loadQuota() async {
    final dio = ref.read(dioProvider);
    final repo = DailyDropRepository(dio);
    final quota = await repo.fetchQuota();
    if (mounted) {
      setState(() {
        _remainingQuota = quota['remaining'] as int? ?? 5;
      });
    }
  }

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  Future<void> _handleGenerate() async {
    final prompt = _promptController.text.trim();
    if (prompt.isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final dio = ref.read(dioProvider);
    final repo = DailyDropRepository(dio);

    try {
      final res = await repo.generateRemix(
        outfitId: widget.outfit.id,
        tweakPrompt: prompt,
        presetStyle: _selectedPreset,
      );
      if (mounted) {
        setState(() {
          _remixResult = res;
          _isLoading = false;
          _remainingQuota = (_remainingQuota > 0) ? _remainingQuota - 1 : 0;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          if (e.toString().contains('429')) {
            _errorMessage = 'Daily limit of 5 remixes reached. Resets at midnight KST.';
          } else {
            _errorMessage = 'Could not generate remix. Please check prompt or try again.';
          }
        });
      }
    }
  }

  void _attachToJournal() {
    Navigator.of(context).pop();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => JournalFormScreen(
          initialOutfit: widget.outfit,
          initialRemixUrl: _remixResult?.remixedImageUrl,
          initialProposedChange: _promptController.text,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_awesome, color: Color(0xFF818CF8), size: 20),
                    const SizedBox(width: 8),
                    const Text(
                      'AI Visual Remix Studio',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF475569)),
                      ),
                      child: Text(
                        '$_remainingQuota/5 left today',
                        style: TextStyle(
                          color: _remainingQuota > 0 ? const Color(0xFF38BDF8) : const Color(0xFFF87171),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white54, size: 20),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFF1E293B)),

          // Scrollable Body
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Error Banner
                if (_errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF7F1D1D).withOpacity(0.5),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFEF4444)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: Color(0xFFFCA5A5), size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // Split Preview Container
                Container(
                  height: 220,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: const Color(0xFF1E293B),
                    border: Border.all(color: const Color(0xFF334155)),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Row(
                    children: [
                      // Before
                      Expanded(
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.network(
                              widget.outfit.imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (c, e, s) => Container(color: Colors.black26),
                            ),
                            Positioned(
                              top: 8,
                              left: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.7),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'ORIGINAL LOOK',
                                  style: TextStyle(color: Colors.white70, fontSize: 9, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(width: 2, color: const Color(0xFF818CF8)),
                      // After
                      Expanded(
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (_isLoading)
                              Container(
                                color: const Color(0xFF0F172A),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    CircularProgressIndicator(color: Color(0xFF818CF8)),
                                    SizedBox(height: 12),
                                    Text(
                                      'Rendering Redesign...',
                                      style: TextStyle(color: Color(0xFFA5B4FC), fontSize: 11),
                                    ),
                                  ],
                                ),
                              )
                            else if (_remixResult != null) ...[
                              Image.network(
                                _remixResult!.remixedImageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (c, e, s) => Container(color: Colors.black38),
                              ),
                              Positioned(
                                top: 8,
                                right: 8,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF4338CA).withOpacity(0.9),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: const [
                                      Icon(Icons.auto_awesome, color: Colors.white, size: 10),
                                      SizedBox(width: 3),
                                      Text(
                                        'AI REMIX',
                                        style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ] else
                              Container(
                                color: const Color(0xFF0F172A),
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Icon(Icons.palette_outlined, color: Colors.white24, size: 36),
                                    SizedBox(height: 8),
                                    Text(
                                      'Tap "Generate Remix" below to visualize your design changes',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.white38, fontSize: 11),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Prompt input
                const Text(
                  'DESCRIBE YOUR REDESIGN TWEAKS',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: Color(0xFF94A3B8),
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _promptController,
                  maxLines: 3,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFF1E293B),
                    hintText: 'E.g. Swap heavy wool for crisp nylon, crop to waist with asymmetric zip...',
                    hintStyle: const TextStyle(color: Colors.white38, fontSize: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFF475569)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFF334155)),
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // Preset chips
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _presets.map((preset) {
                    final isSelected = _selectedPreset == preset;
                    return ChoiceChip(
                      label: Text(
                        preset,
                        style: TextStyle(
                          fontSize: 10,
                          color: isSelected ? Colors.white : const Color(0xFFCBD5E1),
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: const Color(0xFF4F46E5),
                      backgroundColor: const Color(0xFF1E293B),
                      side: BorderSide(color: isSelected ? const Color(0xFF818CF8) : const Color(0xFF475569)),
                      padding: EdgeInsets.zero,
                      onSelected: (selected) {
                        setState(() {
                          _selectedPreset = selected ? preset : null;
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),

                // AI Analysis Card
                if (_remixResult?.physicsAnalysis != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      border: Border.all(color: const Color(0xFF334155)),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'AI TEXTILE & DESIGN CRITIQUE',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF38BDF8),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _remixResult!.physicsAnalysis!,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFFCBD5E1),
                            height: 1.4,
                          ),
                        ),
                        if (_remixResult!.predictedMaterials.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: _remixResult!.predictedMaterials.map((mat) {
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF334155),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  mat,
                                  style: const TextStyle(fontSize: 10, color: Color(0xFFE2E8F0)),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Action Buttons
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _handleGenerate,
                  icon: const Icon(Icons.auto_awesome, size: 16),
                  label: Text(
                    _isLoading
                        ? 'Rendering Remix...'
                        : (_remixResult != null ? 'Re-Generate Adjustments' : 'Generate AI Remix'),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4F46E5),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 8),

                if (_remixResult != null)
                  OutlinedButton.icon(
                    onPressed: _attachToJournal,
                    icon: const Icon(Icons.attach_file, size: 16, color: Color(0xFFA5B4FC)),
                    label: const Text(
                      'Attach Remix to Journal Critique',
                      style: TextStyle(color: Color(0xFFA5B4FC), fontWeight: FontWeight.bold),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF6366F1), width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
