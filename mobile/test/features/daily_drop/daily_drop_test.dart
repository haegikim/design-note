import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:design_note/features/daily_drop/domain/daily_outfit.dart";
import "package:design_note/features/daily_drop/presentation/daily_drop_screen.dart";
import "package:design_note/features/daily_drop/presentation/widgets/material_chip_bar.dart";
import "package:design_note/features/daily_drop/presentation/widgets/critique_spark_card.dart";
import "package:design_note/features/daily_drop/presentation/ai_remix_modal.dart";

void main() {
  group("DailyOutfit Model & Widgets", () {
    test("DailyOutfit fromJson and toJson", () {
      final json = {
        "id": 1,
        "date": "2026-09-02",
        "title": "Oversized Boucle Trench",
        "image_url": "https://example.com/image.jpg",
        "category": "Tailoring & Wool",
        "materials": [
          {"name": "Heavy Boucle Wool", "weight": "580gsm"}
        ],
        "palette": ["#1E293B", "#8C7A6B"],
        "critique_prompt": "Notice the shoulder line.",
      };

      final outfit = DailyOutfit.fromJson(json);
      expect(outfit.title, "Oversized Boucle Trench");
      expect(outfit.materials.length, 1);
      expect(outfit.palette.length, 2);
      expect(outfit.critiquePrompt, "Notice the shoulder line.");
    });

    testWidgets("CritiqueSparkCard displays prompt text", (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CritiqueSparkCard(prompt: "How does the heavy drape contrast with the denim?"),
          ),
        ),
      );

      expect(find.text("TODAY'S DESIGN SPARK"), findsOneWidget);
      expect(find.text("“How does the heavy drape contrast with the denim?”"), findsOneWidget);
    });

    testWidgets("MaterialChipBar displays detected textiles", (tester) async {
      final materials = [
        {"name": "Heavy Boucle", "weight": "580gsm"},
        {"name": "Raw Denim", "weight": "14oz"}
      ];
      final palette = ["#1E293B", "#8C7A6B"];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MaterialChipBar(materials: materials, palette: palette),
          ),
        ),
      );

      expect(find.text("IDENTIFIED TEXTILES & DETAILS"), findsOneWidget);
      expect(find.text("🧵 Heavy Boucle (580gsm)"), findsOneWidget);
      expect(find.text("🧵 Raw Denim (14oz)"), findsOneWidget);
      expect(find.text("COLOR PALETTE"), findsOneWidget);
    });

    testWidgets("DailyDropScreen renders weekly timeline, hero UI, and CTA", (tester) async {
      final testOutfit = DailyOutfit(
        id: 1,
        date: "2026-09-02",
        title: "Oversized Boucle Trench",
        imageUrl: "https://example.com/outfit.jpg",
        category: "Tailoring & Wool",
        materials: [
          {"name": "Heavy Boucle", "weight": "580gsm"}
        ],
        palette: ["#1E293B"],
        critiquePrompt: "Notice the shoulder line.",
        weeklyTheme: "Architectural Tailoring & Wool",
        weekNumber: 36,
        isLookOfTheWeek: true,
      );

      final testCapsule = WeeklyThemeCapsule(
        weekNumber: 36,
        weeklyTheme: "Architectural Tailoring & Wool",
        themeDescription: "Exploration of wool weights.",
        lookOfTheWeek: testOutfit,
        dailyOutfits: [testOutfit],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            weeklyThemeCapsuleProvider.overrideWith((ref) => Future.value(testCapsule)),
          ],
          child: const MaterialApp(
            home: DailyDropScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text("STUDIO NOTE"), findsOneWidget);
      expect(find.text("2/4 THIS WEEK"), findsOneWidget);
      expect(find.text("WEEK 36"), findsOneWidget);
      expect(find.text("ARCHITECTURAL TAILORING & WOOL"), findsOneWidget);
      expect(find.text("Oversized Boucle Trench"), findsOneWidget);
      expect(find.text("LOOK OF THE WEEK"), findsOneWidget);
      expect(find.text("✨ Tweak & Visualize with AI"), findsOneWidget);
      expect(find.text("Write Weekly Synthesis Critique (+1 Streak)"), findsOneWidget);
    });

    test("AIRemixResult fromJson parses properly", () {
      final json = {
        "original_image_url": "https://example.com/orig.jpg",
        "remixed_image_url": "https://example.com/remix.jpg",
        "tweak_prompt": "Swap to ripstop nylon",
        "physics_analysis": "Drape shifts from heavy wool to crisp lightweight tension.",
        "predicted_materials": ["Ripstop Nylon", "Polyester Membrane"],
      };

      final result = AIRemixResult.fromJson(json);
      expect(result.originalImageUrl, "https://example.com/orig.jpg");
      expect(result.remixedImageUrl, "https://example.com/remix.jpg");
      expect(result.tweakPrompt, "Swap to ripstop nylon");
      expect(result.physicsAnalysis, contains("crisp lightweight"));
      expect(result.predictedMaterials, hasLength(2));
    });

    testWidgets("AIRemixModal renders header, quota indicator, presets, and action CTA", (tester) async {
      final testOutfit = DailyOutfit(
        id: 42,
        date: "2026-09-02",
        title: "Experimental Parka",
        imageUrl: "https://example.com/outfit.jpg",
        category: "Outerwear",
        materials: [],
        palette: [],
        critiquePrompt: "Observe structural drape.",
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: AIRemixModal(outfit: testOutfit),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text("AI Visual Remix Studio"), findsOneWidget);
      expect(find.textContaining("left today"), findsOneWidget);
      expect(find.text("🧥 Ripstop Swap"), findsOneWidget);
      expect(find.text("✂️ Cropped Cut"), findsOneWidget);
      expect(find.text("DESCRIBE YOUR REDESIGN TWEAKS"), findsOneWidget);
      expect(find.text("Generate AI Remix"), findsOneWidget);
    });
  });
}

