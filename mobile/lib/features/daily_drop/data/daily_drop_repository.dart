import 'package:dio/dio.dart';
import '../domain/daily_outfit.dart';

class DailyDropRepository {
  final Dio _dio;

  DailyDropRepository(this._dio);

  // Fallback offline seed
  static final DailyOutfit fallbackOutfit = DailyOutfit(
    id: 1,
    date: DateTime.now().toIso8601String().split('T')[0],
    title: 'Oversized Bouclé Trench & Raw Denim',
    imageUrl: 'https://images.unsplash.com/photo-1548624149-f9b1859aa9d0?auto=format&fit=crop&w=1200&q=85',
    thumbnailUrl: 'https://images.unsplash.com/photo-1548624149-f9b1859aa9d0?auto=format&fit=crop&w=400&q=80',
    category: 'Tailoring & Wool',
    designerOrSource: 'Parisian Studio Study · Look 08',
    materials: [
      {'name': 'Heavy Bouclé Wool', 'weight': '580gsm', 'location': 'Outer Trench'},
      {'name': '14oz Raw Denim', 'weight': '14oz', 'location': 'Trousers'},
      {'name': 'Horn Button Closures', 'location': 'Front'}
    ],
    palette: ['#1E293B', '#8C7A6B', '#E5DFD5', '#475569', '#B8977E'],
    critiquePrompt: 'Notice how the stiff, structured bouclé shoulders balance the fluid drape of the wide-leg denim. What alternative closure or lining would you redesign for all-day mobility?',
    aiAnalysis: {
      'silhouette': 'Structured Cocoon / Dropped Shoulder',
      'drape': 'Heavy structured top with fluid columnar bottom',
    },
  );

  Future<DailyOutfit> getTodayOutfit({String? targetDate}) async {
    try {
      final response = await _dio.get(
        '/fashion/today',
        queryParameters: targetDate != null ? {'target_date': targetDate} : null,
      );
      if (response.statusCode == 200 && response.data != null) {
        return DailyOutfit.fromJson(Map<String, dynamic>.from(response.data as Map));
      }
    } catch (_) {
      // Return fallback on network error/offline
    }
    return fallbackOutfit;
  }

  Future<WeeklyThemeCapsule> getWeeklyTheme({String? targetDate}) async {
    try {
      final response = await _dio.get(
        '/fashion/weekly',
        queryParameters: targetDate != null ? {'target_date': targetDate} : null,
      );
      if (response.statusCode == 200 && response.data != null) {
        return WeeklyThemeCapsule.fromJson(Map<String, dynamic>.from(response.data as Map));
      }
    } catch (_) {}
    return WeeklyThemeCapsule(
      weekNumber: 36,
      weeklyTheme: 'Architectural Tailoring & Wool',
      themeDescription: 'Exploration of wool weights, sharp canvas structure, and asymmetrical proportions.',
      lookOfTheWeek: fallbackOutfit,
      dailyOutfits: [fallbackOutfit],
    );
  }

  Future<List<DailyOutfit>> getFeed({int limit = 10, int offset = 0}) async {

    try {
      final response = await _dio.get(
        '/fashion/feed',
        queryParameters: {'limit': limit, 'offset': offset},
      );
      if (response.statusCode == 200 && response.data is List) {
        return (response.data as List)
            .map((e) => DailyOutfit.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
    } catch (_) {}
    return [fallbackOutfit];
  }

  Future<AIRemixResult> generateRemix({
    required int outfitId,
    required String tweakPrompt,
    String? presetStyle,
  }) async {
    final response = await _dio.post(
      '/fashion/remix',
      data: {
        'outfit_id': outfitId,
        'tweak_prompt': tweakPrompt,
        if (presetStyle != null) 'preset_style': presetStyle,
      },
    );
    if (response.statusCode == 200 && response.data != null) {
      return AIRemixResult.fromJson(Map<String, dynamic>.from(response.data as Map));
    }
    throw Exception('Failed to generate remix: status ${response.statusCode}');
  }

  Future<Map<String, dynamic>> fetchQuota() async {
    try {
      final response = await _dio.get('/fashion/remix/quota');
      if (response.statusCode == 200 && response.data != null) {
        return Map<String, dynamic>.from(response.data as Map);
      }
    } catch (_) {}
    return {'daily_limit': 5, 'used_today': 0, 'remaining': 5};
  }
}
