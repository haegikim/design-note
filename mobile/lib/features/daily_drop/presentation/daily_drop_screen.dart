import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/daily_outfit.dart';
import '../data/daily_drop_repository.dart';
import 'widgets/fabric_zoom_viewer.dart';
import 'widgets/material_chip_bar.dart';
import 'widgets/critique_spark_card.dart';
import 'widgets/weekly_timeline_bar.dart';
import 'ai_remix_modal.dart';
import '../../../core/providers.dart';
import '../../journal/presentation/journal_form_screen.dart';

final weeklyThemeCapsuleProvider = FutureProvider<WeeklyThemeCapsule>((ref) async {
  final dio = ref.watch(dioProvider);
  final repo = DailyDropRepository(dio);
  return await repo.getWeeklyTheme();
});

class DailyDropScreen extends ConsumerStatefulWidget {
  const DailyDropScreen({super.key});

  @override
  ConsumerState<DailyDropScreen> createState() => _DailyDropScreenState();
}

class _DailyDropScreenState extends ConsumerState<DailyDropScreen> {
  DailyOutfit? _selectedOutfit;

  @override
  Widget build(BuildContext context) {
    final capsuleAsync = ref.watch(weeklyThemeCapsuleProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'STUDIO NOTE',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
                color: Color(0xFF0F172A),
              ),
            ),
            Text(
              'DAILY FASHION DROP',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              border: Border.all(color: const Color(0xFFFCD34D)),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.local_fire_department, color: Color(0xFFD97706), size: 14),
                SizedBox(width: 4),
                Text(
                  '2/4 THIS WEEK',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF92400E),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: capsuleAsync.when(
        data: (capsule) {
          final currentOutfit = _selectedOutfit ??
              (capsule.dailyOutfits.isNotEmpty ? capsule.dailyOutfits.first : DailyDropRepository.fallbackOutfit);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Weekly Thematic Strip & 7-Day Day Selector
                WeeklyTimelineBar(
                  capsule: capsule,
                  selectedOutfit: currentOutfit,
                  onSelectOutfit: (outfit) {
                    setState(() {
                      _selectedOutfit = outfit;
                    });
                  },
                ),
                const SizedBox(height: 14),

                // 2. Hero Look Card
                _buildHeroCard(context, currentOutfit),
                const SizedBox(height: 14),

                // 3. Material & Color Bar
                MaterialChipBar(
                  materials: currentOutfit.materials,
                  palette: currentOutfit.palette,
                ),
                const SizedBox(height: 14),

                // 4. Critique Spark Card
                CritiqueSparkCard(prompt: currentOutfit.critiquePrompt),
                const SizedBox(height: 16),

                // 5. AI Visual Remix Action Button
                OutlinedButton.icon(
                  onPressed: () => AIRemixModal.show(context, currentOutfit),
                  icon: const Icon(Icons.auto_awesome, size: 16, color: Color(0xFF4F46E5)),
                  label: const Text(
                    '✨ Tweak & Visualize with AI',
                    style: TextStyle(
                      color: Color(0xFF4F46E5),
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: const Color(0xFFEEF2FF),
                    side: const BorderSide(color: Color(0xFFC7D2FE), width: 1.2),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 8),

                // 6. Primary Write Critique CTA
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (ctx) => JournalFormScreen(initialOutfit: currentOutfit),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit_note, size: 18),
                  label: Text(
                    currentOutfit.isLookOfTheWeek
                        ? 'Write Weekly Synthesis Critique (+1 Streak)'
                        : 'Write Critique (+1 Streak)',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E293B),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF1E293B))),
        error: (_, __) => _buildHeroCard(context, DailyDropRepository.fallbackOutfit),
      ),
    );
  }

  Widget _buildHeroCard(BuildContext context, DailyOutfit outfit) {
    return GestureDetector(
      onTap: () => FabricZoomViewer.show(context, imageUrl: outfit.imageUrl, title: outfit.title),
      child: Container(
        height: 290,
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4)),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              outfit.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color: const Color(0xFF1E293B),
                child: const Center(
                  child: Icon(Icons.broken_image, color: Colors.white30, size: 48),
                ),
              ),
            ),
            // Gradient overlay
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black38,
                      Colors.transparent,
                      Colors.black87,
                    ],
                    stops: [0.0, 0.35, 1.0],
                  ),
                ),
              ),
            ),
            // Look of the Week Gold Ribbon or Category Tag
            Positioned(
              top: 14,
              left: 14,
              child: outfit.isLookOfTheWeek
                  ? Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 2)),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.emoji_events, color: Colors.white, size: 13),
                          SizedBox(width: 4),
                          Text(
                            'LOOK OF THE WEEK',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.65),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.auto_awesome, color: Color(0xFFF59E0B), size: 12),
                          const SizedBox(width: 4),
                          Text(
                            outfit.category.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
            // Zoom / Inspect button
            Positioned(
              top: 14,
              right: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.65),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.zoom_in, color: Colors.white, size: 12),
                    SizedBox(width: 3),
                    Text(
                      'Inspect Drape',
                      style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ),
            // Bottom title & curator note
            Positioned(
              bottom: 14,
              left: 14,
              right: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    outfit.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (outfit.curatorNote != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      outfit.curatorNote!,
                      style: const TextStyle(
                        color: Color(0xFFCBD5E1),
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ] else if (outfit.designerOrSource != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      outfit.designerOrSource!,
                      style: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

