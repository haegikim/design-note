class DailyOutfit {
  final int id;
  final String date;
  final String title;
  final String imageUrl;
  final String? thumbnailUrl;
  final String category;
  final String? designerOrSource;
  final List<Map<String, dynamic>> materials;
  final List<String> palette;
  final String critiquePrompt;
  final Map<String, dynamic>? aiAnalysis;
  final String? weeklyTheme;
  final int? weekNumber;
  final bool isLookOfTheWeek;
  final String? curatorNote;

  DailyOutfit({
    required this.id,
    required this.date,
    required this.title,
    required this.imageUrl,
    this.thumbnailUrl,
    required this.category,
    this.designerOrSource,
    this.materials = const [],
    this.palette = const [],
    required this.critiquePrompt,
    this.aiAnalysis,
    this.weeklyTheme,
    this.weekNumber,
    this.isLookOfTheWeek = false,
    this.curatorNote,
  });

  factory DailyOutfit.fromJson(Map<String, dynamic> json) {
    return DailyOutfit(
      id: json["id"] as int? ?? 1,
      date: json["date"] as String? ?? "",
      title: json["title"] as String? ?? "Today's Look",
      imageUrl: json["image_url"] as String? ?? "",
      thumbnailUrl: json["thumbnail_url"] as String?,
      category: json["category"] as String? ?? "Tailoring & Wool",
      designerOrSource: json["designer_or_source"] as String?,
      materials: (json["materials"] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
      palette: (json["palette"] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      critiquePrompt: json["critique_prompt"] as String? ?? "",
      aiAnalysis: json["ai_analysis"] != null
          ? Map<String, dynamic>.from(json["ai_analysis"] as Map)
          : null,
      weeklyTheme: json["weekly_theme"] as String?,
      weekNumber: json["week_number"] as int?,
      isLookOfTheWeek: json["is_look_of_the_week"] as bool? ?? false,
      curatorNote: json["curator_note"] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "date": date,
      "title": title,
      "image_url": imageUrl,
      "thumbnail_url": thumbnailUrl,
      "category": category,
      "designer_or_source": designerOrSource,
      "materials": materials,
      "palette": palette,
      "critique_prompt": critiquePrompt,
      "ai_analysis": aiAnalysis,
      "weekly_theme": weeklyTheme,
      "week_number": weekNumber,
      "is_look_of_the_week": isLookOfTheWeek,
      "curator_note": curatorNote,
    };
  }
}

class WeeklyThemeCapsule {
  final int weekNumber;
  final String weeklyTheme;
  final String themeDescription;
  final DailyOutfit? lookOfTheWeek;
  final List<DailyOutfit> dailyOutfits;

  WeeklyThemeCapsule({
    required this.weekNumber,
    required this.weeklyTheme,
    required this.themeDescription,
    this.lookOfTheWeek,
    this.dailyOutfits = const [],
  });

  factory WeeklyThemeCapsule.fromJson(Map<String, dynamic> json) {
    return WeeklyThemeCapsule(
      weekNumber: json["week_number"] as int? ?? 36,
      weeklyTheme: json["weekly_theme"] as String? ?? "Form & Structure",
      themeDescription: json["theme_description"] as String? ?? "",
      lookOfTheWeek: json["look_of_the_week"] != null
          ? DailyOutfit.fromJson(Map<String, dynamic>.from(json["look_of_the_week"] as Map))
          : null,
      dailyOutfits: (json["daily_outfits"] as List<dynamic>?)
              ?.map((e) => DailyOutfit.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          [],
    );
  }
}


class AIRemixResult {
  final String originalImageUrl;
  final String remixedImageUrl;
  final String tweakPrompt;
  final String? physicsAnalysis;
  final List<String> predictedMaterials;

  AIRemixResult({
    required this.originalImageUrl,
    required this.remixedImageUrl,
    required this.tweakPrompt,
    this.physicsAnalysis,
    this.predictedMaterials = const [],
  });

  factory AIRemixResult.fromJson(Map<String, dynamic> json) {
    return AIRemixResult(
      originalImageUrl: json["original_image_url"] as String? ?? "",
      remixedImageUrl: json["remixed_image_url"] as String? ?? "",
      tweakPrompt: json["tweak_prompt"] as String? ?? "",
      physicsAnalysis: json["physics_analysis"] as String?,
      predictedMaterials: (json["predicted_materials"] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }
}
